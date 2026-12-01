"""Smart ad suggestions grounded in a saved analysis. LLM drafts; code enforces what may be claimed."""
import re
from typing import Literal

from pydantic import BaseModel

from ..errors import TathyaError
from ..utils.text import clean
from .evidence import EvidenceStore
from .pipeline import confidence, valid_ids

# Per-channel copy limits (Google RSA: headline 30 / description 90).
LIMITS = {"google_search": (30, 90), "default": (60, 200)}
ABSOLUTES = re.compile(r"\b(best|#1|no\.?\s?1|number one|guaranteed?|100%|risk[- ]free|cure[sd]?|miracle|proven|unbeatable)\b", re.I)

PERSONAS = {
    "customer": "Ads shown to CONSUMERS considering this product/category. Lead with a real customer pain point or a SUPPORTED claim; "
                "build trust with honest, checkable messages (e.g. what real buyers report). Never promise a fix or benefit that is not in supported_claims.",
    "entrepreneur": "Ad concepts an ENTREPRENEUR can run to VALIDATE and launch into the market gap: demand-test ads aimed at the underserved "
                    "segment (use clusters/opportunities and trend facts). Frame as tests of a proposed offer, not claims about an existing product.",
    "business": "Ads an existing BRAND/SELLER can run honestly: advertise only supported_claims and strengths; where complaints exist, "
                "suggest transparent messaging about what the brand can verify. Do not advertise anything listed in do_not_claim.",
}


class AdIdea(BaseModel):
    channel: str
    headline: str
    body: str
    call_to_action: str = ""
    target_segment: str = ""
    angle: Literal["pain_point", "supported_claim", "market_gap", "trust", "comparison"] = "pain_point"
    claims_used: list[str] = []
    evidence_ids: list[str] = []
    rationale: str = ""


class Insight(BaseModel):
    insight: str
    evidence_ids: list[str] = []


class AdsLLM(BaseModel):
    ideas: list[AdIdea] = []
    persona_insights: list[Insight] = []


def _trim(text: str, limit: int) -> tuple[str, bool]:
    text = clean(text, 400)
    if len(text) <= limit:
        return text, False
    cut = text[:limit].rsplit(" ", 1)[0].rstrip(",;:- ")
    return (cut or text[:limit]), True


def _norm(s: str) -> str:
    return re.sub(r"\s+", " ", (s or "").strip().lower())


def context_from(report: dict) -> dict:
    """Deterministic extraction of what a saved analysis allows us to say."""
    r, kind = report["result"], report["type"]
    ctx = {"kind": kind, "supported": [], "do_not_claim": [], "strengths": [], "pain_points": [],
           "opportunities": [], "facts": [], "subject": ""}
    if kind == "transparency":
        ctx["subject"] = " ".join(x for x in (r.get("brand"), r.get("product")) if x)
        for c in r.get("claim_analysis", []):
            if c["verdict"] == "supported":
                ctx["supported"].append({"claim": c["claim"], "evidence_ids": c["supporting_evidence_ids"]})
            else:
                ctx["do_not_claim"].append({"claim": c["claim"], "verdict": c["verdict"],
                                            "evidence_ids": c.get("contradicting_evidence_ids", [])})
        op = r.get("customer_opinions") or {}
        ctx["strengths"] = [{"theme": t["theme"], "evidence_ids": t["evidence_ids"]} for t in op.get("positive_themes", [])]
        ctx["pain_points"] = [{"theme": t["theme"], "severity": t.get("severity"), "evidence_ids": t["evidence_ids"]}
                              for t in op.get("complaint_themes", [])]
        ctx["facts"] = [{"fact": f["fact"], "evidence_ids": [f["evidence_id"]]} for f in r.get("verified_facts", [])]
    elif kind == "demand":
        ctx["subject"] = " ".join(x for x in (r.get("topic"), r.get("location")) if x)
        ctx["pain_points"] = [{"theme": c["theme"], "category": c["category"], "location_specific": c["location_specific"],
                               "evidence_ids": c["evidence_ids"]} for c in r.get("clusters", [])]
        ctx["opportunities"] = [{"title": o["title"], "rationale": o["rationale"], "target_segment": o["target_segment"],
                                 "evidence_ids": o["evidence_ids"]} for o in r.get("opportunities", [])]
        ctx["facts"] = [{"fact": f["fact"], "evidence_ids": []} for f in r.get("verified_facts", []) if f.get("fact")]
    elif kind == "comparison":
        a, b = r.get("product_a", {}), r.get("product_b", {})
        ctx["subject"] = f"{a.get('name', '')} vs {b.get('name', '')}"
        for m in (r.get("similarity") or {}).get("matching_attributes", []):
            ids = (a.get("attributes", {}).get(m["attribute"]) or {}).get("evidence_ids", [])
            ctx["facts"].append({"fact": f"Both list {m['attribute']}: {m['a']}", "evidence_ids": ids})
    return ctx


