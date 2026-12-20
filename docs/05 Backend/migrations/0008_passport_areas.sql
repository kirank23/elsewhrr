-- =====================================================================
-- 0008_passport_areas.sql  Passport area map: areas, quests, check-ins, stamps
-- Run after 0007_flow_fixes.sql.
--
--  DESTRUCTIVE: drops the old badge, curated quest, neighbourhood-visit,
--  Guess the place and story card tables with their data. Meant to run before
--  launch. If real users already have badges, export them first.
--
--  1. Removes the old games and the functions that used them.
--  2. areas, area_quests, completions, stamps, reminders, city votes.
--  3. One server path that completes a quest, moves the stamp and gives the
--     gold reward. The app can never write progress itself.
--  4. Host check-in completes booked and social quests (trigger).
--  5. passport_check_in() for self-guided quests, called by the
--     `passport-check-in` Edge Function only.
--  6. passport_city() and passport_area() for the app.
--  7. discover() with the quest row reading area quests.
--  8. Access rules and the private passport-photos bucket.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Remove the old badges, curated quests and games
-- ---------------------------------------------------------------------
drop function if exists public.draft_auto_quests(uuid, uuid, integer, integer);
drop function if exists public.quests_for_experience(uuid);
drop function if exists private.quest_matches(uuid);
drop function if exists private.experience_matches_quest(public.quests, public.experiences);
drop view if exists public.guess_games_public;
drop policy if exists badges_read on public.badges;
drop function if exists private.has_badge(uuid);

-- Reward rules: badges are no longer a reward, and the quest trigger is now "an area turned gold".
delete from reward_grants where rule_id in (select id from reward_rules where kind = 'badge');
delete from reward_rules where kind = 'badge';
alter table reward_rules drop constraint reward_amount, drop column quest_id, drop column badge_id;
alter type reward_kind rename to reward_kind_old;
create type reward_kind as enum ('credits','xp','promo');
alter table reward_rules alter column kind type reward_kind using kind::text::reward_kind;
drop type reward_kind_old;
alter type reward_trigger rename value 'quest_complete' to 'area_gold';
alter table reward_rules add constraint reward_amount
  check ((kind in ('credits','xp') and amount > 0) or (kind = 'promo' and promo_code_id is not null));

alter table promo_codes drop constraint if exists promo_quest_fk, drop column if exists quest_id;
drop table user_badges, user_quest_progress, quest_items, quests, badges,
           user_neighbourhoods, guess_attempts, guess_games, user_story_cards, story_cards, phrases;
drop type quest_kind, quest_rule, badge_category, badge_tier;
delete from feature_flags where key in ('badge_collection','guess_the_place','neighbourhood_map','story_cards');
-- xp_source keeps 'guess_place' so XP people already earned still adds up.

-- ---------------------------------------------------------------------
-- 2. Tables
-- ---------------------------------------------------------------------
create type area_status             as enum ('live','coming_soon');
create type area_quest_kind         as enum ('booked','self_guided','seasonal','social');
create type stamp_tier              as enum ('bronze','silver','gold');
create type quest_completion_source as enum ('booking','check_in','social');

create table areas (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references cities(id),
  slug text not null,                              -- same id as in <city>_map.json
  name text not null, short_name text not null, region_label text, description text,
  status area_status not null default 'coming_soon',
  sort_order integer not null default 0, map_version integer not null default 1,
  unique (city_id, slug)
);
-- A listing's area comes from its neighbourhood, so hosts pick only one place.
alter table neighbourhoods add column area_id uuid references areas(id);
create index neighbourhoods_area_idx on neighbourhoods (area_id);

create table area_quests (
  id uuid primary key default gen_random_uuid(),
  area_id uuid not null references areas(id),
  kind area_quest_kind not null, title text not null, meta text not null default '',
  experience_id uuid references experiences(id),   -- a booked quest may wait for its listing: the app offers "Remind me"
  lat numeric, lng numeric, radius_m integer not null default 150 check (radius_m between 50 and 1000),
  season_months integer[], sort_order integer not null, is_live boolean not null default true,
  unique (area_id, sort_order),
  constraint quest_place check ((lat is null) = (lng is null)),
  constraint quest_self_guided check (kind <> 'self_guided' or lat is not null),
  constraint quest_season check ((kind = 'seasonal') = (season_months is not null)
    and (season_months is null or (cardinality(season_months) > 0 and season_months <@ array[1,2,3,4,5,6,7,8,9,10,11,12])))
);
create index area_quests_experience_idx on area_quests (experience_id) where is_live;

