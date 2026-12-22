-- =====================================================================
-- disc_test.sql  Tests for 0006_discovery.sql on 10,000 listings
-- Run after disc_test_data.sql. Prints passed / failed and any failures.
-- =====================================================================
\set ON_ERROR_STOP off
drop schema if exists t cascade;
create schema t;
create table t.log (n serial, label text, ok boolean, detail text);
grant usage on schema t to anon, authenticated;
grant insert on t.log to anon, authenticated;
grant usage on sequence t.log_n_seq to anon, authenticated;

create function t.as_user(uid uuid) returns void language plpgsql as $$
begin perform set_config('request.jwt.claim.sub', uid::text, true); set local role authenticated; end $$;
create function t.as_anon() returns void language plpgsql as $$
begin perform set_config('request.jwt.claim.sub', '', true); set local role anon; end $$;
create function t.ok(lbl text, cond boolean, detail text default '') returns void language plpgsql as $$
begin insert into t.log(label, ok, detail) values (lbl, coalesce(cond, false), detail); end $$;
create function t.denied(lbl text, q text) returns void language plpgsql as $$
declare rc int;
begin execute q; get diagnostics rc = row_count;
  insert into t.log(label, ok, detail) values (lbl, rc = 0, 'rows: ' || rc);
exception when others then insert into t.log(label, ok, detail) values (lbl, sqlstate = '42501', sqlstate || ' ' || sqlerrm);
end $$;
create function t.allowed(lbl text, q text) returns void language plpgsql as $$
declare rc int;
begin execute q; get diagnostics rc = row_count;
  insert into t.log(label, ok, detail) values (lbl, rc >= 1, 'rows: ' || rc);
exception when others then insert into t.log(label, ok, detail) values (lbl, false, sqlerrm);
end $$;
grant execute on all functions in schema t to anon, authenticated;

-- ids used below
-- city C1 = 00000000-0000-0000-0000-0000000000c1, G1 food fan, G2 new, G3 trek browser, G4 G1's friend, AD admin
select public.refresh_experience_scores();
select public.refresh_user_affinity();

