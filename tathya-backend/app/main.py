import logging
import secrets
import time

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException
from contextlib import asynccontextmanager

from .config import get_settings
from .store import SupabaseStore
from .errors import TathyaError
from .routers import analysis, system
from .services.container import Services
from .services.llm import LLMClient
from .services.scrapingdog import ScrapingdogClient
from .utils.ratelimit import SlidingWindowLimiter

log = logging.getLogger("tathya")


def _err(status, code, message, details=None):
    return JSONResponse(status_code=status, content={"success": False, "data": None, "meta": None,
                                                     "error": {"code": code, "message": message, "details": details}})


def create_app(services: Services | None = None) -> FastAPI:
    settings = services.settings if services else get_settings()
    logging.basicConfig(level=settings.log_level, format="%(asctime)s %(levelname)s %(name)s: %(message)s")

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        if services is None:
            store = SupabaseStore(settings.supabase_url, settings.supabase_service_key)
            app.state.services = Services(settings, store, ScrapingdogClient(settings, store), LLMClient(settings))
            if not await store.ping():
                log.warning("Supabase not reachable: check SUPABASE_URL / SUPABASE_SERVICE_KEY and run supabase/schema.sql")
        else:
            app.state.services = services
        yield
        svc = app.state.services
        await svc.sd.aclose()
        await svc.llm.aclose()
        if hasattr(svc.store, "aclose"):
            await svc.store.aclose()

    app = FastAPI(title="TATHYA API", version="1.0.0", lifespan=lifespan,
                  description="From Web to Wisdom: evidence-backed product transparency, product intelligence and demand discovery.")
    origins = [o.strip() for o in settings.cors_origins.split(",") if o.strip()]
    app.add_middleware(CORSMiddleware, allow_origins=origins, allow_credentials=origins != ["*"],
                       allow_methods=["*"], allow_headers=["*"])
    limiter = SlidingWindowLimiter(settings.rate_limit_per_minute)

    @app.middleware("http")
    async def guard(request: Request, call_next):
        path = request.url.path
        if request.method != "OPTIONS" and path.startswith("/api") and path != "/api/health":
            if settings.tathya_api_key and not secrets.compare_digest(
                    request.headers.get("x-api-key", ""), settings.tathya_api_key):
                return _err(401, "unauthorized", "Missing or invalid X-API-Key")
            ip = request.client.host if request.client else "unknown"
            if not limiter.allow(ip):
                return _err(429, "rate_limited", "Too many requests, slow down")
        t0 = time.perf_counter()
        resp = await call_next(request)
        log.info("%s %s -> %s (%dms)", request.method, path, resp.status_code, (time.perf_counter() - t0) * 1000)
        return resp

    @app.exception_handler(TathyaError)
    async def _tathya(_, exc: TathyaError):
        return _err(exc.status_code, exc.code, exc.message)

    @app.exception_handler(RequestValidationError)
    async def _validation(_, exc: RequestValidationError):
        details = [{"field": ".".join(str(p) for p in e["loc"][1:]), "message": e["msg"]} for e in exc.errors()]
        return _err(422, "validation_error", "Invalid request", details)

    @app.exception_handler(StarletteHTTPException)
    async def _http(_, exc: StarletteHTTPException):
        return _err(exc.status_code, "http_error", str(exc.detail))

    @app.exception_handler(Exception)
    async def _unhandled(_, exc: Exception):
        log.exception("unhandled error")
        return _err(500, "internal_error", "Unexpected server error")

    app.include_router(system.router)
    app.include_router(analysis.router)
    return app


app = create_app()
