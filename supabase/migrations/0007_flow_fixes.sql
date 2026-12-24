-- =====================================================================
-- 0007_flow_fixes.sql  Backend pieces found missing in the app-flow review
-- Run after 0006_discovery.sql.
--
--  1. Sign-up: a trigger on auth.users creates the profile, the customer role and
--     notification settings; complete_onboarding() and my_session_state() tell the
--     app whether to show Profile setup (new user) or Home (returning user).
--  2. Blocking is enforced: friendships and requests end, direct chats close,
--     messages from blocked people are hidden, profiles hide each other.
--  3. Trip group chats ("Koli walk group"): members, open and close times.
--  4. Change date: reschedule_options() for the app, apply_reschedule() for the server.
--  5. SOS alerts: raise_sos(), update_sos_location(), mark_sos_safe().
--  6. Waitlist offers with a 30-minute seat hold.
--  7. Host side: session cancellation reasons, listing draft step, payout status,
--     review replies (editable for 48 hours).
--  8. Admin side: payout batches that need a second finance approval, and
--     broadcasts that cannot be scheduled in quiet hours.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Sign-up and onboarding
-- ---------------------------------------------------------------------
alter table profiles add column onboarded_at timestamptz;
update profiles set onboarded_at = created_at where onboarded_at is null;   -- existing users are onboarded

-- Supabase calls this for every new auth user (phone OTP sign-up).
create or replace function private.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
declare base text; uname text; n int := 0;
begin
  base := 'user' || substr(replace(new.id::text, '-', ''), 1, 8);
  uname := base;
  while exists (select 1 from public.profiles where username = uname) loop
    n := n + 1; uname := base || n::text;
  end loop;
  insert into public.profiles (id, full_name, username, phone_e164, email, referral_code)
  values (new.id, '', uname, new.phone, new.email, upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)))
  on conflict (id) do nothing;
  insert into public.user_roles (user_id, role) values (new.id, 'customer') on conflict do nothing;
  -- marketing (deal alerts, WhatsApp offers) stays off until the user says yes in Profile setup or Settings
  insert into public.notification_preferences (user_id, deals, whatsapp_offers) values (new.id, false, false) on conflict do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

-- Profile setup screen: name, interests, city and the "Trip reminders and deals" choice in one call.
create or replace function public.complete_onboarding(p_name text, p_interests text[], p_city uuid, p_deal_alerts boolean default false)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  if coalesce(length(btrim(p_name)), 0) < 1 or length(p_name) > 60 then raise exception 'name is required' using errcode = '22023'; end if;
  if cardinality(coalesce(p_interests, '{}')) > 12 then raise exception 'too many interests' using errcode = '22023'; end if;
  if p_interests is not null and exists (select 1 from unnest(p_interests) i where i not in (select id from public.categories)) then
    raise exception 'unknown interest' using errcode = '22023';
  end if;
  update public.profiles set full_name = btrim(p_name), interests = coalesce(p_interests, '{}'), home_city_id = p_city,
         onboarded_at = coalesce(onboarded_at, now()), updated_at = now()
  where id = auth.uid();
  insert into public.notification_preferences (user_id, deals) values (auth.uid(), coalesce(p_deal_alerts, false))
  on conflict (user_id) do update set deals = excluded.deals;
  -- record the choice (DPDP: consent must be specific and provable)
  insert into public.consents (user_id, key, granted, updated_at) values (auth.uid(), 'marketing', coalesce(p_deal_alerts, false), now())
  on conflict (user_id, key) do update set granted = excluded.granted, updated_at = now();
end $$;

-- After OTP the app calls this to pick the first screen.
create or replace function public.my_session_state()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'signed_in', auth.uid() is not null,
    'onboarded', coalesce((select p.onboarded_at is not null from public.profiles p where p.id = auth.uid()), false),
    'start_screen', case when auth.uid() is null then 'welcome'
                         when coalesce((select p.onboarded_at is null from public.profiles p where p.id = auth.uid()), true) then 'profile_setup'
                         else 'home' end,
    'roles', coalesce((select jsonb_agg(r.role order by r.role) from public.user_roles r where r.user_id = auth.uid()), '[]'::jsonb),
    'host_id', private.my_host_id())
