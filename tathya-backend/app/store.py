
"""Supabase (Postgres) persistence through PostgREST. Uses the service_role key: backend only, never the frontend."""
from datetime import datetime, timedelta, timezone

import httpx
from fastapi.encoders import jsonable_encoder

from .errors import TathyaError


class StoreError(TathyaError):
    status_code = 503
    code = "storage_error"


def _now():
    return datetime.now(timezone.utc)


class SupabaseStore:
    def __init__(self, url: str, service_key: str, transport: httpx.AsyncBaseTransport | None = None, timeout=30):
        self._http = httpx.AsyncClient(
            base_url=f"{url.rstrip('/')}/rest/v1", timeout=timeout, transport=transport,
            headers=self._headers(service_key))

    @staticmethod
    def _headers(key: str) -> dict:
        h = {"apikey": key, "Content-Type": "application/json"}
        if not key.startswith("sb_"):  # new-style sb_secret_ keys are not JWTs: send via apikey only
            h["Authorization"] = f"Bearer {key}"
        return h

    async def aclose(self):
        await self._http.aclose()

    async def _write(self, table, rows, upsert_on=None):
        rows = jsonable_encoder(rows)
        if not rows:
            return
        prefer, params = "return=minimal", {}
        if upsert_on:
            prefer += ",resolution=merge-duplicates"
            params["on_conflict"] = upsert_on
        r = await self._http.post(f"/{table}", json=rows, params=params, headers={"Prefer": prefer})
        if r.status_code >= 300:
            raise StoreError(f"{table} write failed ({r.status_code}): {r.text[:200]}")

    async def _read(self, table, params, count=False):
        headers = {"Prefer": "count=exact"} if count else {}
        r = await self._http.get(f"/{table}", params=params, headers=headers)
        if r.status_code >= 300:
            raise StoreError(f"{table} read failed ({r.status_code}): {r.text[:200]}")
        return r

    async def ping(self) -> bool:
        try:
            await self._read("reports", {"select": "id", "limit": 1})
            return True
        except Exception:
            return False

    # ---- cache / usage -------------------------------------------------
    async def cache_get(self, key: str, ttl_hours: int):
        rows = (await self._read("scrape_cache", {"key": f"eq.{key}", "select": "response,created_at"})).json()
        if not rows:
            return None
        created = datetime.fromisoformat(rows[0]["created_at"].replace("Z", "+00:00"))
        if _now() - created > timedelta(hours=ttl_hours):
            return None
        return rows[0]["response"]

    async def cache_put(self, key, kind, params, response):
        await self._write("scrape_cache", [{"key": key, "kind": kind, "params": params, "response": response,
                                            "created_at": _now()}], upsert_on="key")

    async def log_usage(self, row: dict):
        await self._write("api_usage", [{**row, "at": _now()}])

    async def usage_summary(self, analysis_id: str | None = None) -> list[dict]:
        p = {"select": "*"}
        if analysis_id:
            p["analysis_id"] = f"eq.{analysis_id}"
        return (await self._read("usage_summary", p)).json()

    # ---- reports / history ---------------------------------------------
    async def save_report(self, row: dict):
        await self._write("reports", [{**row, "created_at": _now()}], upsert_on="id")

    async def add_history(self, row: dict):
        await self._write("search_history", [{**row, "at": _now()}])

    async def list_reports(self, type: str | None, limit: int, skip: int):
        p = {"select": "id,type,status,request,credits_used,cache_hits,api_calls,warnings,duration_ms,created_at",
             "order": "created_at.desc", "limit": limit, "offset": skip}
        if type:
            p["type"] = f"eq.{type}"
        r = await self._read("reports", p, count=True)
        total = int(r.headers.get("content-range", "0-0/0").split("/")[-1] or 0)
        return r.json(), total

    async def get_report(self, rid: str):
        rows = (await self._read("reports", {"id": f"eq.{rid}", "select": "*"})).json()
        return rows[0] if rows else None

    # ---- domain tables -------------------------------------------------
    async def upsert_sources(self, items: list[dict]):
        if not items:
            return

        cleaned_items = [
            {k: v for k, v in e.items() if k != "id"}
            for e in items
        ]

        # Keep only keys shared by every evidence item.
        common_keys = set(cleaned_items[0])

        for item in cleaned_items[1:]:
            common_keys.intersection_update(item.keys())

        rows = [
            {
                **{k: v for k, v in item.items() if k in common_keys},
                "last_seen": _now()
            }
            for item in cleaned_items
        ]

        await self._write("sources", rows, upsert_on="digest")

    async def insert_rows(self, table: str, rows: list[dict]):
        await self._write(table, rows)
