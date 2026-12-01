"""Test harness. Fixtures below are *test inputs* shaped like Scrapingdog docs; production code never uses them."""
import httpx
import pytest
from httpx import ASGITransport, AsyncClient
from .fake_store import FakeStore

from app.config import Settings
from app.main import create_app
from app.services.container import Services
from app.services.llm import LLMClient
from app.services.scrapingdog import ScrapingdogClient
from app.services import transparency as T, comparison as C, demand as D, ads as A

CALLS = []


def organic(prefix, n=4):
    return {"organic_results": [
        {"title": f"{prefix} result {i}", "link": f"https://site{i}.example.com/{prefix.replace(' ', '-')}",
         "snippet": f"Customers say the {prefix} battery drains quickly and the charger broke after weeks, review {i}."}
        for i in range(n)]}


def handler(request: httpx.Request) -> httpx.Response:
    path, q = request.url.path, dict(request.url.params)
    CALLS.append(path)
    if path == "/google":
        if q.get("query", "").startswith("EMPTY"):
            return httpx.Response(200, json={"organic_results": []})
        return httpx.Response(200, json=organic(q["query"][:20]))
    if path == "/google_shopping":
        if q["query"].startswith("EMPTY"):
            return httpx.Response(200, json={"shopping_results": []})
        base = q["query"]
        return httpx.Response(200, json={"shopping_results": [
            {"title": f"{base} Pro", "product_link": f"https://google.com/shopping/product/{i}{abs(hash(base)) % 999}",
             "product_id": f"{i}{abs(hash(base)) % 999}", "source": f"Seller{i}", "price": "₹1,999",
             "extracted_price": 1999.0 + i * 100, "rating": 4.1, "reviews": 120,
             "immersive_product_page_token": f"tok{i}"} for i in range(3)]})
    if path == "/google_immersive_product":
        return httpx.Response(200, json={"product_results": {"reviews": [
            {"text": "Stopped charging after two months, very disappointed with durability."}],
            "about_the_product": ["Battery capacity 5000 mAh with fast charging support for all-day use"]}})
    if path == "/google_trends":
        vals = [10, 11, 12, 10, 11, 12, 13, 14, 20, 25, 30, 35]
        return httpx.Response(200, json={"interest_over_time": {"timeline_data": [
            {"date": f"w{i}", "values": [{"query": "x", "extracted_value": v}]} for i, v in enumerate(vals)]}})
    if path == "/google_news":
        return httpx.Response(200, json={"news_results": [
            {"title": "Market news item", "link": "https://news.example.com/a", "snippet": "Demand for compact devices is growing fast.", "source": "News"}]})
    if path == "/account":
        return httpx.Response(200, json={"requestLimit": 2000, "requestUsed": 100})
    return httpx.Response(404, json={})


class FakeLLM(LLMClient):
    configured = True

    def __init__(self, s):
        super().__init__(s)

    async def json_call(self, task, payload, model_cls):
        ids = [e["id"] for e in payload["evidence"]]
        if model_cls is T.TransparencyLLM:
            return T.TransparencyLLM(
                claims=[T.ClaimVerdict(claim="Long battery life", source_evidence_ids=ids[:1], verdict="contradicted",
                                       reasoning="Feedback reports fast drain.", contradicting_ids=ids[3:5]),
                        T.ClaimVerdict(claim="Premium build", verdict="supported", supporting_ids=["E999"])],
                overall_sentiment="negative", sentiment_summary="Mostly negative.",
                complaint_themes=[T.Theme(theme="Battery drain", evidence_ids=ids[3:6]),
                                  T.Theme(theme="Made up", evidence_ids=["E404"])], summary="Claims weak.")
        if model_cls is C.CompareLLM:
            def prof(tag, mfr):
                mine = [e["id"] for e in payload["evidence"] if e["tag"] == tag][:2]
                return C.ProductProfile(model_number="X-100", category="power bank",
                                        manufacturer=C.Manufacturer(name=mfr, evidence_ids=mine[:1]),
                                        attributes={"battery": C.Attr(value="5000 mAh", evidence_ids=mine),
                                                    "ports": C.Attr(value="2" if tag == "a" else "3", evidence_ids=mine),
                                                    "ghost": C.Attr(value="x", evidence_ids=["E999"])},
                                        description_summary="compact power bank fast charging")
            return C.CompareLLM(product_a=prof("a", "Acme Corp"), product_b=prof("b", "ACME corp."))
        if model_cls is D.DemandLLM:
            loc = [e["id"] for e in payload["evidence"] if e["tag"] == "location"][:2]
            return D.DemandLLM(
                clusters=[D.Cluster(theme="Short battery life", type="problem", evidence_ids=ids[:3]),
                          D.Cluster(theme="Local shortage", type="unmet_need", evidence_ids=loc),
                          D.Cluster(theme="Unsupported", evidence_ids=["E999"])],
                opportunities=[D.Opportunity(title="Long-life power bank", rationale="Recurring complaints", evidence_ids=ids[:3])],
                summary="Battery life is the main gap.")
        if model_cls is A.AdsLLM:
            ids = [e["id"] for e in payload["evidence"]]
            ok = dict(channel="instagram", headline="Real buyers report fast battery drain", body="See what customers say before you buy.",
                      angle="pain_point", evidence_ids=ids[:2], claims_used=[])
            return A.AdsLLM(ideas=[
                A.AdIdea(**ok),
                A.AdIdea(**{**ok, "claims_used": ["Long battery life"], "headline": "Long battery life"}),  # contradicted claim
                A.AdIdea(**{**ok, "channel": "linkedin"}),                                              # not requested
                A.AdIdea(**{**ok, "evidence_ids": ["E999"]}),                                           # untraceable
                A.AdIdea(**{**ok, "channel": "google_search", "headline": "The best power bank guaranteed today", "body": "x" * 150})],
                persona_insights=[A.Insight(insight="Battery life is the top complaint.", evidence_ids=ids[:1]),
                                  A.Insight(insight="Invented", evidence_ids=["E404"])])
        raise AssertionError(model_cls)


@pytest.fixture
async def ctx():
    CALLS.clear()
    s = Settings(scrapingdog_api_key="test-key", anthropic_api_key="x", scrapingdog_backoff_seconds=0,
                 rate_limit_per_minute=0, cors_origins="*")
    store = FakeStore()
    svc = Services(s, store, ScrapingdogClient(s, store, transport=httpx.MockTransport(handler)), FakeLLM(s))
    app = create_app(svc)
    async with app.router.lifespan_context(app):
        async with AsyncClient(transport=ASGITransport(app=app), base_url="http://t") as c:
            yield c, svc
