import asyncio
import re

from pydantic import BaseModel

from ..utils.text import alnum, clean, jaccard
from .evidence import EvidenceStore
from .pipeline import confidence, envelope_data, safe_call, valid_ids

WEIGHTS = {"model_number": 0.25, "attributes": 0.40, "text": 0.15, "category": 0.05, "price": 0.15}


class Attr(BaseModel):
    value: str
    evidence_ids: list[str] = []


class Manufacturer(BaseModel):
    name: str
    evidence_ids: list[str] = []


class ProductProfile(BaseModel):
    brand: str | None = None
    model_number: str | None = None
    category: str | None = None
    manufacturer: Manufacturer | None = None
    attributes: dict[str, Attr] = {}
    description_summary: str = ""


class CompareLLM(BaseModel):
    product_a: ProductProfile
    product_b: ProductProfile


TASK = (
    "Extract a normalised profile for product A and product B ONLY from evidence whose `tag` is 'a' or 'b' respectively. "
    "Fields: brand, model_number, category, manufacturer (only if an evidence item explicitly states who manufactures it), "
    "attributes (specification key -> value, e.g. 'battery': '5000 mAh'; use short lowercase keys shared across products where possible), "
    "description_summary. Every attribute and manufacturer must cite evidence ids. Use null/omit when evidence is silent. "
    "Do not infer shared manufacturers; do not guess model numbers."
)


async def run(svc, req, tracker):
    country = req.country or svc.settings.default_country
    ev = EvidenceStore()
    warnings_extra = []

    shop_a = await safe_call(svc, "shopping", {"query": req.product_a, "country": country}, tracker, req.force_refresh)
    list_a = ev.ingest_shopping(shop_a, tag="a", limit=5) if shop_a else []
    candidates = []
    list_b = []
    name_b = req.product_b
    if name_b:
        shop_b = await safe_call(svc, "shopping", {"query": name_b, "country": country}, tracker, req.force_refresh)
        list_b = ev.ingest_shopping(shop_b, tag="b", limit=5) if shop_b else []
    elif req.discover_similar and shop_a:
        # similar products from other sellers/brands in the same Google Shopping result set
        top_a = _best(list_a, req.product_a)
        for l in list_a:
            if l is top_a or not l.get("title"):
                continue
            candidates.append({"title": l["title"], "seller": l.get("seller"), "url": l["url"],
                               "title_similarity": round(jaccard(l["title"], top_a["title"] if top_a else req.product_a), 2),
                               "evidence_id": l["evidence_id"]})
        candidates.sort(key=lambda c: -c["title_similarity"])
        if candidates:
            pick = next(l for l in list_a if l["evidence_id"] == candidates[0]["evidence_id"])
            list_b, name_b = [pick], pick["title"]
            # re-tag that listing evidence as B
            for e in ev.items:
                if e["id"] == pick["evidence_id"]:
                    e["tag"] = "b"

    top_a, top_b = _best(list_a, req.product_a), _best(list_b, name_b or "")

    async def details(name, top, tag):
        calls = [safe_call(svc, "search", {"query": f"{name} specifications model number manufacturer",
                                           "country": country, "results": 10}, tracker, req.force_refresh)]
        if top and top.get("page_token"):
            calls.append(safe_call(svc, "immersive", {"page_token": top["page_token"]}, tracker, req.force_refresh))
        res = await asyncio.gather(*calls)
        if res[0]:
            ev.ingest_search(res[0], tag, limit=8)
        if len(res) > 1 and res[1]:
            ev.ingest_immersive(res[1], top["url"], tag)

    if name_b:
        await details(req.product_a, top_a, "a")
        await details(name_b, top_b, "b")
    else:
        await details(req.product_a, top_a, "a")

    limitations = ["Similarity reflects publicly listed attributes only and is NOT proof of a shared manufacturer.",
                   "Specifications come from search snippets and Google Shopping panels; missing fields are treated as unknown."]
    na, nb = ev.count(tag="a"), ev.count(tag="b")
    if not name_b or na < 2 or nb < 2 or len(ev.items) < svc.settings.min_evidence:
        body = {"product_a": req.product_a, "product_b": name_b, "similar_candidates": candidates,
                "message": "Not enough public evidence for both products to produce a reliable comparison."
                           if name_b else "No comparable second product could be discovered from the available data."}
        data = envelope_data("comparison", "insufficient_evidence", body, ev, set(), limitations)
        data["_store"] = ev
        return "insufficient_evidence", data

    out: CompareLLM = await svc.llm.json_call(
        TASK, {"product_a": req.product_a, "product_b": name_b, "evidence": ev.for_llm()}, CompareLLM)
    by_id = ev.by_id()
    pa, pb = _clean_profile(out.product_a, by_id), _clean_profile(out.product_b, by_id)
    sc = score(pa, pb, list_a, list_b, top_a, top_b)

    cited = set()
    for p in (pa, pb):
        for a in p["attributes"].values():
            cited.update(a["evidence_ids"])
        if p["manufacturer"]:
            cited.update(p["manufacturer"]["evidence_ids"])
    for l in (top_a, top_b):
        if l and l.get("evidence_id"):
            cited.add(l["evidence_id"])

    mfr = None
    ma, mb = pa["manufacturer"], pb["manufacturer"]
    if ma and mb and alnum(ma["name"]) == alnum(mb["name"]):
        ids = ma["evidence_ids"] + mb["evidence_ids"]
        mfr = {"type": "verified_fact_from_source", "manufacturer": ma["name"], "evidence_ids": ids,
               "note": "Both products' sources name this manufacturer. Treat as a lead, not a conclusion.",
               "confidence": confidence(ids, by_id)}

    label = ("highly_similar" if sc["score"] >= 0.8 and sc["compared_attributes"] >= 5
             else "similar" if sc["score"] >= 0.55 else "different")
    ev_ids = sorted(cited)
    body = {"product_a": {"name": req.product_a, **pa}, "product_b": {"name": name_b, **pb},
            "similar_candidates": candidates,
            "similarity": {"type": "calculated", "score": sc["score"], "relationship": label,
                           "components": sc["components"], "weights_used": sc["weights_used"],
                           "matching_attributes": sc["matching"], "differing_attributes": sc["differing"],
                           "only_in_a": sc["only_a"], "only_in_b": sc["only_b"],
                           "confidence": {"label": "high" if sc["compared_attributes"] >= 6 else
                                          "medium" if sc["compared_attributes"] >= 3 else "low",
                                          "compared_attributes": sc["compared_attributes"],
                                          **{k: v for k, v in confidence(ev_ids, by_id).items() if k == "independent_sources"}}},
            "possible_common_manufacturer": mfr,
            "ai_summary": {"type": "ai_interpretation",
                           "text": f"Calculated attribute similarity is {sc['score']} ({label}); "
                                   "this does not establish a shared manufacturer."}}
    status = "ok" if sc["compared_attributes"] or sc["components"] else "insufficient_evidence"
    data = envelope_data("comparison", status, body, ev, cited, limitations)
    data["_store"] = ev
    return status, data


