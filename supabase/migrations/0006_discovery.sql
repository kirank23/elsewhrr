-- =====================================================================
-- 0006_discovery.sql  Discovery, ranking, personalisation, pagination,
--                     rule-based quests and reward rules
-- Run after 0005_storage.sql. Designed for 10,000+ live activities.
--
-- What it adds
--   1. Search: full-text index on listings + typo-tolerant title search (pg_trgm)
--   2. experience_scores: an hourly score per listing (quality, demand, reliability,
--      freshness, availability) refreshed by refresh_experience_scores()
--   3. user_events + user_category_affinity: what each user views, saves, books,
--      turned into a per-category interest score by refresh_user_affinity()
--   4. collections (admin-curated rows) and sponsored_placements (labelled ads)
--   5. Rule-based quests ("any 3 food walks in South Mumbai") and auto-drafted quests
--   6. reward_rules + reward_grants: reward budgets and per-user limits
--   7. discover(), home_feed(): ranked, personalised, cursor-paginated lists
-- Tuning lives in app_config key 'ranking' (weights), editable by admin.
-- =====================================================================

create schema if not exists extensions;
create extension if not exists pg_trgm with schema extensions;

-- ---------------------------------------------------------------------
-- 1. Search indexes
-- ---------------------------------------------------------------------
-- array_to_string is not marked immutable; for text[] it is safe, so wrap it for the generated column.
create or replace function private.tags_text(t text[]) returns text language sql immutable parallel safe set search_path = ''
  as $$ select coalesce(array_to_string(t, ' '), '') $$;

-- 'simple' config: no English stemming, so Hindi/Marathi words and place names match as typed.
alter table experiences add column search_tsv tsvector generated always as (
  setweight(to_tsvector('simple'::regconfig, coalesce(title, '')), 'A') ||
  setweight(to_tsvector('simple'::regconfig, private.tags_text(tags)), 'B') ||
  setweight(to_tsvector('simple'::regconfig, coalesce(summary, '')), 'C') ||
  setweight(to_tsvector('simple'::regconfig, coalesce(meeting_point_name, '')), 'C') ||
  setweight(to_tsvector('simple'::regconfig, coalesce(description, '')), 'D')
) stored;
create index experiences_search_idx on experiences using gin (search_tsv);
create index experiences_title_trgm_idx on experiences using gin (lower(title) extensions.gin_trgm_ops);
create index experiences_live_idx on experiences (city_id, category_id) where status = 'live';
create index experiences_geo_idx on experiences (meeting_lat, meeting_lng) where status = 'live';
create index slots_upcoming_idx on slots (experience_id, starts_at) where status = 'open';

-- ---------------------------------------------------------------------
-- 2. Ranking settings (admin can tune without a release)
-- ---------------------------------------------------------------------
insert into app_config (key, value) values ('ranking', jsonb_build_object(
  'w_quality', 0.30, 'w_demand', 0.25, 'w_reliability', 0.15, 'w_freshness', 0.15, 'w_availability', 0.15,
  'star_host_boost', 0.05,
  'w_interest', 0.25, 'w_affinity', 0.30, 'w_distance', 0.20, 'w_text', 1.50,
  'rating_prior_mean', 4.3, 'rating_prior_weight', 10,
  'new_listing_boost_days', 30,
  'max_per_host_per_page', 2, 'host_repeat_penalty', 0.15,
  'category_free_slots', 6, 'category_repeat_penalty', 0.03,
  'near_me_km', 15, 'page_size_default', 20, 'page_size_max', 50
)) on conflict (key) do nothing;

-- ---------------------------------------------------------------------
-- 3. Per-listing scores (no client access; read through discover())
-- ---------------------------------------------------------------------
create table experience_scores (
  experience_id uuid primary key references experiences(id) on delete cascade,
  quality real not null default 0,        -- 0..1, rating adjusted for how many reviews it has
  demand real not null default 0,         -- 0..1, recent bookings, saves and views vs the busiest listing
  reliability real not null default 0,    -- 0..1, host cancellations and reply speed
  freshness real not null default 0,      -- 0..1, temporary boost for new listings
  availability real not null default 0,   -- 0..1, open seats in the next 14 days
  base_score real not null default 0,     -- weighted sum, same for every user
  bookings_30d integer not null default 0,
  views_7d integer not null default 0,
  saves_30d integer not null default 0,
  next_slot_at timestamptz,
  seats_left_14d integer not null default 0,
  from_price_paise integer,               -- lowest price incl. live deals
  has_deal boolean not null default false,
  deal_ends_at timestamptz,
  computed_at timestamptz not null default now()
);
create index experience_scores_base_idx on experience_scores (base_score desc, experience_id);

-- ---------------------------------------------------------------------
-- 4. Behaviour tracking and interest scores
-- ---------------------------------------------------------------------
create type discovery_event as enum ('impression','view','click','share','skip','search_click');

-- Append-only. Bookings and saves are not logged here: they are read from bookings and wishlists.
-- Partition by month (or archive rows older than 180 days) once it passes a few million rows.
create table user_events (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references profiles(id) on delete cascade,
  experience_id uuid not null references experiences(id) on delete cascade,
  event_type discovery_event not null,
  rail text,                       -- which row or screen it came from: for_you, trending, search …
  query text,                      -- search text, only for search_click
  created_at timestamptz not null default now(),
  constraint user_events_query_len check (query is null or length(query) <= 120)
);
create index user_events_exp_idx on user_events (experience_id, created_at desc);
create index user_events_user_idx on user_events (user_id, created_at desc);

