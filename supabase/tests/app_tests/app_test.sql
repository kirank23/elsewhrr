-- 0016 and 0017, on the full chain. Uses the helpers (schema t) from the top
-- of flow_test.sql; see ../run.sh for the order.
truncate t.log;
\set a '''a0000000-0000-0000-0000-00000000000a'''
\set b '''b0000000-0000-0000-0000-00000000000b'''
\set c '''c0000000-0000-0000-0000-00000000000c'''

-- ---------------------------------------------------------------- listings
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.allowed('listing: the host can write safety notes and a rain plan on a draft', $q$update experiences set safety_notes = 's', solo_safety_notes = 't', rain_plan = 'r' where id = 'e2000000-0000-0000-0000-000000000002'$q$);
  perform t.denied('listing: not on a live listing', $q$update experiences set safety_notes = 's' where id = 'e1000000-0000-0000-0000-000000000001'$q$);
end $$;

-- ---------------------------------------------------------------- host status
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.err('host status: refused 3 days before', $q$select public.set_host_status('51000000-0000-0000-0000-000000000001', 'on_the_way')$q$, '42501');
  perform t.denied('host status: cannot be written directly', $q$update slots set host_status = 'on_the_way' where id = '51000000-0000-0000-0000-000000000001'$q$);
end $$;
update slots set starts_at = now() + interval '1 hour', ends_at = now() + interval '3 hours' where id = '51000000-0000-0000-0000-000000000001';
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.err('host status: another host is refused', $q$select public.set_host_status('51000000-0000-0000-0000-000000000001', 'on_the_way')$q$, '42501');
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.allowed('host status: works on trip day', $q$select public.set_host_status('51000000-0000-0000-0000-000000000001', 'running_late')$q$);
end $$;
insert into t.log select 'host status: saved with the time', host_status = 'running_late' and host_status_at is not null, '' from slots where id = '51000000-0000-0000-0000-000000000001';
update slots set starts_at = now() + interval '3 days', ends_at = now() + interval '3 days 2 hours' where id = '51000000-0000-0000-0000-000000000001';