async def run(svc, req, tracker):
    report = await svc.store.get_report(req.analysis_id)
    if not report:
        raise TathyaError("No saved analysis with that id", code="analysis_not_found", status_code=404)
    if report["type"] == "ads" or not isinstance(report.get("result"), dict):
        raise TathyaError("Pick an analysis of type transparency, comparison or demand", code="invalid_source", status_code=400)

    src = report["result"]
    ctx = context_from(report)
    source = {"analysis_id": req.analysis_id, "type": report["type"], "subject": ctx["subject"]}
    limitations = ["Drafts only: verify every claim and check each ad platform's policies before publishing.",
                   "Suggestions are grounded in public snippets from the source analysis, not in sales or campaign data."]
    base = {"persona": req.persona, "source": source, "audience_context": {k: ctx[k] for k in
            ("strengths", "pain_points", "opportunities", "facts")}, "do_not_claim": ctx["do_not_claim"]}
    empty = EvidenceStore()

    if src.get("status") != "ok" or not (ctx["pain_points"] or ctx["supported"] or ctx["opportunities"] or ctx["facts"]):
        data = {"type": "ads", "status": "insufficient_evidence", **base, "suggestions": [], "persona_insights": [],
                "message": "The source analysis has too little verified evidence to base ads on.",
                "evidence": [], "sources": [], "limitations": limitations}
        data["_store"] = empty
        return "insufficient_evidence", data

    ev_list = src.get("evidence", [])
    by_id = {e["id"]: e for e in ev_list}
    lim = {c: LIMITS.get(c, LIMITS["default"]) for c in req.channels}
    out: AdsLLM = await svc.llm.json_call(
        f"Persona: {req.persona}. {PERSONAS[req.persona]} Create up to {req.count} ad ideas spread over the requested channels, "
        f"in language '{req.language}' ('hinglish' = Hindi in Roman script). Respect max lengths in `limits` as (headline, body) "
        "characters. `claims_used` may contain ONLY strings copied exactly from `supported_claims`; if none apply, leave it empty. "
        "Every idea must cite evidence_ids from `evidence`. Never use superlatives or guarantees (best, #1, guaranteed, 100%, "
        "proven). Never advertise anything in `do_not_claim`. Add up to 3 persona_insights explaining what this persona should know.",
        {"persona": req.persona, "goal": req.goal, "language": req.language, "channels": req.channels, "count": req.count,
         "limits": lim, "subject": ctx["subject"], "supported_claims": [c["claim"] for c in ctx["supported"]],
         "do_not_claim": [c["claim"] for c in ctx["do_not_claim"]], "strengths": ctx["strengths"],
         "pain_points": ctx["pain_points"], "opportunities": ctx["opportunities"], "facts": ctx["facts"],
         "evidence": [{"id": e["id"], "publisher": e.get("publisher"), "text": e["text"]} for e in ev_list]},
        AdsLLM)

    allowed = {_norm(c["claim"]) for c in ctx["supported"]}
    cited, ideas, dropped = set(), [], 0
    for i in out.ideas:
        ids = valid_ids(i.evidence_ids, by_id)
        if (not ids or i.channel not in lim or any(_norm(c) not in allowed for c in i.claims_used)):
            dropped += 1  # untraceable, wrong channel, or uses a claim the evidence does not support
            continue
        hmax, bmax = lim[i.channel]
        head, t1 = _trim(i.headline, hmax)
        body, t2 = _trim(i.body, bmax)
        flags = (["trimmed_to_channel_limit"] if t1 or t2 else []) + \
                (["absolute_claim_language"] if ABSOLUTES.search(f"{head} {body}") else [])
        cited.update(ids)
        ideas.append({"channel": i.channel, "headline": head, "body": body, "call_to_action": clean(i.call_to_action, 40),
                      "target_segment": clean(i.target_segment, 160), "angle": i.angle, "claims_used": i.claims_used,
                      "rationale": clean(i.rationale, 300), "type": "ai_interpretation", "evidence_ids": ids,
                      "confidence": confidence(ids, by_id), "compliance_flags": flags, "needs_review": bool(flags)})
        if len(ideas) >= req.count:
            break
    insights = []
    for p in out.persona_insights[:3]:
        ids = valid_ids(p.evidence_ids, by_id)
        if ids:
            cited.update(ids)
            insights.append({"insight": clean(p.insight, 300), "evidence_ids": ids, "type": "ai_interpretation"})

    if dropped:
        tracker.warnings.append(f"{dropped} AI idea(s) dropped: untraceable evidence, unsupported claim, or wrong channel")
    status = "ok" if ideas else "insufficient_evidence"
    data = {"type": "ads", "status": status, **base, "suggestions": ideas, "persona_insights": insights,
            "evidence": [e for e in ev_list if e["id"] in cited],
            "sources": sorted({e["source_url"] for e in ev_list if e["id"] in cited and e.get("source_url")}),
            "limitations": limitations}
    data["_store"], data["_ads"] = empty, ideas
    return status, data
