-- 0014_referral_codes.sql
-- A new guest enters a friend's code once, before their first booking, and gets the
-- reward as credit straight away. The friend gets theirs when that guest is checked in
-- on their first trip. Amounts live in app_config, never in the app.
create schema if not exists private;

insert into app_config (key, value) values
  ('referral_reward_paise', '20000'),
  ('referral_credit_days', '90')
on conflict (key) do nothing;

alter table referrals add column if not exists blocked_reason text;

-- One friend's code per person, ever. This also settles two taps at once.
create unique index if not exists referrals_one_per_invitee on referrals (invitee_id) where invitee_id is not null;

create or replace function private.referral_config(p_key text, p_default integer)
returns integer language sql stable security definer set search_path = '' as $$
  select coalesce((select (value #>> '{}')::integer from public.app_config where key = p_key), p_default)
$$;

-- New means no paid booking and no trip. XP is checked too, because old bookings are deleted.
create or replace function private.is_new_guest(p_user uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select not exists (select 1 from public.bookings where user_id = p_user and status in ('confirmed','completed','awaiting_friends'))
     and not exists (select 1 from public.booking_guests where user_id = p_user and status = 'checked_in')
     and not exists (select 1 from public.xp_events where user_id = p_user and source = 'check_in')
$$;

-- "Have a friend's code?": whether to ask, and who they joined with.
create or replace function public.my_referral_state()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'can_redeem', auth.uid() is not null and r.id is null and private.is_new_guest(auth.uid()),
    'joined_with', split_part(p.full_name, ' ', 1),
    'reward_paise', r.reward_paise)
  from (select 1) one
  left join public.referrals r on r.invitee_id = auth.uid()
  left join public.profiles p on p.id = r.referrer_id
$$;

create or replace function public.redeem_referral_code(p_code text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  code text := upper(btrim(coalesce(p_code, '')));
  friend public.profiles;
  reward integer := private.referral_config('referral_reward_paise', 20000);
begin
  if me is null then raise exception 'sign in first' using errcode = '42501'; end if;
  -- one attempt at a time per person
  perform 1 from public.profiles where id = me for update;
  if exists (select 1 from public.referrals where invitee_id = me) then
    raise exception 'code already used' using errcode = '22023', hint = 'referral_used';
  end if;
  if not private.is_new_guest(me) then
    raise exception 'only before the first booking' using errcode = '22023', hint = 'referral_not_new';
  end if;
  select * into friend from public.profiles where upper(referral_code) = code and not is_deleted;
  if friend.id = me then
    raise exception 'that is your own code' using errcode = '22023', hint = 'referral_own';
  end if;
  if friend.id is null or exists (
       select 1 from public.blocks b
       where (b.blocker_id = me and b.blocked_id = friend.id) or (b.blocker_id = friend.id and b.blocked_id = me)) then
    raise exception 'unknown code' using errcode = '22023', hint = 'referral_unknown';
  end if;

  insert into public.referrals (referrer_id, invitee_id, status, reward_paise) values (friend.id, me, 'joined', reward);
  insert into public.credit_ledger (user_id, amount_paise, reason, note, expires_at)
  values (me, reward, 'referral', split_part(friend.full_name, ' ', 1) || '''s invite code',
          now() + make_interval(days => private.referral_config('referral_credit_days', 90)));
  insert into public.notifications (user_id, type, title, body, deep_link)
  values (friend.id, 'friend', 'A friend joined with your code', 'You get your reward after their first trip.', '/social/invite');
  return jsonb_build_object('reward_paise', reward, 'joined_with', split_part(friend.full_name, ' ', 1));
end $$;

-- The friend's side, paid once by the invitee's first check-in.
create or replace function private.reward_referrer()
returns trigger language plpgsql security definer set search_path = '' as $$
declare r public.referrals;
begin
  if new.user_id is null or new.status <> 'checked_in' or old.status = 'checked_in' then return new; end if;
  update public.referrals set status = 'rewarded'
  where invitee_id = new.user_id and status = 'joined' and blocked_reason is null returning * into r;
  if not found then return new; end if;
  insert into public.credit_ledger (user_id, amount_paise, reason, expires_at)
  values (r.referrer_id, r.reward_paise, 'referral', now() + make_interval(days => private.referral_config('referral_credit_days', 90)));
  insert into public.notifications (user_id, type, title, body, deep_link)
  values (r.referrer_id, 'friend', 'You earned ₹' || (r.reward_paise / 100)::text, 'Your friend finished their first trip. The credit is ready to use.', '/account/credits');
  return new;
end $$;
drop trigger if exists referral_on_check_in on booking_guests;
create trigger referral_on_check_in after update of status on booking_guests
  for each row execute function private.reward_referrer();

revoke all on function private.referral_config(text, integer), private.is_new_guest(uuid), private.reward_referrer() from public, anon, authenticated;
revoke all on function public.redeem_referral_code(text), public.my_referral_state() from public, anon;
grant execute on function public.redeem_referral_code(text), public.my_referral_state() to authenticated;