-- ---------------------------------------------------------------- date changes
insert into booking_changes (booking_id, from_slot_id, to_slot_id, price_diff_paise, by_host, applied_at, hold_expires_at) values
 ('b1000000-0000-0000-0000-000000000001', '51000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 0, false, null, now()),
 ('b1000000-0000-0000-0000-000000000001', '51000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 0, false, null, now()),
 ('b1000000-0000-0000-0000-000000000001', '51000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 0, true, now(), null),
 ('b1000000-0000-0000-0000-000000000001', '51000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 0, true, now(), null);
do $$ declare n int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*) into n from public.reschedule_options('b1000000-0000-0000-0000-000000000001');
  perform t.ok('date change: unpaid tries and host moves don''t use up changes', n > 0, n::text);
  perform t.denied('date change: a guest cannot mark one as done', $q$update booking_changes set applied_at = now()$q$);
end $$;
do $$ begin
  perform private.apply_reschedule('b1000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-00000000000a');
  perform private.apply_reschedule('b1000000-0000-0000-0000-000000000001', '51000000-0000-0000-0000-000000000001', 'd0000000-0000-0000-0000-0000000000a1');
end $$;
insert into t.log select 'date change: a real move is marked done, and who asked', count(*) filter (where changed_by = :a and not by_host) = 1 and count(*) filter (where changed_by <> :a and by_host) = 1, ''
  from booking_changes where changed_by is not null and applied_at is not null;
do $$ begin
  perform private.apply_reschedule('b1000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-00000000000a');
end $$;
do $$ declare n int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*) into n from public.reschedule_options('b1000000-0000-0000-0000-000000000001');
  perform t.ok('date change: no more after 2 real ones', n = 0, n::text);
end $$;

-- ---------------------------------------------------------------- chats and bookings
do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.denied('chat: cannot mark someone else''s as read', $q$update conversation_members set last_read_at = now() where user_id <> auth.uid()$q$);
  perform t.denied('booking: a guest cannot write the reminder flag directly', $q$update bookings set whatsapp_reminder = true$q$);
end $$;
insert into conversation_members (conversation_id, user_id) select id, :b from conversations where id = 'c0000000-0000-0000-0000-0000000000c4' on conflict do nothing;
do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.allowed('chat: can mark their own as read', $q$update conversation_members set last_read_at = now() where user_id = auth.uid()$q$);
end $$;

-- ---------------------------------------------------------------- SOS
insert into emergency_contacts (id, user_id, name, phone_e164) values
 ('ec000000-0000-0000-0000-000000000001', :a, 'Mine', '+910000000001'), ('ec000000-0000-0000-0000-000000000002', :b, 'Not mine', '+910000000002');
do $$ declare s uuid; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  s := public.raise_sos(null, 1, 1, null, true, true, array['ec000000-0000-0000-0000-000000000001', 'ec000000-0000-0000-0000-000000000002']::uuid[]);
  perform t.ok('sos: only their own contacts are kept', (select contact_ids = array['ec000000-0000-0000-0000-000000000001']::uuid[] from sos_alerts where id = s));
  perform t.ok('sos: still works without contacts', public.raise_sos(null, 1, 1) is not null);
end $$;
insert into t.log select 'sos: not callable signed out', not has_function_privilege('anon', 'public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean, uuid[])', 'execute'), '';

-- ---------------------------------------------------------------- payment issues and weekend drops
insert into payment_issues (kind, title, amount_paise, detail) values ('dispute', 'x', 1, 'x');
do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('payment issues: hidden from guests', 'select * from payment_issues', 0);
  perform t.rows('weekend drops: hidden from guests', 'select * from weekend_drops', 0);
  perform t.denied('weekend drops: a guest cannot plan one', $q$insert into weekend_drops (city_id, title, body, deep_link, send_at) values ('11111111-1111-1111-1111-111111111111', 'x', 'x', 'x', now())$q$);
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.rows('payment issues: hidden from hosts', 'select * from payment_issues', 0);
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  perform t.rows('payment issues: hidden from support', 'select * from payment_issues', 0);
  perform t.as_user('e0000000-0000-0000-0000-000000000002');
  perform t.rows('payment issues: finance sees them', 'select * from payment_issues', 1);
  perform t.denied('payment issues: closed by the server only', $q$update payment_issues set status = 'resolved'$q$);
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform t.allowed('weekend drops: an admin can plan one', $q$insert into weekend_drops (city_id, title, body, deep_link, send_at) values ('11111111-1111-1111-1111-111111111111', 'x', 'x', 'x', now())$q$);
  perform t.denied('weekend drops: an admin cannot fake a sent one', $q$update weekend_drops set sent_at = now()$q$);
  perform t.as_anon();
  perform t.denied('payment issues: signed out', 'select * from payment_issues');
  perform t.denied('weekend drops: signed out', 'select * from weekend_drops');
end $$;

-- ---------------------------------------------------------------- mystery listings
insert into experiences(id,host_id,city_id,category_id,title,slug,summary,description,duration_minutes,max_group_size,price_paise,meeting_point_name,meeting_lat,meeting_lng,status,is_mystery) values
 ('e9000000-0000-0000-0000-000000000009','f0000000-0000-0000-0000-0000000000b2','11111111-1111-1111-1111-111111111111','trek','Secret','e9','s','d',120,10,50000,'secret place',19,72,'live',true);
insert into slots(id,experience_id,starts_at,ends_at,capacity,seats_booked) values
 ('59000000-0000-0000-0000-000000000009','e9000000-0000-0000-0000-000000000009',now()+interval '3 days',now()+interval '3 days 2 hours',10,1);
insert into bookings(id,code,user_id,slot_id,experience_id,host_id,guests,seat_price_paise,subtotal_paise,total_paise,status) values
 ('b9000000-0000-0000-0000-000000000009','ELS-MYST',:a,'59000000-0000-0000-0000-000000000009','e9000000-0000-0000-0000-000000000009','f0000000-0000-0000-0000-0000000000b2',1,50000,50000,50000,'confirmed');
select public.refresh_experience_scores();
insert into t.log select 'mystery: no score, so never in a list', count(*) = 0, '' from experience_scores where experience_id = 'e9000000-0000-0000-0000-000000000009';
insert into t.log select 'mystery: other live listings keep their score', count(*) = 2, count(*)::text from experience_scores;
do $$ begin
  perform t.as_anon();
  perform t.rows('mystery: hidden signed out', $q$select * from experiences where is_mystery$q$, 0);
  perform t.rows('mystery: other listings still show signed out', $q$select * from experiences$q$, 2);
  perform t.rows('mystery: sessions hidden signed out', $q$select * from slots where id = '59000000-0000-0000-0000-000000000009'$q$, 0);
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('mystery: hidden from the guest 3 days before', $q$select * from experiences where is_mystery$q$, 0);
  perform t.ok('mystery: search does not find it', public.discover('search', null, null, null, 'secret') -> 'items' = '[]'::jsonb);
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.rows('mystery: its host sees it', $q$select * from experiences where is_mystery$q$, 1);
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  perform t.rows('mystery: staff see it', $q$select * from experiences where is_mystery$q$, 1);
end $$;
update slots set starts_at = now() + interval '23 hours', ends_at = now() + interval '25 hours' where id = '59000000-0000-0000-0000-000000000009';
do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('mystery: the guest sees it a day before', $q$select * from experiences where is_mystery$q$, 1);
  perform t.rows('mystery: and its session', $q$select * from slots where id = '59000000-0000-0000-0000-000000000009'$q$, 1);
  perform t.as_user('c0000000-0000-0000-0000-00000000000c');
  perform t.rows('mystery: still hidden from everyone else', $q$select * from experiences where is_mystery$q$, 0);
end $$;
update bookings set status = 'cancelled_by_user' where id = 'b9000000-0000-0000-0000-000000000009';
do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('mystery: hidden again after cancelling', $q$select * from experiences where is_mystery$q$, 0);
end $$;

-- ---------------------------------------------------------------- structure, on the full chain
insert into t.log select 'structure: every public table has RLS on', count(*) = 0, coalesce(string_agg(c.relname, ', '), 'ok')
 from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;
insert into t.log select 'structure: no write grants for anon', count(*) = 0, coalesce(string_agg(distinct table_name, ', '), 'none')
 from information_schema.role_table_grants where grantee = 'anon' and table_schema = 'public' and privilege_type <> 'SELECT';
insert into t.log select 'structure: every definer function pins its search path', count(*) = 0, coalesce(string_agg(p.oid::regprocedure::text, ', '), 'ok')
 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname in ('public', 'private') and p.prosecdef and not coalesce(p.proconfig::text like '%search_path=%', false);
insert into t.log select 'structure: server-only functions are not callable from the app', not (has_function_privilege('authenticated', 'private.apply_reschedule(uuid, uuid, uuid)', 'execute')
  or has_function_privilege('authenticated', 'public.refresh_experience_scores()', 'execute')), '';
insert into t.log select 'structure: bookings carry no commission', count(*) = 0, '' from information_schema.columns where table_name = 'bookings' and column_name ~ 'commission|host_share';

select label, detail from t.log where not ok order by label;
select count(*) filter (where ok) as passed, count(*) filter (where not ok) as failed from t.log;
