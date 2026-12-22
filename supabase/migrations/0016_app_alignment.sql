-- 0016: what the app stores that 0001 to 0015 didn't have yet.
--
-- Left out on purpose, because this schema keeps them elsewhere:
--   commission on bookings  -> booking_financials (guests must never see it)
--   payouts                 -> host_ledger, settlements and payout_batches

-- ---------- 1. Listings: safety notes and the rain plan ----------
alter table public.experiences
  add column safety_notes text,
  add column solo_safety_notes text,          -- for women and solo guests
  add column rain_plan text;
grant insert (safety_notes, solo_safety_notes, rain_plan), update (safety_notes, solo_safety_notes, rain_plan)
  on public.experiences to authenticated;     -- row policies still limit it to the host's own drafts

-- ---------- 2. Trip day: where the host is ----------
create type host_live_status as enum ('on_the_way', 'running_late', 'at_meeting_point');
alter table public.slots
  add column host_status host_live_status,
  add column host_status_at timestamptz;

create or replace function public.set_host_status(p_slot uuid, p_status host_live_status)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.slots s set host_status = p_status, host_status_at = now()
  where s.id = p_slot and private.owns_experience(s.experience_id) and s.status in ('open', 'full')
    and now() >= s.starts_at - interval '3 hours' and now() < s.ends_at;
  if not found then raise exception 'not your session, or more than 3 hours before it starts' using errcode = '42501'; end if;
end $$;
revoke all on function public.set_host_status(uuid, host_live_status) from public, anon;
grant execute on function public.set_host_status(uuid, host_live_status) to authenticated;

-- ---------- 3. Bookings: they asked for a WhatsApp reminder ----------
alter table public.bookings add column whatsapp_reminder boolean not null default false;

-- ---------- 4. Date changes: waiting for payment, or offered by the host ----------
alter table public.booking_changes
  add column by_host boolean not null default false,
  add column payment_id uuid references public.payments(id),
  add column hold_expires_at timestamptz,     -- unpaid, or the host's offer is open, until then
  add column applied_at timestamptz;          -- null until the booking has really moved
update public.booking_changes set applied_at = created_at;
create index booking_changes_payment_idx on public.booking_changes (payment_id);

-- As in 0010, but only moves that happened and that the guest asked for use up a change.
create or replace function public.reschedule_options(p_booking uuid)
returns table (slot_id uuid, starts_at timestamptz, seats_left integer, seat_price_paise integer, price_diff_paise integer)
language plpgsql stable security definer set search_path = '' as $$
declare b record;
begin
  select bk.* into b from public.bookings bk
  where bk.id = p_booking;
  if not found or b.user_id <> auth.uid() then raise exception 'not your booking' using errcode = '42501'; end if;
  if b.status <> 'confirmed' or not private.can_move(p_booking)
     or (select count(*) from public.booking_changes c where c.booking_id = p_booking and c.applied_at is not null and not c.by_host)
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

-- As in 0007, noting who moved it and when.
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
  insert into public.booking_changes (booking_id, from_slot_id, to_slot_id, price_diff_paise, changed_by, by_host, applied_at)
  values (p_booking, o.id, n.id, diff, p_actor,
          exists (select 1 from public.hosts h where h.id = b.host_id and h.user_id = p_actor), now());
  return diff;
end $$;

-- ---------- 5. Chats: read up to here ----------
alter table public.conversation_members add column last_read_at timestamptz;
grant update (last_read_at) on public.conversation_members to authenticated;   -- own row only (members_mute)

-- ---------- 6. SOS: which contacts to tell ----------
alter table public.sos_alerts add column contact_ids uuid[] not null default '{}';
drop function public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean);
create or replace function public.raise_sos(p_booking uuid, p_lat numeric, p_lng numeric, p_accuracy integer default null,
                                            p_notify_contacts boolean default true, p_notify_team boolean default true,
                                            p_contacts uuid[] default '{}')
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
  insert into public.sos_alerts (user_id, booking_id, lat, lng, accuracy_m, notify_contacts, notify_team, ticket_id, contact_ids)
  values (auth.uid(), p_booking, p_lat, p_lng, p_accuracy, p_notify_contacts, p_notify_team, tid,
          -- only the person's own contacts
          coalesce((select array_agg(c.id) from public.emergency_contacts c where c.user_id = auth.uid() and c.id = any (p_contacts)), '{}')) returning id into aid;
  return aid;
end $$;
revoke all on function public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean, uuid[]) from public, anon;
grant execute on function public.raise_sos(uuid, numeric, numeric, integer, boolean, boolean, uuid[]) to authenticated;

-- ---------- 7. Admin: payment problems and the weekend drop ----------
create type payment_issue_kind as enum ('refund_failed', 'dispute', 'late_payment', 'ledger_mismatch');
create type payment_issue_status as enum ('open', 'waiting', 'resolved');
create table public.payment_issues (
  id uuid primary key default gen_random_uuid(),
  kind payment_issue_kind not null,
  booking_id uuid references public.bookings(id),
  refund_id uuid references public.refunds(id),
  title text not null,
  amount_paise integer not null,
  detail text not null,
  respond_by timestamptz,
  status payment_issue_status not null default 'open',
  resolution text,
  resolved_by uuid references public.profiles(id),
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);
create index payment_issues_booking_idx on public.payment_issues (booking_id);
create index payment_issues_refund_idx on public.payment_issues (refund_id);
create index payment_issues_open_idx on public.payment_issues (created_at) where status <> 'resolved';
alter table public.payment_issues enable row level security;
revoke all on public.payment_issues from anon, authenticated;
grant select on public.payment_issues to authenticated;      -- written by the server only
create policy payment_issues_read on public.payment_issues for select to authenticated using (private.is_finance());

create table public.weekend_drops (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id),
  title text not null,
  body text not null,
  deep_link text not null,
  category_ids text[] not null default '{}',
  skip_recent_bookers boolean not null default false,
  send_at timestamptz not null,
  sent_at timestamptz,                        -- set by the server, with recipients
  recipients integer,
  created_by uuid references public.profiles(id) default auth.uid(),
  created_at timestamptz not null default now()
);
create index weekend_drops_city_idx on public.weekend_drops (city_id, send_at);
alter table public.weekend_drops enable row level security;
revoke all on public.weekend_drops from anon, authenticated;
grant select, delete on public.weekend_drops to authenticated;
grant insert (city_id, title, body, deep_link, category_ids, skip_recent_bookers, send_at) on public.weekend_drops to authenticated;
create policy weekend_drops_read on public.weekend_drops for select to authenticated using (private.is_staff());
create policy weekend_drops_insert on public.weekend_drops for insert to authenticated with check (private.is_admin());
create policy weekend_drops_delete on public.weekend_drops for delete to authenticated using (private.is_admin() and sent_at is null);