-- ---------------------------------------------------------------------
-- Anonymous visitor
-- ---------------------------------------------------------------------
begin;
do $$
declare r jsonb; cur text; seen uuid[] := '{}'; pages int := 0; dup int; items jsonb; h jsonb; titles text[];
begin
  perform t.as_anon();
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1');
  perform t.ok('anon: first page has 20 cards by default', jsonb_array_length(r -> 'items') = 20, jsonb_array_length(r -> 'items')::text);
  perform t.ok('anon: first page has a next cursor', r ->> 'next_cursor' is not null);

  -- walk every page of 50
  cur := null;
  loop
    r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}'::jsonb, cur, 50);
    pages := pages + 1;
    seen := seen || array(select (x ->> 'id')::uuid from jsonb_array_elements(r -> 'items') x);
    cur := r ->> 'next_cursor';
    exit when cur is null or pages > 300;
  end loop;
  select count(*) - count(distinct u) into dup from unnest(seen) u;
  perform t.ok('pagination: walking every page reaches all 9,800 live listings', cardinality(seen) = 9800, cardinality(seen) || ' in ' || pages || ' pages');
  perform t.ok('pagination: no listing appears twice across pages', dup = 0, dup::text);
  perform t.ok('pagination: drafts never appear', not exists (select 1 from unnest(seen) u join public.experiences e on e.id = u where e.status <> 'live'));
  perform t.ok('pagination: the sold-out listing is still reachable', '50000000-0000-0000-0000-000000000200'::uuid = any (seen));
  perform t.ok('ranking: the sold-out listing sits in the bottom half',
    array_position(seen, '50000000-0000-0000-0000-000000000200'::uuid) > 4900, array_position(seen, '50000000-0000-0000-0000-000000000200'::uuid)::text);

  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}'::jsonb, null, 500);
  perform t.ok('pagination: page size is capped at 50', jsonb_array_length(r -> 'items') = 50, jsonb_array_length(r -> 'items')::text);

  -- search
  r := public.discover('search', '00000000-0000-0000-0000-0000000000c1', null, null, 'kalavantin');
  perform t.ok('search: exact word finds Kalavantin first', r -> 'items' -> 0 ->> 'id' = '50000000-0000-0000-0000-000000000101', r -> 'items' -> 0 ->> 'title');
  r := public.discover('search', '00000000-0000-0000-0000-0000000000c1', null, null, 'kalavntin');
  perform t.ok('search: a typo still finds Kalavantin first', r -> 'items' -> 0 ->> 'id' = '50000000-0000-0000-0000-000000000101', coalesce(r -> 'items' -> 0 ->> 'title', 'nothing'));
  r := public.discover('search', '00000000-0000-0000-0000-0000000000c1', null, null, 'mohamed ali road');
  perform t.ok('search: a misspelt place name still finds the food walk',
    exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'id' = '50000000-0000-0000-0000-000000000102'));
  r := public.discover('search', '00000000-0000-0000-0000-0000000000c1', null, null, 'pottery');
  perform t.ok('search: a common word returns a full page with a next cursor',
    jsonb_array_length(r -> 'items') = 20 and r ->> 'next_cursor' is not null, jsonb_array_length(r -> 'items')::text);
  r := public.discover('search', '00000000-0000-0000-0000-0000000000c1', null, null, 'zzqxw');
  perform t.ok('search: nonsense returns an empty list, not an error', jsonb_array_length(r -> 'items') = 0);

  -- filters
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{"max_price_paise":50000}', null, 50);
  perform t.ok('filter: max price keeps only cheaper listings', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where (x ->> 'from_price_paise')::int > 50000));
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{"category_ids":["food","walks"]}', null, 50);
  perform t.ok('filter: categories keep only those categories', jsonb_array_length(r -> 'items') = 50 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'category_id' not in ('food','walks')));
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{"good_for_solo":true,"difficulty":["easy"]}', null, 50);
  perform t.ok('filter: solo-friendly + easy combine', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x join public.experiences e on e.id = (x ->> 'id')::uuid
                where not e.good_for_solo or e.difficulty <> 'easy'));
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', 19.07, 72.87, null, '{"max_km":3}', null, 50);
  perform t.ok('filter: distance keeps listings within 3 km', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where (x ->> 'distance_km')::numeric > 3));
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', null, null, null,
         jsonb_build_object('date_from', (now() + interval '3 days')::date, 'date_to', (now() + interval '4 days')::date), null, 50);
  perform t.ok('filter: dates keep listings with an open seat on those days', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where not exists (select 1 from public.slots s
      where s.experience_id = (x ->> 'id')::uuid and s.status = 'open'
      and s.starts_at >= ((now() + interval '3 days')::date)::timestamp at time zone 'Asia/Kolkata'
      and s.starts_at < ((now() + interval '5 days')::date)::timestamp at time zone 'Asia/Kolkata')));

  -- rails
  r := public.discover('deals', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', null, 50);
  perform t.ok('rail: deals shows only live deals', jsonb_array_length(r -> 'items') = 50 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where not (x ->> 'has_deal')::boolean));
  r := public.discover('near_weekend', '00000000-0000-0000-0000-0000000000c1', 19.07, 72.87, null, '{}', null, 50);
  perform t.ok('rail: near you this weekend is within 15 km', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where (x ->> 'distance_km')::numeric > 15));
  r := public.discover('new', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', null, 50);
  perform t.ok('rail: new and rising shows listings from the last 30 days', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x join public.experiences e on e.id = (x ->> 'id')::uuid
                where e.created_at < now() - interval '30 days'));
  r := public.discover('trending', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', null, 20);
  perform t.ok('fairness: one host (40 very popular listings) takes at most 4 of 20 trending cards',
    (select count(*) from jsonb_array_elements(r -> 'items') x join public.experiences e on e.id = (x ->> 'id')::uuid
     where e.host_id = '40000000-0000-0000-0000-000000000001') <= 4,
    (select count(*) from jsonb_array_elements(r -> 'items') x join public.experiences e on e.id = (x ->> 'id')::uuid
     where e.host_id = '40000000-0000-0000-0000-000000000001')::text || ' of 20');
  perform t.ok('rail: trending page 1 shows no sold-out listing',
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where (x ->> 'seats_left_14d')::int = 0));
  perform t.ok('sponsored: never shown on the trending row', r -> 'sponsored' = 'null'::jsonb or r -> 'sponsored' is null);

  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1');
  perform t.ok('sponsored: one labelled sponsored card comes with the for-you row',
    r -> 'sponsored' ->> 'id' = '50000000-0000-0000-0000-000000009000' and r -> 'sponsored' ->> 'label' = 'Sponsored');
  perform t.ok('sponsored: the sponsored card is not repeated among the normal cards',
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'id' = '50000000-0000-0000-0000-000000009000'));
  perform t.ok('cards: every card carries a cover photo and price',
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'cover_url' is null or x ->> 'price_paise' is null));

  begin
    perform public.discover('bogus', '00000000-0000-0000-0000-0000000000c1');
    perform t.ok('input: an unknown row name is refused', false, 'was accepted');
  exception when others then perform t.ok('input: an unknown row name is refused', sqlstate = '22023', sqlerrm);
  end;

  -- home page
  h := public.home_feed('00000000-0000-0000-0000-0000000000c1', 19.07, 72.87);
  titles := array(select x ->> 'title' from jsonb_array_elements(h -> 'rows') x);
  perform t.ok('home (anon): not personalised', (h ->> 'personalised')::boolean = false);
  perform t.ok('home (anon): pinned collection is the first row', titles[1] = 'Monsoon treks', array_to_string(titles, ' | '));
  perform t.ok('home (anon): shows "Popular in the city" instead of "Picked for you"',
    'Popular in the city' = any (titles) and not ('Picked for you' = any (titles)), array_to_string(titles, ' | '));
  perform t.ok('home (anon): no friends row', not ('Your friends went' = any (titles)));
  perform t.ok('home (anon): expired collection is hidden', not ('Expired list' = any (titles)));
  perform t.ok('home (anon): every row has at most 10 cards',
    not exists (select 1 from jsonb_array_elements(h -> 'rows') x where jsonb_array_length(x -> 'items') > 10));

  -- anonymous access to the new tables
  perform t.denied('anon: cannot read listing scores', 'select 1 from public.experience_scores');
  perform t.denied('anon: cannot log events', $q$insert into public.user_events(experience_id, event_type) values ('50000000-0000-0000-0000-000000000001','view')$q$);
  perform t.denied('anon: cannot read sponsored placements', 'select 1 from public.sponsored_placements');
  perform t.denied('anon: cannot run the score refresh', 'select public.refresh_experience_scores()');