create table user_category_affinity (
  user_id uuid not null references profiles(id) on delete cascade,
  category_id text not null references categories(id),
  score real not null,             -- 0..1, the user's strongest category = 1
  updated_at timestamptz not null default now(),
  primary key (user_id, category_id)
);

-- ---------------------------------------------------------------------
-- 5. Curated rows and sponsored placements
-- ---------------------------------------------------------------------
create table collections (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references cities(id),
  title text not null,                       -- e.g. "Monsoon treks"
  subtitle text,
  slug text not null unique,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  sort_order integer not null default 0,     -- lower = higher on the home page
  pinned boolean not null default false,     -- pinned rows sit above the personalised rows
  is_active boolean not null default true,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now()
);
create table collection_items (
  collection_id uuid not null references collections(id) on delete cascade,
  experience_id uuid not null references experiences(id) on delete cascade,
  sort_order integer not null default 0,
  primary key (collection_id, experience_id)
);

-- Paid promotion. Always labelled in the app; never mixed into organic ranking.
create table sponsored_placements (
  id uuid primary key default gen_random_uuid(),
  experience_id uuid not null references experiences(id) on delete cascade,
  city_id uuid not null references cities(id),
  rails text[] not null default array['for_you','search'],
  label text not null default 'Sponsored',
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  daily_cap integer,                          -- max impressions a day (enforced by the Edge Function)
  price_paise integer,                        -- what the host pays; finance reads it
  is_active boolean not null default true,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  constraint sponsored_dates check (ends_at > starts_at)
);
create index sponsored_live_idx on sponsored_placements (city_id, starts_at, ends_at) where is_active;

-- ---------------------------------------------------------------------
-- 6. Rule-based quests
-- ---------------------------------------------------------------------
-- 'curated' quests keep using quest_items. 'rule' quests match any live listing that fits,
-- so new listings join quests automatically. Auto-drafted quests stay inactive until an admin approves.
create type quest_kind as enum ('curated','rule');
alter table quests
  add column kind quest_kind not null default 'curated',
  add column match_category_ids text[],          -- null = any category
  add column match_neighbourhood_ids uuid[],     -- null = anywhere in the city
  add column match_tags text[],                  -- listing must have at least one of these tags
  add column match_min_rating numeric(2,1),
  add column match_max_price_paise integer,
  add column is_auto boolean not null default false,
  add column approved_by uuid references profiles(id),
  add column approved_at timestamptz,
  add constraint quest_rule_has_criteria check (kind = 'curated' or
    match_category_ids is not null or match_neighbourhood_ids is not null or match_tags is not null),
  add constraint quest_rule_count check (kind = 'curated' or (rule = 'any_n' and required_count >= 1));

-- Does this listing count toward this quest?
create or replace function private.experience_matches_quest(q public.quests, e public.experiences)
returns boolean language sql stable security definer set search_path = '' as $$
  select q.is_active
     and (q.starts_at is null or q.starts_at <= now())
     and (q.ends_at is null or q.ends_at > now())
     and e.city_id = q.city_id
     and case when q.kind = 'curated' then
           exists (select 1 from public.quest_items qi where qi.quest_id = q.id and qi.experience_id = e.id)
         else
           (q.match_category_ids is null or e.category_id = any (q.match_category_ids))
           and (q.match_neighbourhood_ids is null or e.neighbourhood_id = any (q.match_neighbourhood_ids))
           and (q.match_tags is null or e.tags && q.match_tags)
           and (q.match_min_rating is null or coalesce(e.rating_avg, 0) >= q.match_min_rating)
           and (q.match_max_price_paise is null or e.price_paise <= q.match_max_price_paise)
         end
$$;

-- Every (quest, listing) pair for a city in one set-based query (used by the quest row of the feed).
create or replace function private.quest_matches(p_city uuid)
returns table (quest_id uuid, experience_id uuid) language sql stable security definer set search_path = '' as $$
  select q.id, qi.experience_id
  from public.quests q join public.quest_items qi on qi.quest_id = q.id
  join public.experiences e on e.id = qi.experience_id and e.status = 'live'
  where q.kind = 'curated' and q.is_active and (p_city is null or q.city_id = p_city)
    and (q.starts_at is null or q.starts_at <= now()) and (q.ends_at is null or q.ends_at > now())
  union all
  select q.id, e.id
  from public.quests q join public.experiences e on e.city_id = q.city_id and e.status = 'live'
  where q.kind = 'rule' and q.is_active and (p_city is null or q.city_id = p_city)
    and (q.starts_at is null or q.starts_at <= now()) and (q.ends_at is null or q.ends_at > now())
    and (q.match_category_ids is null or e.category_id = any (q.match_category_ids))
    and (q.match_neighbourhood_ids is null or e.neighbourhood_id = any (q.match_neighbourhood_ids))
    and (q.match_tags is null or e.tags && q.match_tags)
    and (q.match_min_rating is null or coalesce(e.rating_avg, 0) >= q.match_min_rating)
    and (q.match_max_price_paise is null or e.price_paise <= q.match_max_price_paise)
$$;

-- Quests a listing counts toward, with the caller's progress (for "Counts toward your quest" on cards)
create or replace function public.quests_for_experience(p_experience uuid)
returns table (quest_id uuid, name text, required integer, done integer, xp_reward integer)
language sql stable security definer set search_path = '' as $$
  select q.id, q.name,
         case when q.rule = 'all' and q.kind = 'curated'
              then (select count(*)::int from public.quest_items qi where qi.quest_id = q.id)
              else q.required_count end,
         coalesce(cardinality(p.completed_experience_ids), 0),
         q.xp_reward
  from public.experiences e
  join public.quests q on private.experience_matches_quest(q, e)
  left join public.user_quest_progress p on p.quest_id = q.id and p.user_id = auth.uid()
  where e.id = p_experience and e.status = 'live'
    and (p.completed_at is null)
  order by q.ends_at nulls last
  limit 3