$$;

-- ---------------------------------------------------------------------
-- 2. Blocking
-- ---------------------------------------------------------------------
create or replace function private.is_blocked_between(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select a is not null and b is not null and a <> b and exists (
    select 1 from public.blocks k
    where (k.blocker_id = a and k.blocked_id = b) or (k.blocker_id = b and k.blocked_id = a))
$$;

-- Blocking someone ends the friendship and any pending request between you.
create or replace function private.on_block()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  delete from public.friendships
  where (user_a = new.blocker_id and user_b = new.blocked_id) or (user_a = new.blocked_id and user_b = new.blocker_id);
  update public.friend_requests set status = 'cancelled'
  where status = 'pending'
    and ((from_user_id = new.blocker_id and to_user_id = new.blocked_id) or (from_user_id = new.blocked_id and to_user_id = new.blocker_id));
  return new;
end $$;
create trigger blocks_side_effects after insert on blocks for each row execute function private.on_block();
alter table blocks add constraint blocks_not_self check (blocker_id <> blocked_id);

-- Profiles of people on either side of a block are hidden from each other.
create or replace view public.public_profiles with (security_invoker = false) as
  select p.id, p.full_name, p.username, p.avatar_url, p.about, p.home_city_id, p.level_id,
         case when p.show_on_leaderboards then p.xp end as xp
  from public.profiles p
  where not p.is_deleted and not private.is_blocked_between(auth.uid(), p.id);

-- ---------------------------------------------------------------------
-- 3. Trip group chats
-- ---------------------------------------------------------------------
create type conversation_kind as enum ('direct','support','trip_group');
alter table conversations
  add column kind conversation_kind not null default 'direct',
  add column slot_id uuid references slots(id),
  add column title text,
  add column opens_at timestamptz,
  add column closes_at timestamptz,
  alter column user_id drop not null;
update conversations set kind = 'support' where ticket_id is not null;
alter table conversations
  add constraint conversation_kind_shape check (
    (kind = 'direct' and user_id is not null and host_id is not null)
    or (kind = 'support' and user_id is not null and ticket_id is not null)
    or (kind = 'trip_group' and slot_id is not null and opens_at is not null and closes_at > opens_at));
-- Code written before 0007 creates support chats without a kind: infer it.
create or replace function private.conversation_kind_default()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.ticket_id is not null and new.kind = 'direct' then new.kind := 'support'; end if;
  return new;
end $$;
create trigger conversations_kind_default before insert on conversations for each row execute function private.conversation_kind_default();
create unique index one_group_per_slot on conversations (slot_id) where kind = 'trip_group';

create table conversation_members (
  conversation_id uuid not null references conversations(id) on delete cascade,
  user_id uuid not null references profiles(id) on delete cascade,
  muted boolean not null default false,
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  primary key (conversation_id, user_id)
);

create or replace function private.is_conversation_member(c uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.conversation_members m where m.conversation_id = c and m.user_id = auth.uid() and m.left_at is null)
$$;

create or replace function private.can_see_conversation(c uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations v
    where v.id = c
      and (v.user_id = auth.uid()
           or v.host_id = private.my_host_id()
           or (v.ticket_id is not null and private.is_support())
           or (v.kind = 'trip_group' and private.is_conversation_member(v.id)))
  )
$$;

-- Who may post, as what. Group chats accept posts only while open.
create or replace function private.message_sender_ok(c uuid, st public.message_sender_type)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations v
    where v.id = c
      and ((v.kind = 'direct' and st = 'user' and v.user_id = auth.uid())
        or (v.kind = 'direct' and st = 'host' and v.host_id = private.my_host_id())
        or (v.kind = 'support' and st = 'user' and v.user_id = auth.uid())
        or (v.kind = 'support' and st = 'agent' and private.is_support())
        or (v.kind = 'trip_group' and now() >= v.opens_at and now() < v.closes_at
            and ((st = 'user' and private.is_conversation_member(v.id))
              or (st = 'host' and v.host_id = private.my_host_id()))))
  )
