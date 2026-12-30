-- =====================================================================
-- passport_test.sql  Tests for 0008_passport_areas.sql
-- Run after: migrations 0001 to 0007, rls_test_data.sql, flow_test_data.sql, then 0008.
-- Each check logs PASS or FAIL into t.log; the last query prints the summary.
-- =====================================================================
drop schema if exists t cascade;
create schema t;
create table t.log (label text, ok boolean, detail text);
grant usage on schema t to anon, authenticated;
grant insert on t.log to anon, authenticated;
create function t.ok(lbl text, cond boolean, detail text default '') returns void language sql as $$ insert into t.log values (lbl, coalesce(cond, false), detail) $$;
create function t.denied(lbl text, q text) returns void language plpgsql as $$
declare rc int;
begin
  execute q; get diagnostics rc = row_count;
  insert into t.log values (lbl, rc = 0, 'rows: ' || rc);
exception when others then insert into t.log values (lbl, sqlstate = '42501', sqlstate || ' ' || sqlerrm);
end $$;
create function t.err(lbl text, q text, code text) returns void language plpgsql as $$
begin execute q; insert into t.log values (lbl, false, 'no error');
exception when others then insert into t.log values (lbl, sqlstate = code, sqlstate || ' ' || sqlerrm); end $$;
grant execute on all functions in schema t to anon, authenticated;

