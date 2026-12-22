-- 0015_remove_sponsored.sql
-- Elsewhrr has no paid placements. discover() is as in 0008 without the sponsored card,
-- then the table goes, with its data, rules and index. Run after 0008.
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
  res jsonb; nxt text;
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

  return jsonb_build_object('rail', p_rail, 'items', coalesce(res, '[]'::jsonb), 'next_cursor', nxt);
end $$;

revoke all on function public.discover(text, uuid, numeric, numeric, text, jsonb, text, integer) from public;
grant execute on function public.discover(text, uuid, numeric, numeric, text, jsonb, text, integer) to anon, authenticated;

drop table if exists public.sponsored_placements;