create table user_area_quest_completions (
  user_id uuid references profiles(id) on delete cascade, quest_id uuid references area_quests(id),
  completed_at timestamptz not null default now(), source quest_completion_source not null,
  photo_path text, photo_public boolean not null default false, people_consent boolean not null default false,
  primary key (user_id, quest_id),
  constraint public_photo_needs_consent check (not photo_public or (people_consent and photo_path is not null))
);

create table user_area_stamps (
  user_id uuid references profiles(id) on delete cascade, area_id uuid references areas(id),
  tier stamp_tier not null, gold_at timestamptz, reward_promo_id uuid references promo_codes(id),
  seen_celebration boolean not null default false,
  primary key (user_id, area_id),
  constraint gold_has_date check ((tier = 'gold') = (gold_at is not null))
);

-- "Notify me" on a closed area, "Remind me" on an out-of-season quest.
create table passport_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  area_id uuid references areas(id), quest_id uuid references area_quests(id),
  created_at timestamptz not null default now(), sent_at timestamptz,
  constraint reminder_one_target check (num_nonnulls(area_id, quest_id) = 1),
  unique (user_id, area_id), unique (user_id, quest_id)
);
create table city_votes (user_id uuid primary key references profiles(id) on delete cascade, city_name text not null check (length(city_name) between 2 and 60), created_at timestamptz not null default now());

-- For the rate limit and abuse checks. Never holds a position.
create table passport_check_in_attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null references profiles(id) on delete cascade, quest_id uuid not null references area_quests(id),
  result text not null, created_at timestamptz not null default now()
);
create index check_in_attempts_user_idx on passport_check_in_attempts (user_id, created_at);

insert into app_config (key, value) values ('passport_rules',
  '{"bronze_at":3,"silver_at":6,"gold_at":10,"quests_per_area_target":12,"min_non_seasonal_to_go_live":10,"gold_reward":{"type":"flat_off","amount_paise":20000,"valid_days":60}}')
on conflict (key) do nothing;
insert into feature_flags (key, enabled, description) values ('passport_india_view', false, 'Passport: India map of cities')
on conflict (key) do nothing;

-- An area opens only with enough quests that can be done all year.
create or replace function private.check_area_can_open()
returns trigger language plpgsql security definer set search_path = '' as $$
declare need int := (select (value ->> 'min_non_seasonal_to_go_live')::int from public.app_config where key = 'passport_rules'); n int;
begin
  if new.status = 'live' and (tg_op = 'INSERT' or old.status <> 'live') then
    select count(*) into n from public.area_quests where area_id = new.id and is_live and kind <> 'seasonal';
    if n < need then raise exception 'this area has % of the % year-round quests it needs', n, need using errcode = '23514'; end if;
  end if;
  return new;
end $$;
create trigger area_can_open before insert or update of status on areas for each row execute function private.check_area_can_open();

-- ---------------------------------------------------------------------
-- 3. Completing a quest (server only)
-- ---------------------------------------------------------------------
create or replace function private.complete_area_quest(
  p_user uuid, p_quest uuid, p_source public.quest_completion_source,
  p_photo text default null, p_public boolean default false, p_consent boolean default false)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare q public.area_quests; a public.areas; rules jsonb; n int; before public.stamp_tier; after public.stamp_tier; promo uuid;
