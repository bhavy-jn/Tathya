import asyncio
from typing import Literal

from pydantic import BaseModel, Field

from ..utils.text import clean
from ..utils.product_matching import match_product
from .evidence import EvidenceStore, official_tokens
from .pipeline import confidence, envelope_data, safe_call, valid_ids


class ClaimVerdict(BaseModel):
    claim: str
    source_evidence_ids: list[str] = Field(default_factory=list)
    verdict: Literal["supported", "contradicted", "inconclusive"] = "inconclusive"
    reasoning: str = ""
    supporting_ids: list[str] = Field(default_factory=list)
    contradicting_ids: list[str] = Field(default_factory=list)


class Theme(BaseModel):
    theme: str
    severity: Literal["low", "medium", "high"] = "medium"
    evidence_ids: list[str] = Field(default_factory=list)


class TransparencyLLM(BaseModel):
    claims: list[ClaimVerdict] = Field(default_factory=list)
    overall_sentiment: Literal["positive", "mixed", "negative", "unknown"] = "unknown"
    sentiment_summary: str = ""
    positive_themes: list[Theme] = Field(default_factory=list)
    complaint_themes: list[Theme] = Field(default_factory=list)
    summary: str = ""


TASK = (
    "Evaluate brand claims for the product against customer feedback evidence. "
    "1) If `provided_claims` is non-empty, evaluate exactly those; otherwise extract up to 6 concrete, testable claims "
    "from evidence with kind official/listing/spec (cite them in source_evidence_ids). "
    "2) For each claim give a verdict: 'supported' only if feedback evidence confirms it, 'contradicted' only if feedback "
    "evidence conflicts with it, else 'inconclusive'. List the supporting_ids / contradicting_ids. "
    "3) Summarise customer sentiment and recurring positive themes and complaint themes, each with evidence ids "
    "(use feedback-tagged evidence for customer opinions). 4) Write a 2-3 sentence neutral summary."
)


