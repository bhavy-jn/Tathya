"""Shared pipeline steps: safe collection, evidence validation, confidence scoring."""
import logging

from ..errors import BudgetExceeded, ScrapingdogError, ScrapingdogFatal
from ..utils.text import domain

log = logging.getLogger("tathya.pipeline")


async def safe_call(svc, kind, params, tracker, force_refresh=False):
    """Collect one source; non-fatal failures become warnings so partial results survive."""
    try:
        return await svc.sd.call(kind, params, tracker, force_refresh)
    except ScrapingdogFatal:
        raise
    except (ScrapingdogError, BudgetExceeded) as e:
        tracker.warnings.append(f"{kind}: {e.message}")
        return None


def valid_ids(ids, by_id) -> list[str]:
    seen, out = set(), []
    for i in ids or []:
        if i in by_id and i not in seen:
            seen.add(i)
            out.append(i)
    return out


def confidence(ids, by_id) -> dict:
    """Evidence-based (not LLM self-reported): more independent publishers + items => higher."""
    pubs = {by_id[i]["publisher"] or domain(by_id[i]["source_url"]) for i in ids if i in by_id}
    score = round(min(1.0, 0.2 * len(pubs) + 0.1 * len(ids)), 2)
    label = "high" if score >= 0.7 else "medium" if score >= 0.4 else "low"
    return {"score": score, "label": label, "independent_sources": len(pubs), "evidence_count": len(ids)}


def envelope_data(kind: str, status: str, body: dict, ev_store, cited: set[str], limitations: list[str]) -> dict:
    return {"type": kind, "status": status, **body,
            "evidence": ev_store.public(cited),
            "sources": sorted({e["source_url"] for e in ev_store.items if e["source_url"]}),
            "limitations": limitations}
