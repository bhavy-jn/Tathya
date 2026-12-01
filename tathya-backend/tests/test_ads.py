async def _analysis(c):
    r = await c.post("/api/transparency/analyze", json={"product": "Acme PowerBank", "brand": "Acme"})
    return r.json()["data"]["analysis_id"]


async def test_ads_enforce_claims_channels_and_evidence(ctx):
    c, svc = ctx
    aid = await _analysis(c)
    r = await c.post("/api/ads/suggest", json={"analysis_id": aid, "persona": "business", "count": 5,
                                               "channels": ["instagram", "google_search"]})
    assert r.status_code == 200, r.text
    d, m = r.json()["data"], r.json()["meta"]
    assert m["credits_used"] == 0 and m["warnings"]
    heads = [s["headline"] for s in d["suggestions"]]
    assert "Long battery life" not in heads            # contradicted claim never advertised
    assert len(d["suggestions"]) == 2                  # linkedin + untraceable dropped
    g = next(s for s in d["suggestions"] if s["channel"] == "google_search")
    assert len(g["headline"]) <= 30 and len(g["body"]) <= 90
    assert "trimmed_to_channel_limit" in g["compliance_flags"] and "absolute_claim_language" in g["compliance_flags"]
    assert g["needs_review"] is True
    assert [i["insight"] for i in d["persona_insights"]] == ["Battery life is the top complaint."]
    assert {x["claim"] for x in d["do_not_claim"]} >= {"Long battery life"}
    assert all(s["evidence_ids"] for s in d["suggestions"])
    assert svc.store.tables["ad_suggestions"]


async def test_ads_unknown_and_invalid_source(ctx):
    c, _ = ctx
    r = await c.post("/api/ads/suggest", json={"analysis_id": "doesnotexist", "persona": "customer"})
    assert r.status_code == 404 and r.json()["error"]["code"] == "analysis_not_found"
    r = await c.post("/api/ads/suggest", json={"analysis_id": "abcdef", "persona": "nobody"})
    assert r.status_code == 422


async def test_ads_from_demand_for_entrepreneur(ctx):
    c, _ = ctx
    d = (await c.post("/api/demand/analyze", json={"topic": "power bank", "location": "Jaipur"})).json()["data"]
    r = await c.post("/api/ads/suggest", json={"analysis_id": d["analysis_id"], "persona": "entrepreneur", "language": "hinglish"})
    out = r.json()["data"]
    assert out["status"] == "ok" and out["source"]["type"] == "demand"
    assert out["audience_context"]["opportunities"]


async def test_ads_insufficient_source(ctx):
    c, _ = ctx
    a = (await c.post("/api/transparency/analyze", json={"product": "EMPTY thing"})).json()["data"]["analysis_id"]
    out = (await c.post("/api/ads/suggest", json={"analysis_id": a, "persona": "customer"})).json()["data"]
    assert out["status"] == "insufficient_evidence" and out["suggestions"] == []