$$;

-- p_badge: the badge these quests award (e.g. a generic "Neighbourhood explorer" badge).
-- Draft one quest per (neighbourhood, category) that has at least p_min live listings and no quest yet.
-- Drafts are inactive; an admin reviews and switches them on in the Quest builder.
create or replace function public.draft_auto_quests(p_city uuid, p_badge uuid, p_min integer default 5, p_days integer default 90)
returns integer language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  if not (private.is_admin() or auth.role() = 'service_role') then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  insert into public.quests (name, city_id, description, rule, required_count, badge_id, starts_at, ends_at, xp_reward, kind,
                             match_category_ids, match_neighbourhood_ids, is_auto, is_active)
  select c.name || ' in ' || nb.name, p_city,
         'Try ' || least(3, count(*))::text || ' ' || lower(c.name) || ' experiences in ' || nb.name || '.',
         'any_n', least(3, count(*))::int, p_badge, now(), now() + make_interval(days => p_days), 150, 'rule',
         array[c.id], array[nb.id], true, false
  from public.experiences e
  join public.categories c on c.id = e.category_id
  join public.neighbourhoods nb on nb.id = e.neighbourhood_id
  where e.city_id = p_city and e.status = 'live'
    and not exists (select 1 from public.quests q where q.kind = 'rule' and q.city_id = p_city
                    and q.match_category_ids = array[c.id] and q.match_neighbourhood_ids = array[nb.id])
  group by c.id, c.name, nb.id, nb.name
  having count(*) >= p_min;
  get diagnostics n = row_count;
  return n;
end $$;

-- ---------------------------------------------------------------------
-- 7. Reward rules, budgets and per-user limits
-- ---------------------------------------------------------------------
create type reward_trigger as enum ('quest_complete','level_up','first_booking','review_posted','referral','streak','manual');
create type reward_kind as enum ('credits','xp','badge','promo');
create type reward_period as enum ('once','per_day','per_week','per_month','unlimited');

create table reward_rules (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  trigger reward_trigger not null,
  quest_id uuid references quests(id),            -- only for quest_complete; null = any quest
  kind reward_kind not null,
  amount integer,                                 -- paise for credits, points for xp
  badge_id uuid references badges(id),
  promo_code_id uuid references promo_codes(id),
  per_user_limit integer not null default 1,      -- grants per user per period
  period reward_period not null default 'once',
  monthly_budget_paise bigint,                    -- cap on credits granted per calendar month; null = no cap
  credit_expiry_days integer default 90,
  is_active boolean not null default true,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  constraint reward_amount check ((kind in ('credits','xp') and amount > 0) or (kind = 'badge' and badge_id is not null)
                                  or (kind = 'promo' and promo_code_id is not null))
);

create table reward_grants (
  id uuid primary key default gen_random_uuid(),
  rule_id uuid not null references reward_rules(id),
  user_id uuid not null references profiles(id),
  source_id uuid,                     -- the quest, booking or review that earned it
  amount integer,
  granted_at timestamptz not null default now(),
  unique (rule_id, user_id, source_id)
);
create index reward_grants_rule_month_idx on reward_grants (rule_id, granted_at);

-- Server-only: may this rule pay this user now? Checks the per-user limit and the monthly budget.
create or replace function private.reward_allowed(p_rule uuid, p_user uuid)
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare r public.reward_rules; used integer; spent bigint; since timestamptz;
begin
  select * into r from public.reward_rules where id = p_rule and is_active;
  if not found then return false; end if;
  since := case r.period when 'per_day' then date_trunc('day', now()) when 'per_week' then date_trunc('week', now())
                         when 'per_month' then date_trunc('month', now()) else '-infinity'::timestamptz end;
  if r.period <> 'unlimited' then
    select count(*) into used from public.reward_grants where rule_id = p_rule and user_id = p_user and granted_at >= since;
    if used >= r.per_user_limit then return false; end if;
  end if;
  if r.kind = 'credits' and r.monthly_budget_paise is not null then
    select coalesce(sum(amount), 0) into spent from public.reward_grants
    where rule_id = p_rule and granted_at >= date_trunc('month', now());
    if spent + r.amount > r.monthly_budget_paise then return false; end if;
  end if;
  return true;
end $$;

-- ---------------------------------------------------------------------
-- 8. Score refresh jobs (pg_cron: scores hourly, affinity nightly)
-- ---------------------------------------------------------------------
-- No SET clause on purpose: it lets Postgres inline this into the ranking query (built-in functions only).
create or replace function private.haversine_km(lat1 numeric, lng1 numeric, lat2 numeric, lng2 numeric)
returns double precision language sql immutable parallel safe as $$
  select 6371 * 2 * pg_catalog.asin(pg_catalog.sqrt(
    pg_catalog.power(pg_catalog.sin(pg_catalog.radians((lat2 - lat1)::float8) / 2), 2) +
    pg_catalog.cos(pg_catalog.radians(lat1::float8)) * pg_catalog.cos(pg_catalog.radians(lat2::float8))
    * pg_catalog.power(pg_catalog.sin(pg_catalog.radians((lng2 - lng1)::float8) / 2), 2)))
$$;

create or replace function private.cfg(k text)
returns double precision language sql stable security definer set search_path = '' as $$
  select (value ->> k)::double precision from public.app_config where key = 'ranking'