end $$;
commit;

-- ---------------------------------------------------------------------
-- G2: brand-new user
-- ---------------------------------------------------------------------
begin;
do $$ declare h jsonb; begin
  perform t.as_user('20000000-0000-0000-0000-000000000002');
  h := public.home_feed('00000000-0000-0000-0000-0000000000c1');
  perform t.ok('new user: home falls back to popular (not personalised)', (h ->> 'personalised')::boolean = false);
end $$;
commit;

-- ---------------------------------------------------------------------
-- G1: picked "food" at sign-up; friend G4 went on listing 103
-- ---------------------------------------------------------------------
begin;
do $$ declare r jsonb; h jsonb; titles text[]; food int; n int; begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1');
  select count(*) into food from jsonb_array_elements(r -> 'items') x where x ->> 'category_id' = 'food';
  perform t.ok('personal: a food fan''s first page leans to food (8 to 16 of 20) but still mixes in other things', food between 8 and 16, food || ' of 20 (food is 1 in 8 listings)');
  perform t.ok('personal: food cards say "Matches your interests"',
    exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'reason' = 'Matches your interests'));
  r := public.discover('trending', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', null, 20);
  select count(*) into food from jsonb_array_elements(r -> 'items') x where x ->> 'category_id' = 'food';
  perform t.ok('personal: the trending row stays the same for everyone (not tilted to food)', food <= 8, food || ' of 20');
  r := public.discover('friends', '00000000-0000-0000-0000-0000000000c1');
  perform t.ok('friends: shows what a friend went on', r -> 'items' -> 0 ->> 'id' = '50000000-0000-0000-0000-000000000103');
  h := public.home_feed('00000000-0000-0000-0000-0000000000c1', 19.07, 72.87);
  titles := array(select x ->> 'title' from jsonb_array_elements(h -> 'rows') x);
  perform t.ok('home (food fan): personalised with "Picked for you" and "Your friends went"',
    (h ->> 'personalised')::boolean and 'Picked for you' = any (titles) and 'Your friends went' = any (titles), array_to_string(titles, ' | '));

  -- quests
  perform t.ok('quest: a food listing in Worli shows "Counts toward Worli food trail"',
    exists (select 1 from public.quests_for_experience('50000000-0000-0000-0000-000000000002') q where q.name = 'Worli food trail'));
  perform t.ok('quest: a trek elsewhere counts toward no quest',
    not exists (select 1 from public.quests_for_experience('50000000-0000-0000-0000-000000000001')));
  r := public.discover('quest', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', null, 50);
  perform t.ok('quest row: every card is a Worli food listing', jsonb_array_length(r -> 'items') > 0 and
    not exists (select 1 from jsonb_array_elements(r -> 'items') x
                where x ->> 'category_id' <> 'food' or x ->> 'neighbourhood_id' <> '00000000-0000-0000-0000-000000000103'),
    jsonb_array_length(r -> 'items')::text);
  perform t.ok('quest row: cards carry the quest progress', r -> 'items' -> 0 -> 'quest' ->> 'name' = 'Worli food trail');

  -- events and privacy
  perform t.allowed('events: can log own view', $q$insert into public.user_events(experience_id, event_type, rail) values ('50000000-0000-0000-0000-000000000002','view','for_you')$q$);
  perform t.allowed('events: can log a search click with its search words', $q$insert into public.user_events(experience_id, event_type, query) values ('50000000-0000-0000-0000-000000000101','search_click','kalavantin')$q$);
  perform t.denied('events: cannot log an event as someone else', $q$insert into public.user_events(user_id, experience_id, event_type) values ('20000000-0000-0000-0000-000000000003','50000000-0000-0000-0000-000000000002','view')$q$);
  perform t.denied('events: search words only on search clicks', $q$insert into public.user_events(experience_id, event_type, query) values ('50000000-0000-0000-0000-000000000002','view','secret')$q$);
  select count(*) into n from public.user_events;
  perform t.ok('events: a user cannot read the event log (even their own)', n = 0, n::text);
  perform t.denied('events: cannot edit events', 'update public.user_events set rail = ''x''');
  select count(*) into n from public.user_category_affinity where user_id = '20000000-0000-0000-0000-000000000003';
  perform t.ok('affinity: cannot see another user''s interest scores', n = 0, n::text);
  select count(*) into n from public.experience_scores;
  perform t.ok('scores: a guest reads no listing scores', n = 0, n::text);
  select count(*) into n from public.reward_rules;
  perform t.ok('rewards: a guest cannot read reward rules or budgets', n = 0, n::text);
  select count(*) into n from public.sponsored_placements;
  perform t.ok('sponsored: a guest cannot read placement deals or prices', n = 0, n::text);
  perform t.denied('collections: a guest cannot create a collection', $q$insert into public.collections(city_id, title, slug) values ('00000000-0000-0000-0000-0000000000c1','x','x')$q$);
  perform t.denied('jobs: a guest cannot run the score refresh', 'select public.refresh_experience_scores()');
  perform t.denied('jobs: a guest cannot run the interest refresh', 'select public.refresh_user_affinity()');
  perform t.denied('quests: a guest cannot draft auto quests', $q$select public.draft_auto_quests('00000000-0000-0000-0000-0000000000c1','00000000-0000-0000-0000-0000000000b1')$q$);
  perform t.denied('quests: a guest cannot switch on a quest', $q$update public.quests set is_active = true$q$);
end $$;
commit;

-- friend hides their trips -> the friends row is empty
update profiles set friends_can_see_trips = false where id = '20000000-0000-0000-0000-000000000004';
begin;
do $$ declare r jsonb; begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  r := public.discover('friends', '00000000-0000-0000-0000-0000000000c1');
  perform t.ok('privacy: a friend who hides their trips is not shown', jsonb_array_length(r -> 'items') = 0);
end $$;
commit;
update profiles set friends_can_see_trips = true where id = '20000000-0000-0000-0000-000000000004';

-- G1 finishes one listing of the quest -> it leaves the quest row
insert into user_quest_progress (user_id, quest_id, completed_experience_ids)
values ('20000000-0000-0000-0000-000000000001', '80000000-0000-0000-0000-000000000001', array['50000000-0000-0000-0000-000000000002'::uuid]);
begin;
do $$ declare r jsonb; cur text; ids uuid[] := '{}'; begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  loop
    r := public.discover('quest', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', cur, 50);
    ids := ids || array(select (x ->> 'id')::uuid from jsonb_array_elements(r -> 'items') x);
    cur := r ->> 'next_cursor'; exit when cur is null;
  end loop;
  perform t.ok('quest row: a listing already done for the quest is not suggested again',
    not ('50000000-0000-0000-0000-000000000002'::uuid = any (ids)), cardinality(ids) || ' left');
  perform t.ok('quest progress: the card shows 1 done', exists (select 1 from public.quests_for_experience('50000000-0000-0000-0000-000000000026') q where q.done = 1));
end $$;
commit;

-- a new food listing in Worli joins the quest automatically
insert into experiences (id, host_id, city_id, neighbourhood_id, category_id, title, slug, summary, description, duration_minutes,
  max_group_size, price_paise, meeting_point_name, meeting_lat, meeting_lng, status)
values ('50000000-0000-0000-0000-000000099999', '40000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-0000000000c1',
  '00000000-0000-0000-0000-000000000103', 'food', 'Worli bhel tasting', 'worli-bhel', 's', 'd', 60, 10, 40000, 'Worli', 19.01, 72.82, 'live');
insert into slots (experience_id, starts_at, ends_at, capacity)
values ('50000000-0000-0000-0000-000000099999', now() + interval '3 days', now() + interval '3 days 2 hours', 10);
select public.refresh_experience_scores();
begin;
do $$ begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  perform t.ok('quest: a new matching listing joins the rule quest with no admin work',
    exists (select 1 from public.quests_for_experience('50000000-0000-0000-0000-000000099999') q where q.name = 'Worli food trail'));
  perform t.ok('ranking: a brand-new listing is visible on "New and rising" page 1',
    exists (select 1 from jsonb_array_elements(public.discover('new', '00000000-0000-0000-0000-0000000000c1', null, null, null,
            '{"category_ids":["food"]}', null, 20) -> 'items') x where x ->> 'id' = '50000000-0000-0000-0000-000000099999'));
end $$;
commit;

-- ---------------------------------------------------------------------
-- G3: no interests picked, but keeps viewing treks
-- ---------------------------------------------------------------------
begin;
do $$ declare r jsonb; treks int; a real; begin
  perform t.as_user('20000000-0000-0000-0000-000000000003');
  select score into a from public.user_category_affinity where user_id = '20000000-0000-0000-0000-000000000003' and category_id = 'treks';
  perform t.ok('affinity: viewing treks makes treks the top interest (score 1)', a = 1, coalesce(a::text, 'none'));
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1');
  select count(*) into treks from jsonb_array_elements(r -> 'items') x where x ->> 'category_id' = 'treks';
  perform t.ok('personal: behaviour alone tilts the first page to treks (8 to 16 of 20)', treks between 8 and 16, treks || ' of 20');
  perform t.ok('personal: cards explain "Because you liked similar trips"',
    exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'reason' = 'Because you liked similar trips'));
end $$;
commit;

-- ---------------------------------------------------------------------
-- Admin
-- ---------------------------------------------------------------------
begin;
do $$ declare n int; m int; begin
  perform t.as_user('20000000-0000-0000-0000-000000000005');
  n := public.draft_auto_quests('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000b1', 5);
  perform t.ok('admin: auto quests drafted per neighbourhood and category', n > 0, n || ' drafts');
  m := public.draft_auto_quests('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000b1', 5);
  perform t.ok('admin: drafting again adds no duplicates', m = 0, m::text);
  perform t.ok('admin: drafts start switched off', not exists (select 1 from public.quests where is_auto and is_active));
  perform t.allowed('admin: can create a collection', $q$insert into public.collections(city_id, title, slug) values ('00000000-0000-0000-0000-0000000000c1','Rainy day','rainy-day')$q$);
  perform t.allowed('admin: can create a reward rule', $q$insert into public.reward_rules(name, trigger, kind, amount) values ('Review bonus','review_posted','xp',50)$q$);
  select count(*) into n from public.experience_scores;
  perform t.ok('admin: can read listing scores', n > 9000, n::text);
  perform t.denied('admin: cannot hand out reward grants from the app', $q$insert into public.reward_grants(rule_id, user_id) values ('90000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001')$q$);
end $$;
commit;

-- auto quests stay out of the quest row until approved
begin;
do $$ declare r jsonb; begin
  perform t.as_user('20000000-0000-0000-0000-000000000002');
  r := public.discover('quest', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{}', null, 50);
  perform t.ok('quest row: unapproved auto quests are not shown',
    not exists (select 1 from jsonb_array_elements(r -> 'items') x
                where x ->> 'category_id' <> 'food' or x ->> 'neighbourhood_id' <> '00000000-0000-0000-0000-000000000103'));
end $$;
commit;

-- ---------------------------------------------------------------------
-- Reward limits and budgets (server-side check used by the Edge Functions)
-- rule: 10,000 paise credits, 2 per user per month, 25,000 paise monthly budget
-- ---------------------------------------------------------------------
do $$ declare r uuid := '90000000-0000-0000-0000-000000000001'; u1 uuid := '30000000-0000-0000-0000-000000000001';
          u2 uuid := '30000000-0000-0000-0000-000000000002'; begin
  perform t.ok('rewards: first grant allowed', private.reward_allowed(r, u1));
  insert into reward_grants (rule_id, user_id, source_id, amount) values (r, u1, gen_random_uuid(), 10000);
  perform t.ok('rewards: second grant allowed', private.reward_allowed(r, u1));
  insert into reward_grants (rule_id, user_id, source_id, amount) values (r, u1, gen_random_uuid(), 10000);
  perform t.ok('rewards: third grant in the month refused (per-user limit 2)', not private.reward_allowed(r, u1));
  perform t.ok('rewards: another user refused once the monthly budget would be passed (20,000 + 10,000 > 25,000)', not private.reward_allowed(r, u2));
  update reward_rules set is_active = false where id = r;
  perform t.ok('rewards: a switched-off rule pays nothing', not private.reward_allowed(r, '30000000-0000-0000-0000-000000000003'));
  update reward_rules set is_active = true where id = r;
end $$;

-- ---------------------------------------------------------------------
-- Speed on 10,000 listings (generous limits; real numbers in the detail column)
-- ---------------------------------------------------------------------
begin;
do $$ declare t0 timestamptz; ms numeric; r jsonb; begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  t0 := clock_timestamp(); r := public.home_feed('00000000-0000-0000-0000-0000000000c1', 19.07, 72.87);
  ms := round(extract(epoch from clock_timestamp() - t0) * 1000);
  perform t.ok('speed: whole home page (8 rows) under 1.5 s', ms < 1500, ms || ' ms');
  t0 := clock_timestamp(); r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', 19.07, 72.87);
  ms := round(extract(epoch from clock_timestamp() - t0) * 1000);
  perform t.ok('speed: one personalised page under 300 ms', ms < 300, ms || ' ms');
  t0 := clock_timestamp(); r := public.discover('search', '00000000-0000-0000-0000-0000000000c1', null, null, 'kalavntin');
  ms := round(extract(epoch from clock_timestamp() - t0) * 1000);
  perform t.ok('speed: a typo search under 300 ms', ms < 300, ms || ' ms');
  t0 := clock_timestamp(); r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', 19.07, 72.87, null, '{}', null, 20);
  r := public.discover('for_you', '00000000-0000-0000-0000-0000000000c1', 19.07, 72.87, null, '{}', r ->> 'next_cursor', 20);
  ms := round(extract(epoch from clock_timestamp() - t0) * 1000);
  perform t.ok('speed: first two pages under 600 ms', ms < 600, ms || ' ms');
end $$;
commit;
do $$ declare t0 timestamptz; ms numeric; begin
  t0 := clock_timestamp(); perform public.refresh_experience_scores();
  ms := round(extract(epoch from clock_timestamp() - t0) * 1000);
  perform t.ok('speed: hourly score refresh for 10,000 listings under 5 s', ms < 5000, ms || ' ms');
end $$;

-- structure
insert into t.log(label, ok, detail) select 'structure: every public table has RLS on', count(*) = 0, coalesce(string_agg(c.relname, ', '), 'ok')
from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;

select count(*) filter (where ok) as passed, count(*) filter (where not ok) as failed from t.log;
select label, detail from t.log where not ok order by n;
select label, detail from t.log where label like 'speed:%' or label like 'fairness:%' or label like 'personal:%' or label like 'pagination: walking%' order by n;
