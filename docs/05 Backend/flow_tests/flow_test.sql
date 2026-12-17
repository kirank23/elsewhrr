-- =====================================================================
-- flow_test.sql  Tests for 0007_flow_fixes.sql (sign-up, blocking, group chats, change date, SOS, waitlist, host and admin flows)
-- Run after: migrations 0001 to 0007, rls_test_data.sql and flow_test_data.sql.
-- Each check logs PASS or FAIL into t.log; the last query prints the summary.
-- On Supabase use `supabase test db` or run it in the SQL editor of a throwaway project.
-- =====================================================================
drop schema if exists t cascade;
create schema t;
create table t.log (label text, ok boolean, detail text);
grant usage on schema t to anon, authenticated;
grant insert on t.log to anon, authenticated;

create function t.as_user(uid uuid) returns void language plpgsql as $$
begin perform set_config('request.jwt.claim.sub', uid::text, true); set local role authenticated; end $$;
create function t.as_anon() returns void language plpgsql as $$
begin perform set_config('request.jwt.claim.sub', '', true); set local role anon; end $$;

-- expect exactly n rows (a permission error counts as a failure)
create function t.rows(lbl text, q text, n int) returns void language plpgsql as $$
declare c int;
begin
  execute 'select count(*) from (' || q || ') x' into c;
  insert into t.log values (lbl, c = n, 'expected ' || n || ', got ' || c);
exception when others then
  insert into t.log values (lbl, false, 'error: ' || sqlerrm);
end $$;

-- expect the statement to be refused (permission error, policy violation, or zero rows touched)
create function t.denied(lbl text, q text) returns void language plpgsql as $$
declare rc int;
begin
  execute q;
  get diagnostics rc = row_count;
  insert into t.log values (lbl, rc = 0, case when rc = 0 then 'no rows touched' else 'WAS ALLOWED: ' || rc || ' row(s)' end);
exception
  when insufficient_privilege then insert into t.log values (lbl, true, 'permission denied');
  when others then insert into t.log values (lbl, sqlstate = '42501', 'error: ' || sqlerrm);
end $$;

-- expect the statement to succeed and touch at least one row
create function t.allowed(lbl text, q text) returns void language plpgsql as $$
declare rc int;
begin
  execute q;
  get diagnostics rc = row_count;
  insert into t.log values (lbl, rc >= 1, 'rows: ' || rc);
exception when others then
  insert into t.log values (lbl, false, 'error: ' || sqlerrm);
end $$;
grant execute on all functions in schema t to anon, authenticated;

-- expect an error with a given SQLSTATE
create function t.err(lbl text, q text, code text) returns void language plpgsql as $$
begin
  execute q;
  insert into t.log values (lbl, false, 'no error raised');
exception when others then
  insert into t.log values (lbl, sqlstate = code, sqlstate || ' ' || sqlerrm);
end $$;
create function t.ok(lbl text, cond boolean, detail text default '') returns void language plpgsql as $$
begin insert into t.log values (lbl, coalesce(cond, false), detail); end $$;
grant execute on all functions in schema t to anon, authenticated;

-- ---------------------------------------------------------------- sign-up and onboarding
insert into auth.users (id, phone) values ('5e000000-0000-0000-0000-000000000001', '+919800000001');
insert into t.log select 'sign-up: a new auth user gets a profile with a username and no onboarding yet',
  count(*) = 1, string_agg(username, ',') from profiles where id = '5e000000-0000-0000-0000-000000000001' and username like 'user%' and onboarded_at is null and phone_e164 = '+919800000001';
insert into t.log select 'sign-up: the new user gets the customer role', count(*) = 1, '' from user_roles where user_id = '5e000000-0000-0000-0000-000000000001' and role = 'customer';
insert into t.log select 'sign-up: the new user gets notification settings with deal alerts OFF (opt-in)', count(*) = 1, '' from notification_preferences where user_id = '5e000000-0000-0000-0000-000000000001' and not deals and not whatsapp_offers;
insert into auth.users (id, phone) values ('5e000000-0000-0000-0000-000000000002', '+919800000002');
insert into t.log select 'sign-up: usernames never clash', count(distinct username) = 2, '' from profiles where id::text like '5e000000%';

do $$ begin
  perform t.as_user('5e000000-0000-0000-0000-000000000001');
  perform t.ok('start: a brand-new user is sent to Profile setup', public.my_session_state() ->> 'start_screen' = 'profile_setup', public.my_session_state()::text);
  perform t.err('onboarding: an empty name is refused', $q$select public.complete_onboarding('  ', '{food}', null)$q$, '22023');
  perform t.err('onboarding: an unknown interest is refused', $q$select public.complete_onboarding('Zara', '{skydiving}', null)$q$, '22023');
  perform public.complete_onboarding('Zara', '{trek}', null, false);
  perform t.ok('start: after Profile setup the user goes to Home next time', public.my_session_state() ->> 'start_screen' = 'home');