$$;

create or replace function public.refresh_experience_scores()
returns integer language plpgsql security definer set search_path = '' as $$
declare n integer; m double precision := private.cfg('rating_prior_mean'); c double precision := private.cfg('rating_prior_weight');
        fresh_days double precision := private.cfg('new_listing_boost_days');
        wq double precision := private.cfg('w_quality'); wd double precision := private.cfg('w_demand');
        wr double precision := private.cfg('w_reliability'); wf double precision := private.cfg('w_freshness');
        wa double precision := private.cfg('w_availability'); ws double precision := private.cfg('star_host_boost');
begin
  with live as (
    select e.id, e.host_id, e.created_at, e.price_paise, coalesce(e.rating_avg, 0)::float8 r, coalesce(e.rating_count, 0) rc
    from public.experiences e where e.status = 'live'
  ), b as (
    select experience_id, count(*) n from public.bookings
    where status in ('confirmed','completed') and created_at > now() - interval '30 days' group by 1
  ), v as (
    select experience_id, count(*) n from public.user_events
    where event_type in ('view','click','search_click') and created_at > now() - interval '7 days' group by 1
  ), s as (
    select experience_id, count(*) n from public.wishlists where created_at > now() - interval '30 days' group by 1
  ), sl as (
    select s.experience_id, min(s.starts_at) next_at,
           sum(greatest(s.capacity - s.seats_booked - s.seats_held, 0)) seats
    from public.slots s where s.status = 'open' and s.starts_at > now() and s.starts_at < now() + interval '14 days'
    group by 1
  ), d as (
    select s.experience_id, min(sd.deal_price_paise) price, min(sd.ends_at) ends
    from public.slot_discounts sd join public.slots s on s.id = sd.slot_id
    where sd.is_active and now() between sd.starts_at and sd.ends_at and s.status = 'open' and s.starts_at > now()
    group by 1
  ), raw as (
    select l.id,
      greatest(0, least(1, (((c * m + l.r * l.rc) / (c + l.rc)) - 3.0) / 2.0)) quality,
      ln(1 + coalesce(b.n, 0)) * 3 + ln(1 + coalesce(s.n, 0)) * 1.5 + ln(1 + coalesce(v.n, 0)) demand_raw,
      greatest(0, least(1, 1 - coalesce(h.cancellation_rate_bps, 0) / 2000.0))
        * case when coalesce(h.response_minutes_avg, 60) <= 60 then 1 when h.response_minutes_avg <= 240 then 0.85 else 0.7 end reliability,
      greatest(0, 1 - extract(epoch from now() - l.created_at) / 86400 / fresh_days) freshness,
      least(1, coalesce(sl.seats, 0) / 8.0) availability,
      coalesce(h.is_star_host, false) star,
      coalesce(b.n, 0) b30, coalesce(v.n, 0) v7, coalesce(s.n, 0) s30, sl.next_at, coalesce(sl.seats, 0) seats,
      least(l.price_paise, coalesce(d.price, l.price_paise)) from_price, d.price is not null has_deal, d.ends
    from live l
    join public.hosts h on h.id = l.host_id
    left join b on b.experience_id = l.id left join v on v.experience_id = l.id left join s on s.experience_id = l.id
    left join sl on sl.experience_id = l.id left join d on d.experience_id = l.id
  ), norm as (
    select r.*, case when max(demand_raw) over () > 0 then demand_raw / max(demand_raw) over () else 0 end demand
    from raw r
  )
  insert into public.experience_scores as es (experience_id, quality, demand, reliability, freshness, availability, base_score,
    bookings_30d, views_7d, saves_30d, next_slot_at, seats_left_14d, from_price_paise, has_deal, deal_ends_at, computed_at)
  select id, quality, demand, reliability, freshness, availability,
    wq * quality + wd * demand + wr * reliability + wf * freshness + wa * availability + case when star then ws else 0 end,
    b30, v7, s30, next_at, seats, from_price, has_deal, ends, now()
  from norm
  on conflict (experience_id) do update set quality = excluded.quality, demand = excluded.demand,
    reliability = excluded.reliability, freshness = excluded.freshness, availability = excluded.availability,
    base_score = excluded.base_score, bookings_30d = excluded.bookings_30d, views_7d = excluded.views_7d,
    saves_30d = excluded.saves_30d, next_slot_at = excluded.next_slot_at, seats_left_14d = excluded.seats_left_14d,
    from_price_paise = excluded.from_price_paise, has_deal = excluded.has_deal, deal_ends_at = excluded.deal_ends_at,
    computed_at = excluded.computed_at;
  get diagnostics n = row_count;
  delete from public.experience_scores es where not exists
    (select 1 from public.experiences e where e.id = es.experience_id and e.status = 'live');
  return n;
end $$;

