from datetime import datetime, timezone

from fastapi import APIRouter, HTTPException, Query, Request

router = APIRouter(prefix="/api", tags=["system"])


@router.get("/health")
async def health(request: Request):
    svc = request.app.state.services
    db_ok = await svc.store.ping()
    data = {"status": "ok" if db_ok else "degraded", "database": db_ok, "database_type": "supabase",
            "scrapingdog_configured": bool(svc.settings.scrapingdog_api_key),
            "llm_configured": svc.llm.configured, "llm_model": svc.settings.llm_model,
            "time": datetime.now(timezone.utc).isoformat()}
    return {"success": db_ok, "data": data, "meta": None, "error": None}


@router.get("/history")
async def history(request: Request, type: str | None = Query(None, pattern="^(transparency|comparison|demand|ads)$"),
                  limit: int = Query(20, ge=1, le=100), skip: int = Query(0, ge=0)):
    items, total = await request.app.state.services.store.list_reports(type, limit, skip)
    return {"success": True, "data": {"items": items, "total": total, "limit": limit, "skip": skip},
            "meta": None, "error": None}


@router.get("/history/{analysis_id}")
async def history_item(analysis_id: str, request: Request):
    doc = await request.app.state.services.store.get_report(analysis_id)
    if not doc:
        raise HTTPException(404, "analysis not found")
    return {"success": True, "data": doc, "meta": None, "error": None}


@router.get("/credits")
async def credits(request: Request, live: bool = True, analysis_id: str | None = None):
    svc = request.app.state.services
    rows = await svc.store.usage_summary(analysis_id)
    by: dict[str, dict] = {}
    for r in rows:
        k = by.setdefault(r["kind"], {"credits": 0, "calls": 0, "cache_hits": 0})
        for f in k:
            k[f] += r[f]
    data = {"local_usage": {"credits_used": sum(v["credits"] for v in by.values()),
                            "api_calls": sum(v["calls"] for v in by.values()),
                            "cache_hits": sum(v["cache_hits"] for v in by.values()), "by_endpoint": by},
            "per_analysis_budget": svc.settings.max_credits_per_analysis, "account": None}
    if live and svc.settings.scrapingdog_api_key:
        try:
            data["account"] = await svc.sd.account()
        except Exception as e:
            data["account_error"] = getattr(e, "message", type(e).__name__)
    return {"success": True, "data": data, "meta": None, "error": None}
