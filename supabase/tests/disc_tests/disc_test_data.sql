-- Discovery test data: 10,000 activities in Mumbai (9,800 live), 1,000 hosts, 20,000 bookings.
-- Fixed ids for the people and listings the tests look at.
set session_replication_role = default;
select setseed(0.42);

insert into cities (id, name, slug, state, lat, lng) values
 ('00000000-0000-0000-0000-0000000000c1', 'Mumbai', 'mumbai', 'MH', 19.07, 72.87)
on conflict (id) do nothing;
insert into categories (id, name, icon, sort_order) values
 ('walks','Walks','walk',1),('treks','Treks','trek',2),('food','Food','food',3),('workshops','Workshops','brush',4),
 ('camping','Camping','tent',5),('water','Water','wave',6),('nightlife','Nightlife','moon',7),('wellness','Wellness','leaf',8)
on conflict (id) do nothing;
insert into neighbourhoods (id, city_id, name, polygon)
select ('00000000-0000-0000-0000-0000000001' || lpad(i::text, 2, '0'))::uuid, '00000000-0000-0000-0000-0000000000c1',
       (array['Colaba','Fort','Worli','Bandra','Khar','Juhu','Andheri','Powai','Versova','Matunga','Girgaon','Borivali'])[i], '[]'
from generate_series(1, 12) i;
insert into badges (id, slug, name, category, tier, description) values
 ('00000000-0000-0000-0000-0000000000b1','nb-explorer','Neighbourhood explorer','social','bronze','Finish a neighbourhood quest');

-- people: 1,000 host users, then guests
insert into profiles (id, full_name, username, referral_code, interests)
select ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid, 'Host ' || i, 'host' || i, 'H' || i, '{}'
from generate_series(1, 1000) i;
insert into profiles (id, full_name, username, referral_code, interests) values
 ('20000000-0000-0000-0000-000000000001','Guest Food','g_food','G1','{food}'),          -- G1: picked food at sign-up
 ('20000000-0000-0000-0000-000000000002','Guest New','g_new','G2','{}'),               -- G2: brand new, no signal
 ('20000000-0000-0000-0000-000000000003','Guest Trek','g_trek','G3','{}'),             -- G3: no interests, browses treks
 ('20000000-0000-0000-0000-000000000004','Guest Friend','g_friend','G4','{}'),         -- G4: G1's friend
 ('20000000-0000-0000-0000-000000000005','Admin','admin','AD','{}');
insert into profiles (id, full_name, username, referral_code)
select ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid, 'Buyer ' || i, 'buyer' || i, 'B' || i
from generate_series(1, 500) i;
insert into user_roles (user_id, role) values ('20000000-0000-0000-0000-000000000005', 'admin');
insert into friendships (user_a, user_b) values ('20000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000004');

