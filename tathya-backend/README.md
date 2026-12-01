# TATHYA backend: From Web to Wisdom

FastAPI + Supabase (Postgres) + Scrapingdog (Google APIs only) + LLM (Anthropic, or any OpenAI-compatible API such as Gemini, Groq, OpenRouter).
Every insight carries evidence ids, source URLs and a computed confidence. Facts, customer opinions and AI interpretations are labelled with `type`.

## Setup
```bash
cd tathya-backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
# 1) Supabase Dashboard -> SQL Editor -> paste and run supabase/schema.sql
cp .env.example .env        # fill SCRAPINGDOG_API_KEY, LLM_API_KEY, SUPABASE_URL, SUPABASE_SERVICE_KEY
uvicorn app.main:app --reload --port 8000
```
Interactive docs: `http://localhost:8000/docs`. Put this folder next to your frontend, never inside it; nothing here touches the frontend. Point it at `http://localhost:8000/api` (CORS origins come from `CORS_ORIGINS`).
Tests: `pytest` (uses an in-memory store and a stubbed Scrapingdog transport; no credits spent).

## Response envelope
```json
{"success": true, "data": {...}, "meta": {"analysis_id": "...", "credits_used": 30, "api_calls": 5, "cache_hits": 0, "duration_ms": 8123, "warnings": []}, "error": null}
```
Errors: `{"success": false, "error": {"code": "...", "message": "...", "details": ...}}`.
`data.status`: `ok` or `insufficient_evidence` (no LLM call is made and no conclusions are returned when evidence is thin).

## Endpoints
| Method | Path | Body / params |
|---|---|---|
| POST | `/api/transparency/analyze` | `product`, `brand?`, `claims?[]`, `official_url?`, `include_news?`, `country?`, `force_refresh?` |
| POST | `/api/products/compare` | `product_a`, `product_b?`, `discover_similar?` (auto-picks a similar listing if `product_b` omitted) |
| POST | `/api/demand/analyze` | `topic`, `location?`, `include_trends?`, `include_news?` |
| POST | `/api/ads/suggest` | `analysis_id` (saved analysis), `persona` = `customer`/`entrepreneur`/`business`, `goal?`, `channels?`, `language?` (`en`/`hi`/`hinglish`), `count?`; costs 0 Scrapingdog credits |
| GET | `/api/history` | `type?`, `limit`, `skip`; `/api/history/{analysis_id}` returns the full report |
| GET | `/api/credits` | `live=true` also calls Scrapingdog's account API; `analysis_id?` |
| GET | `/api/health` | DB and config status |

```bash
curl -X POST localhost:8000/api/transparency/analyze -H 'content-type: application/json' \
  -d '{"product":"Mi Power Bank 3i 20000mAh","brand":"Xiaomi"}'
```

## Smart ad suggestions
`POST /api/ads/suggest` turns a saved analysis into ad drafts for one persona:
- **customer**: consumer-facing ads led by real pain points and supported claims.
- **entrepreneur**: demand-test ad concepts aimed at the market gap.
- **business**: honest ads a brand can run from its supported claims and strengths.

Guardrails enforced in code, not by the LLM: only claims the analysis marked `supported` may appear (`claims_used` is checked), contradicted or inconclusive claims are returned in `do_not_claim`, every idea must cite valid evidence ids, copy is trimmed to channel limits (Google Search 30/90 characters), and superlatives or guarantees set `needs_review`.
If you already created the tables before this feature, run `supabase/002_ad_suggestions.sql` once.

## Scrapingdog usage (checked against docs.scrapingdog.com)
`/google` (search), `/google_shopping`, `/google_news`, `/google_trends`, `/google_immersive_product` (product panel via `page_token`), `/account`.
Google Product API (`/google_product`) is reported as deprecated by Google (Sept 2025), so it is not used.
Typical cost: transparency about 30 credits, comparison about 45, demand about 25-35 (cache hits are free). Credit costs per call are configurable in `.env` because published docs differ (Shopping shows 5 and 10 credits in different places); check your dashboard.
A hard per-analysis budget (`MAX_CREDITS_PER_ANALYSIS`) stops calls and returns a partial result with warnings.

## Pipeline
Collect (cached, deduped, retried) → clean/extract into evidence items `E1..En` → LLM analysis (must cite ids) → validation (unknown ids dropped; verdicts without valid evidence become `inconclusive`; themes without evidence are removed) → confidence from independent sources → stored in Supabase.
Similarity scores are computed in code from weighted attribute matches (model number, attributes, text, category, price); a shared manufacturer is only reported when both products' sources name it, with a caveat.

## Supabase tables (`supabase/schema.sql`)
`products, brand_claims, reviews, sources, comparisons, demand_signals, reports, api_usage, search_history, scrape_cache` plus the `usage_summary` view. RLS is enabled with no policies, so the public anon key cannot access them; the backend uses the `service_role` key only. Cache expiry is checked in code (`CACHE_TTL_HOURS`).

## Known limits
- Evidence is mostly search snippets and Google Shopping panel text, not full review corpora.
- The immersive-product parser is best-effort; verify the live response shape with one real call.
- Rate limiter is in-memory (single process). Set `TATHYA_API_KEY` to require an `X-API-Key` header.

## Choosing an LLM provider
Set `LLM_PROVIDER=anthropic` with an Anthropic key, or `LLM_PROVIDER=openai` with `LLM_BASE_URL` and `LLM_MODEL` for any OpenAI-compatible API.
Example for Google Gemini (key from Google AI Studio): `LLM_BASE_URL=https://generativelanguage.googleapis.com/v1beta/openai/`.
Output quality differs by model; the evidence validation in code works the same with every provider.