-- Interest per category from the last 90 days, newer actions count more (30-day half-life feel).
create or replace function public.refresh_user_affinity()
returns integer language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  with sig as (
    select ue.user_id, e.category_id,
      case ue.event_type when 'impression' then 0.1 when 'view' then 1 when 'click' then 1.5 when 'search_click' then 2
                         when 'share' then 3 when 'skip' then -0.5 end
      * exp(-extract(epoch from now() - ue.created_at) / 86400 / 30) w
    from public.user_events ue join public.experiences e on e.id = ue.experience_id
    where ue.created_at > now() - interval '90 days'
    union all
    select w.user_id, e.category_id, 4 * exp(-extract(epoch from now() - w.created_at) / 86400 / 30)
    from public.wishlists w join public.experiences e on e.id = w.experience_id
    where w.created_at > now() - interval '90 days'
    union all
    select bk.user_id, e.category_id, 8 * exp(-extract(epoch from now() - bk.created_at) / 86400 / 60)
    from public.bookings bk join public.experiences e on e.id = bk.experience_id
    where bk.status in ('confirmed','completed') and bk.created_at > now() - interval '180 days'
  ), agg as (
    select user_id, category_id, greatest(sum(w), 0) s from sig group by 1, 2
  ), nrm as (
    select user_id, category_id, case when max(s) over (partition by user_id) > 0
           then s / max(s) over (partition by user_id) else 0 end score from agg
  )
  insert into public.user_category_affinity (user_id, category_id, score, updated_at)
  select user_id, category_id, score, now() from nrm where score > 0
  on conflict (user_id, category_id) do update set score = excluded.score, updated_at = excluded.updated_at;
  get diagnostics n = row_count;
  delete from public.user_category_affinity where updated_at < now() - interval '1 hour';
  return n;
end $$;

-- ---------------------------------------------------------------------
-- 9. discover(): one ranked, personalised, cursor-paginated list
-- ---------------------------------------------------------------------
-- p_rail: for_you | near_weekend | trending | deals | new | quest | friends | collection | search | category
-- p_filters (all optional): {"category_ids":[], "neighbourhood_ids":[], "min_price_paise":0, "max_price_paise":0,
--   "date_from":"2026-12-19", "date_to":"2026-12-21", "difficulty":["easy"], "good_for_solo":true,
--   "beginner_friendly":true, "max_km":10, "collection_id":"…", "quest_id":"…"}
-- p_cursor: next_cursor from the previous page (null for page 1). Pages never repeat or skip items
-- while scores are unchanged; scores refresh hourly, so a long scroll can see small shifts.
-- Returns {"items":[…], "next_cursor": text|null, "sponsored": item|null}
create or replace function public.discover(
  p_rail text default 'for_you', p_city uuid default null, p_lat numeric default null, p_lng numeric default null,
  p_query text default null, p_filters jsonb default '{}'::jsonb, p_cursor text default null, p_limit integer default null)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  lim integer := least(coalesce(p_limit, private.cfg('page_size_default')::int), private.cfg('page_size_max')::int);
  c_score double precision; c_id uuid;
  tsq tsquery; q text := nullif(btrim(lower(coalesce(p_query, ''))), '');
  my_interests text[]; has_signal boolean;
  wk_from timestamptz; wk_to timestamptz;
  res jsonb; nxt text; spon jsonb;
  max_per_host int := private.cfg('max_per_host_per_page')::int;
  w_int double precision := private.cfg('w_interest'); w_aff double precision := private.cfg('w_affinity');
  w_dist double precision := private.cfg('w_distance'); w_txt double precision := private.cfg('w_text');
  pen double precision := private.cfg('host_repeat_penalty');
  cat_pen double precision := private.cfg('category_repeat_penalty'); cat_free int := private.cfg('category_free_slots')::int;
  near_km double precision := coalesce((p_filters ->> 'max_km')::float8, private.cfg('near_me_km'));
