-- Run once in Supabase Dashboard -> SQL Editor.
create table if not exists scrape_cache (
  key text primary key, kind text, params jsonb, response jsonb,
  created_at timestamptz not null default now());

create table if not exists reports (
  id text primary key, type text not null, status text, request jsonb, result jsonb,
  credits_used int default 0, cache_hits int default 0, api_calls int default 0,
  warnings jsonb default '[]', duration_ms int, created_at timestamptz not null default now());
create index if not exists reports_created_idx on reports (created_at desc);
create index if not exists reports_type_idx on reports (type);

create table if not exists api_usage (
  id bigserial primary key, analysis_id text, kind text, endpoint text, params jsonb,
  credits int default 0, cached boolean default false, at timestamptz not null default now());
create index if not exists api_usage_analysis_idx on api_usage (analysis_id);

create table if not exists sources (
  digest text primary key, kind text, tag text, source_url text, publisher text, title text,
  text text, origin text, extra jsonb, fetched_at text, last_seen timestamptz default now());

create table if not exists products (
  id bigserial primary key, analysis_id text, title text, url text, data jsonb,
  created_at timestamptz default now());

create table if not exists brand_claims (
  id bigserial primary key, analysis_id text, product text, brand text, claim text,
  verdict text, source_ids jsonb, created_at timestamptz default now());

create table if not exists reviews (
  id bigserial primary key, analysis_id text, product text, evidence_id text,
  source_url text, text text, created_at timestamptz default now());

create table if not exists comparisons (
  id bigserial primary key, analysis_id text, request jsonb, result jsonb,
  created_at timestamptz default now());

create table if not exists demand_signals (
  id bigserial primary key, analysis_id text, topic text, location text, data jsonb,
  created_at timestamptz default now());

create table if not exists search_history (
  id bigserial primary key, analysis_id text, type text, request jsonb, status text,
  at timestamptz not null default now());

create table if not exists ad_suggestions (
  id bigserial primary key, analysis_id text, source_analysis_id text, persona text, data jsonb,
  created_at timestamptz default now());
alter table ad_suggestions enable row level security;

create or replace view usage_summary as
  select analysis_id, kind,
         coalesce(sum(credits),0)::int as credits,
         count(*) filter (where not cached)::int as calls,
         count(*) filter (where cached)::int as cache_hits
  from api_usage group by analysis_id, kind;

-- Backend uses the service_role key only (bypasses RLS). With RLS on and no policies,
-- the public anon key can read/write nothing.
alter table scrape_cache enable row level security;
alter table reports enable row level security;
alter table api_usage enable row level security;
alter table sources enable row level security;
alter table products enable row level security;
alter table brand_claims enable row level security;
alter table reviews enable row level security;
alter table comparisons enable row level security;
alter table demand_signals enable row level security;
alter table search_history enable row level security;

-- Optional: purge expired cache daily (needs pg_cron extension)
-- select cron.schedule('tathya-cache-purge', '0 3 * * *', $$delete from scrape_cache where created_at < now() - interval '7 days'$$);
