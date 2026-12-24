-- 0017: a mystery listing gives nothing away before its reveal.
--
-- Until now anyone, signed out too, could read its host and exact meeting
-- point from `experiences`, and discover() listed it like any other.
-- It is now hidden from everyone but its host, staff, and guests with a
-- confirmed booking from 24 hours before they start.
--
-- STILL TO DO with the server functions: a mystery card (city, price, dates
-- and clues only) for the Mystery Saturday page, and hiding host_id and
-- experience_id on a mystery booking until the reveal.

create or replace function private.mystery_revealed(exp uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.bookings b join public.slots s on s.id = b.slot_id
    where b.experience_id = exp and b.status in ('confirmed', 'completed') and now() >= s.starts_at - interval '24 hours'
      and (b.user_id = auth.uid()
           or exists (select 1 from public.booking_guests g where g.booking_id = b.id and g.user_id = auth.uid())))
$$;
revoke all on function private.mystery_revealed(uuid) from public;
grant execute on function private.mystery_revealed(uuid) to anon, authenticated;

drop policy experiences_read on public.experiences;
create policy experiences_read on public.experiences for select to anon, authenticated
  using ((status = 'live' and (not is_mystery or private.mystery_revealed(id)))
         or host_id = private.my_host_id() or private.is_staff());

-- Its photos, sessions and deals follow the same rule.
create or replace function private.experience_is_live(exp uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.experiences e where e.id = exp and e.status = 'live'
                 and (not e.is_mystery or private.mystery_revealed(e.id)))
$$;

-- discover() and home_feed() only list what has a score, so a mystery gets none.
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
    from public.experiences e where e.status = 'live' and not e.is_mystery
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
    (select 1 from public.experiences e where e.id = es.experience_id and e.status = 'live' and not e.is_mystery);
  return n;
end $$;
delete from public.experience_scores es using public.experiences e where e.id = es.experience_id and e.is_mystery;
