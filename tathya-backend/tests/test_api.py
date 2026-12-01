import pytest
from .conftest import CALLS


async def test_health(ctx):
    c, _ = ctx
    r = await c.get("/api/health")
    assert r.status_code == 200 and r.json()["data"]["database"] is True


async def test_validation_envelope(ctx):
    c, _ = ctx
    r = await c.post("/api/transparency/analyze", json={"product": "x"})
    assert r.status_code == 422 and r.json()["error"]["code"] == "validation_error"


async def test_transparency_validates_citations_and_caches(ctx):
    c, svc = ctx
    body = {"product": "Acme PowerBank", "brand": "Acme"}
    r = await c.post("/api/transparency/analyze", json=body)
    assert r.status_code == 200, r.text
    d, m = r.json()["data"], r.json()["meta"]
    assert d["status"] == "ok" and m["credits_used"] == 30  # shopping10 + 3 search 15 + immersive 5
    by = {e["id"] for e in d["evidence"]}
    claims = {x["claim"]: x for x in d["claim_analysis"]}
    assert claims["Long battery life"]["verdict"] == "contradicted"
    assert claims["Premium build"]["verdict"] == "inconclusive"  # bogus id => downgraded
    themes = [t["theme"] for t in d["customer_opinions"]["complaint_themes"]]
    assert themes == ["Battery drain"]  # untraceable theme dropped
    for x in d["claim_analysis"]:
        assert set(x["supporting_evidence_ids"] + x["contradicting_evidence_ids"]) <= by
    assert all(e["source_url"] for e in d["evidence"])
    n_calls = len(CALLS)
    r2 = await c.post("/api/transparency/analyze", json=body)
    assert r2.json()["meta"]["credits_used"] == 0 and r2.json()["meta"]["cache_hits"] >= 5
    assert len(CALLS) == n_calls  # zero new network calls
    h = (await c.get("/api/history")).json()["data"]
    assert h["total"] == 2
    one = await c.get(f"/api/history/{d['analysis_id']}")
    assert one.status_code == 200
    cr = (await c.get("/api/credits")).json()["data"]
    assert cr["local_usage"]["credits_used"] == 30 and cr["account"]["requestLimit"] == 2000


async def test_transparency_insufficient_evidence(ctx):
    c, _ = ctx
    r = await c.post("/api/transparency/analyze", json={"product": "EMPTY thing"})
    d = r.json()["data"]
    assert d["status"] == "insufficient_evidence" and d["claim_analysis"] == []


async def test_compare_score_and_manufacturer_caveat(ctx):
    c, _ = ctx
    r = await c.post("/api/products/compare", json={"product_a": "Acme PB", "product_b": "Zeta PB"})
    d = r.json()["data"]
    sim = d["similarity"]
    assert d["status"] == "ok"
    assert {m["attribute"] for m in sim["matching_attributes"]} == {"battery"}
    assert {m["attribute"] for m in sim["differing_attributes"]} == {"ports"}
    assert "ghost" not in d["product_a"]["attributes"]
    assert 0 < sim["score"] < 1 and d["possible_common_manufacturer"]["manufacturer"]
    assert any("NOT proof" in x for x in d["limitations"])


async def test_compare_discovers_similar(ctx):
    c, _ = ctx
    r = await c.post("/api/products/compare", json={"product_a": "Acme PB"})
    d = r.json()["data"]
    assert d["similar_candidates"] and d["status"] == "ok"


async def test_demand_location_and_trend(ctx):
    c, _ = ctx
    r = await c.post("/api/demand/analyze", json={"topic": "power bank", "location": "Jaipur"})
    d = r.json()["data"]
    names = {x["theme"]: x for x in d["clusters"]}
    assert "Unsupported" not in names
    assert names["Local shortage"]["location_specific"] is True
    assert names["Short battery life"]["location_specific"] in (True, False)
    assert d["verified_facts"][0]["direction"] == "rising"
    assert d["opportunities"][0]["evidence_ids"]


async def test_auth_and_budget(ctx):
    c, svc = ctx
    svc.settings.max_credits_per_analysis = 12
    r = await c.post("/api/transparency/analyze", json={"product": "Budget Item", "brand": "Acme"})
    assert r.json()["meta"]["credits_used"] <= 12
    assert r.json()["meta"]["warnings"]


async def test_data_lands_in_supabase_tables(ctx):
    c, svc = ctx
    await c.post("/api/transparency/analyze", json={"product": "Acme PowerBank", "brand": "Acme"})
    t = svc.store.tables
    assert t["products"] and t["brand_claims"] and t["reviews"] and t["sources"]
    assert t["brand_claims"][0]["verdict"] in ("supported", "contradicted", "inconclusive")


async def test_supabase_store_request_shape():
    import httpx, json
    from app.store import SupabaseStore
    seen = []

    def h(req):
        seen.append(req)
        if req.method == "GET":
            return httpx.Response(200, json=[{"id": "a"}], headers={"content-range": "0-0/7"})
        return httpx.Response(201)

    st = SupabaseStore("https://x.supabase.co", "svc-key", transport=httpx.MockTransport(h))
    await st.save_report({"id": "a", "type": "demand", "result": {}})
    items, total = await st.list_reports("demand", 5, 0)
    assert total == 7 and items == [{"id": "a"}]
    w, r = seen
    assert w.url.path == "/rest/v1/reports" and w.url.params["on_conflict"] == "id"
    assert "merge-duplicates" in w.headers["prefer"]
    assert w.headers["apikey"] == "svc-key" and w.headers["authorization"] == "Bearer svc-key"
    assert r.url.params["type"] == "eq.demand" and r.url.params["order"] == "created_at.desc"


async def test_new_style_secret_key_uses_apikey_header_only():
    from app.store import SupabaseStore
    assert "Authorization" not in SupabaseStore._headers("sb_secret_abc")
    assert SupabaseStore._headers("eyJ.legacy.jwt")["Authorization"] == "Bearer eyJ.legacy.jwt"