$$;

-- In a direct chat, nobody can write across a block.
create or replace function private.direct_chat_blocked(c uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations v join public.hosts h on h.id = v.host_id
    where v.id = c and v.kind = 'direct' and private.is_blocked_between(v.user_id, h.user_id))
$$;

drop policy conversations_read on conversations;
create policy conversations_read on conversations for select to authenticated using (private.can_see_conversation(id));
drop policy messages_read on messages;
create policy messages_read on messages for select to authenticated
  using (private.can_see_conversation(conversation_id) and not private.is_blocked_between(auth.uid(), sender_id));
drop policy messages_insert on messages;
create policy messages_insert on messages for insert to authenticated
  with check (sender_id = auth.uid() and private.message_sender_ok(conversation_id, sender_type)
              and not private.direct_chat_blocked(conversation_id));

alter table conversation_members enable row level security;
revoke all on conversation_members from anon, authenticated;
grant select on conversation_members to authenticated;
grant update (muted) on conversation_members to authenticated;
create policy members_read on conversation_members for select to authenticated using (private.can_see_conversation(conversation_id));
create policy members_mute on conversation_members for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Server job: open a group the evening before (6 pm IST), close it a day after the slot ends.
create or replace function private.ensure_trip_group(p_slot uuid)
returns uuid language plpgsql security definer set search_path = '' as $$
declare s record; cid uuid;
begin
  select sl.id, sl.starts_at, sl.ends_at, e.host_id, e.title into s
  from public.slots sl join public.experiences e on e.id = sl.experience_id where sl.id = p_slot;
  if not found then return null; end if;
  insert into public.conversations (kind, slot_id, host_id, title, opens_at, closes_at)
  values ('trip_group', s.id, s.host_id, s.title || ' group',
          ((s.starts_at at time zone 'Asia/Kolkata')::date - 1 + time '18:00') at time zone 'Asia/Kolkata', s.ends_at + interval '1 day')
  on conflict (slot_id) where kind = 'trip_group' do nothing;
  select id into cid from public.conversations where slot_id = s.id and kind = 'trip_group';
  insert into public.conversation_members (conversation_id, user_id)
  select cid, g.uid from (
    select b.user_id uid from public.bookings b where b.slot_id = s.id and b.status in ('confirmed','completed')
    union
    select bg.user_id from public.booking_guests bg join public.bookings b on b.id = bg.booking_id
    where b.slot_id = s.id and b.status in ('confirmed','completed') and bg.user_id is not null) g
  on conflict do nothing;
  return cid;
end $$;

-- ---------------------------------------------------------------------
-- 4. Change date (reschedule)
-- ---------------------------------------------------------------------
create table booking_changes (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references bookings(id) on delete cascade,
  from_slot_id uuid not null references slots(id),
  to_slot_id uuid not null references slots(id),
  price_diff_paise integer not null,          -- positive: guest pays more; negative: refunded
  changed_by uuid references profiles(id),
  created_at timestamptz not null default now()
);
create index booking_changes_booking_idx on booking_changes (booking_id);
insert into app_config (key, value) values ('max_date_changes_per_booking', '2') on conflict (key) do nothing;

create or replace function private.slot_seat_price(p_slot uuid)
returns integer language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select min(sd.deal_price_paise) from public.slot_discounts sd where sd.slot_id = p_slot and sd.is_active and now() between sd.starts_at and sd.ends_at),
    (select e.price_paise from public.slots s join public.experiences e on e.id = s.experience_id where s.id = p_slot))