def _best(listings, name):
    return max(listings, key=lambda l: jaccard(l.get("title", ""), name), default=None) if listings else None


def _clean_profile(p: ProductProfile, by_id) -> dict:
    attrs = {}
    for k, a in p.attributes.items():
        ids = valid_ids(a.evidence_ids, by_id)
        if ids and a.value:
            attrs[clean(k, 60).lower()] = {"value": clean(a.value, 120), "evidence_ids": ids}
    mf = None
    if p.manufacturer and p.manufacturer.name:
        ids = valid_ids(p.manufacturer.evidence_ids, by_id)
        if ids:
            mf = {"name": clean(p.manufacturer.name, 120), "evidence_ids": ids}
    return {"brand": p.brand, "model_number": p.model_number, "category": p.category,
            "manufacturer": mf, "attributes": attrs, "description_summary": clean(p.description_summary, 400)}


_NUM = re.compile(r"\d+(?:[.,]\d+)?")


def _norm_val(v: str) -> str:
    return re.sub(r"[^a-z0-9.]", "", v.lower())


def _num(v: str):
    m = _NUM.search(v)
    return float(m.group().replace(",", ".")) if m else None


def _attr_match(a: str, b: str) -> bool:
    if _norm_val(a) == _norm_val(b):
        return True
    na, nb = _num(a), _num(b)
    if na is not None and nb is not None and na and nb:
        unit_a, unit_b = re.sub(r"[\d.,\s]", "", a.lower()), re.sub(r"[\d.,\s]", "", b.lower())
        return unit_a == unit_b and abs(na - nb) / max(na, nb) <= 0.02
    return False


def score(pa, pb, list_a, list_b, top_a, top_b) -> dict:
    comps = {}
    ma, mb = alnum(pa["model_number"] or ""), alnum(pb["model_number"] or "")
    if ma and mb:
        comps["model_number"] = 1.0 if ma == mb else 0.0
    aa, ab = pa["attributes"], pb["attributes"]
    shared = set(aa) & set(ab)
    matching, differing = [], []
    for k in sorted(shared):
        row = {"attribute": k, "a": aa[k]["value"], "b": ab[k]["value"]}
        (matching if _attr_match(aa[k]["value"], ab[k]["value"]) else differing).append(row)
    if shared:
        comps["attributes"] = round(len(matching) / len(shared), 3)
    if pa["description_summary"] and pb["description_summary"]:
        comps["text"] = round(jaccard(pa["description_summary"], pb["description_summary"]), 3)
    if pa["category"] and pb["category"]:
        comps["category"] = round(jaccard(pa["category"], pb["category"]), 3)
    pr_a, pr_b = (top_a or {}).get("extracted_price"), (top_b or {}).get("extracted_price")
    if pr_a and pr_b:
        comps["price"] = round(min(pr_a, pr_b) / max(pr_a, pr_b), 3)
    total_w = sum(WEIGHTS[k] for k in comps)
    final = round(sum(WEIGHTS[k] * v for k, v in comps.items()) / total_w, 3) if total_w else 0.0
    return {"score": final, "components": comps,
            "weights_used": {k: round(WEIGHTS[k] / total_w, 3) for k in comps} if total_w else {},
            "matching": matching, "differing": differing, "compared_attributes": len(shared),
            "only_a": sorted(set(aa) - set(ab)), "only_b": sorted(set(ab) - set(aa))}
