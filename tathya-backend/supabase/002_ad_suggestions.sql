-- Run this once if you already ran schema.sql before the ads feature.
create table if not exists ad_suggestions (
  id bigserial primary key, analysis_id text, source_analysis_id text, persona text, data jsonb,
  created_at timestamptz default now());
alter table ad_suggestions enable row level security;
