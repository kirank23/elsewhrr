-- =====================================================================
-- rls_test.sql  Row level security tests for Elsewhrr
-- Run after: schema (0001, 0002), 0003_rls.sql and rls_test_data.sql.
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

do $$ begin
  perform t.as_anon();
  perform t.rows('anon: sees cities','select id from cities',1);
  perform t.rows('anon: sees only live experiences','select id from experiences',2);
  perform t.rows('anon: sees slots of live listings','select id from slots',2);
  perform t.rows('anon: sees public_hosts','select id from public_hosts',2);
  perform t.rows('anon: sees only non-hidden badges','select id from badges',1);
  perform t.rows('anon: public_reviews hides the reviewer name when show_name is false','select id from public_reviews where reviewer_name is null',1);
  perform t.denied('anon: cannot read hosts','select id from hosts');
  perform t.denied('anon: cannot read profiles','select id from profiles');
  perform t.denied('anon: cannot read public_profiles','select id from public_profiles');
  perform t.denied('anon: cannot read bookings','select id from bookings');
  perform t.denied('anon: cannot read payments','select id from payments');
  perform t.denied('anon: cannot insert cities','insert into cities(name,slug,state,lat,lng) values (''x'',''x'',''x'',1,1)');
  perform t.denied('anon: cannot read trivia_questions','select id from trivia_questions');
end $$;

