-- The quest row of discover() after 0008. Uses the helper functions (schema t)
-- that disc_test.sql creates; see README.md for the order.
insert into areas (id, city_id, slug, name, short_name)
values ('a0000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000c1', 'worli', 'Worli', 'Worli');
insert into area_quests (area_id, kind, title, experience_id, sort_order)
select 'a0000000-0000-0000-0000-000000000001', 'booked', title, id, row_number() over (order by id)
from experiences where neighbourhood_id = '00000000-0000-0000-0000-000000000103' and category_id = 'food' and status = 'live' order by id limit 12;
update areas set status = 'live' where slug = 'worli';
truncate t.log;
begin;
do $$ declare r jsonb; begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  perform t.ok('a Worli quest listing counts toward Worli',
    exists (select 1 from public.area_for_experience('50000000-0000-0000-0000-000000000002') q where q.name = 'Worli' and q.done = 0));
  perform t.ok('a listing that is no quest counts toward nothing', not exists (select 1 from public.area_for_experience('50000000-0000-0000-0000-000000000001')));
  r := public.discover('quest', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{"area_id":"a0000000-0000-0000-0000-000000000001"}', null, 50);
  perform t.ok('quest row: only the area''s quest listings', jsonb_array_length(r -> 'items') > 0 and not exists (
    select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'neighbourhood_id' <> '00000000-0000-0000-0000-000000000103' or x ->> 'category_id' <> 'food'),
    jsonb_array_length(r -> 'items')::text);
  perform t.ok('quest row: cards name the area', r -> 'items' -> 0 -> 'quest' ->> 'name' = 'Worli');
  perform t.denied('a guest cannot complete a quest', $q$insert into public.user_area_quest_completions (user_id, quest_id, source) select '20000000-0000-0000-0000-000000000001', id, 'booking' from public.area_quests limit 1$q$);
  perform t.denied('a guest cannot open an area', $q$update public.areas set status = 'live'$q$);
end $$;
commit;
insert into user_area_quest_completions (user_id, quest_id, source)
select '20000000-0000-0000-0000-000000000001', id, 'booking' from area_quests where experience_id = '50000000-0000-0000-0000-000000000002';
begin;
do $$ declare r jsonb; begin
  perform t.as_user('20000000-0000-0000-0000-000000000001');
  r := public.discover('quest', '00000000-0000-0000-0000-0000000000c1', null, null, null, '{"area_id":"a0000000-0000-0000-0000-000000000001"}', null, 50);
  perform t.ok('quest row: a done quest is not suggested again',
    not exists (select 1 from jsonb_array_elements(r -> 'items') x where x ->> 'id' = '50000000-0000-0000-0000-000000000002'));
  perform t.ok('progress: the card shows 1 done', exists (select 1 from public.area_for_experience('50000000-0000-0000-0000-000000000026') q where q.done = 1));
end $$;
commit;
select label, detail from t.log where not ok;
select count(*) as checks, count(*) filter (where not ok) as failed from t.log;