begin
  if lim < 1 then lim := 1; end if;
  if p_rail not in ('for_you','near_weekend','trending','deals','new','quest','friends','collection','search','category') then
    raise exception 'unknown rail %', p_rail using errcode = '22023';
  end if;
  if p_cursor is not null then
    c_score := split_part(p_cursor, '|', 1)::float8; c_id := split_part(p_cursor, '|', 2)::uuid;
  end if;
  if q is not null then
    if length(q) > 120 then q := left(q, 120); end if;
    tsq := websearch_to_tsquery('simple'::regconfig, q);
  end if;
  select coalesce(p.interests, '{}') into my_interests from public.profiles p where p.id = uid;
  has_signal := uid is not null and (cardinality(coalesce(my_interests, '{}')) > 0
                 or exists (select 1 from public.user_category_affinity a where a.user_id = uid));
  -- the coming weekend (Asia/Kolkata): Friday 6 pm to Sunday midnight
  wk_from := (date_trunc('week', now() at time zone 'Asia/Kolkata') + interval '4 days 18 hours') at time zone 'Asia/Kolkata';
  if wk_from + interval '54 hours' < now() then wk_from := wk_from + interval '7 days'; end if;
  wk_to := wk_from + interval '54 hours';

  with aff as materialized (
    select a.category_id, a.score from public.user_category_affinity a where a.user_id = uid
  ), cand as materialized (
    select e.id, e.host_id, e.title, e.slug, e.category_id, e.neighbourhood_id, e.price_paise, e.rating_avg, e.rating_count,
           e.duration_minutes, e.good_for_solo, e.created_at, h.display_name host_name, h.is_star_host,
           es.base_score, es.next_slot_at, es.seats_left_14d, es.from_price_paise, es.has_deal, es.deal_ends_at,
           es.bookings_30d, es.freshness, g.km,
           case when tsq is null then 0
                else ts_rank_cd(e.search_tsv, tsq) + extensions.similarity(lower(e.title), q) end text_rank,
           case when e.category_id = any (coalesce(my_interests, '{}')) then 1 else 0 end interest,
           coalesce(aff.score, 0) affinity
    from public.experiences e
    join public.experience_scores es on es.experience_id = e.id
    join public.hosts h on h.id = e.host_id
    left join aff on aff.category_id = e.category_id
    cross join lateral (select case when p_lat is null or p_lng is null then null
                                    else private.haversine_km(p_lat, p_lng, e.meeting_lat, e.meeting_lng) end km) g
    where e.status = 'live'
      and (p_city is null or e.city_id = p_city)
      -- the caller's own listings are not recommended back to them
      and (uid is null or h.user_id <> uid)
      -- filters
      and (p_filters -> 'category_ids' is null or e.category_id in (select jsonb_array_elements_text(p_filters -> 'category_ids')))
      and (p_filters -> 'neighbourhood_ids' is null or e.neighbourhood_id in (select (jsonb_array_elements_text(p_filters -> 'neighbourhood_ids'))::uuid))
      and (p_filters ->> 'min_price_paise' is null or es.from_price_paise >= (p_filters ->> 'min_price_paise')::int)
      and (p_filters ->> 'max_price_paise' is null or es.from_price_paise <= (p_filters ->> 'max_price_paise')::int)
      and (p_filters -> 'difficulty' is null or e.difficulty::text in (select jsonb_array_elements_text(p_filters -> 'difficulty')))
      and (p_filters ->> 'good_for_solo' is null or e.good_for_solo = (p_filters ->> 'good_for_solo')::boolean)
      and (p_filters ->> 'beginner_friendly' is null or e.beginner_friendly = (p_filters ->> 'beginner_friendly')::boolean)
      and (p_filters ->> 'date_from' is null or e.id in (select s.experience_id from public.slots s where s.status = 'open'
             and s.starts_at >= ((p_filters ->> 'date_from')::date)::timestamp at time zone 'Asia/Kolkata'
             and s.starts_at < ((coalesce(p_filters ->> 'date_to', p_filters ->> 'date_from'))::date + 1)::timestamp at time zone 'Asia/Kolkata'
             and s.capacity > s.seats_booked + s.seats_held))
      and (p_filters ->> 'max_km' is null or g.km is null or g.km <= (p_filters ->> 'max_km')::float8)
      -- search: full-text or close spelling of the title
      and (tsq is null or e.search_tsv @@ tsq or extensions.similarity(lower(e.title), q) > 0.3
           or lower(e.title) like '%' || replace(replace(q, '%', ''), '_', '') || '%')
      -- rails (each list below is computed once per call)
      and (p_rail <> 'near_weekend' or ((g.km is null or g.km <= near_km) and e.id in (
             select s.experience_id from public.slots s where s.status = 'open'
             and s.starts_at between wk_from and wk_to and s.capacity > s.seats_booked + s.seats_held)))
      and (p_rail <> 'deals' or es.has_deal)
      and (p_rail <> 'new' or e.created_at > now() - interval '30 days')
      and (p_rail <> 'trending' or es.bookings_30d + es.views_7d > 0)
      and (p_rail <> 'collection' or e.id in (select ci.experience_id from public.collection_items ci
             join public.collections co on co.id = ci.collection_id
             where co.id = (p_filters ->> 'collection_id')::uuid and co.is_active
               and co.starts_at <= now() and (co.ends_at is null or co.ends_at > now())))
      and (p_rail <> 'quest' or e.id in (select qm.experience_id from private.quest_matches(p_city) qm
             where (p_filters ->> 'quest_id' is null or qm.quest_id = (p_filters ->> 'quest_id')::uuid)
               and (uid is null or not exists (select 1 from public.user_quest_progress up where up.quest_id = qm.quest_id
                    and up.user_id = uid and (up.completed_at is not null or qm.experience_id = any (up.completed_experience_ids))))))
      and (p_rail <> 'friends' or (uid is not null and e.id in (select fb.experience_id from public.bookings fb
             join public.friendships f on (f.user_a = uid and f.user_b = fb.user_id) or (f.user_b = uid and f.user_a = fb.user_id)
             join public.profiles fp on fp.id = fb.user_id and fp.friends_can_see_trips
             where fb.status in ('confirmed','completed') and fb.created_at > now() - interval '90 days')))
  ), scored as materialized (
    select c.*,
      c.base_score
      + case when p_rail in ('for_you','search','category','near_weekend','quest','deals') and has_signal
             then w_int * c.interest + w_aff * c.affinity else 0 end
      + case when c.km is null then 0 else w_dist * greatest(0, 1 - c.km / 30.0) end
      + w_txt * c.text_rank
      + case p_rail when 'trending' then 0.5 * ln(1 + c.bookings_30d) / 5
                    when 'new' then 0.5 * c.freshness
                    when 'deals' then 0.3 * (1 - c.from_price_paise::float8 / nullif(c.price_paise, 0))
                    else 0 end
      + case when c.seats_left_14d = 0 then -0.5 else 0 end      -- sold out: push down, keep reachable
      as raw_score
    from cand c
  ), diversified as (
    -- a host's 3rd, 4th … listing loses a little each time, so one host cannot fill a page;
    -- on personalised rows the same happens per category, so a food fan still sees some other things
    select s.*, s.raw_score
             - pen * greatest(row_number() over (partition by s.host_id order by s.raw_score desc, s.id) - max_per_host, 0)
             - case when p_rail in ('for_you','near_weekend') and has_signal
                    then cat_pen * greatest(row_number() over (partition by s.category_id order by s.raw_score desc, s.id) - cat_free, 0)
                    else 0 end as score
    from scored s
  ), keyed as (
    select d.*, round(d.score::numeric, 6)::float8 as k from diversified d
  ), page as (
    select * from keyed
    where c_score is null or (k, id) < (c_score, c_id)
    order by k desc, id desc
    limit lim + 1
  )
  select jsonb_agg(jsonb_build_object(
      'id', p.id, 'slug', p.slug, 'title', p.title, 'category_id', p.category_id, 'neighbourhood_id', p.neighbourhood_id,
      'price_paise', p.price_paise, 'from_price_paise', p.from_price_paise, 'has_deal', p.has_deal, 'deal_ends_at', p.deal_ends_at,
      'rating_avg', p.rating_avg, 'rating_count', p.rating_count, 'duration_minutes', p.duration_minutes,
      'good_for_solo', p.good_for_solo, 'next_slot_at', p.next_slot_at, 'seats_left_14d', p.seats_left_14d,
      'distance_km', round(p.km::numeric, 1), 'host_name', p.host_name, 'is_star_host', p.is_star_host,
      'cover_url', (select ph.url from public.experience_photos ph where ph.experience_id = p.id order by ph.sort_order limit 1),
      'quest', (select jsonb_build_object('id', qf.quest_id, 'name', qf.name, 'done', qf.done, 'required', qf.required)
                from public.quests_for_experience(p.id) qf limit 1),
      'reason', case when p.text_rank > 0 then 'Matches your search'
                     when p.interest = 1 then 'Matches your interests'
                     when p.affinity >= 0.5 then 'Because you liked similar trips'
                     when p.km is not null and p.km < 5 then 'Near you'
                     when p.freshness > 0.5 then 'New on Elsewhrr'
                     when p.bookings_30d >= 5 then 'Popular this month' else null end
    ) order by p.k desc, p.id desc),
    case when (select count(*) from page) > lim then
      (select pp.k::text || '|' || pp.id::text from page pp order by pp.k desc, pp.id desc offset lim - 1 limit 1) end
  into res, nxt
  from (select * from page order by k desc, id desc limit lim) p;

  -- one sponsored card per page, never on curated, friends or quest rows, never a repeat of an organic card
  if p_rail in ('for_you','search','category') then
    select jsonb_build_object('id', e.id, 'slug', e.slug, 'title', e.title, 'price_paise', e.price_paise,
             'rating_avg', e.rating_avg, 'label', sp.label, 'placement_id', sp.id,
             'cover_url', (select ph.url from public.experience_photos ph where ph.experience_id = e.id order by ph.sort_order limit 1))
    into spon
    from public.sponsored_placements sp join public.experiences e on e.id = sp.experience_id and e.status = 'live'
    where sp.is_active and now() between sp.starts_at and sp.ends_at and p_rail = any (sp.rails)
      and (p_city is null or sp.city_id = p_city)
      and (tsq is null or e.search_tsv @@ tsq)
      and not (coalesce(res, '[]'::jsonb) @> jsonb_build_array(jsonb_build_object('id', e.id)))
    order by md5(sp.id::text || coalesce(p_cursor, '') || now()::date::text)
    limit 1;
  end if;

  return jsonb_build_object('rail', p_rail, 'items', coalesce(res, '[]'::jsonb), 'next_cursor', nxt, 'sponsored', spon);