do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('A: sees only their own bookings','select id from bookings',2);
  perform t.rows('A: cannot see another guest''s booking','select id from bookings where id=''b2000000-0000-0000-0000-000000000002''',0);
  perform t.rows('A: sees only their own payments','select id from payments',1);
  perform t.rows('A: sees their own booking guests plus those on their bookings','select id from booking_guests',2);
  perform t.denied('A: cannot insert payments','insert into payments(booking_id,gateway_order_id,amount_paise) values (''b1000000-0000-0000-0000-000000000001'',''o'',1)');
  perform t.denied('A: cannot insert refunds','insert into refunds(booking_id,amount_paise,reason) values (''b1000000-0000-0000-0000-000000000001'',1,''x'')');
  perform t.denied('A: cannot insert ledger rows','insert into host_ledger(host_id,type,amount_paise,available_at) values (''f0000000-0000-0000-0000-0000000000a1'',''adjustment'',1,now())');
  perform t.denied('A: cannot insert webhook events','insert into webhook_events(id,type,payload) values (''x'',''x'',''{}'')');
  perform t.denied('A: cannot create bookings','insert into bookings(code,user_id,slot_id,experience_id,host_id,guests,seat_price_paise,subtotal_paise,total_paise) values (''X'',''a0000000-0000-0000-0000-00000000000a'',''51000000-0000-0000-0000-000000000001'',''e1000000-0000-0000-0000-000000000001'',''f0000000-0000-0000-0000-0000000000a1'',1,1,1,1)');
  perform t.denied('A: cannot change a booking total','update bookings set total_paise=1 where id=''b1000000-0000-0000-0000-000000000001''');
  perform t.denied('A: cannot grant themselves a role','insert into user_roles(user_id,role) values (''a0000000-0000-0000-0000-00000000000a'',''admin'')');
  perform t.denied('A: cannot edit their roles','update user_roles set role=''admin'' where user_id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.denied('A: cannot change their own xp','update profiles set xp=999 where id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.denied('A: cannot change their own level','update profiles set level_id=null where id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.allowed('A: can change their own name','update profiles set full_name=''New name'' where id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.denied('A: cannot change someone else''s profile','update profiles set full_name=''Hacked'' where id=''b0000000-0000-0000-0000-00000000000b''');
  perform t.rows('A: reads only their own profile row','select id from profiles',1);
  perform t.rows('A: public_profiles lists everyone who is not deleted','select id from public_profiles',8);
  perform t.rows('A: public_profiles never exposes phone or email','select 1 from public_profiles where to_jsonb(public_profiles) ?| array[''phone_e164'',''email'']',0);
  perform t.rows('A: cannot read the hosts table','select id from hosts',0);
  perform t.rows('A: reads public_hosts','select id from public_hosts',2);
  perform t.rows('A: public_hosts never exposes payout or GSTIN','select 1 from public_hosts where to_jsonb(public_hosts) ?| array[''payout_account_ref'',''gstin'']',0);
  perform t.rows('A: cannot read host ledger','select id from host_ledger',0);
  perform t.rows('A: cannot read settlements','select id from settlements',0);
  perform t.rows('A: cannot read webhook events','select id from webhook_events',0);
  perform t.rows('A: sees only the global commission rule, not a host''s negotiated rule','select id from commission_rules',1);
  perform t.rows('A: cannot read commission agreements','select id from host_commission_agreements',0);
  perform t.rows('A: sees their own notifications','select id from notifications',1);
  perform t.allowed('A: can mark a notification read','update notifications set read_at=now() where user_id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.denied('A: cannot rewrite a notification','update notifications set title=''x'' where user_id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.rows('A: my_referrals shows the referrer their own referral','select id from my_referrals',1);
  perform t.rows('A: my_referrals hides invitee hashes','select 1 from my_referrals where to_jsonb(my_referrals) ?| array[''invitee_phone_hash'',''invitee_device_hash'']',0);
  perform t.rows('A: cannot read the referrals table','select id from referrals',0);
  perform t.rows('A: cannot read trivia answers table','select id from trivia_questions',0);
  perform t.rows('A: trivia_questions_public returns questions','select id from trivia_questions_public',1);
  perform t.rows('A: trivia_questions_public hides the correct answer','select 1 from trivia_questions_public where to_jsonb(trivia_questions_public) ?| array[''correct_index'',''explanation'']',0);
  perform t.rows('A: cannot read guess game answers','select id from guess_games',0);
  perform t.rows('A: guess_games_public returns the game','select id from guess_games_public',1);
  perform t.rows('A: guess_games_public hides the answer','select 1 from guess_games_public where to_jsonb(guess_games_public) ?| array[''answer'',''accepted_answers'']',0);
  perform t.rows('A: sees the public promo and the one they hold an entitlement for','select id from promo_codes',2);
  perform t.rows('A: sees their own saved payment methods','select id from payment_methods',1);
  perform t.denied('A: cannot add a saved payment method','insert into payment_methods(user_id,type,label,gateway_token) values (''a0000000-0000-0000-0000-00000000000a'',''card'',''x'',''tok'')');
  perform t.rows('A: sees only their own roles','select user_id from user_roles',1);
  perform t.rows('A: sees their two conversations','select id from conversations',2);
  perform t.rows('A: sees messages in their conversations','select id from messages',1);
  perform t.allowed('A: can send a message as a user in their conversation','insert into messages(conversation_id,sender_type,sender_id,body) values (''c0000000-0000-0000-0000-0000000000c1'',''user'',''a0000000-0000-0000-0000-00000000000a'',''hi'')');
  perform t.denied('A: cannot send a message pretending to be the host','insert into messages(conversation_id,sender_type,sender_id,body) values (''c0000000-0000-0000-0000-0000000000c1'',''host'',''a0000000-0000-0000-0000-00000000000a'',''hi'')');
  perform t.denied('A: cannot set moderation flags on a message','insert into messages(conversation_id,sender_type,sender_id,body,is_flagged) values (''c0000000-0000-0000-0000-0000000000c1'',''user'',''a0000000-0000-0000-0000-00000000000a'',''hi'',true)');
  perform t.denied('A: cannot review a booking that is not completed','insert into reviews(booking_id,experience_id,user_id,rating) values (''b1000000-0000-0000-0000-000000000001'',''e1000000-0000-0000-0000-000000000001'',''a0000000-0000-0000-0000-00000000000a'',4)');
  perform t.allowed('A: can review a completed booking','insert into reviews(booking_id,experience_id,user_id,rating) values (''b3000000-0000-0000-0000-000000000003'',''e1000000-0000-0000-0000-000000000001'',''a0000000-0000-0000-0000-00000000000a'',4)');
  perform t.denied('A: cannot write a host reply on a review','update reviews set host_reply=''x'' where user_id=''a0000000-0000-0000-0000-00000000000a''');
  perform t.denied('A: cannot create an experience (not a host)','insert into experiences(host_id,city_id,category_id,title,slug,summary,description,duration_minutes,max_group_size,price_paise,meeting_point_name,meeting_lat,meeting_lng) values (''f0000000-0000-0000-0000-0000000000a1'',''11111111-1111-1111-1111-111111111111'',''trek'',''t'',''sx'',''s'',''d'',1,1,1,''p'',1,1)');
  perform t.denied('A: cannot change reference data','update cities set name=''x''');
  perform t.denied('A: cannot create promo codes','insert into promo_codes(code,title,type,starts_at,ends_at) values (''X'',''x'',''percent'',now(),now())');
end $$;

do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.rows('B: sees only their own booking','select id from bookings',1);
  perform t.rows('B: sees only the public promo','select id from promo_codes',1);
  perform t.rows('B: sees no payment methods that belong to others','select id from payment_methods',0);
  perform t.rows('B: cannot see another user''s conversations','select id from conversations',0);
  perform t.rows('B: cannot see another user''s messages','select id from messages',0);
  perform t.denied('B: cannot review someone else''s booking','insert into reviews(booking_id,experience_id,user_id,rating) values (''b3000000-0000-0000-0000-000000000003'',''e1000000-0000-0000-0000-000000000001'',''b0000000-0000-0000-0000-00000000000b'',4)');
  perform t.denied('B: cannot review as someone else','insert into reviews(booking_id,experience_id,user_id,rating) values (''b3000000-0000-0000-0000-000000000003'',''e1000000-0000-0000-0000-000000000001'',''a0000000-0000-0000-0000-00000000000a'',4)');
  perform t.denied('B: cannot message in someone else''s conversation','insert into messages(conversation_id,sender_type,sender_id,body) values (''c0000000-0000-0000-0000-0000000000c1'',''user'',''b0000000-0000-0000-0000-00000000000b'',''hi'')');
  perform t.rows('B: sees only the booking guests of their own booking','select id from booking_guests',1);
end $$;

do $$ begin
  perform t.as_user('c0000000-0000-0000-0000-00000000000c');
  perform t.rows('C: sees the booking they are a guest on','select id from bookings',1);
  perform t.rows('C: does not see payments of that booking','select id from payments',0);
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.rows('HAU: sees only bookings for their own sessions','select id from bookings',2);
  perform t.rows('HAU: cannot see payments (gateway data)','select id from payments',0);
  perform t.rows('HAU: sees refunds on their bookings','select id from refunds',1);
  perform t.rows('HAU: sees only their own ledger','select id from host_ledger',1);
  perform t.rows('HAU: sees only their own settlements','select id from settlements',1);
  perform t.rows('HAU: sees the global rule but not another host''s negotiated rule','select id from commission_rules',1);
  perform t.rows('HAU: sees their accepted agreement but not the draft','select id from host_commission_agreements',1);
  perform t.rows('HAU: sees their own draft plus all live listings','select id from experiences',3);
  perform t.allowed('HAU: can edit their own draft listing','update experiences set title=''Edited'' where id=''e2000000-0000-0000-0000-000000000002''');
  perform t.denied('HAU: cannot edit a live listing directly','update experiences set title=''Edited'' where id=''e1000000-0000-0000-0000-000000000001''');
  perform t.denied('HAU: cannot edit another host''s listing','update experiences set title=''Edited'' where id=''e3000000-0000-0000-0000-000000000003''');
  perform t.denied('HAU: cannot set a listing status','update experiences set status=''live'' where id=''e2000000-0000-0000-0000-000000000002''');
  perform t.denied('HAU: cannot set their own rating','update experiences set rating_avg=5 where id=''e2000000-0000-0000-0000-000000000002''');
  perform t.allowed('HAU: can add a slot to their own listing','insert into slots(experience_id,starts_at,ends_at,capacity) values (''e1000000-0000-0000-0000-000000000001'',now()+interval ''9 days'',now()+interval ''9 days 2 hours'',8)');
  perform t.denied('HAU: cannot add a slot to another host''s listing','insert into slots(experience_id,starts_at,ends_at,capacity) values (''e3000000-0000-0000-0000-000000000003'',now()+interval ''9 days'',now()+interval ''9 days 2 hours'',8)');
  perform t.denied('HAU: cannot edit seats booked','update slots set seats_booked=0 where id=''51000000-0000-0000-0000-000000000001''');
  perform t.denied('HAU: cannot cut capacity below seats already sold','update slots set capacity=1 where id=''51000000-0000-0000-0000-000000000001''');
  perform t.allowed('HAU: can raise capacity','update slots set capacity=12 where id=''51000000-0000-0000-0000-000000000001''');
  perform t.denied('HAU: cannot delete a slot that has bookings','delete from slots where id=''51000000-0000-0000-0000-000000000001''');
  perform t.rows('HAU: sees the guests on their bookings only','select id from booking_guests',2);
  perform t.rows('HAU: sees their own host row only','select id from hosts',1);
  perform t.allowed('HAU: can edit their bio','update hosts set bio=''Hello'' where id=''f0000000-0000-0000-0000-0000000000a1''');
  perform t.denied('HAU: cannot change their payout account reference','update hosts set payout_account_ref=''acc_evil'' where id=''f0000000-0000-0000-0000-0000000000a1''');
  perform t.denied('HAU: cannot make themselves a star host','update hosts set is_star_host=true where id=''f0000000-0000-0000-0000-0000000000a1''');
  perform t.rows('HAU: sees only their own conversation','select id from conversations',1);
  perform t.allowed('HAU: can reply to a guest as the host','insert into messages(conversation_id,sender_type,sender_id,body) values (''c0000000-0000-0000-0000-0000000000c1'',''host'',''d0000000-0000-0000-0000-0000000000a1'',''hi'')');
  perform t.denied('HAU: cannot post as a user','insert into messages(conversation_id,sender_type,sender_id,body) values (''c0000000-0000-0000-0000-0000000000c1'',''user'',''d0000000-0000-0000-0000-0000000000a1'',''hi'')');
  perform t.rows('HAU: sees reviews of their own listing (includes the review guest A wrote above)','select id from reviews',2);
  perform t.rows('HAU: sees only their own profile row','select id from profiles',1);
  perform t.rows('HAU: sees active promo campaigns','select id from promo_codes',2);
  perform t.allowed('HAU: can award a Great Guest on their own booking','insert into great_guest_awards(booking_guest_id,host_id) values (''91000000-0000-0000-0000-000000000001'',''f0000000-0000-0000-0000-0000000000a1'')');
  perform t.denied('HAU: cannot award a Great Guest on another host''s booking','insert into great_guest_awards(booking_guest_id,host_id) values (''92000000-0000-0000-0000-000000000001'',''f0000000-0000-0000-0000-0000000000a1'')');
  perform t.denied('HAU: cannot write ledger rows','insert into host_ledger(host_id,type,amount_paise,available_at) values (''f0000000-0000-0000-0000-0000000000a1'',''adjustment'',1,now())');
  perform t.denied('HAU: cannot insert a settlement','insert into settlements(host_id,period_end,amount_paise) values (''f0000000-0000-0000-0000-0000000000a1'',current_date,1)');
  perform t.rows('HAU: cannot read trivia answers','select id from trivia_questions',0);
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.rows('HBU: sees only their own booking','select id from bookings',1);
  perform t.rows('HBU: sees only their own ledger','select id from host_ledger',1);
  perform t.rows('HBU: cannot see host A''s ledger','select id from host_ledger where host_id=''f0000000-0000-0000-0000-0000000000a1''',0);
  perform t.rows('HBU: sees global rule and their own negotiated rule','select id from commission_rules',2);
  perform t.rows('HBU: sees their own accepted agreement','select id from host_commission_agreements',1);
  perform t.rows('HBU: sees live listings, not host A''s draft','select id from experiences',2);
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform t.rows('ADM: sees all bookings','select id from bookings',3);
  perform t.rows('ADM: sees all profiles','select id from profiles',8);
  perform t.rows('ADM: sees all roles','select user_id from user_roles',8);
  perform t.rows('ADM: reads webhook events','select id from webhook_events',1);
  perform t.rows('ADM: sees all host ledger rows','select id from host_ledger',2);
  perform t.rows('ADM: reads trivia answers','select id from trivia_questions',1);
  perform t.rows('ADM: reads the audit log table','select id from admin_audit_log',0);
  perform t.allowed('ADM: can edit reference data','update cities set name=''Mumbai X''');
  perform t.allowed('ADM: can create a city','insert into cities(name,slug,state,lat,lng) values (''Pune'',''pune'',''MH'',18.5,73.8)');
  perform t.allowed('ADM: can create a promo code','insert into promo_codes(code,title,type,starts_at,ends_at) values (''NEW'',''new'',''percent'',now(),now()+interval ''1 day'')');
  perform t.denied('ADM: cannot write payments from the client','insert into payments(booking_id,gateway_order_id,amount_paise) values (''b1000000-0000-0000-0000-000000000001'',''o'',1)');
  perform t.denied('ADM: cannot write ledger rows from the client','insert into host_ledger(host_id,type,amount_paise,available_at) values (''f0000000-0000-0000-0000-0000000000a1'',''adjustment'',1,now())');
  perform t.denied('ADM: cannot change a listing status from the client (use the review function)','update experiences set status=''paused'' where id=''e1000000-0000-0000-0000-000000000001''');
  perform t.denied('ADM: cannot grant roles from the client','insert into user_roles(user_id,role) values (''b0000000-0000-0000-0000-00000000000b'',''admin'')');
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000002');
  perform t.rows('FIN: sees all host ledger rows','select id from host_ledger',2);
  perform t.rows('FIN: sees all settlements','select id from settlements',2);
  perform t.rows('FIN: reads webhook events','select id from webhook_events',1);
  perform t.rows('FIN: sees all payments','select id from payments',2);
  perform t.rows('FIN: sees all agreements including drafts','select id from host_commission_agreements',3);
  perform t.rows('FIN: sees all commission rules','select id from commission_rules',2);
  perform t.rows('FIN: reads referrals','select id from referrals',1);
  perform t.rows('FIN: sees only their own profile','select id from profiles',1);
  perform t.denied('FIN: cannot edit reference data','update cities set name=''x''');
  perform t.denied('FIN: cannot create promo codes','insert into promo_codes(code,title,type,starts_at,ends_at) values (''F'',''x'',''percent'',now(),now())');
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  perform t.rows('SUP: sees all profiles','select id from profiles',8);
  perform t.rows('SUP: sees all bookings','select id from bookings',3);
  perform t.rows('SUP: sees all payments','select id from payments',2);
  perform t.rows('SUP: sees all tickets','select id from support_tickets',1);
  perform t.allowed('SUP: can resolve a ticket','update support_tickets set status=''resolved'' where id=''71000000-0000-0000-0000-000000000001''');
  perform t.rows('SUP: sees only ticket conversations','select id from conversations',1);
  perform t.rows('SUP: cannot read host ledger','select id from host_ledger',0);
  perform t.rows('SUP: cannot read webhook events','select id from webhook_events',0);
  perform t.rows('SUP: cannot read referrals','select id from referrals',0);
  perform t.denied('SUP: cannot edit reference data','update cities set name=''x''');
end $$;

do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('A: cannot see commission on their own bookings','select booking_id from booking_financials',0);
end $$;

do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.rows('B: cannot see commission on their own booking','select booking_id from booking_financials',0);
end $$;

do $$ begin
  perform t.as_user('c0000000-0000-0000-0000-00000000000c');
  perform t.rows('C: cannot see commission as a friend on a booking','select booking_id from booking_financials',0);
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.rows('HAU: sees commission only on their own two bookings','select booking_id from booking_financials',2);
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.rows('HBU: sees commission only on their own booking','select booking_id from booking_financials',1);
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000002');
  perform t.rows('FIN: sees all commission snapshots','select booking_id from booking_financials',3);
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform t.rows('ADM: sees all commission snapshots','select booking_id from booking_financials',3);
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  perform t.rows('SUP: support cannot see commission snapshots','select booking_id from booking_financials',0);
end $$;

do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('A: bookings no longer carry commission columns','select 1 from information_schema.columns where table_name=''bookings'' and column_name like ''commission%''',0);
  perform t.denied('A: cannot write commission snapshots','update booking_financials set commission_paise=0');
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.denied('HAU: host cannot change their commission snapshot','update booking_financials set commission_paise=0 where host_id=''f0000000-0000-0000-0000-0000000000a1''');
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform t.denied('ADM: admin cannot write commission snapshots from the client','update booking_financials set commission_paise=0');
end $$;

do $$ begin
  perform t.as_anon();
  perform t.rows('anon: storage: anon reads public avatars','select id from storage.objects where bucket_id=''avatars''',2);
  perform t.rows('anon: storage: anon reads listing photos','select id from storage.objects where bucket_id=''experience-photos''',2);
  perform t.rows('anon: storage: anon reads content assets','select id from storage.objects where bucket_id=''content-assets''',1);
  perform t.rows('anon: storage: anon cannot list KYC documents','select id from storage.objects where bucket_id=''host-kyc''',0);
  perform t.rows('anon: storage: anon cannot list invoices','select id from storage.objects where bucket_id=''invoices''',0);
  perform t.rows('anon: storage: anon cannot list chat attachments','select id from storage.objects where bucket_id=''chat-attachments''',0);
  perform t.denied('anon: storage: anon cannot upload','insert into storage.objects(bucket_id,name) values (''avatars'',''x/y.png'')');
end $$;

do $$ begin
  perform t.as_user('a0000000-0000-0000-0000-00000000000a');
  perform t.rows('A: storage: sees only their own KYC document','select id from storage.objects where bucket_id=''host-kyc''',1);
  perform t.rows('A: storage: sees only their own invoice','select id from storage.objects where bucket_id=''invoices''',1);
  perform t.rows('A: storage: sees their own data export','select id from storage.objects where bucket_id=''exports''',1);
  perform t.rows('A: storage: sees attachments of their two conversations','select id from storage.objects where bucket_id=''chat-attachments''',2);
  perform t.rows('A: storage: cannot see host agreements','select id from storage.objects where bucket_id=''agreements''',0);
  perform t.rows('A: storage: cannot see host statements','select id from storage.objects where bucket_id=''statements''',0);
  perform t.allowed('A: storage: can upload an avatar into their own folder','insert into storage.objects(bucket_id,name) values (''avatars'',''a0000000-0000-0000-0000-00000000000a/new.png'')');
  perform t.denied('A: storage: cannot upload an avatar into someone else folder','insert into storage.objects(bucket_id,name) values (''avatars'',''b0000000-0000-0000-0000-00000000000b/new.png'')');
  perform t.allowed('A: storage: can upload a KYC document into their own folder','insert into storage.objects(bucket_id,name) values (''host-kyc'',''a0000000-0000-0000-0000-00000000000a/pan.png'')');
  perform t.denied('A: storage: cannot upload a KYC document for someone else','insert into storage.objects(bucket_id,name) values (''host-kyc'',''b0000000-0000-0000-0000-00000000000b/pan.png'')');
  perform t.denied('A: storage: cannot overwrite a KYC document','update storage.objects set name=''a0000000-0000-0000-0000-00000000000a/swapped.png'' where bucket_id=''host-kyc''');
  perform t.denied('A: storage: cannot delete a KYC document','delete from storage.objects where bucket_id=''host-kyc''');
  perform t.denied('A: storage: cannot upload an agreement','insert into storage.objects(bucket_id,name) values (''agreements'',''f0000000-0000-0000-0000-0000000000a1/fake.pdf'')');
  perform t.denied('A: storage: cannot upload a statement','insert into storage.objects(bucket_id,name) values (''statements'',''f0000000-0000-0000-0000-0000000000a1/fake.pdf'')');
  perform t.denied('A: storage: cannot upload an invoice','insert into storage.objects(bucket_id,name) values (''invoices'',''a0000000-0000-0000-0000-00000000000a/fake.pdf'')');
  perform t.denied('A: storage: cannot upload a listing photo (not a host)','insert into storage.objects(bucket_id,name) values (''experience-photos'',''a0000000-0000-0000-0000-00000000000a/p.jpg'')');
  perform t.denied('A: storage: cannot upload content assets','insert into storage.objects(bucket_id,name) values (''content-assets'',''badges/evil.svg'')');
  perform t.allowed('A: storage: can attach a file to their own host chat','insert into storage.objects(bucket_id,name) values (''chat-attachments'',''c0000000-0000-0000-0000-0000000000c1/new.png'')');
  perform t.denied('A: storage: a folder that is not a uuid is refused','insert into storage.objects(bucket_id,name) values (''chat-attachments'',''not-a-uuid/new.png'')');
  perform t.allowed('A: storage: can upload a review photo into their folder','insert into storage.objects(bucket_id,name) values (''review-photos'',''a0000000-0000-0000-0000-00000000000a/r.jpg'')');
  perform t.denied('A: storage: cannot upload a review photo into someone else folder','insert into storage.objects(bucket_id,name) values (''review-photos'',''b0000000-0000-0000-0000-00000000000b/r.jpg'')');
end $$;

do $$ begin
  perform t.as_user('b0000000-0000-0000-0000-00000000000b');
  perform t.rows('B: storage: sees only their own KYC document','select id from storage.objects where bucket_id=''host-kyc''',1);
  perform t.rows('B: storage: cannot see anyone else chat attachments','select id from storage.objects where bucket_id=''chat-attachments''',0);
  perform t.rows('B: storage: cannot see exports of others','select id from storage.objects where bucket_id=''exports''',0);
  perform t.denied('B: storage: cannot attach to someone else conversation','insert into storage.objects(bucket_id,name) values (''chat-attachments'',''c0000000-0000-0000-0000-0000000000c1/evil.png'')');
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000a1');
  perform t.rows('HAU: storage: sees their own agreements','select id from storage.objects where bucket_id=''agreements''',1);
  perform t.rows('HAU: storage: sees their own statements','select id from storage.objects where bucket_id=''statements''',1);
  perform t.rows('HAU: storage: sees the attachments of their guest chat (incl. guest A new upload)','select id from storage.objects where bucket_id=''chat-attachments''',2);
  perform t.rows('HAU: storage: no KYC access from the host side','select id from storage.objects where bucket_id=''host-kyc''',0);
  perform t.allowed('HAU: storage: can upload a listing photo into their host folder','insert into storage.objects(bucket_id,name) values (''experience-photos'',''f0000000-0000-0000-0000-0000000000a1/new.jpg'')');
  perform t.denied('HAU: storage: cannot upload a listing photo into another host folder','insert into storage.objects(bucket_id,name) values (''experience-photos'',''f0000000-0000-0000-0000-0000000000b2/evil.jpg'')');
  perform t.denied('HAU: storage: cannot upload an agreement','insert into storage.objects(bucket_id,name) values (''agreements'',''f0000000-0000-0000-0000-0000000000a1/fake.pdf'')');
  perform t.denied('HAU: storage: cannot delete another host photo','delete from storage.objects where bucket_id=''experience-photos'' and name like ''f0000000-0000-0000-0000-0000000000b2/%''');
  perform t.allowed('HAU: storage: can delete their own listing photo','delete from storage.objects where bucket_id=''experience-photos'' and name like ''f0000000-0000-0000-0000-0000000000a1/%''');
end $$;

do $$ begin
  perform t.as_user('d0000000-0000-0000-0000-0000000000b2');
  perform t.rows('HBU: storage: sees only their own statements','select id from storage.objects where bucket_id=''statements''',1);
  perform t.rows('HBU: storage: sees only their own agreements','select id from storage.objects where bucket_id=''agreements''',1);
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000001');
  perform t.rows('ADM: storage: admin reads all KYC documents (3 incl. the one guest A uploaded above)','select id from storage.objects where bucket_id=''host-kyc''',3);
  perform t.rows('ADM: storage: admin reads all invoices','select id from storage.objects where bucket_id=''invoices''',2);
  perform t.rows('ADM: storage: admin reads all agreements','select id from storage.objects where bucket_id=''agreements''',2);
  perform t.rows('ADM: storage: admin cannot read user data exports','select id from storage.objects where bucket_id=''exports''',0);
  perform t.allowed('ADM: storage: admin can upload content assets','insert into storage.objects(bucket_id,name) values (''content-assets'',''badges/ok.svg'')');
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000002');
  perform t.rows('FIN: storage: finance reads all agreements','select id from storage.objects where bucket_id=''agreements''',2);
  perform t.rows('FIN: storage: finance reads all statements','select id from storage.objects where bucket_id=''statements''',2);
  perform t.rows('FIN: storage: finance cannot read KYC documents','select id from storage.objects where bucket_id=''host-kyc''',0);
  perform t.rows('FIN: storage: finance cannot read guest invoices','select id from storage.objects where bucket_id=''invoices''',0);
end $$;

do $$ begin
  perform t.as_user('e0000000-0000-0000-0000-000000000003');
  perform t.rows('SUP: storage: support reads KYC documents (3 incl. the new upload)','select id from storage.objects where bucket_id=''host-kyc''',3);
  perform t.rows('SUP: storage: support reads guest invoices','select id from storage.objects where bucket_id=''invoices''',2);
  perform t.rows('SUP: storage: support cannot read agreements','select id from storage.objects where bucket_id=''agreements''',0);
  perform t.rows('SUP: storage: support cannot read statements','select id from storage.objects where bucket_id=''statements''',0);
end $$;

-- ---- structural checks (run as the superuser)
insert into t.log select 'structure: every public table has RLS enabled',
  count(*) = 0, coalesce(string_agg(c.relname, ', '), 'none missing')
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;

insert into t.log select 'structure: anon has no write privileges anywhere',
  count(*) = 0, coalesce(string_agg(distinct table_name, ', '), 'none')
from information_schema.role_table_grants
where grantee = 'anon' and table_schema = 'public' and privilege_type <> 'SELECT';

insert into t.log select 'structure: clients have no write privileges on server-only tables',
  count(*) = 0, coalesce(string_agg(distinct table_name, ', '), 'none')
from information_schema.role_table_grants
where grantee = 'authenticated' and table_schema = 'public' and privilege_type in ('INSERT','UPDATE','DELETE')
  and table_name in ('payments','refunds','payment_shares','webhook_events','host_ledger','settlements',
    'disputes','reconciliation_runs','bookings','booking_guests','credit_ledger','xp_events','streaks',
    'user_roles','booking_financials','referrals','promo_entitlements','promo_redemptions','promo_host_optins','commission_rules',
    'commission_notices','host_commission_agreements','agreement_scopes','admin_audit_log','friendships',
    'friend_requests','trivia_attempts','guess_attempts','user_quest_progress',
    'data_export_requests','deletion_requests','experience_versions','listing_reviews','price_history',
    'star_host_progress','slot_discounts');

insert into t.log select 'structure: storage buckets are private except the five public ones',
  count(*) = 0, coalesce(string_agg(id, ', '), 'ok')
from storage.buckets where public and id not in ('avatars','experience-photos','review-photos','content-assets');

insert into t.log select 'structure: payouts table is gone', to_regclass('public.payouts') is null, 'dropped';

-- ---- summary
select count(*) filter (where ok) as passed, count(*) filter (where not ok) as failed from t.log;
select label, detail from t.log where not ok order by label;
