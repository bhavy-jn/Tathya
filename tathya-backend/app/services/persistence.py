async def save_report(store, kind: str, request: dict, data: dict, tracker, status: str, duration_ms: int, evidence) -> str:
    rid = tracker.analysis_id
    await store.save_report({
        "id": rid, "type": kind, "status": status, "request": request, "result": data,
        "credits_used": tracker.used, "cache_hits": tracker.cache_hits, "api_calls": tracker.calls,
        "warnings": tracker.warnings, "duration_ms": duration_ms})
    await store.add_history({"analysis_id": rid, "type": kind, "request": request, "status": status})
    await store.upsert_sources(evidence.items)
    return rid


async def save_transparency(store, rid, product, brand, listings, claims, evidence):
    await store.insert_rows("products", [{"analysis_id": rid, "title": l["title"], "url": l["url"], "data": l}
                                         for l in listings])
    await store.insert_rows("brand_claims", [{"analysis_id": rid, "product": product, "brand": brand,
                                              "claim": c["claim"], "verdict": c["verdict"],
                                              "source_ids": c["source_ids"]} for c in claims])
    await store.insert_rows("reviews", [{"analysis_id": rid, "product": product, "evidence_id": e["id"],
                                         "source_url": e["source_url"], "text": e["text"]}
                                        for e in evidence.items if e["tag"] == "feedback" or e["kind"] == "review"])


async def save_comparison(store, rid, doc):
    await store.insert_rows("comparisons", [{"analysis_id": rid, **doc}])


async def save_demand(store, rid, topic, location, clusters):
    await store.insert_rows("demand_signals", [{"analysis_id": rid, "topic": topic, "location": location, "data": c}
                                               for c in clusters])


async def save_ads(store, rid, source_id, persona, ideas):
    await store.insert_rows("ad_suggestions", [{"analysis_id": rid, "source_analysis_id": source_id,
                                                "persona": persona, "data": i} for i in ideas])
