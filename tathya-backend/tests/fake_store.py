"""In-memory stand-in for SupabaseStore (tests only)."""
from datetime import datetime, timedelta, timezone


class FakeStore:
    def __init__(self):
        self.cache, self.usage, self.reports, self.history = {}, [], {}, []
        self.tables: dict[str, list] = {}

    async def ping(self): return True
    async def aclose(self): pass

    async def cache_get(self, key, ttl_hours):
        v = self.cache.get(key)
        if not v or datetime.now(timezone.utc) - v[1] > timedelta(hours=ttl_hours):
            return None
        return v[0]

    async def cache_put(self, key, kind, params, response):
        self.cache[key] = (response, datetime.now(timezone.utc))

    async def log_usage(self, row): self.usage.append(row)

    async def usage_summary(self, analysis_id=None):
        agg = {}
        for u in self.usage:
            if analysis_id and u["analysis_id"] != analysis_id:
                continue
            a = agg.setdefault((u["analysis_id"], u["kind"]), {"analysis_id": u["analysis_id"], "kind": u["kind"],
                                                               "credits": 0, "calls": 0, "cache_hits": 0})
            a["credits"] += u["credits"]
            a["cache_hits" if u["cached"] else "calls"] += 1
        return list(agg.values())

    async def save_report(self, row): self.reports[row["id"]] = row
    async def add_history(self, row): self.history.append(row)

    async def list_reports(self, type, limit, skip):
        rows = [r for r in self.reports.values() if not type or r["type"] == type]
        return [{k: v for k, v in r.items() if k != "result"} for r in rows][skip:skip + limit], len(rows)

    async def get_report(self, rid): return self.reports.get(rid)
    async def upsert_sources(self, items): self.tables.setdefault("sources", []).extend(items)
    async def insert_rows(self, table, rows): self.tables.setdefault(table, []).extend(rows)