begin
  select * into q from public.area_quests where id = p_quest and is_live;
  if not found then return jsonb_build_object('result', 'not_found'); end if;
  select * into a from public.areas where id = q.area_id;
  if a.status <> 'live' then return jsonb_build_object('result', 'not_open'); end if;
  if q.season_months is not null and not (extract(month from now() at time zone 'Asia/Kolkata')::int = any (q.season_months)) then
    return jsonb_build_object('result', 'out_of_season');
  end if;
  -- one at a time per person and area, so two check-ins can't both issue the gold reward
  perform pg_advisory_xact_lock(hashtextextended(p_user::text || q.area_id::text, 0));
  insert into public.user_area_quest_completions (user_id, quest_id, source, photo_path, photo_public, people_consent)
  values (p_user, p_quest, p_source, p_photo, coalesce(p_public and p_consent and p_photo is not null, false), coalesce(p_consent, false))
  on conflict do nothing;
  if not found then return jsonb_build_object('result', 'already_done'); end if;

  select value into rules from public.app_config where key = 'passport_rules';
  -- retired quests still count for the people who did them
  select count(*) into n from public.user_area_quest_completions c join public.area_quests aq on aq.id = c.quest_id
  where c.user_id = p_user and aq.area_id = q.area_id;
  select tier into before from public.user_area_stamps where user_id = p_user and area_id = q.area_id;
  after := case when before = 'gold' or n >= (rules ->> 'gold_at')::int then 'gold'
                when n >= (rules ->> 'silver_at')::int then 'silver'
                when n >= (rules ->> 'bronze_at')::int then 'bronze' end;
  if after is not null and after is distinct from before then
    if after = 'gold' then
      insert into public.promo_codes (code, title, description, type, amount_off_paise, per_user_limit, total_limit, requires_entitlement, starts_at, ends_at)
      values ('GOLD' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10)), a.name || ' gold reward',
              'For completing ' || a.name || ' in your Passport. Works on any experience.', 'fixed',
              (rules #>> '{gold_reward,amount_paise}')::int, 1, 1, true, now(), now() + make_interval(days => (rules #>> '{gold_reward,valid_days}')::int))
      returning id into promo;
      insert into public.promo_entitlements (promo_code_id, user_id, source, source_ref, expires_at)
      select promo, p_user, 'quest', q.area_id, pc.ends_at from public.promo_codes pc where pc.id = promo;
    end if;
    insert into public.user_area_stamps (user_id, area_id, tier, gold_at, reward_promo_id)
    values (p_user, q.area_id, after, case when after = 'gold' then now() end, promo)
    on conflict (user_id, area_id) do update set tier = excluded.tier, gold_at = excluded.gold_at, reward_promo_id = excluded.reward_promo_id;
  end if;
  return jsonb_build_object('result', 'ok', 'completed', n, 'tier', after, 'tier_up', after is distinct from before);
end $$;

-- ---------------------------------------------------------------------
-- 4. Host check-in: booked and social quests
-- ---------------------------------------------------------------------
create or replace function private.on_guest_checked_in()
returns trigger language plpgsql security definer set search_path = '' as $$
declare exp uuid; area uuid; r record;
begin
  if new.user_id is null or new.status <> 'checked_in' or old.status = 'checked_in' then return new; end if;
  select b.experience_id, nb.area_id into exp, area
  from public.bookings b join public.experiences e on e.id = b.experience_id
  left join public.neighbourhoods nb on nb.id = e.neighbourhood_id where b.id = new.booking_id;
  for r in select id from public.area_quests where experience_id = exp and is_live and kind in ('booked','seasonal') loop
    perform private.complete_area_quest(new.user_id, r.id, 'booking');
  end loop;
  -- Social: 3 or more friends attended on the same booking. Checked for everyone
  -- already in, because the last friend to arrive completes it for the others.
  if area is not null then
    for r in
      select me.user_id, aq.id quest from public.booking_guests me join public.area_quests aq on aq.area_id = area and aq.kind = 'social' and aq.is_live
      where me.booking_id = new.booking_id and me.status = 'checked_in' and me.user_id is not null
        and (select count(distinct o.user_id) from public.booking_guests o
             join public.friendships f on (f.user_a = me.user_id and f.user_b = o.user_id) or (f.user_b = me.user_id and f.user_a = o.user_id)
             where o.booking_id = new.booking_id and o.status = 'checked_in') >= 3
    loop
      perform private.complete_area_quest(r.user_id, r.quest, 'social');
    end loop;
  end if;
  return new;
end $$;
create trigger passport_on_check_in after update of status on booking_guests for each row execute function private.on_guest_checked_in();

-- ---------------------------------------------------------------------
-- 5. Self-guided check-in (service role only, called by the Edge Function
--    after it has verified the user and stripped EXIF data from the photo)
-- ---------------------------------------------------------------------
create or replace function public.passport_check_in(
  p_user uuid, p_quest uuid, p_lat numeric, p_lng numeric, p_accuracy_m numeric, p_mocked boolean,
  p_photo text, p_public boolean default false, p_consent boolean default false)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare q public.area_quests; metres double precision; res jsonb;
begin
  perform pg_advisory_xact_lock(hashtextextended('check_in' || p_user::text, 0));
  if (select count(*) from public.passport_check_in_attempts where user_id = p_user and created_at > now() - interval '10 minutes') >= 10 then
    return jsonb_build_object('result', 'rate_limited');
  end if;
  select * into q from public.area_quests where id = p_quest and is_live and lat is not null and experience_id is null and kind in ('self_guided','seasonal');
  if not found then return jsonb_build_object('result', 'not_found'); end if;
  if coalesce(p_mocked, false) then res := jsonb_build_object('result', 'mocked');
  elsif p_accuracy_m is null or p_accuracy_m < 0 or p_accuracy_m > 100 then res := jsonb_build_object('result', 'low_accuracy');
  else
    metres := private.haversine_km(q.lat, q.lng, p_lat, p_lng) * 1000;
    if metres is null or metres > q.radius_m then res := jsonb_build_object('result', 'too_far', 'distance_m', round(metres::numeric));
    elsif p_photo is null or split_part(p_photo, '/', 1) <> p_user::text then res := jsonb_build_object('result', 'photo_needed');
    else res := private.complete_area_quest(p_user, p_quest, 'check_in', p_photo, p_public, p_consent);
    end if;
  end if;
  insert into public.passport_check_in_attempts (user_id, quest_id, result) values (p_user, p_quest, res ->> 'result');
  return res;
end $$;

-- ---------------------------------------------------------------------
-- 6. What the app reads
-- ---------------------------------------------------------------------
-- A finished area never goes back to coming soon for the person who finished it.
create or replace function private.has_gold(p_area uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_area_stamps where area_id = p_area and user_id = auth.uid() and tier = 'gold')
$$;

create or replace function public.passport_city(p_city text)
returns jsonb language sql stable security definer set search_path = '' as $$
  with mine as (
    select aq.area_id, count(*)::int n, max(c.completed_at) last_at
    from public.user_area_quest_completions c join public.area_quests aq on aq.id = c.quest_id where c.user_id = auth.uid() group by 1
  ), rows as (
    select a.*, coalesce(m.n, 0) done, m.last_at, s.tier from public.areas a join public.cities ci on ci.id = a.city_id and ci.slug = p_city
    left join mine m on m.area_id = a.id left join public.user_area_stamps s on s.area_id = a.id and s.user_id = auth.uid()
  )
  select jsonb_build_object(
    'city', p_city,
    'rules', (select value from public.app_config where key = 'passport_rules'),
    'areas', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'slug', slug, 'status', case when tier = 'gold' then 'live' else status::text end, 'completed', done, 'tier', tier) order by sort_order) from rows), '[]'::jsonb),
    'recent_area_ids', coalesce((select jsonb_agg(slug order by last_at desc) from
        (select slug, last_at from rows where status = 'live' and done > 0 and tier is distinct from 'gold' order by last_at desc limit 3) t), '[]'::jsonb))