end $$;
do $$ begin
  perform t.as_anon();
  perform t.ok('start: someone signed out sees Welcome', public.my_session_state() ->> 'start_screen' = 'welcome');
end $$;
do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.ok('start: an existing user goes straight to Home', public.my_session_state() ->> 'start_screen' = 'home');
end $$;

-- ---------------------------------------------------------------- trip group chat
do $$ declare n int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*) into n from conversations where kind = 'trip_group';
  perform t.ok('group: a guest sees the trip group of their session', n = 1, n::text);
  select count(*) into n from messages where conversation_id = 'c0000000-0000-0000-0000-0000000000c3';
  perform t.ok('group: a guest reads the group messages', n = 2, n::text);
  perform t.allowed('group: a guest can mute the group for themselves', $q$update conversation_members set muted = true where user_id = 'a0000000-0000-0000-0000-00000000000a'$q$);
  perform t.denied('group: a guest cannot mute someone else', $q$update conversation_members set muted = true where user_id = 'c0000000-0000-0000-0000-00000000000c'$q$);
end $$;
do $$ begin
  perform t.as_user('c0000000-0000-0000-0000-00000000000c');
  perform t.allowed('group: a friend on the booking can post while the group is open', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c3','user','c0000000-0000-0000-0000-00000000000c','hi all')$q$);
  perform t.denied('group: a member cannot post as the host', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c3','host','c0000000-0000-0000-0000-00000000000c','x')$q$);
end $$;
do $$ declare n int; begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  select count(*) into n from conversations where id = 'c0000000-0000-0000-0000-0000000000c3';
  perform t.ok('group: someone on another session cannot see the group', n = 0, n::text);
  perform t.denied('group: an outsider cannot post', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c3','user','b0000000-0000-0000-0000-00000000000b','x')$q$);
  perform t.allowed('direct: guest B can message their host', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c4','user','b0000000-0000-0000-0000-00000000000b','hello')$q$);
end $$;
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.allowed('group: the host can post in their session''s group', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c3','host','d0000000-0000-0000-0000-0000000000a1','meet at the gate')$q$);
end $$;

-- ---------------------------------------------------------------- blocking
do $$ declare n int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.allowed('block: a user can block someone', $q$insert into blocks(blocker_id, blocked_id) values ('a0000000-0000-0000-0000-00000000000a','c0000000-0000-0000-0000-00000000000c')$q$);
  perform t.denied('block: nobody can block themselves (from the app)', $q$insert into blocks(blocker_id, blocked_id) values ('a0000000-0000-0000-0000-00000000000a','a0000000-0000-0000-0000-00000000000a')$q$);
  perform t.denied('block: a user cannot block on someone else''s behalf', $q$insert into blocks(blocker_id, blocked_id) values ('b0000000-0000-0000-0000-00000000000b','c0000000-0000-0000-0000-00000000000c')$q$);
  select count(*) into n from public_profiles where id = 'c0000000-0000-0000-0000-00000000000c';
  perform t.ok('block: the blocked person''s profile is hidden', n = 0, n::text);
  select count(*) into n from messages where conversation_id = 'c0000000-0000-0000-0000-0000000000c3' and sender_id = 'c0000000-0000-0000-0000-00000000000c';
  perform t.ok('block: their group messages are hidden from the blocker', n = 0, n::text);
  select count(*) into n from messages where conversation_id = 'c0000000-0000-0000-0000-0000000000c3';
  perform t.ok('block: other group messages still show', n = 2, n::text);
end $$;
do $$ begin perform t.err('block: nobody can block themselves (database rule)', $q$insert into blocks(blocker_id, blocked_id) values ('b0000000-0000-0000-0000-00000000000b','b0000000-0000-0000-0000-00000000000b')$q$, '23514'); end $$;
insert into t.log select 'block: blocking ends the friendship', count(*) = 0, count(*)::text from friendships
 where (user_a = 'a0000000-0000-0000-0000-00000000000a' and user_b = 'c0000000-0000-0000-0000-00000000000c') or (user_b = 'a0000000-0000-0000-0000-00000000000a' and user_a = 'c0000000-0000-0000-0000-00000000000c');
do $$ declare n int; begin
  perform t.as_user('c0000000-0000-0000-0000-00000000000c');
  select count(*) into n from public_profiles where id = 'a0000000-0000-0000-0000-00000000000a';
  perform t.ok('block: the blocked person can''t see the blocker''s profile either', n = 0, n::text);
  select count(*) into n from messages where sender_id = 'a0000000-0000-0000-0000-00000000000a';
  perform t.ok('block: the blocked person can''t read the blocker''s messages', n = 0, n::text);
end $$;
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.allowed('block: a host can block a guest', $q$insert into blocks(blocker_id, blocked_id) values ('d0000000-0000-0000-0000-0000000000b2','b0000000-0000-0000-0000-00000000000b')$q$);
  perform t.denied('block: the host can no longer message the blocked guest', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c4','host','d0000000-0000-0000-0000-0000000000b2','x')$q$);
end $$;
do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.denied('block: the blocked guest can no longer message the host', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c4','user','b0000000-0000-0000-0000-00000000000b','x')$q$);
end $$;
update conversations set closes_at = now() - interval '1 minute', opens_at = now() - interval '2 days' where id = 'c0000000-0000-0000-0000-0000000000c3';
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.denied('group: nobody can post after the group closes', $q$insert into messages(conversation_id, sender_type, sender_id, body) values ('c0000000-0000-0000-0000-0000000000c3','host','d0000000-0000-0000-0000-0000000000a1','late')$q$);
end $$;

-- ---------------------------------------------------------------- change date
do $$ declare n int; d int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*), max(price_diff_paise) into n, d from public.reschedule_options('b1000000-0000-0000-0000-000000000001');
  perform t.ok('change date: offers only sessions with room for the whole booking (the full one is left out)', n = 1, n || ' option(s)');
  perform t.ok('change date: a cheaper deal session shows the refund (2 guests × ₹100)', d = -20000, d::text);
  perform t.err('change date: the app cannot move seats itself', $q$select private.apply_reschedule('b1000000-0000-0000-0000-000000000001','54000000-0000-0000-0000-000000000004','a0000000-0000-0000-0000-00000000000a')$q$, '42501');
end $$;
do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.err('change date: nobody else can see options for your booking', $q$select * from public.reschedule_options('b1000000-0000-0000-0000-000000000001')$q$, '42501');
end $$;
do $$ declare diff int; begin
  diff := private.apply_reschedule('b1000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-00000000000a');
  perform t.ok('change date: the server move returns the price difference', diff = -20000, diff::text);
end $$;
insert into t.log select 'change date: seats leave the old session', seats_booked = 0, seats_booked::text from slots where id = '51000000-0000-0000-0000-000000000001';
insert into t.log select 'change date: seats land in the new session', seats_booked = 2, seats_booked::text from slots where id = '54000000-0000-0000-0000-000000000004';
insert into t.log select 'change date: the booking points at the new session', slot_id = '54000000-0000-0000-0000-000000000004', '' from bookings where id = 'b1000000-0000-0000-0000-000000000001';
do $$ begin
  perform t.err('change date: moving into a full session is refused', $q$select private.apply_reschedule('b1000000-0000-0000-0000-000000000001','53000000-0000-0000-0000-000000000003',null)$q$, '22023');
end $$;
do $$ declare n int; begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  select count(*) into n from booking_changes;
  perform t.ok('change date: the host sees the change history of their booking', n = 1, n::text);
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  select count(*) into n from booking_changes;
  perform t.ok('change date: other guests don''t', n = 0, n::text);
end $$;
insert into booking_changes (booking_id, from_slot_id, to_slot_id, price_diff_paise) values
 ('b1000000-0000-0000-0000-000000000001', '54000000-0000-0000-0000-000000000004', '51000000-0000-0000-0000-000000000001', 0);
do $$ declare n int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*) into n from public.reschedule_options('b1000000-0000-0000-0000-000000000001');
  perform t.ok('change date: no more free changes after 2', n = 0, n::text);
end $$;

-- ---------------------------------------------------------------- SOS
do $$ declare a uuid; n int; begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  a := public.raise_sos('b1000000-0000-0000-0000-000000000001', 19.01, 72.82);
  perform t.ok('sos: a guest can raise an alert for their trip', a is not null);
  select count(*) into n from sos_alerts;
  perform t.ok('sos: the guest sees their own alert', n = 1, n::text);
  perform public.update_sos_location(a, 19.02, 72.83, 15);
  perform t.ok('sos: live location updates while the alert is open', (select lat from sos_alerts where id = a) = 19.02);
  perform t.denied('sos: alerts cannot be written directly', $q$insert into sos_alerts(user_id) values ('a0000000-0000-0000-0000-00000000000a')$q$);
  perform public.mark_sos_safe(a);
  perform t.err('sos: location stops once marked safe', format($q$select public.update_sos_location(%L, 1, 1)$q$, a), '22023');
  perform public.raise_sos(null, 19, 72); perform public.raise_sos(null, 19, 72);
  perform t.err('sos: more than 3 alerts in 10 minutes points to 112', $q$select public.raise_sos(null, 19, 72)$q$, '54000');
end $$;
insert into t.log select 'sos: the safety team gets a safety-priority ticket', count(*) >= 1, count(*)::text from support_tickets where priority = 'safety' and user_id = 'a0000000-0000-0000-0000-00000000000a';
do $$ declare n int; begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  select count(*) into n from sos_alerts;
  perform t.ok('sos: another guest cannot see someone''s alert or location', n = 0, n::text);
  perform t.err('sos: a guest cannot raise an alert on someone else''s booking', $q$select public.raise_sos('b1000000-0000-0000-0000-000000000001', 1, 1)$q$, '42501');
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  select count(*) into n from sos_alerts;
  perform t.ok('sos: the host cannot see guests'' locations', n = 0, n::text);
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  select count(*) into n from sos_alerts;
  perform t.ok('sos: support sees every alert', n = 3, n::text);
end $$;

-- ---------------------------------------------------------------- waitlist
do $$ declare n int; begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.allowed('waitlist: a guest can join the waitlist of a full session', $q$insert into waitlist(slot_id, user_id, seats) values ('53000000-0000-0000-0000-000000000003','b0000000-0000-0000-0000-00000000000b',1)$q$);
  perform t.denied('waitlist: a guest cannot give themselves an offer', $q$insert into waitlist(slot_id, user_id, seats, status) values ('54000000-0000-0000-0000-000000000004','b0000000-0000-0000-0000-00000000000b',1,'offered')$q$);
  perform t.denied('waitlist: nobody can add someone else', $q$insert into waitlist(slot_id, user_id, seats) values ('53000000-0000-0000-0000-000000000003','a0000000-0000-0000-0000-00000000000a',1)$q$);
  perform t.err('waitlist: one entry per session', $q$insert into waitlist(slot_id, user_id, seats) values ('53000000-0000-0000-0000-000000000003','b0000000-0000-0000-0000-00000000000b',1)$q$, '23505');
end $$;
update slots set seats_booked = 1 where id = '53000000-0000-0000-0000-000000000003';   -- someone cancelled
do $$ begin perform t.ok('waitlist: a freed seat is offered to the first person waiting', private.offer_waitlist_seats('53000000-0000-0000-0000-000000000003') = 1); end $$;
insert into t.log select 'waitlist: the offered seat is held for 30 minutes', w.status = 'offered' and s.seats_held = 1 and w.offer_expires_at > now() + interval '29 minutes', w.status || ' held ' || s.seats_held
 from waitlist w join slots s on s.id = w.slot_id where w.slot_id = '53000000-0000-0000-0000-000000000003';
update waitlist set offer_expires_at = now() - interval '1 minute' where slot_id = '53000000-0000-0000-0000-000000000003';
do $$ begin perform private.offer_waitlist_seats('53000000-0000-0000-0000-000000000003'); end $$;
insert into t.log select 'waitlist: an unanswered offer expires and the seat is released', w.status = 'expired' and s.seats_held = 0, w.status || ' held ' || s.seats_held
 from waitlist w join slots s on s.id = w.slot_id where w.slot_id = '53000000-0000-0000-0000-000000000003';

-- ---------------------------------------------------------------- host side
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.allowed('listing: a host saves their place in a draft', $q$update experiences set draft_step = 3 where id = 'e2000000-0000-0000-0000-000000000002'$q$);
  perform t.denied('listing: not on a live listing', $q$update experiences set draft_step = 2 where id = 'e1000000-0000-0000-0000-000000000001'$q$);
  perform t.denied('payouts: a host cannot mark their own payout account active', $q$update hosts set payout_status = 'active' where id = 'f0000000-0000-0000-0000-0000000000a1'$q$);
  perform public.host_reply_review('c1000000-0000-0000-0000-000000000001', 'Thank you!');
  perform t.ok('reviews: a host can reply to a review of their listing', (select host_reply from reviews where id = 'c1000000-0000-0000-0000-000000000001') = 'Thank you!');
  perform public.host_reply_review('c1000000-0000-0000-0000-000000000001', 'Thank you, see you soon!');
  perform t.ok('reviews: the host can edit the reply within 48 hours', (select host_reply from reviews where id = 'c1000000-0000-0000-0000-000000000001') = 'Thank you, see you soon!');
  perform t.err('reviews: a reply can''t be empty', $q$select public.host_reply_review('c1000000-0000-0000-0000-000000000001', '  ')$q$, '22023');
end $$;
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.err('reviews: another host cannot reply', $q$select public.host_reply_review('c1000000-0000-0000-0000-000000000001', 'hi')$q$, '42501');
end $$;
update reviews set host_replied_at = now() - interval '3 days' where id = 'c1000000-0000-0000-0000-000000000001';
do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.err('reviews: replies are locked after 48 hours', $q$select public.host_reply_review('c1000000-0000-0000-0000-000000000001', 'edit')$q$, '42501');
end $$;

-- ---------------------------------------------------------------- admin side
do $$ declare n int; begin
  perform t.as_user('e0000000-0000-0000-0000-000000000002');
  perform t.err('payouts: the person who prepared a batch cannot approve it', $q$select public.approve_payout_batch('99000000-0000-0000-0000-000000000001')$q$, '42501');
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  perform t.err('payouts: support cannot approve payouts', $q$select public.approve_payout_batch('99000000-0000-0000-0000-000000000001')$q$, '42501');
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform public.approve_payout_batch('99000000-0000-0000-0000-000000000001');
  perform t.ok('payouts: a second finance person approves', (select status from payout_batches where id = '99000000-0000-0000-0000-000000000001') = 'approved');
  perform t.err('payouts: an approved batch cannot be approved again', $q$select public.approve_payout_batch('99000000-0000-0000-0000-000000000001')$q$, '22023');
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*) into n from payout_batches;
  perform t.ok('payouts: guests cannot see payout batches', n = 0, n::text);
end $$;
insert into t.log select 'payouts: the approval is written to the audit log', count(*) = 1, '' from admin_audit_log where action = 'approve_payout_batch';
do $$ declare n int; begin
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform t.err('broadcast: cannot be scheduled at 11 pm India time', $q$insert into broadcasts(title, body, scheduled_at) values ('x','y', (current_date + 1 + time '23:00') at time zone 'Asia/Kolkata')$q$, '23514');
  perform t.allowed('broadcast: admin schedules one for 6 pm', $q$insert into broadcasts(title, body, scheduled_at, segment) values ('Weekend drops','11 under ₹500', (current_date + 1 + time '18:00') at time zone 'Asia/Kolkata', '{"interests":["trek"]}')$q$);
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  select count(*) into n from broadcasts;
  perform t.ok('broadcast: support can read scheduled broadcasts', n = 1, n::text);
  perform t.denied('broadcast: support cannot create one', $q$insert into broadcasts(title, body, scheduled_at) values ('x','y', (current_date + 1 + time '12:00') at time zone 'Asia/Kolkata')$q$);
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  select count(*) into n from broadcasts;
  perform t.ok('broadcast: guests cannot read broadcasts', n = 0, n::text);
end $$;
insert into t.log select 'consent: a "no" in Profile setup is recorded', count(*) = 1, '' from consents where user_id = '5e000000-0000-0000-0000-000000000001' and key = 'marketing' and not granted;
insert into t.log select 'broadcast: only people who turned deal alerts on are reached',
  array_agg(user_id::text) = array['a0000000-0000-0000-0000-00000000000a'], coalesce(array_agg(user_id::text)::text, 'none')
 from private.broadcast_audience((select id from broadcasts limit 1));

-- ---------------------------------------------------------------- structure
insert into t.log select 'structure: every public table has RLS on', count(*) = 0, coalesce(string_agg(c.relname, ', '), 'ok')
 from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;
insert into t.log select 'structure: server-only functions are not callable from the app',
  not (has_function_privilege('authenticated', 'private.apply_reschedule(uuid, uuid, uuid)', 'execute')
    or has_function_privilege('authenticated', 'private.offer_waitlist_seats(uuid)', 'execute')
    or has_function_privilege('authenticated', 'private.ensure_trip_group(uuid)', 'execute')
    or has_function_privilege('authenticated', 'private.broadcast_audience(uuid)', 'execute')
    or has_function_privilege('anon', 'public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean)', 'execute')), '';
insert into t.log select 'structure: no write grants for anon', count(*) = 0, coalesce(string_agg(distinct table_name, ', '), 'none')
 from information_schema.role_table_grants where grantee = 'anon' and table_schema = 'public' and privilege_type <> 'SELECT';

select count(*) filter (where ok) as passed, count(*) filter (where not ok) as failed from t.log;
select label, detail from t.log where not ok order by label;
