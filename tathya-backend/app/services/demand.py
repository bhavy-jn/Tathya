import asyncio
from statistics import mean
from typing import Literal

from pydantic import BaseModel

from ..utils.text import clean
from .evidence import EvidenceStore
from .pipeline import confidence, envelope_data, safe_call, valid_ids


class Cluster(BaseModel):
    theme: str
    type: Literal["problem", "feature_request", "unmet_need"] = "problem"
    description: str = ""
    evidence_ids: list[str] = []


class Opportunity(BaseModel):
    title: str
    rationale: str = ""
    target_segment: str = ""
    cluster_themes: list[str] = []
    evidence_ids: list[str] = []


class DemandLLM(BaseModel):
    clusters: list[Cluster] = []
    opportunities: list[Opportunity] = []
    emerging_signals: list[Cluster] = []
    summary: str = ""


TASK = (
    "From the evidence (search snippets of discussions, reviews, complaints, news) cluster recurring customer problems, "
    "feature requests and unmet needs about the topic. Each cluster needs >=2 evidence ids from different items where possible. "
    "Then propose business opportunities that directly follow from clusters (cite evidence ids and cluster_themes). "
    "`emerging_signals` are newer or less frequent themes seen only in news/recent items. Do not size markets or invent statistics."
)


async def run(svc, req, tracker):
    country = req.country or svc.settings.default_country
    topic, loc = req.topic, req.location
    ev = EvidenceStore()

    plan = [(f"{topic} common problems complaints", "general"),
            (f"{topic} wish it had feature request", "general"),
            (f"{topic} reddit forum frustrations unmet need", "general")]
    if loc:
        plan += [(f"{topic} {loc} shortage not available complaints", "location"),
                 (f"best {topic} in {loc} problems", "location")]
    calls = [safe_call(svc, "search", {"query": q, "country": country, "results": 10}, tracker, req.force_refresh)
             for q, _ in plan]
    trend_call = None
    if req.include_trends:
        trend_call = safe_call(svc, "trends", {"query": topic, "data_type": "TIMESERIES",
                                               "geo": country.upper(), "date": "today 12-m"}, tracker, req.force_refresh)
    if req.include_news:
        calls.append(safe_call(svc, "news", {"query": f"{topic} {loc or ''}".strip(), "country": country},
                               tracker, req.force_refresh))
    results = await asyncio.gather(*calls)
    trends_resp = await trend_call if trend_call else None
    for (q, tag), resp in zip(plan, results):
        if resp:
            ev.ingest_search(resp, tag)
    if req.include_news and results[-1]:
        ev.ingest_news(results[-1])

    trend = _trend(trends_resp, country) if trends_resp else None
    limitations = ["Demand signals are inferred from public search snippets and trends, not from sales or survey data.",
                   "Location-specific findings are only flagged when cited evidence came from location-targeted queries."]
    if len(ev.items) < svc.settings.min_evidence:
        body = {"topic": topic, "location": loc, "verified_facts": [trend] if trend else [], "clusters": [],
                "opportunities": [], "message": "Not enough public discussion was found to identify demand signals."}
        data = envelope_data("demand", "insufficient_evidence", body, ev, set(), limitations)
        data["_store"] = ev
        return "insufficient_evidence", data

    out: DemandLLM = await svc.llm.json_call(
        TASK, {"topic": topic, "location": loc, "evidence": ev.for_llm()}, DemandLLM)
    by_id = ev.by_id()
    cited: set[str] = set()

    def build(cs):
        rows = []
        for c in cs:
            ids = valid_ids(c.evidence_ids, by_id)
            if not ids:
                continue
            cited.update(ids)
            local = any(by_id[i]["tag"] == "location" for i in ids)
            rows.append({"theme": clean(c.theme, 160), "category": c.type, "description": clean(c.description, 400),
                         "type": "ai_interpretation", "demand_signal_count": len(ids),
                         "location_specific": bool(loc) and local, "evidence_ids": ids,
                         "confidence": confidence(ids, by_id)})
        return sorted(rows, key=lambda r: -r["demand_signal_count"])

    clusters, emerging = build(out.clusters), build(out.emerging_signals)
    opps = []
    for o in out.opportunities:
        ids = valid_ids(o.evidence_ids, by_id)
        if not ids:
            continue
        cited.update(ids)
        opps.append({"title": clean(o.title, 160), "rationale": clean(o.rationale, 500),
                     "target_segment": clean(o.target_segment, 160), "linked_clusters": o.cluster_themes[:5],
                     "type": "ai_interpretation", "evidence_ids": ids, "confidence": confidence(ids, by_id)})
    opps.sort(key=lambda r: -r["confidence"]["score"])

    body = {"topic": topic, "location": loc, "verified_facts": [trend] if trend else [],
            "clusters": clusters, "emerging_signals": emerging, "opportunities": opps,
            "ai_summary": {"type": "ai_interpretation", "text": clean(out.summary, 800)}}
    status = "ok" if clusters else "insufficient_evidence"
    data = envelope_data("demand", status, body, ev, cited, limitations)
    data["_store"], data["_clusters"] = ev, clusters
    return status, data


def _trend(resp: dict, country: str):
    pts = []
    for row in (resp.get("interest_over_time") or {}).get("timeline_data", []):
        vals = row.get("values") or []
        if vals:
            try:
                pts.append(float(vals[0].get("extracted_value", vals[0].get("value"))))
            except (TypeError, ValueError):
                pass
    if len(pts) < 8:
        return None
    q = max(1, len(pts) // 4)
    recent, base = mean(pts[-q:]), mean(pts[:-q])
    change = (recent - base) / base * 100 if base else 0.0
    direction = "rising" if change > 15 else "falling" if change < -15 else "stable"
    return {"type": "verified_fact", "source": "google_trends", "geo": country.upper(), "period": "past 12 months",
            "data_points": len(pts), "direction": direction, "change_vs_earlier_pct": round(change, 1),
            "fact": f"Google Trends interest is {direction} ({round(change, 1)}% vs earlier period) in {country.upper()}."}