$$;

create or replace function public.passport_area(p_area uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('id', a.id, 'slug', a.slug, 'name', a.name, 'region_label', a.region_label, 'description', a.description,
    'status', case when private.has_gold(a.id) then 'live' else a.status::text end,
    'completed', (select count(*) from public.user_area_quest_completions c join public.area_quests x on x.id = c.quest_id where x.area_id = a.id and c.user_id = auth.uid()),
    'tier', (select s.tier from public.user_area_stamps s where s.area_id = a.id and s.user_id = auth.uid()),
    'quests', case when a.status = 'live' or private.has_gold(a.id) then coalesce((select jsonb_agg(jsonb_build_object('id', q.id, 'kind', q.kind, 'title', q.title, 'meta', q.meta,
        'experience_slug', e.slug, 'lat', q.lat, 'lng', q.lng, 'radius_m', q.radius_m, 'season_months', q.season_months, 'sort', q.sort_order,
        'completed_at', c.completed_at, 'photo_path', c.photo_path) order by q.sort_order)
      from public.area_quests q left join public.experiences e on e.id = q.experience_id
      left join public.user_area_quest_completions c on c.quest_id = q.id and c.user_id = auth.uid()
      where q.area_id = a.id and q.is_live), '[]'::jsonb) else '[]'::jsonb end)
  from public.areas a where a.id = p_area
$$;

-- The area a listing counts toward, with the caller's progress (the line on cards).
create or replace function public.area_for_experience(p_experience uuid)
returns table (area_id uuid, name text, required integer, done integer)
language sql stable security definer set search_path = '' as $$
  select a.id, a.name, (select (value ->> 'gold_at')::int from public.app_config where key = 'passport_rules'),
         (select count(*)::int from public.user_area_quest_completions c join public.area_quests x on x.id = c.quest_id
          where x.area_id = a.id and c.user_id = auth.uid())
  from public.area_quests q join public.areas a on a.id = q.area_id and a.status = 'live'
  where q.experience_id = p_experience and q.is_live order by q.sort_order limit 1
$$;

-- ---------------------------------------------------------------------
-- 7. discover(): as in 0006; only the quest row and the card's quest changed
--    (p_filters takes "area_id" where it took "quest_id")
-- ---------------------------------------------------------------------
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
      and (p_rail <> 'quest' or e.id in (select aq.experience_id from public.area_quests aq
             join public.areas ar on ar.id = aq.area_id and ar.status = 'live'
             where aq.is_live and aq.experience_id is not null and (p_filters ->> 'area_id' is null or ar.id = (p_filters ->> 'area_id')::uuid)
               and (uid is null or not exists (select 1 from public.user_area_quest_completions c where c.quest_id = aq.id and c.user_id = uid))))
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
      'quest', (select jsonb_build_object('area_id', qf.area_id, 'name', qf.name, 'done', qf.done, 'required', qf.required)
                from public.area_for_experience(p.id) qf limit 1),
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
-- 8. Access rules (deny by default, as in 0004)
-- ---------------------------------------------------------------------
do $$ declare t text; begin
  foreach t in array array['areas','area_quests','user_area_quest_completions','user_area_stamps','passport_reminders','city_votes','passport_check_in_attempts'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
  end loop;
end $$;

-- areas and quests: everyone reads, admin writes
grant select on areas, area_quests to anon, authenticated;
grant insert, update, delete on areas, area_quests to authenticated;
create policy areas_read on areas for select to anon, authenticated using (true);
create policy areas_admin on areas for all to authenticated using (private.is_admin()) with check (private.is_admin());
create policy area_quests_read on area_quests for select to anon, authenticated using (is_live or private.is_admin());
create policy area_quests_admin on area_quests for all to authenticated using (private.is_admin()) with check (private.is_admin());

-- progress: people read their own; only the server writes it
grant select on user_area_quest_completions, user_area_stamps to authenticated;
create policy completions_read on user_area_quest_completions for select to authenticated using (user_id = auth.uid());
create policy stamps_read on user_area_stamps for select to authenticated using (user_id = auth.uid());
grant update (seen_celebration) on user_area_stamps to authenticated;
create policy stamps_seen on user_area_stamps for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, delete on passport_reminders to authenticated;
grant insert (user_id, area_id, quest_id) on passport_reminders to authenticated;
create policy reminders_own on passport_reminders for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, delete on city_votes to authenticated;
grant update (city_name) on city_votes to authenticated;
create policy city_votes_own on city_votes for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
-- passport_check_in_attempts: no policy, so only the server sees it

revoke all on function private.complete_area_quest(uuid, uuid, public.quest_completion_source, text, boolean, boolean),
  private.on_guest_checked_in(), private.check_area_can_open() from public, anon, authenticated;
revoke all on function public.passport_check_in(uuid, uuid, numeric, numeric, numeric, boolean, text, boolean, boolean) from public, anon, authenticated;
grant execute on function public.passport_check_in(uuid, uuid, numeric, numeric, numeric, boolean, text, boolean, boolean) to service_role;
revoke all on function public.passport_city(text), public.passport_area(uuid), public.area_for_experience(uuid) from public;
grant execute on function public.passport_city(text), public.passport_area(uuid), public.area_for_experience(uuid) to anon, authenticated;

-- Photos stay private. The server makes a public copy only when photo_public and people_consent are both true.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('passport-photos', 'passport-photos', false, 5242880, array['image/jpeg'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
create policy st_passport_read on storage.objects for select to authenticated using (bucket_id = 'passport-photos' and private.folder_is_me(name));
create policy st_passport_write on storage.objects for insert to authenticated with check (bucket_id = 'passport-photos' and private.folder_is_me(name));
create policy st_passport_delete on storage.objects for delete to authenticated using (bucket_id = 'passport-photos' and private.folder_is_me(name));

-- safety net: every public table still has RLS on
do $$ declare t text; begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity loop
    raise exception 'RLS is off on public.%', t;
  end loop;
end $$;