end $$;

-- ---------------------------------------------------------------------
-- 10. home_feed(): the first page of every row, in order, empty rows dropped
-- ---------------------------------------------------------------------
create or replace function public.home_feed(p_city uuid, p_lat numeric default null, p_lng numeric default null,
                                            p_per_row integer default 10)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare rows jsonb := '[]'::jsonb; r jsonb; col record; uid uuid := auth.uid(); personal boolean;
begin
  personal := uid is not null and (
    exists (select 1 from public.profiles p where p.id = uid and cardinality(p.interests) > 0)
    or exists (select 1 from public.user_category_affinity a where a.user_id = uid));
  -- pinned admin collections first
  for col in select id, title, subtitle from public.collections
             where is_active and pinned and city_id = p_city and starts_at <= now() and (ends_at is null or ends_at > now())
             order by sort_order loop
    r := public.discover('collection', p_city, p_lat, p_lng, null, jsonb_build_object('collection_id', col.id), null, p_per_row);
    if jsonb_array_length(r -> 'items') > 0 then
      rows := rows || jsonb_build_array(jsonb_build_object('key', 'collection', 'title', col.title, 'subtitle', col.subtitle, 'collection_id', col.id) || r);
    end if;
  end loop;
  -- personalised and standard rows; new users get "Popular in the city" instead of "Picked for you"
  for col in select * from (values
      (1, 'near_weekend', 'Near you this weekend'),
      (2, case when personal then 'for_you' else 'trending' end, case when personal then 'Picked for you' else 'Popular in the city' end),
      (3, 'quest', 'Continue your quest'),
      (4, 'deals', 'Deals ending soon'),
      (5, 'friends', 'Your friends went'),
      (6, case when personal then 'trending' else 'for_you' end, case when personal then 'Trending in the city' else 'Something for everyone' end),
      (7, 'new', 'New and rising')) v(o, key, title) order by o loop
    if col.key = 'friends' and uid is null then continue; end if;
    r := public.discover(col.key, p_city, p_lat, p_lng, null, '{}'::jsonb, null, p_per_row);
    if jsonb_array_length(r -> 'items') > 0 then
      rows := rows || jsonb_build_array(jsonb_build_object('key', col.key, 'title', col.title) || r);
    end if;
  end loop;
  -- other active collections at the end
  for col in select id, title, subtitle from public.collections
             where is_active and not pinned and city_id = p_city and starts_at <= now() and (ends_at is null or ends_at > now())
             order by sort_order loop
    r := public.discover('collection', p_city, p_lat, p_lng, null, jsonb_build_object('collection_id', col.id), null, p_per_row);
    if jsonb_array_length(r -> 'items') > 0 then
      rows := rows || jsonb_build_array(jsonb_build_object('key', 'collection', 'title', col.title, 'subtitle', col.subtitle, 'collection_id', col.id) || r);
    end if;
  end loop;
  return jsonb_build_object('rows', rows, 'personalised', personal, 'generated_at', now());
