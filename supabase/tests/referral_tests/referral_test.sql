-- referral_test.sql  Tests for 0014_referral_codes.sql. See README.md for the order.
drop schema if exists t cascade;
create schema t;
create table t.log (label text, ok boolean, detail text);
grant usage on schema t to anon, authenticated;
grant insert on t.log to anon, authenticated;
create function t.as_user(uid uuid) returns void language plpgsql as $$
begin perform set_config('request.jwt.claim.sub', uid::text, true); set local role authenticated; end $$;
create function t.ok(lbl text, pass boolean, d text default '') returns void language sql as $$ insert into t.log values (lbl, coalesce(pass, false), d) $$;
-- expect a refusal with this hint
create function t.refused(lbl text, code text, want text) returns void language plpgsql as $$
declare h text;
begin
  perform public.redeem_referral_code(code);
  insert into t.log values (lbl, false, 'WAS ALLOWED');
exception when others then
  get stacked diagnostics h = pg_exception_hint;
  insert into t.log values (lbl, h = want, 'hint ' || h || ': ' || sqlerrm);
end $$;

-- N1 and N2 are new; A has booked before (rls_test_data.sql)
insert into profiles (id, full_name, username, referral_code) values
 ('aa000000-0000-0000-0000-000000000001', 'Meera Shah', 'meera', 'MEERA1'),
 ('aa000000-0000-0000-0000-000000000002', 'Dev Rao', 'dev', 'DEVRA1');
insert into blocks (blocker_id, blocked_id) values ('b0000000-0000-0000-0000-00000000000b', 'aa000000-0000-0000-0000-000000000001');

do $$ declare j jsonb; begin
  perform t.as_user('aa000000-0000-0000-0000-000000000001');
  perform t.ok('a new guest may use a code', (public.my_referral_state() ->> 'can_redeem')::boolean);
  perform t.refused('an unknown code is refused', 'NOPE99', 'referral_unknown');
  perform t.refused('an empty code is refused', '', 'referral_unknown');
  perform t.refused('your own code is refused', 'meera1', 'referral_own');
  perform t.refused('the code of someone who blocked you looks unknown', 'RB', 'referral_unknown');
  j := public.redeem_referral_code(' ra ');
  perform t.ok('a code works in any case, with spaces', j ->> 'joined_with' = 'Guest' and (j ->> 'reward_paise')::int = 20000, j::text);
  perform t.refused('a second code is refused', 'DEVRA1', 'referral_used');
  j := public.my_referral_state();
  perform t.ok('the state shows whose code it was', not (j ->> 'can_redeem')::boolean and j ->> 'joined_with' = 'Guest', j::text);
end $$;
insert into t.log select 'the new guest gets the credit once, with an end date', count(*) = 1 and min(amount_paise) = 20000 and min(expires_at) > now() + interval '89 days', count(*)::text
 from credit_ledger where user_id = 'aa000000-0000-0000-0000-000000000001';
insert into t.log select 'the referral is saved as joined', count(*) = 1, count(*)::text
 from referrals where invitee_id = 'aa000000-0000-0000-0000-000000000001' and referrer_id = 'a0000000-0000-0000-0000-00000000000a' and status = 'joined';
insert into t.log select 'the friend is paid nothing yet', count(*) = 0, count(*)::text
 from credit_ledger where user_id = 'a0000000-0000-0000-0000-00000000000a' and reason = 'referral';

do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.refused('someone who has booked is refused', 'DEVRA1', 'referral_not_new');
end $$;
do $$ begin
  perform set_config('request.jwt.claim.sub', '', true);
  begin perform public.redeem_referral_code('RA'); perform t.ok('signed out is refused', false);
  exception when insufficient_privilege then perform t.ok('signed out is refused', true); end;
end $$;

-- the first trip: a guest on someone's booking counts too
insert into booking_guests (id, booking_id, user_id, name, qr_token) values
 ('99000000-0000-0000-0000-000000000001', 'b1000000-0000-0000-0000-000000000001', 'aa000000-0000-0000-0000-000000000001', 'Meera', 'qr-meera');
update booking_guests set status = 'checked_in', checked_in_at = now() where id = '99000000-0000-0000-0000-000000000001';
insert into t.log select 'the friend is paid at the first check-in', count(*) = 1 and min(amount_paise) = 20000, count(*)::text
 from credit_ledger where user_id = 'a0000000-0000-0000-0000-00000000000a' and reason = 'referral';
insert into t.log select 'the referral is now rewarded', status = 'rewarded', status from referrals where invitee_id = 'aa000000-0000-0000-0000-000000000001';
update booking_guests set status = 'booked' where id = '99000000-0000-0000-0000-000000000001';
update booking_guests set status = 'checked_in' where id = '99000000-0000-0000-0000-000000000001';
insert into t.log select 'a second check-in pays nothing more', count(*) = 1, count(*)::text
 from credit_ledger where user_id = 'a0000000-0000-0000-0000-00000000000a' and reason = 'referral';
do $$ begin
  insert into referrals (referrer_id, invitee_id) values ('b0000000-0000-0000-0000-00000000000b', 'aa000000-0000-0000-0000-000000000001');
  perform t.ok('the database allows one code per person', false);
exception when unique_violation then perform t.ok('the database allows one code per person', true); end $$;
insert into t.log select 'visitors can''t call it', not has_function_privilege('anon', 'public.redeem_referral_code(text)', 'execute'), '';
insert into t.log select 'the app can''t call the helpers', not (has_function_privilege('authenticated', 'private.is_new_guest(uuid)', 'execute')
  or has_function_privilege('authenticated', 'private.referral_config(text, integer)', 'execute')), '';
insert into t.log select 'the app can''t write credits or referrals', not (has_table_privilege('authenticated', 'credit_ledger', 'insert')
  or has_table_privilege('authenticated', 'referrals', 'insert') or has_table_privilege('authenticated', 'referrals', 'update')), '';

select count(*) filter (where ok) as passed, count(*) filter (where not ok) as failed from t.log;
select label, detail from t.log where not ok order by label;