insert into hosts (id, user_id, display_name, city_id, is_star_host, response_minutes_avg, cancellation_rate_bps)
select ('40000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid, ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
       'Host ' || i, '00000000-0000-0000-0000-0000000000c1', i % 20 = 0, 15 + (random() * 300)::int,
       case when i % 50 = 0 then 900 else (random() * 200)::int end
from generate_series(1, 1000) i;

-- 10,000 listings. Host 1 owns listings 1..40 (to test that one host cannot fill a page).
insert into experiences (id, host_id, city_id, neighbourhood_id, category_id, title, slug, summary, description, tags,
  duration_minutes, max_group_size, price_paise, meeting_point_name, meeting_lat, meeting_lng, good_for_solo, beginner_friendly,
  difficulty, status, rating_avg, rating_count, created_at)
select ('50000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
  ('40000000-0000-0000-0000-' || lpad((case when i <= 40 then 1 else 2 + (i % 999) end)::text, 12, '0'))::uuid,
  '00000000-0000-0000-0000-0000000000c1',
  ('00000000-0000-0000-0000-0000000001' || lpad((1 + i % 12)::text, 2, '0'))::uuid,
  (array['walks','treks','food','workshops','camping','water','nightlife','wellness'])[1 + i % 8],
  (array['Sunrise','Hidden','Old town','Monsoon','Midnight','Secret','Local','Weekend'])[1 + (i / 8) % 8] || ' '
    || (array['heritage walk','fort trek','food crawl','pottery class','lakeside camp','kayak session','gig night','sound bath'])[1 + i % 8]
    || ' #' || i,
  'exp-' || i, 'A small-group experience in Mumbai', 'Long description for listing ' || i,
  array[(array['walks','treks','food','workshops','camping','water','nightlife','wellness'])[1 + i % 8], case when i % 3 = 0 then 'solo-friendly' else 'groups' end],
  60 + (i % 6) * 30, 12, 30000 + (random() * 300000)::int, 'Meeting point ' || i,
  19.07 + (random() - 0.5) * 0.30, 72.87 + (random() - 0.5) * 0.20, i % 3 = 0, i % 2 = 0,
  (array['easy','moderate','hard'])[1 + i % 3]::difficulty_level,
  case when i > 9800 then 'draft' else 'live' end::experience_status,
  round((3.2 + random() * 1.8)::numeric, 2), (random() * 120)::int,
  now() - make_interval(days => case when i % 50 = 0 then (random() * 9)::int else 31 + (random() * 330)::int end)
from generate_series(1, 10000) i;

-- named listings the search tests look for
update experiences set title = 'Kalavantin night trek', slug = 'kalavantin-night-trek', category_id = 'treks', tags = '{treks}'
 where id = '50000000-0000-0000-0000-000000000101';
update experiences set title = 'Mohammed Ali Road food walk', slug = 'mohammed-ali-road', category_id = 'food', tags = '{food}'
 where id = '50000000-0000-0000-0000-000000000102';
update experiences set title = 'Koli village sunrise walk', slug = 'koli-village', category_id = 'walks', tags = '{walks}'
 where id = '50000000-0000-0000-0000-000000000103';

insert into experience_photos (experience_id, url, sort_order)
select id, 'https://cdn.example/' || slug || '.jpg', 0 from experiences;

-- slots: 2 per live listing in the next 20 days; one of them on the coming weekend for every 4th listing
insert into slots (id, experience_id, starts_at, ends_at, capacity, seats_booked)
select gen_random_uuid(), e.id, now() + make_interval(hours => 24 + (random() * 456)::int),
       now() + make_interval(hours => 27 + (random() * 456)::int), 10, 0
from experiences e cross join generate_series(1, 2) where e.status = 'live';
insert into slots (experience_id, starts_at, ends_at, capacity)
select e.id,
  ((date_trunc('week', now() at time zone 'Asia/Kolkata') + interval '5 days 8 hours'
    + case when (date_trunc('week', now() at time zone 'Asia/Kolkata') + interval '5 days 8 hours') < (now() at time zone 'Asia/Kolkata')
           then interval '7 days' else interval '0' end) at time zone 'Asia/Kolkata'),
  ((date_trunc('week', now() at time zone 'Asia/Kolkata') + interval '5 days 11 hours'
    + case when (date_trunc('week', now() at time zone 'Asia/Kolkata') + interval '5 days 8 hours') < (now() at time zone 'Asia/Kolkata')
           then interval '7 days' else interval '0' end) at time zone 'Asia/Kolkata'),
  10
from experiences e where e.status = 'live' and right(e.slug, 1) in ('0','4','8');
-- listing 200 is sold out for the next 14 days
update slots set seats_booked = capacity where experience_id = '50000000-0000-0000-0000-000000000200';

-- deals on 300 listings
insert into slot_discounts (slot_id, percent_off, reference_price_paise, deal_price_paise, starts_at, ends_at, created_by)
select distinct on (s.experience_id) s.id, 25, e.price_paise, (e.price_paise * 0.75)::int, now() - interval '1 hour', now() + interval '2 days',
       '10000000-0000-0000-0000-000000000001'
from slots s join experiences e on e.id = s.experience_id
where e.status = 'live' and (right(e.id::text, 12))::int % 33 = 0 and s.starts_at > now()
order by s.experience_id, s.starts_at limit 300;

-- 20,000 bookings in the last 30 days; listings 301..400 are the busy ones
insert into bookings (code, user_id, slot_id, experience_id, host_id, guests, seat_price_paise, subtotal_paise, total_paise, status, created_at)
select 'BK' || g, ('30000000-0000-0000-0000-' || lpad((1 + g % 500)::text, 12, '0'))::uuid, s.id, e.id, e.host_id, 1,
       e.price_paise, e.price_paise, e.price_paise, 'confirmed', now() - make_interval(days => (random() * 29)::int)
from generate_series(1, 20000) g
join lateral (select case when g % 2 = 0 then 301 + g % 100 else 1 + (g * 7919) % 9800 end n) pick on true
join experiences e on e.id = ('50000000-0000-0000-0000-' || lpad(pick.n::text, 12, '0'))::uuid
join lateral (select id from slots where experience_id = e.id order by starts_at limit 1) s on true;

-- Host 1's 40 listings are all very popular too
insert into bookings (code, user_id, slot_id, experience_id, host_id, guests, seat_price_paise, subtotal_paise, total_paise, status)
select 'H1-' || g, ('30000000-0000-0000-0000-' || lpad((1 + g % 500)::text, 12, '0'))::uuid, s.id, e.id, e.host_id, 1,
       e.price_paise, e.price_paise, e.price_paise, 'confirmed'
from generate_series(1, 4000) g
join experiences e on e.id = ('50000000-0000-0000-0000-' || lpad((1 + g % 40)::text, 12, '0'))::uuid
join lateral (select id from slots where experience_id = e.id order by starts_at limit 1) s on true;

-- G4 (G1's friend) went on listing 103
insert into bookings (code, user_id, slot_id, experience_id, host_id, guests, seat_price_paise, subtotal_paise, total_paise, status)
select 'FR1', '20000000-0000-0000-0000-000000000004', s.id, e.id, e.host_id, 1, 1, 1, 1, 'completed'
from experiences e join lateral (select id from slots where experience_id = e.id limit 1) s on true
where e.id = '50000000-0000-0000-0000-000000000103';

-- G3 keeps looking at treks
insert into user_events (user_id, experience_id, event_type, rail)
select '20000000-0000-0000-0000-000000000003', e.id, 'view', 'search'
from experiences e where e.category_id = 'treks' and e.status = 'live' order by e.id limit 60;

-- collections: one pinned, one regular
insert into collections (id, city_id, title, slug, pinned, sort_order) values
 ('60000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-0000000000c1','Monsoon treks','monsoon-treks',true,1),
 ('60000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-0000000000c1','Date night','date-night',false,2),
 ('60000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-0000000000c1','Expired list','expired',false,3);
update collections set ends_at = now() - interval '1 day' where id = '60000000-0000-0000-0000-000000000003';
insert into collection_items (collection_id, experience_id, sort_order)
select '60000000-0000-0000-0000-000000000001', id, row_number() over () from experiences
where category_id = 'treks' and status = 'live' order by id limit 12;
insert into collection_items (collection_id, experience_id)
select '60000000-0000-0000-0000-000000000002', id from experiences where category_id = 'nightlife' and status = 'live' order by id limit 8;
insert into collection_items (collection_id, experience_id)
select '60000000-0000-0000-0000-000000000003', id from experiences where status = 'live' order by id limit 5;

-- a sponsored listing
insert into sponsored_placements (id, experience_id, city_id, starts_at, ends_at) values
 ('70000000-0000-0000-0000-000000000001','50000000-0000-0000-0000-000000009000','00000000-0000-0000-0000-0000000000c1',
  now() - interval '1 day', now() + interval '6 days');

-- quests: a rule quest (any 3 food in Colaba) and a curated one
insert into quests (id, name, city_id, description, rule, required_count, badge_id, starts_at, ends_at, is_active, kind,
                    match_category_ids, match_neighbourhood_ids, xp_reward) values
 ('80000000-0000-0000-0000-000000000001','Worli food trail','00000000-0000-0000-0000-0000000000c1','Any 3 food experiences in Worli',
  'any_n', 3, '00000000-0000-0000-0000-0000000000b1', now() - interval '1 day', now() + interval '60 days', true, 'rule',
  array['food'], array['00000000-0000-0000-0000-000000000103'::uuid], 200);

-- reward rules: a capped credits rule
insert into reward_rules (id, name, trigger, kind, amount, per_user_limit, period, monthly_budget_paise) values
 ('90000000-0000-0000-0000-000000000001','Quest bonus','quest_complete','credits',10000,2,'per_month',25000);