-- One area: 9 self-guided quests, 1 booked (E1), 1 social, 1 seasonal this month, 1 seasonal another month.
insert into areas (id, city_id, slug, name, short_name) values
 ('aa000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'ghatkopar', 'Ghatkopar', 'Ghatkopar'),
 ('aa000000-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'kurla', 'Kurla', 'Kurla');
select t.err('an area without quests cannot open', $$update areas set status = 'live' where slug = 'kurla'$$, '23514');
insert into area_quests (id, area_id, kind, title, lat, lng, sort_order)
select ('ab000000-0000-0000-0000-0000000000' || lpad(i::text, 2, '0'))::uuid, 'aa000000-0000-0000-0000-000000000001', 'self_guided', 'Quest ' || i, 19.0861, 72.9085, i from generate_series(1, 9) i;
insert into area_quests (id, area_id, kind, title, experience_id, season_months, lat, lng, sort_order) values
 ('ab000000-0000-0000-0000-000000000010', 'aa000000-0000-0000-0000-000000000001', 'booked', 'Booked', 'e1000000-0000-0000-0000-000000000001', null, 19.08, 72.90, 10),
 ('ab000000-0000-0000-0000-000000000011', 'aa000000-0000-0000-0000-000000000001', 'social', 'Social', null, null, null, null, 11),
 ('ab000000-0000-0000-0000-000000000012', 'aa000000-0000-0000-0000-000000000001', 'seasonal', 'Now', null, array[extract(month from now() at time zone 'Asia/Kolkata')::int], 19.0861, 72.9085, 12),
 ('ab000000-0000-0000-0000-000000000013', 'aa000000-0000-0000-0000-000000000001', 'seasonal', 'Later', null, array[(extract(month from now() at time zone 'Asia/Kolkata')::int % 12) + 1], 19.0861, 72.9085, 13);
update areas set status = 'live' where slug = 'ghatkopar';
insert into neighbourhoods (id, city_id, name, polygon, area_id) values ('ac000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Ghatkopar East', '[]', 'aa000000-0000-0000-0000-000000000001');
update experiences set neighbourhood_id = 'ac000000-0000-0000-0000-000000000001' where id = 'e1000000-0000-0000-0000-000000000001';

create function t.go(u text, n int, la numeric default 19.0861, acc numeric default 12, mock boolean default false, photo text default null, pub boolean default false, consent boolean default false)
returns jsonb language sql as $$
  select passport_check_in(u::uuid, ('ab000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, la, 72.9085, acc, mock, coalesce(photo, u || '/p.jpg'), pub, consent) $$;
create function t.reset_limit() returns void language sql as $$ delete from passport_check_in_attempts $$;
\set a a0000000-0000-0000-0000-00000000000a

-- check-in rules
select t.ok('too far', t.go(:'a', 1, 19.0961) ->> 'result' = 'too_far');
select t.ok('low accuracy', t.go(:'a', 1, 19.0861, 101) ->> 'result' = 'low_accuracy');
select t.ok('mocked', t.go(:'a', 1, 19.0861, 12, true) ->> 'result' = 'mocked');
select t.ok('no accuracy', t.go(:'a', 1, 19.0861, null) ->> 'result' = 'low_accuracy');
select t.ok('someone else''s photo path', t.go(:'a', 1, 19.0861, 12, false, 'b0000000-0000-0000-0000-00000000000b/p.jpg') ->> 'result' = 'photo_needed');
select t.ok('booked quests need a host check-in', t.go(:'a', 10) ->> 'result' = 'not_found');
select t.ok('out of season', t.go(:'a', 13) ->> 'result' = 'out_of_season');
select t.ok('nothing counted so far', (select count(*) = 0 from user_area_quest_completions));
select t.ok('attempts hold no position', (select count(*) = 0 from information_schema.columns where table_name = 'passport_check_in_attempts' and column_name in ('lat', 'lng', 'accuracy')));
select t.reset_limit();

-- tiers
select t.ok('bronze at 1', t.go(:'a', 1) @> '{"result":"ok","completed":1,"tier":"bronze","tier_up":true}');
select t.ok('once only', t.go(:'a', 1) ->> 'result' = 'already_done');
select t.ok('second quest', t.go(:'a', 2, 19.0861, 12, false, null, true, false) ->> 'result' = 'ok');
select t.ok('public without consent stays private', (select not photo_public from user_area_quest_completions where quest_id = 'ab000000-0000-0000-0000-000000000002'));
select t.ok('silver at 3', t.go(:'a', 3, 19.0861, 12, false, null, true, true) @> '{"tier":"silver","tier_up":true}');
select t.ok('public with consent', (select photo_public from user_area_quest_completions where quest_id = 'ab000000-0000-0000-0000-000000000003'));
select t.ok('no tier-up at 4', t.go(:'a', 4) @> '{"tier":"silver","tier_up":false}');
select t.ok('5', t.go(:'a', 5) ->> 'result' = 'ok');
select t.ok('no tier-up at 6', t.go(:'a', 6) @> '{"tier":"silver","tier_up":false}');
select t.reset_limit();
select t.ok('7', t.go(:'a', 7) ->> 'result' = 'ok');
select t.ok('8', t.go(:'a', 8) ->> 'result' = 'ok');
select t.ok('in-season quest counts', t.go(:'a', 12) @> '{"result":"ok","completed":9}');
select t.ok('no reward before gold', (select count(*) = 0 from promo_codes where code like 'GOLD%'));

-- host check-in completes the booked quest, which turns the area gold
update booking_guests set status = 'checked_in', checked_in_at = now() where id = '91000000-0000-0000-0000-000000000001';
select t.ok('host check-in completes the booked quest', (select source = 'booking' from user_area_quest_completions where user_id = :'a' and quest_id = 'ab000000-0000-0000-0000-000000000010'));
select t.ok('gold at 10', (select tier = 'gold' and gold_at is not null and reward_promo_id is not null from user_area_stamps where user_id = :'a'));
select t.ok('one ₹200 code for 60 days, only for them', (select count(*) = 1 and bool_and(amount_off_paise = 20000 and total_limit = 1 and requires_entitlement and ends_at between now() + interval '59 days' and now() + interval '61 days') from promo_codes where code like 'GOLD%'));
select t.ok('the reward says Sidequests', (select bool_and(description = 'For completing Ghatkopar in your Sidequests. Works on any experience.') from promo_codes where code like 'GOLD%'));
select t.ok('entitled', (select count(*) = 1 from promo_entitlements e join promo_codes p on p.id = e.promo_code_id where p.code like 'GOLD%' and e.user_id = :'a'));
select t.ok('an 11th quest gives no second reward', t.go(:'a', 9) @> '{"completed":11,"tier":"gold","tier_up":false}' and (select count(*) = 1 from promo_codes where code like 'GOLD%'));
update area_quests set is_live = false where sort_order <= 5;
select t.ok('retired quests still count', (select (x ->> 'completed')::int = 11 and x ->> 'tier' = 'gold' from (select set_config('request.jwt.claim.sub', :'a', false), passport_area('aa000000-0000-0000-0000-000000000001') x) s));
update area_quests set is_live = true;
select t.ok('an attempt limit applies', (select bool_or(t.go('b0000000-0000-0000-0000-00000000000b', 1, 18) ->> 'result' = 'rate_limited') from generate_series(1, 12)));

-- social: three friends on the same booking, whoever is checked in last
insert into friendships (user_a, user_b) values
 ('a0000000-0000-0000-0000-00000000000a', 'b0000000-0000-0000-0000-00000000000b'), ('a0000000-0000-0000-0000-00000000000a', 'd0000000-0000-0000-0000-0000000000b2');
insert into booking_guests (id, booking_id, user_id, name, qr_token) values
 ('91000000-0000-0000-0000-000000000003', 'b1000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-00000000000b', 'B', 'qr7'),
 ('91000000-0000-0000-0000-000000000004', 'b1000000-0000-0000-0000-000000000001', 'd0000000-0000-0000-0000-0000000000b2', 'D', 'qr8');
update booking_guests set status = 'checked_in' where id in ('91000000-0000-0000-0000-000000000002', '91000000-0000-0000-0000-000000000003');
select t.ok('two friends are not enough', (select count(*) = 0 from user_area_quest_completions where source = 'social'));
update booking_guests set status = 'checked_in' where id = '91000000-0000-0000-0000-000000000004';
select t.ok('the third friend completes it, only for the one with 3 friends there', (select count(*) = 1 and bool_and(user_id = :'a') from user_area_quest_completions where source = 'social'));

-- reads
select t.ok('passport_city', (select jsonb_array_length(x -> 'areas') = 2 and x -> 'areas' @> '[{"slug":"ghatkopar","completed":12,"tier":"gold"}]' and x #>> '{rules,gold_at}' = '10' from (select passport_city('mumbai') x) s));
select t.ok('a closed area shows no quests', (select passport_area('aa000000-0000-0000-0000-000000000002') -> 'quests' = '[]'::jsonb));
select t.ok('area_for_experience', (select name = 'Ghatkopar' and done = 12 and required = 10 from area_for_experience('e1000000-0000-0000-0000-000000000001')));
select refresh_experience_scores();
select set_config('request.jwt.claim.sub', 'e0000000-0000-0000-0000-000000000003', false);
select t.ok('quest row lists quests still to do', (select jsonb_array_length(discover('quest', '11111111-1111-1111-1111-111111111111') -> 'items') = 1));
select t.ok('the card names the area', (select discover('quest', '11111111-1111-1111-1111-111111111111') #>> '{items,0,quest,name}' = 'Ghatkopar'));
select t.ok('area filter', (select jsonb_array_length(discover('quest', '11111111-1111-1111-1111-111111111111', null, null, null, '{"area_id":"aa000000-0000-0000-0000-000000000002"}') -> 'items') = 0));
select set_config('request.jwt.claim.sub', :'a', false);
select t.ok('quest row drops done ones', (select jsonb_array_length(discover('quest', '11111111-1111-1111-1111-111111111111') -> 'items') = 0));

-- access
set role authenticated;
select t.denied('cannot add a completion', $$insert into user_area_quest_completions (user_id, quest_id, source) values (auth.uid(), 'ab000000-0000-0000-0000-000000000013', 'check_in')$$);
select t.denied('cannot change a tier', $$update user_area_stamps set tier = 'gold'$$);
select t.denied('cannot call the check-in function', $$select passport_check_in(auth.uid(), 'ab000000-0000-0000-0000-000000000001', 1, 1, 1, false, 'x')$$);
select t.denied('cannot complete directly', $$select private.complete_area_quest(auth.uid(), 'ab000000-0000-0000-0000-000000000013', 'check_in')$$);
select t.denied('cannot edit quests', $$update area_quests set title = 'x'$$);
select t.denied('cannot open an area', $$update areas set status = 'live'$$);
select t.denied('cannot read attempts', $$select * from passport_check_in_attempts$$);
select t.denied('cannot add a reminder for someone else', $$insert into passport_reminders (user_id, area_id) values ('b0000000-0000-0000-0000-00000000000b', 'aa000000-0000-0000-0000-000000000002')$$);
select t.denied('cannot upload into someone else''s photo folder', $$insert into storage.objects (bucket_id, name) values ('passport-photos', 'b0000000-0000-0000-0000-00000000000b/x.jpg')$$);
insert into passport_reminders (user_id, area_id) values (auth.uid(), 'aa000000-0000-0000-0000-000000000002');
update user_area_stamps set seen_celebration = true;
select t.ok('own reminder, own seen flag', (select count(*) = 1 from passport_reminders) and (select bool_and(seen_celebration) from user_area_stamps));
select set_config('request.jwt.claim.sub', 'b0000000-0000-0000-0000-00000000000b', false);
select t.ok('others'' progress is hidden', (select count(*) = 1 and bool_and(user_id = auth.uid()) from user_area_quest_completions) and (select count(*) = 1 and bool_and(user_id = auth.uid()) from user_area_stamps) and (select count(*) = 0 from passport_reminders));
reset role;
set role anon;
select t.ok('visitors can look at the map', (select count(*) = 2 from areas) and (select jsonb_array_length(passport_city('mumbai') -> 'areas') = 2));
reset role;

-- the old system is gone
select t.ok('old tables are gone', (select count(*) = 0 from pg_tables where schemaname = 'public' and tablename in
  ('badges','quests','quest_items','user_quest_progress','user_badges','user_neighbourhoods','guess_games','guess_attempts','story_cards','user_story_cards','phrases')));

select label, detail from t.log where not ok;
select count(*) as checks, count(*) filter (where not ok) as failed from t.log;
