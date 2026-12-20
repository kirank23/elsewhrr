-- 0010: hosts decide whether guests can cancel or change the date.
-- NOT RUN YET: there was no Postgres on the machine it was written on. Run it
-- after 0009 on a throwaway database before using it.

alter table public.experiences
  add column allow_cancellation boolean not null default true,
  add column allow_date_change boolean not null default true;
grant insert (allow_cancellation, allow_date_change), update (allow_cancellation, allow_date_change)
  on public.experiences to authenticated;

-- The rules when they booked. create-booking copies all three from the listing.
alter table public.bookings
  add column cancellation_hours integer not null default 24,
  add column allow_cancellation boolean not null default true,
  add column allow_date_change boolean not null default true;
update public.bookings b set cancellation_hours = e.cancellation_hours from public.experiences e where e.id = b.experience_id;

-- cancel-booking must check this for confirmed bookings, also when guests are
-- removed. Not for seats on hold, host cancellations or account deletion.
create or replace function private.can_cancel(p_booking uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select b.allow_cancellation and now() <= s.starts_at - make_interval(hours => b.cancellation_hours)
  from public.bookings b join public.slots s on s.id = b.slot_id where b.id = p_booking
$$;
create or replace function private.can_move(p_booking uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select b.allow_date_change and now() <= s.starts_at - make_interval(hours => b.cancellation_hours)
  from public.bookings b join public.slots s on s.id = b.slot_id where b.id = p_booking
$$;
revoke all on function private.can_cancel(uuid), private.can_move(uuid) from public, anon, authenticated;

-- As in 0007, with the host's choice and the booking's own rule. The change-date
-- Edge Function must also check can_move when a guest asks; host moves don't.
create or replace function public.reschedule_options(p_booking uuid)
returns table (slot_id uuid, starts_at timestamptz, seats_left integer, seat_price_paise integer, price_diff_paise integer)
language plpgsql stable security definer set search_path = '' as $$
declare b record;
begin
  select bk.* into b from public.bookings bk
  where bk.id = p_booking;
  if not found or b.user_id <> auth.uid() then raise exception 'not your booking' using errcode = '42501'; end if;
  if b.status <> 'confirmed' or not private.can_move(p_booking)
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
