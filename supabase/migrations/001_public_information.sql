-- Bimbo public-information data foundation.
-- Public clients can read reviewed records only. Writes remain server-side.
create extension if not exists pgcrypto;

create table if not exists public.public_updates (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 5 and 240),
  summary text not null default '' check (char_length(summary) <= 1600),
  topic text not null default 'Governance'
    check (topic in ('Education','Economy','Healthcare','Agriculture','Infrastructure','Governance','Public Safety','Other')),
  source_name text not null check (char_length(source_name) between 2 and 120),
  source_url text not null check (source_url ~ '^https?://'),
  published_at timestamptz not null,
  reviewed_at timestamptz,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  unique (source_url)
);
create index if not exists public_updates_published_date_idx on public.public_updates (published_at desc) where is_published = true;
create index if not exists public_updates_topic_idx on public.public_updates (topic, published_at desc) where is_published = true;

create table if not exists public.monitoring_terms (
  id uuid primary key default gen_random_uuid(),
  term text not null unique check (term ~ '^#[A-Za-z0-9_.]+$'),
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);
insert into public.monitoring_terms (term) values
  ('#BimboAdekanmbi'),('#BimboAdekanmbi2027'),('#VoteBimboAdekanmbi2027'),
  ('#APM'),('#Omituntun3.0'),('#OyoState2027'),('#EjekiBimboSeyi')
on conflict (term) do nothing;

alter table public.public_updates enable row level security;
alter table public.monitoring_terms enable row level security;
drop policy if exists "Public can read reviewed updates" on public.public_updates;
create policy "Public can read reviewed updates" on public.public_updates for select to anon, authenticated
  using (is_published = true and reviewed_at is not null);
drop policy if exists "Public can read enabled monitoring terms" on public.monitoring_terms;
create policy "Public can read enabled monitoring terms" on public.monitoring_terms for select to anon, authenticated
  using (enabled = true);

create or replace view public.public_topic_counts with (security_invoker = true) as
select topic, count(*)::bigint as record_count, min(published_at) as first_published_at, max(published_at) as last_published_at
from public.public_updates where is_published = true and reviewed_at is not null group by topic;

grant select on public.public_updates to anon, authenticated;
grant select on public.monitoring_terms to anon, authenticated;
grant select on public.public_topic_counts to anon, authenticated;
-- No browser INSERT, UPDATE or DELETE policies are created.