end $$;

-- ---------------------------------------------------------------------
-- 11. Access rules for everything above (deny by default, as in 0004)
-- ---------------------------------------------------------------------
alter table experience_scores enable row level security;
alter table user_events enable row level security;
alter table user_category_affinity enable row level security;
alter table collections enable row level security;
alter table collection_items enable row level security;
alter table sponsored_placements enable row level security;
alter table reward_rules enable row level security;
alter table reward_grants enable row level security;
revoke all on experience_scores, user_events, user_category_affinity, collections, collection_items,
              sponsored_placements, reward_rules, reward_grants from anon, authenticated;

-- scores: staff only (the app reads them through discover())
grant select on experience_scores to authenticated;
create policy experience_scores_staff on experience_scores for select to authenticated using (private.is_staff());

-- events: a signed-in user adds their own; nobody edits; staff read
grant insert (experience_id, event_type, rail, query) on user_events to authenticated;
grant select on user_events to authenticated;
create policy user_events_insert on user_events for insert to authenticated
  with check (user_id = auth.uid() and (event_type = 'search_click' or query is null));
create policy user_events_staff_read on user_events for select to authenticated using (private.is_staff());

-- interest scores: the user sees their own (for "why am I seeing this" and privacy export); staff read
grant select on user_category_affinity to authenticated;
create policy affinity_read on user_category_affinity for select to authenticated
  using (user_id = auth.uid() or private.is_staff());

-- collections: everyone reads active ones; admin writes
grant select on collections, collection_items to anon, authenticated;
grant insert, update, delete on collections, collection_items to authenticated;
create policy collections_read on collections for select to anon, authenticated
  using ((is_active and starts_at <= now() and (ends_at is null or ends_at > now())) or private.is_admin());
create policy collections_admin on collections for all to authenticated using (private.is_admin()) with check (private.is_admin());
create policy collection_items_read on collection_items for select to anon, authenticated
  using (exists (select 1 from collections c where c.id = collection_id
         and ((c.is_active and c.starts_at <= now() and (c.ends_at is null or c.ends_at > now())) or private.is_admin())));
create policy collection_items_admin on collection_items for all to authenticated using (private.is_admin()) with check (private.is_admin());

-- sponsored: admin writes, finance reads, the host reads their own (shown through discover() to everyone else)
grant select, insert, update, delete on sponsored_placements to authenticated;
create policy sponsored_read on sponsored_placements for select to authenticated
  using (private.is_admin() or private.is_finance() or private.owns_experience(experience_id));
create policy sponsored_admin_ins on sponsored_placements for insert to authenticated with check (private.is_admin());
create policy sponsored_admin_upd on sponsored_placements for update to authenticated using (private.is_admin()) with check (private.is_admin());
create policy sponsored_admin_del on sponsored_placements for delete to authenticated using (private.is_admin());

-- reward rules: admin writes, finance and support read; grants: own read, written by the server only
grant select, insert, update, delete on reward_rules to authenticated;
create policy reward_rules_read on reward_rules for select to authenticated using (private.is_staff());
create policy reward_rules_admin_ins on reward_rules for insert to authenticated with check (private.is_admin());
create policy reward_rules_admin_upd on reward_rules for update to authenticated using (private.is_admin()) with check (private.is_admin());
create policy reward_rules_admin_del on reward_rules for delete to authenticated using (private.is_admin());
grant select on reward_grants to authenticated;
create policy reward_grants_read on reward_grants for select to authenticated using (user_id = auth.uid() or private.is_staff());

-- new quest columns: admin writes already covered by quests_admin_write (0004)

-- functions: lock down, then open what the app calls
revoke all on function public.refresh_experience_scores(), public.refresh_user_affinity() from public, anon, authenticated;
revoke all on function public.discover(text, uuid, numeric, numeric, text, jsonb, text, integer) from public;
revoke all on function public.home_feed(uuid, numeric, numeric, integer) from public;
revoke all on function public.quests_for_experience(uuid) from public;
revoke all on function public.draft_auto_quests(uuid, uuid, integer, integer) from public, anon;
revoke all on function private.reward_allowed(uuid, uuid) from public, anon, authenticated;
grant execute on function public.discover(text, uuid, numeric, numeric, text, jsonb, text, integer) to anon, authenticated;
grant execute on function public.home_feed(uuid, numeric, numeric, integer) to anon, authenticated;
grant execute on function public.quests_for_experience(uuid) to anon, authenticated;
grant execute on function public.draft_auto_quests(uuid, uuid, integer, integer) to authenticated;   -- the function itself checks admin
grant execute on function private.haversine_km(numeric, numeric, numeric, numeric), private.cfg(text), private.quest_matches(uuid),
                         private.experience_matches_quest(public.quests, public.experiences) to anon, authenticated;

-- ---------------------------------------------------------------------
-- 12. Schedules (Supabase: enable pg_cron first; skipped where pg_cron is absent)
-- ---------------------------------------------------------------------
do $$ begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule('refresh-experience-scores', '7 * * * *', 'select public.refresh_experience_scores()');
    perform cron.schedule('refresh-user-affinity', '23 2 * * *', 'select public.refresh_user_affinity()');
    perform cron.schedule('trim-user-events', '41 3 * * *', $c$delete from public.user_events where created_at < now() - interval '180 days'$c$);
  end if;
end $$;

-- safety net: every public table still has RLS on
do $$ declare t text; begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity loop
    raise exception 'RLS is off on public.%', t;
  end loop;
end $$;
