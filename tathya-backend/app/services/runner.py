import logging
import time

from fastapi.encoders import jsonable_encoder

from . import persistence as P
from .scrapingdog import CreditTracker

log = logging.getLogger("tathya.runner")


async def execute(svc, kind: str, req, module) -> dict:
    tracker = CreditTracker(svc.settings.max_credits_per_analysis)
    t0 = time.perf_counter()
    status, data = await module.run(svc, req, tracker)
    ms = int((time.perf_counter() - t0) * 1000)
    store = data.pop("_store")
    listings, claims, clusters = data.pop("_listings", []), data.pop("_claims", []), data.pop("_clusters", [])
    ad_ideas = data.pop("_ads", [])
    data["analysis_id"] = tracker.analysis_id
    request = req.model_dump()
    try:  # persistence must never lose a finished analysis
        await P.save_report(svc.store, kind, request, jsonable_encoder(data), tracker, status, ms, store)
        if kind == "transparency":
            await P.save_transparency(svc.store, tracker.analysis_id, req.product, req.brand, listings, claims, store)
        elif kind == "comparison":
            await P.save_comparison(svc.store, tracker.analysis_id, {"request": request, "result": jsonable_encoder(data)})
        elif kind == "ads":
            await P.save_ads(svc.store, tracker.analysis_id, req.analysis_id, req.persona, jsonable_encoder(ad_ideas))
        elif kind == "demand":
            await P.save_demand(svc.store, tracker.analysis_id, req.topic, req.location, jsonable_encoder(clusters))
    except Exception as e:
        log.exception("persistence failed")
        tracker.warnings.append(f"storage: {type(e).__name__}")
    meta = {"analysis_id": tracker.analysis_id, **tracker.summary(), "duration_ms": ms, "warnings": tracker.warnings}
    return {"success": True, "data": data, "meta": meta, "error": None}