$$;

-- For the Change date screen: open sessions of the same experience with room for the whole booking.
create or replace function public.reschedule_options(p_booking uuid)
returns table (slot_id uuid, starts_at timestamptz, seats_left integer, seat_price_paise integer, price_diff_paise integer)
language plpgsql stable security definer set search_path = '' as $$
declare b record;
begin
  select bk.*, s.starts_at cur_start, e.cancellation_hours into b
  from public.bookings bk join public.slots s on s.id = bk.slot_id join public.experiences e on e.id = bk.experience_id
  where bk.id = p_booking;
  if not found or b.user_id <> auth.uid() then raise exception 'not your booking' using errcode = '42501'; end if;
  if b.status <> 'confirmed' or now() > b.cur_start - make_interval(hours => b.cancellation_hours)
     or (select count(*) from public.booking_changes c where c.booking_id = p_booking)
        >= coalesce((select (value #>> '{}')::int from public.app_config where key = 'max_date_changes_per_booking'), 2) then
    return;   -- no free change possible: the screen shows "Contact the host"
  end if;
  return query
    select s.id, s.starts_at, (s.capacity - s.seats_booked - s.seats_held)::int,
           private.slot_seat_price(s.id), (private.slot_seat_price(s.id) - b.seat_price_paise) * b.guests
    from public.slots s
    where s.experience_id = b.experience_id and s.id <> b.slot_id and s.status = 'open'
      and s.starts_at > now() + interval '2 hours' and s.capacity - s.seats_booked - s.seats_held >= b.guests
    order by s.starts_at
    limit 20;
end $$;

-- Server only (Edge Function "change-date"): moves the seats in one transaction. The function
-- then charges or refunds price_diff_paise through Razorpay and writes the ledger.
create or replace function private.apply_reschedule(p_booking uuid, p_slot uuid, p_actor uuid)
returns integer language plpgsql security definer set search_path = '' as $$
declare b public.bookings; n public.slots; o public.slots; diff integer;
begin
  select * into b from public.bookings where id = p_booking for update;
  if not found or b.status <> 'confirmed' then raise exception 'booking cannot be changed' using errcode = '22023'; end if;
  if p_slot = b.slot_id then raise exception 'same session' using errcode = '22023'; end if;
  -- lock both sessions in a fixed order so two changes can't deadlock
  perform 1 from public.slots where id in (b.slot_id, p_slot) order by id for update;
  select * into o from public.slots where id = b.slot_id;
  select * into n from public.slots where id = p_slot;
  if n.experience_id <> b.experience_id or n.status <> 'open' or n.starts_at <= now() then
    raise exception 'session not available' using errcode = '22023';
  end if;
  if n.capacity - n.seats_booked - n.seats_held < b.guests then raise exception 'not enough seats' using errcode = '22023'; end if;
  diff := (private.slot_seat_price(p_slot) - b.seat_price_paise) * b.guests;
  update public.slots set seats_booked = seats_booked - b.guests where id = o.id;
  update public.slots set seats_booked = seats_booked + b.guests where id = n.id;
  update public.bookings set slot_id = p_slot, updated_at = now() where id = p_booking;
  insert into public.booking_changes (booking_id, from_slot_id, to_slot_id, price_diff_paise, changed_by)
  values (p_booking, o.id, n.id, diff, p_actor);
  return diff;
end $$;

alter table booking_changes enable row level security;
revoke all on booking_changes from anon, authenticated;
grant select on booking_changes to authenticated;
create policy booking_changes_read on booking_changes for select to authenticated using (private.can_see_booking(booking_id));

-- ---------------------------------------------------------------------
-- 5. SOS alerts
-- ---------------------------------------------------------------------
create type sos_status as enum ('open','safe','closed');
create table sos_alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  booking_id uuid references bookings(id),
  lat numeric, lng numeric, accuracy_m integer,
  notify_contacts boolean not null default true,
  notify_team boolean not null default true,
  share_until timestamptz not null default now() + interval '2 hours',
  status sos_status not null default 'open',
  ticket_id uuid references support_tickets(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references profiles(id)
);
create index sos_open_idx on sos_alerts (status, created_at) where status = 'open';

-- The app calls this; an Edge Function picks up new rows and sends the SMS to emergency contacts.
create or replace function public.raise_sos(p_booking uuid, p_lat numeric, p_lng numeric, p_accuracy integer default null,
                                            p_notify_contacts boolean default true, p_notify_team boolean default true)
returns uuid language plpgsql security definer set search_path = '' as $$
declare aid uuid; tid uuid;
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  if p_booking is not null and not private.can_see_booking(p_booking) then raise exception 'not your booking' using errcode = '42501'; end if;
  if (select count(*) from public.sos_alerts where user_id = auth.uid() and created_at > now() - interval '10 minutes') >= 3 then
    raise exception 'too many alerts, call 112' using errcode = '54000';
  end if;
  if p_notify_team then
    insert into public.support_tickets (user_id, booking_id, topic, priority) values (auth.uid(), p_booking, 'SOS alert', 'safety') returning id into tid;
  end if;
  insert into public.sos_alerts (user_id, booking_id, lat, lng, accuracy_m, notify_contacts, notify_team, ticket_id)
  values (auth.uid(), p_booking, p_lat, p_lng, p_accuracy, p_notify_contacts, p_notify_team, tid) returning id into aid;
  return aid;
end $$;

create or replace function public.update_sos_location(p_alert uuid, p_lat numeric, p_lng numeric, p_accuracy integer default null)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.sos_alerts set lat = p_lat, lng = p_lng, accuracy_m = p_accuracy, updated_at = now()
  where id = p_alert and user_id = auth.uid() and status = 'open' and now() < share_until;
  if not found then raise exception 'alert is closed' using errcode = '22023'; end if;
end $$;

create or replace function public.mark_sos_safe(p_alert uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.sos_alerts set status = 'safe', share_until = now(), resolved_at = now(), resolved_by = auth.uid(), updated_at = now()
  where id = p_alert and (user_id = auth.uid() or private.is_support()) and status = 'open';
  if not found then raise exception 'no open alert' using errcode = '22023'; end if;
end $$;

alter table sos_alerts enable row level security;
revoke all on sos_alerts from anon, authenticated;
grant select on sos_alerts to authenticated;
create policy sos_read on sos_alerts for select to authenticated using (user_id = auth.uid() or private.is_support());

-- ---------------------------------------------------------------------
-- 6. Waitlist offers
-- ---------------------------------------------------------------------
create type waitlist_status as enum ('waiting','offered','booked','expired','left');
alter table waitlist
  add column status waitlist_status not null default 'waiting',
  add column offer_expires_at timestamptz,
  add constraint waitlist_one_per_slot unique (slot_id, user_id),
  add constraint waitlist_seats check (seats between 1 and 12);

-- Server job, run when seats free up: offer them in order of joining, holding them for 30 minutes.
create or replace function private.offer_waitlist_seats(p_slot uuid)
returns integer language plpgsql security definer set search_path = '' as $$
declare free int; w record; n int := 0;
begin
  -- expire old offers first and give their seats back
  update public.slots s set seats_held = greatest(s.seats_held - x.seats, 0)
  from (select slot_id, sum(seats) seats from public.waitlist where slot_id = p_slot and status = 'offered' and offer_expires_at < now() group by slot_id) x
  where s.id = x.slot_id;
  update public.waitlist set status = 'expired' where slot_id = p_slot and status = 'offered' and offer_expires_at < now();
  select capacity - seats_booked - seats_held into free from public.slots where id = p_slot and status in ('open','full') for update;
  if free is null or free <= 0 then return 0; end if;
  for w in select * from public.waitlist where slot_id = p_slot and status = 'waiting' order by created_at loop
    exit when free <= 0;
    continue when w.seats > free;
    update public.waitlist set status = 'offered', notified_at = now(), offer_expires_at = now() + interval '30 minutes' where id = w.id;
    update public.slots set seats_held = seats_held + w.seats where id = p_slot;
    free := free - w.seats; n := n + 1;
  end loop;
  return n;
end $$;

-- the user may only add themselves as 'waiting'; they may leave (delete) their own entry
revoke insert on waitlist from authenticated;
grant insert (slot_id, user_id, seats) on waitlist to authenticated;

-- ---------------------------------------------------------------------
-- 7. Host side
-- ---------------------------------------------------------------------
create type host_payout_status as enum ('not_started','pending','active','action_needed');
alter table hosts add column payout_status host_payout_status not null default 'not_started';
update hosts set payout_status = 'active' where payout_account_ref is not null;

alter table slots
  add column cancelled_at timestamptz,
  add column cancel_reason text,
  add column cancellation_excused boolean not null default false;   -- set by admin for an official weather warning

alter table experiences add column draft_step smallint not null default 1 check (draft_step between 1 and 4);
grant update (draft_step) on experiences to authenticated;   -- row policy still limits it to the host's own drafts

-- One public reply per review; the host can edit it for 48 hours after first posting.
create or replace function public.host_reply_review(p_review uuid, p_reply text)
returns void language plpgsql security definer set search_path = '' as $$
declare r record;
begin
  select rv.id, rv.host_replied_at, e.host_id into r
  from public.reviews rv join public.experiences e on e.id = rv.experience_id where rv.id = p_review;
  if not found or r.host_id is distinct from private.my_host_id() then raise exception 'not your review' using errcode = '42501'; end if;
  if coalesce(length(btrim(p_reply)), 0) = 0 or length(p_reply) > 1000 then raise exception 'reply must be 1 to 1000 characters' using errcode = '22023'; end if;
  if r.host_replied_at is not null and r.host_replied_at < now() - interval '48 hours' then
    raise exception 'replies can be edited for 48 hours' using errcode = '42501';
  end if;
  update public.reviews set host_reply = btrim(p_reply), host_replied_at = coalesce(host_replied_at, now()), updated_at = now() where id = p_review;
end $$;

-- ---------------------------------------------------------------------
-- 8. Admin side
-- ---------------------------------------------------------------------
create type payout_batch_status as enum ('draft','approved','sent');
create table payout_batches (
  id uuid primary key default gen_random_uuid(),
  period_end date not null unique,
  status payout_batch_status not null default 'draft',
  prepared_by uuid not null references profiles(id),
  approved_by uuid references profiles(id),
  approved_at timestamptz,
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  constraint four_eyes check (approved_by is null or approved_by <> prepared_by)
);
alter table settlements add column batch_id uuid references payout_batches(id);

-- A second finance person approves; the server then sends the Razorpay Route transfers.
create or replace function public.approve_payout_batch(p_batch uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare b public.payout_batches;
begin
  if not private.is_finance() then raise exception 'finance only' using errcode = '42501'; end if;
  select * into b from public.payout_batches where id = p_batch for update;
  if not found or b.status <> 'draft' then raise exception 'batch is not waiting for approval' using errcode = '22023'; end if;
  if b.prepared_by = auth.uid() then raise exception 'a second person must approve' using errcode = '42501'; end if;
  update public.payout_batches set status = 'approved', approved_by = auth.uid(), approved_at = now() where id = p_batch;
  insert into public.admin_audit_log (admin_id, action, target_type, target_id, before, after)
  values (auth.uid(), 'approve_payout_batch', 'payout_batch', p_batch::text, jsonb_build_object('status', 'draft'),
          jsonb_build_object('status', 'approved', 'period_end', b.period_end));
end $$;

alter table payout_batches enable row level security;
revoke all on payout_batches from anon, authenticated;
grant select on payout_batches to authenticated;
create policy payout_batches_read on payout_batches for select to authenticated using (private.is_finance());

create type broadcast_channel as enum ('push','whatsapp','email');
create type broadcast_status as enum ('draft','scheduled','sent','cancelled');
create table broadcasts (
  id uuid primary key default gen_random_uuid(),
  city_id uuid references cities(id),
  title text not null check (length(title) <= 60),
  body text not null check (length(body) <= 200),
  channel broadcast_channel not null default 'push',
  segment jsonb not null default '{}',          -- {"interests":["treks"],"no_booking_days":14}
  open_target text,                              -- deals | collection:<id>
  scheduled_at timestamptz not null,
  status broadcast_status not null default 'draft',
  reach integer, opened integer, bookings integer,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  -- no marketing between 9 pm and 9 am India time
  constraint broadcast_quiet_hours check (extract(hour from scheduled_at at time zone 'Asia/Kolkata') between 9 and 20)
);
alter table broadcasts enable row level security;
revoke all on broadcasts from anon, authenticated;
grant select, insert, update, delete on broadcasts to authenticated;
create policy broadcasts_read on broadcasts for select to authenticated using (private.is_staff());
create policy broadcasts_admin_ins on broadcasts for insert to authenticated with check (private.is_admin());
create policy broadcasts_admin_upd on broadcasts for update to authenticated using (private.is_admin()) with check (private.is_admin());
create policy broadcasts_admin_del on broadcasts for delete to authenticated using (private.is_admin() and status in ('draft','scheduled'));

-- Who a broadcast reaches: only people who left deal alerts on (server use).
create or replace function private.broadcast_audience(p_broadcast uuid)
returns table (user_id uuid) language sql stable security definer set search_path = '' as $$
  select p.id
  from public.broadcasts b
  join public.profiles p on not p.is_deleted and (b.city_id is null or p.home_city_id = b.city_id)
  join public.notification_preferences np on np.user_id = p.id and np.deals
  where b.id = p_broadcast
    and (b.segment -> 'interests' is null or p.interests && array(select jsonb_array_elements_text(b.segment -> 'interests')))
    and (b.segment ->> 'no_booking_days' is null or not exists (
          select 1 from public.bookings bk where bk.user_id = p.id
          and bk.created_at > now() - make_interval(days => (b.segment ->> 'no_booking_days')::int)))
$$;

-- ---------------------------------------------------------------------
-- Function access
-- ---------------------------------------------------------------------
revoke all on function public.complete_onboarding(text, text[], uuid, boolean), public.my_session_state(),
  public.reschedule_options(uuid), public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean),
  public.update_sos_location(uuid, numeric, numeric, integer), public.mark_sos_safe(uuid),
  public.host_reply_review(uuid, text), public.approve_payout_batch(uuid) from public, anon;
grant execute on function public.complete_onboarding(text, text[], uuid, boolean), public.my_session_state(),
  public.reschedule_options(uuid), public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean),
  public.update_sos_location(uuid, numeric, numeric, integer), public.mark_sos_safe(uuid),
  public.host_reply_review(uuid, text), public.approve_payout_batch(uuid) to authenticated;
grant execute on function public.my_session_state() to anon;
-- server-only helpers: never callable from the app
revoke all on function private.apply_reschedule(uuid, uuid, uuid), private.offer_waitlist_seats(uuid),
  private.ensure_trip_group(uuid), private.broadcast_audience(uuid), private.handle_new_user() from public, anon, authenticated;
grant execute on function private.is_blocked_between(uuid, uuid), private.is_conversation_member(uuid),
  private.direct_chat_blocked(uuid), private.slot_seat_price(uuid) to anon, authenticated;

-- safety net
do $$ declare t text; begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity loop
    raise exception 'RLS is off on public.%', t;
  end loop;
end $$;
