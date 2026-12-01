"""Single reusable Scrapingdog client: async, cached, retried, credit-tracked.

Endpoints (verified against Scrapingdog docs, Nov 2026):
  /google, /google_shopping, /google_news, /google_trends, /google_immersive_product, /account
NOTE: /google_product is reported deprecated by Google (Sept 2025), so product detail
is fetched via /google_immersive_product using the page_token from Shopping results.
"""
import asyncio
import json
import logging
import uuid
import httpx

from ..config import Settings
from ..errors import BudgetExceeded, ScrapingdogError, ScrapingdogFatal
from ..utils.text import digest

log = logging.getLogger("tathya.scrapingdog")

ENDPOINTS = {
    "search": ("/google", "credit_cost_search"),
    "shopping": ("/google_shopping", "credit_cost_shopping"),
    "news": ("/google_news", "credit_cost_news"),
    "trends": ("/google_trends", "credit_cost_trends"),
    "immersive": ("/google_immersive_product", "credit_cost_immersive"),
}


class CreditTracker:
    """Per-analysis credit accounting with a hard budget."""

    def __init__(self, budget: int):
        self.analysis_id = uuid.uuid4().hex[:12]
        self.budget = budget
        self.used = 0
        self.calls = 0
        self.cache_hits = 0
        self.by_kind: dict[str, int] = {}
        self.warnings: list[str] = []

    def reserve(self, cost: int):
        if self.used + cost > self.budget:
            raise BudgetExceeded(f"Credit budget of {self.budget} reached for this analysis")

    def charge(self, kind: str, cost: int):
        self.used += cost
        self.calls += 1
        self.by_kind[kind] = self.by_kind.get(kind, 0) + cost

    def summary(self) -> dict:
        return {"credits_used": self.used, "api_calls": self.calls, "cache_hits": self.cache_hits,
                "by_endpoint": self.by_kind, "budget": self.budget}


class ScrapingdogClient:
    def __init__(self, settings: Settings, store, transport: httpx.AsyncBaseTransport | None = None):
        self.s = settings
        self.store = store
        self._http = httpx.AsyncClient(base_url=settings.scrapingdog_base_url,
                                       timeout=settings.http_timeout_seconds, transport=transport)
        self._sem = asyncio.Semaphore(settings.scrapingdog_concurrency)
        self._inflight: dict[str, asyncio.Future] = {}

    async def aclose(self):
        await self._http.aclose()

    def cost(self, kind: str) -> int:
        return getattr(self.s, ENDPOINTS[kind][1])

    # ------------------------------------------------------------------ public
    async def call(self, kind: str, params: dict, tracker: CreditTracker, force_refresh: bool = False) -> dict:
        if not self.s.scrapingdog_api_key:
            raise ScrapingdogFatal("SCRAPINGDOG_API_KEY is not configured", code="scrapingdog_config")
        params = {k: v for k, v in params.items() if v not in (None, "")}
        key = digest(kind, json.dumps(params, sort_keys=True))

        if not force_refresh:
            cached = await self._cache_get(key)
            if cached is not None:
                tracker.cache_hits += 1
                await self._log(tracker, kind, params, 0, cached=True)
                return cached
        if key in self._inflight:  # identical concurrent request: share result, pay once
            return await self._inflight[key]

        fut = asyncio.ensure_future(self._fetch(kind, params, key, tracker))
        self._inflight[key] = fut
        try:
            return await fut
        finally:
            self._inflight.pop(key, None)

    async def account(self) -> dict:
        r = await self._http.get("/account", params={"api_key": self.s.scrapingdog_api_key})
        if r.status_code != 200:
            raise ScrapingdogError(f"account lookup failed ({r.status_code})")
        return r.json()

    # ----------------------------------------------------------------- private
    async def _fetch(self, kind, params, key, tracker: CreditTracker) -> dict:
        path, _ = ENDPOINTS[kind]
        cost = self.cost(kind)
        tracker.reserve(cost)
        last = "unknown error"
        for attempt in range(1, self.s.scrapingdog_retries + 1):
            try:
                async with self._sem:
                    r = await self._http.get(path, params={**params, "api_key": self.s.scrapingdog_api_key})
            except (httpx.TimeoutException, httpx.TransportError) as e:
                last = type(e).__name__  # never str(e): it may contain the URL with the api key
            else:
                if r.status_code == 200:
                    try:
                        data = r.json()
                    except ValueError:
                        raise ScrapingdogError(f"{kind}: response was not JSON")
                    await self._cache_put(key, kind, params, data)
                    tracker.charge(kind, cost)
                    await self._log(tracker, kind, params, cost, cached=False)
                    return data
                if r.status_code in (401, 403):
                    raise ScrapingdogFatal(f"Scrapingdog rejected the request ({r.status_code}): {r.text[:160]}")
                if r.status_code == 429 or r.status_code >= 500:
                    last = f"HTTP {r.status_code}"
                else:
                    raise ScrapingdogError(f"{kind}: HTTP {r.status_code} {r.text[:160]}")
            log.warning("scrapingdog %s attempt %d failed: %s", kind, attempt, last)
            if attempt < self.s.scrapingdog_retries:
                await asyncio.sleep(self.s.scrapingdog_backoff_seconds * 2 ** (attempt - 1))
        raise ScrapingdogError(f"{kind}: failed after {self.s.scrapingdog_retries} attempts ({last})")

    async def _cache_get(self, key):
        try:
            return await self.store.cache_get(key, self.s.cache_ttl_hours)
        except Exception as e:  # cache problems must never break an analysis
            log.warning("cache read failed: %s", type(e).__name__)
            return None

    async def _cache_put(self, key, kind, params, data):
        try:
            await self.store.cache_put(key, kind, params, data)
        except Exception as e:
            log.warning("cache write failed: %s", type(e).__name__)

    async def _log(self, tracker, kind, params, credits, cached):
        try:
            await self.store.log_usage({"analysis_id": tracker.analysis_id, "kind": kind,
                                        "endpoint": ENDPOINTS[kind][0], "params": params,
                                        "credits": credits, "cached": cached})
        except Exception as e:
            log.warning("usage log failed: %s", type(e).__name__)