async def run(svc, req, tracker) -> tuple[str, dict]:
    country = req.country or svc.settings.default_country
    brand = req.brand or ""
    label = f"{brand} {req.product}".strip()

    ev = EvidenceStore()
    tok = official_tokens(brand, req.official_url)

    shop = await safe_call(
        svc,
        "shopping",
        {"query": label, "country": country},
        tracker,
        req.force_refresh
    )

    listings = ev.ingest_shopping(shop, limit=5) if shop else []

    plan = [
        (f"{label} official features specifications", "official"),
        (f"{label} review problems complaints", "feedback"),
        (f"{label} not working issues reddit", "feedback")
    ]

    results = await asyncio.gather(*[
        safe_call(
            svc,
            "search",
            {"query": q, "country": country, "results": 10},
            tracker,
            req.force_refresh
        )
        for q, _ in plan
    ])

    for (q, tag), resp in zip(plan, results):
        if resp:
            ev.ingest_search(resp, tag, tok)

    top = next(
        (l for l in listings if l.get("page_token")),
        None
    )

    if top:
        imm = await safe_call(
            svc,
            "immersive",
            {"page_token": top["page_token"]},
            tracker,
            req.force_refresh
        )

        if imm:
            ev.ingest_immersive(
                imm,
                top["url"],
                "feedback"
            )

    if req.include_news:
        news = await safe_call(
            svc,
            "news",
            {"query": label, "country": country},
            tracker,
            req.force_refresh
        )

        if news:
            ev.ingest_news(news)

    # Match collected evidence against the requested product.
    for item in ev.items:
        match = match_product(
            req.product,
            brand,
            f"{item.get('title', '')} {item.get('text', '')}"
        )

        item["product_match"] = match.classification
        item["relevance_score"] = match.score
        item["match_reason"] = match.reason

    # Only exact-product evidence can support product-specific claims.
    exact_evidence = [
        item for item in ev.items
        if item["product_match"] == "exact"
    ]

    exact_evidence_ids = {
        item["id"] for item in exact_evidence
    }

    exact_listings = [
        listing for listing in listings
        if listing.get("evidence_id") in exact_evidence_ids
    ]

    # Separate official-source statements from marketplace information.
    facts = _facts(exact_evidence)
    marketplace_facts = _marketplace_facts(exact_listings)

    feedback_n = sum(
        1 for e in exact_evidence
        if e["tag"] == "feedback" or e["kind"] == "review"
    )

    limitations = [
        "Customer opinions come from public search snippets and Google Shopping panels, not full review corpora.",
        "Scrapingdog access is limited to Google endpoints; no marketplace-specific review APIs are used.",
        "Only evidence matching the requested product identity is used for claim verdicts; related products are excluded.",
        "Official-source statements are not independently laboratory verified.",
        "Marketplace prices, ratings and review counts are listing information, not independently verified specifications."
    ]

    if (
        len(exact_evidence) < svc.settings.min_evidence
        or feedback_n < 2
    ):
        body = {
            "product": req.product,
            "brand": req.brand,
            "verified_facts": facts,
            "marketplace_facts": marketplace_facts,
            "customer_opinions": None,
            "claim_analysis": [],
            "message": (
                "Not enough public evidence was collected "
                "to assess these claims reliably."
            )
        }

        fact_ids = {
            f["evidence_id"] for f in facts
        }

        listing_ids = {
            f["evidence_id"] for f in marketplace_facts
        }

        return (
            "insufficient_evidence",
            envelope_data(
                "transparency",
                "insufficient_evidence",
                body,
                ev,
                fact_ids | listing_ids,
                limitations
            ) | {
                "_listings": listings,
                "_store": ev
            }
        )

    # Send only exact-product evidence to Gemini.
    llm_evidence = [
        {
            "id": e["id"],
            "kind": e["kind"],
            "tag": e["tag"],
            "publisher": e["publisher"],
            "title": e["title"],
            "text": e["text"],
            "product_match": e["product_match"],
            "relevance_score": e["relevance_score"]
        }
        for e in exact_evidence
    ]

    out: TransparencyLLM = await svc.llm.json_call(
        TASK,
        {
            "product": req.product,
            "brand": req.brand,
            "provided_claims": req.claims or [],
            "evidence": llm_evidence
        },
        TransparencyLLM
    )

    # Validate citations only against exact-product evidence.
    by_id = {
        e["id"]: e for e in exact_evidence
    }

    cited: set[str] = set()
    claims, claim_rows = [], []

    for c in out.claims[:10]:
        sup = valid_ids(c.supporting_ids, by_id)
        con = valid_ids(c.contradicting_ids, by_id)

        verdict = c.verdict

        if verdict == "supported" and not sup:
            verdict = "inconclusive"

        if verdict == "contradicted" and not con:
            verdict = "inconclusive"

        src = valid_ids(c.source_evidence_ids, by_id)

        used = src + sup + con
        cited |= set(used)

        row = {
            "claim": clean(c.claim, 300),
            "verdict": verdict,
            "type": "ai_interpretation",
            "reasoning": clean(c.reasoning, 500),
            "claim_source_ids": src,
            "supporting_evidence_ids": sup,
            "contradicting_evidence_ids": con,
            "confidence": (
                confidence(sup + con, by_id)
                if verdict != "inconclusive"
                else confidence(used, by_id)
            )
        }

        claims.append(row)

        claim_rows.append({
            "claim": row["claim"],
            "verdict": verdict,
            "source_ids": src
        })

    def themes(ts):
        res = []

        for t in ts:
            ids = valid_ids(t.evidence_ids, by_id)

            if ids:
                cited.update(ids)

                res.append({
                    "theme": clean(t.theme, 200),
                    "severity": t.severity,
                    "evidence_ids": ids,
                    "confidence": confidence(ids, by_id),
                    "type": "customer_opinion"
                })

        return res

    body = {
        "product": req.product,
        "brand": req.brand,
        "verified_facts": facts,
        "marketplace_facts": marketplace_facts,
        "customer_opinions": {
            "type": "customer_opinion",
            "overall_sentiment": out.overall_sentiment,
            "summary": clean(out.sentiment_summary, 600),
            "positive_themes": themes(out.positive_themes),
            "complaint_themes": themes(out.complaint_themes)
        },
        "claim_analysis": claims,
        "ai_summary": {
            "type": "ai_interpretation",
            "text": clean(out.summary, 800)
        }
    }

    for f in facts:
        cited.add(f["evidence_id"])

    for f in marketplace_facts:
        cited.add(f["evidence_id"])

    status = "ok" if claims else "insufficient_evidence"

    data = envelope_data(
        "transparency",
        status,
        body,
        ev,
        cited,
        limitations
    )

    data["_listings"] = listings
    data["_store"] = ev
    data["_claims"] = claim_rows

    return status, data


def _facts(evidence):
    """Extract statements attributed to exact-product official sources."""
    out = []
    seen = set()

    for item in evidence:
        if item.get("kind") not in ("official", "spec"):
            continue

        if item.get("tag") != "official":
            continue

        if not item.get("source_url"):
            continue

        statement = clean(item.get("text", ""), 500)

        if len(statement) < 25:
            continue

        key = (item["id"], statement.lower())

        if key in seen:
            continue

        seen.add(key)

        out.append({
            "type": "source_statement",
            "fact": statement,
            "source_url": item["source_url"],
            "evidence_id": item["id"],
            "verification": "official_source_statement"
        })

    return out


def _marketplace_facts(listings):
    """Keep marketplace listing information separate from specifications."""
    out = []

    for listing in listings:
        if not listing.get("evidence_id"):
            continue

        bits = [
            b for b in (
                f"price {listing['price']}" if listing.get("price") else None,
                f"rating {listing['rating']}" if listing.get("rating") else None,
                f"{listing['reviews']} reviews" if listing.get("reviews") else None
            )
            if b
        ]

        out.append({
            "type": "marketplace_listing",
            "title": clean(listing.get("title", ""), 200),
            "seller": clean(listing.get("seller") or "", 100),
            "details": ", ".join(bits),
            "source_url": listing.get("url") or "",
            "evidence_id": listing["evidence_id"]
        })

    return out