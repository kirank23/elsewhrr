-- ============================================================================
-- Elsewhrr_schema.sql   REFERENCE ONLY: read it, don't run it.
-- The whole database as it stands after supabase/migrations 0001 to 0020:
-- tables, types, functions, triggers, access rules. Made with pg_dump from the
-- migrations on 24 Dec 2026. To build a database, apply the numbered files.
-- Not in here: storage buckets and their rules (0005), the sign-up trigger on
-- auth.users (0007), cron jobs (0006), extensions, and the rows the migrations add.
-- ============================================================================

--
-- PostgreSQL database dump
--

--
-- Name: private; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA private;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';

--
-- Name: agreement_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.agreement_status AS ENUM (
    'draft',
    'sent',
    'accepted',
    'superseded',
    'terminated'
);

--
-- Name: area_quest_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.area_quest_kind AS ENUM (
    'booked',
    'self_guided',
    'seasonal',
    'social'
);

--
-- Name: area_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.area_status AS ENUM (
    'live',
    'coming_soon'
);

--
-- Name: booking_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.booking_status AS ENUM (
    'pending_payment',
    'awaiting_friends',
    'confirmed',
    'completed',
    'cancelled_by_user',
    'cancelled_by_host',
    'expired'
);

--
-- Name: broadcast_channel; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.broadcast_channel AS ENUM (
    'push',
    'whatsapp',
    'email'
);

--
-- Name: broadcast_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.broadcast_status AS ENUM (
    'draft',
    'scheduled',
    'sent',
    'cancelled'
);

--
-- Name: commission_model; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.commission_model AS ENUM (
    'percent',
    'fixed_per_seat',
    'percent_plus_fixed',
    'net_rate_markup'
);

--
-- Name: commission_scope; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.commission_scope AS ENUM (
    'default',
    'star_host',
    'deal',
    'category',
    'host',
    'vendor_type',
    'agreement'
);

--
-- Name: conversation_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.conversation_kind AS ENUM (
    'direct',
    'support',
    'trip_group'
);

--
-- Name: credit_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.credit_reason AS ENUM (
    'referral',
    'host_cancellation',
    'prize',
    'refund_return',
    'booking_use',
    'expiry',
    'admin_adjustment',
    'welcome'
);

--
-- Name: deletion_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.deletion_status AS ENUM (
    'scheduled',
    'cancelled',
    'completed'
);

--
-- Name: difficulty_level; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.difficulty_level AS ENUM (
    'easy',
    'moderate',
    'hard'
);

--
-- Name: discovery_event; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.discovery_event AS ENUM (
    'impression',
    'view',
    'click',
    'share',
    'skip',
    'search_click'
);

--
-- Name: dispute_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.dispute_status AS ENUM (
    'open',
    'won',
    'lost',
    'closed'
);

--
-- Name: entitlement_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.entitlement_source AS ENUM (
    'quest',
    'referral',
    'admin',
    'support',
    'campaign'
);

--
-- Name: experience_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.experience_status AS ENUM (
    'draft',
    'in_review',
    'changes_requested',
    'live',
    'paused',
    'rejected',
    'archived'
);

--
-- Name: export_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.export_status AS ENUM (
    'requested',
    'processing',
    'ready',
    'failed'
);

--
-- Name: friend_request_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.friend_request_status AS ENUM (
    'pending',
    'accepted',
    'ignored',
    'cancelled'
);

--
-- Name: funded_by; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.funded_by AS ENUM (
    'platform',
    'host',
    'shared'
);

--
-- Name: guest_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.guest_status AS ENUM (
    'booked',
    'checked_in',
    'no_show',
    'cancelled'
);

--
-- Name: host_application_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.host_application_status AS ENUM (
    'submitted',
    'trial_scheduled',
    'approved',
    'rejected'
);

--
-- Name: host_live_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.host_live_status AS ENUM (
    'on_the_way',
    'running_late',
    'at_meeting_point'
);

--
-- Name: host_payout_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.host_payout_status AS ENUM (
    'not_started',
    'pending',
    'active',
    'action_needed'
);

--
-- Name: ledger_entry_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.ledger_entry_type AS ENUM (
    'booking_gross',
    'commission',
    'commission_gst',
    'tcs',
    'tds',
    'gateway_fee',
    'host_funded_discount',
    'refund_reversal',
    'commission_reversal',
    'goodwill_charge',
    'host_cancel_penalty',
    'chargeback',
    'adjustment',
    'payout'
);

--
-- Name: legal_doc_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.legal_doc_type AS ENUM (
    'terms',
    'privacy',
    'cancellation',
    'community'
);

--
-- Name: listing_review_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.listing_review_status AS ENUM (
    'pending',
    'approved',
    'changes_requested',
    'rejected'
);

--
-- Name: message_sender_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.message_sender_type AS ENUM (
    'user',
    'host',
    'agent',
    'assistant',
    'system'
);

--
-- Name: notification_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.notification_type AS ENUM (
    'trip',
    'friend',
    'deal',
    'quest',
    'payment',
    'host',
    'system'
);

--
-- Name: payment_issue_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_issue_kind AS ENUM (
    'refund_failed',
    'dispute',
    'late_payment',
    'ledger_mismatch'
);

--
-- Name: payment_issue_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_issue_status AS ENUM (
    'open',
    'waiting',
    'resolved'
);

--
-- Name: payment_method_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_method_type AS ENUM (
    'upi_app',
    'upi_id',
    'card',
    'netbanking',
    'wallet'
);

--
-- Name: payment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_status AS ENUM (
    'created',
    'captured',
    'failed',
    'refunded',
    'partially_refunded',
    'authorized',
    'late_captured'
);

--
-- Name: payout_batch_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payout_batch_status AS ENUM (
    'draft',
    'approved',
    'sent'
);

--
-- Name: promo_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.promo_type AS ENUM (
    'percent',
    'fixed'
);

--
-- Name: quest_completion_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.quest_completion_source AS ENUM (
    'booking',
    'check_in',
    'social'
);

--
-- Name: redemption_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.redemption_status AS ENUM (
    'reserved',
    'consumed',
    'released'
);

--
-- Name: refund_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.refund_status AS ENUM (
    'pending',
    'processed',
    'failed'
);

--
-- Name: report_target; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.report_target AS ENUM (
    'user',
    'review',
    'experience',
    'message'
);

--
-- Name: review_level; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.review_level AS ENUM (
    'full',
    'quick',
    'auto',
    'spot_check'
);

--
-- Name: reward_kind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.reward_kind AS ENUM (
    'credits',
    'xp',
    'promo'
);

--
-- Name: reward_period; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.reward_period AS ENUM (
    'once',
    'per_day',
    'per_week',
    'per_month',
    'unlimited'
);

--
-- Name: reward_trigger; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.reward_trigger AS ENUM (
    'area_gold',
    'level_up',
    'first_booking',
    'review_posted',
    'referral',
    'streak',
    'manual'
);

--
-- Name: settlement_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.settlement_status AS ENUM (
    'draft',
    'processing',
    'paid',
    'failed',
    'carried_forward'
);

--
-- Name: share_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.share_status AS ENUM (
    'pending',
    'paid',
    'expired',
    'refunded'
);

--
-- Name: slot_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.slot_status AS ENUM (
    'open',
    'full',
    'cancelled',
    'completed'
);

--
-- Name: sos_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.sos_status AS ENUM (
    'open',
    'safe',
    'closed'
);

--
-- Name: stamp_tier; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.stamp_tier AS ENUM (
    'bronze',
    'silver',
    'gold'
);

--
-- Name: ticket_priority; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.ticket_priority AS ENUM (
    'normal',
    'high',
    'safety'
);

--
-- Name: ticket_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.ticket_status AS ENUM (
    'open',
    'waiting_on_user',
    'waiting_on_agent',
    'resolved'
);

--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'customer',
    'host',
    'admin',
    'admin_finance',
    'support'
);

--
-- Name: vendor_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.vendor_type AS ENUM (
    'individual',
    'small_business',
    'agency',
    'venue',
    'ngo'
);

--
-- Name: xp_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.xp_source AS ENUM (
    'check_in',
    'review',
    'trivia',
    'guess_place',
    'quest',
    'referral',
    'great_guest',
    'streak'
);

--
-- Name: apply_reschedule(uuid, uuid, uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.apply_reschedule(p_booking uuid, p_slot uuid, p_actor uuid) RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: broadcast_audience(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.broadcast_audience(p_broadcast uuid) RETURNS TABLE(user_id uuid)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: can_cancel(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.can_cancel(p_booking uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select b.allow_cancellation and now() <= s.starts_at - make_interval(hours => b.cancellation_hours)
  from public.bookings b join public.slots s on s.id = b.slot_id where b.id = p_booking
$$;

--
-- Name: can_join_squad(uuid, uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.can_join_squad(s uuid, u uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select (u = auth.uid() or exists (
      select 1 from public.friendships f where (f.user_a = auth.uid() and f.user_b = u) or (f.user_a = u and f.user_b = auth.uid())))
    and (select count(*) from public.squad_members m where m.squad_id = s) < 10
$$;

--
-- Name: can_move(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.can_move(p_booking uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select b.allow_date_change and now() <= s.starts_at - make_interval(hours => b.cancellation_hours)
  from public.bookings b join public.slots s on s.id = b.slot_id where b.id = p_booking
$$;

--
-- Name: can_see_agreement(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.can_see_agreement(a uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (
    select 1 from public.host_commission_agreements g
    where g.id = a
      and (private.is_finance()
           or (g.host_id = private.my_host_id() and g.status <> 'draft'))
  )
$$;

--
-- Name: can_see_booking(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.can_see_booking(b uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.is_booking_owner(b) or private.is_booking_host(b) or private.is_booking_guest(b) or private.is_staff()
$$;

--
-- Name: can_see_conversation(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.can_see_conversation(c uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (
    select 1 from public.conversations v
    where v.id = c
      and (v.user_id = auth.uid()
           or v.host_id = private.my_host_id()
           or (v.ticket_id is not null and private.is_support())
           or (v.kind = 'trip_group' and private.is_conversation_member(v.id)))
  )
$$;

--
-- Name: cfg(text); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.cfg(k text) RETURNS double precision
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select (value ->> k)::double precision from public.app_config where key = 'ranking'
$$;

--
-- Name: complete_area_quest(uuid, uuid, public.quest_completion_source, text, boolean, boolean); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.complete_area_quest(p_user uuid, p_quest uuid, p_source public.quest_completion_source, p_photo text DEFAULT NULL::text, p_public boolean DEFAULT false, p_consent boolean DEFAULT false) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare q public.area_quests; a public.areas; rules jsonb; n int; before public.stamp_tier; after public.stamp_tier; promo uuid;
begin
  select * into q from public.area_quests where id = p_quest and is_live;
  if not found then return jsonb_build_object('result', 'not_found'); end if;
  select * into a from public.areas where id = q.area_id;
  if a.status <> 'live' then return jsonb_build_object('result', 'not_open'); end if;
  if q.season_months is not null and not (extract(month from now() at time zone 'Asia/Kolkata')::int = any (q.season_months)) then
    return jsonb_build_object('result', 'out_of_season');
  end if;
  -- one at a time per person and area, so two check-ins can't both issue the gold reward
  perform pg_advisory_xact_lock(hashtextextended(p_user::text || q.area_id::text, 0));
  insert into public.user_area_quest_completions (user_id, quest_id, source, photo_path, photo_public, people_consent)
  values (p_user, p_quest, p_source, p_photo, coalesce(p_public and p_consent and p_photo is not null, false), coalesce(p_consent, false))
  on conflict do nothing;
  if not found then return jsonb_build_object('result', 'already_done'); end if;

  select value into rules from public.app_config where key = 'passport_rules';
  -- retired quests still count for the people who did them
  select count(*) into n from public.user_area_quest_completions c join public.area_quests aq on aq.id = c.quest_id
  where c.user_id = p_user and aq.area_id = q.area_id;
  select tier into before from public.user_area_stamps where user_id = p_user and area_id = q.area_id;
  after := case when before = 'gold' or n >= (rules ->> 'gold_at')::int then 'gold'
                when n >= (rules ->> 'silver_at')::int then 'silver'
                when n >= (rules ->> 'bronze_at')::int then 'bronze' end;
  if after is not null and after is distinct from before then
    if after = 'gold' then
      insert into public.promo_codes (code, title, description, type, amount_off_paise, per_user_limit, total_limit, requires_entitlement, starts_at, ends_at)
      values ('GOLD' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10)), a.name || ' gold reward',
              'For completing ' || a.name || ' in your Passport. Works on any experience.', 'fixed',
              (rules #>> '{gold_reward,amount_paise}')::int, 1, 1, true, now(), now() + make_interval(days => (rules #>> '{gold_reward,valid_days}')::int))
      returning id into promo;
      insert into public.promo_entitlements (promo_code_id, user_id, source, source_ref, expires_at)
      select promo, p_user, 'quest', q.area_id, pc.ends_at from public.promo_codes pc where pc.id = promo;
    end if;
    insert into public.user_area_stamps (user_id, area_id, tier, gold_at, reward_promo_id)
    values (p_user, q.area_id, after, case when after = 'gold' then now() end, promo)
    on conflict (user_id, area_id) do update set tier = excluded.tier, gold_at = excluded.gold_at, reward_promo_id = excluded.reward_promo_id;
  end if;
  return jsonb_build_object('result', 'ok', 'completed', n, 'tier', after, 'tier_up', after is distinct from before);
end $$;

--
-- Name: conversation_kind_default(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.conversation_kind_default() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
begin
  if new.ticket_id is not null and new.kind = 'direct' then new.kind := 'support'; end if;
  return new;
end $$;

--
-- Name: direct_chat_blocked(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.direct_chat_blocked(c uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (
    select 1 from public.conversations v join public.hosts h on h.id = v.host_id
    where v.id = c and v.kind = 'direct' and private.is_blocked_between(v.user_id, h.user_id))
$$;

--
-- Name: ensure_trip_group(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.ensure_trip_group(p_slot uuid) RETURNS uuid
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: experience_is_editable(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.experience_is_editable(exp uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (
    select 1 from public.experiences e
    where e.id = exp and e.host_id = private.my_host_id()
      and e.status in ('draft', 'changes_requested')
  )
$$;

--
-- Name: experience_is_live(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.experience_is_live(exp uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.experiences e where e.id = exp and e.status = 'live'
                 and (not e.is_mystery or private.mystery_revealed(e.id)))
$$;

--
-- Name: folder_is_me(text); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.folder_is_me(name text) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select (storage.foldername(name))[1] = auth.uid()::text
$$;

--
-- Name: folder_is_my_conversation(text); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.folder_is_my_conversation(name text) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.try_uuid((storage.foldername(name))[1]) is not null
     and private.can_see_conversation(private.try_uuid((storage.foldername(name))[1]))
$$;

--
-- Name: folder_is_my_host(text); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.folder_is_my_host(name text) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.my_host_id() is not null and (storage.foldername(name))[1] = private.my_host_id()::text
$$;

--
-- Name: handle_new_user(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.handle_new_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: has_gold(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.has_gold(p_area uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.user_area_stamps where area_id = p_area and user_id = auth.uid() and tier = 'gold')
$$;

--
-- Name: has_role(public.user_role); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.has_role(r public.user_role) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.user_roles ur where ur.user_id = auth.uid() and ur.role = r)
$$;

--
-- Name: haversine_km(numeric, numeric, numeric, numeric); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.haversine_km(lat1 numeric, lng1 numeric, lat2 numeric, lng2 numeric) RETURNS double precision
    LANGUAGE sql IMMUTABLE PARALLEL SAFE
    AS $$
  select 6371 * 2 * pg_catalog.asin(pg_catalog.sqrt(
    pg_catalog.power(pg_catalog.sin(pg_catalog.radians((lat2 - lat1)::float8) / 2), 2) +
    pg_catalog.cos(pg_catalog.radians(lat1::float8)) * pg_catalog.cos(pg_catalog.radians(lat2::float8))
    * pg_catalog.power(pg_catalog.sin(pg_catalog.radians((lng2 - lng1)::float8) / 2), 2)))
$$;

--
-- Name: is_admin(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_admin() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.has_role('admin')
$$;

--
-- Name: is_blocked_between(uuid, uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_blocked_between(a uuid, b uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select a is not null and b is not null and a <> b and exists (
    select 1 from public.blocks k
    where (k.blocker_id = a and k.blocked_id = b) or (k.blocker_id = b and k.blocked_id = a))
$$;

--
-- Name: is_booking_guest(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_booking_guest(b uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.booking_guests g where g.booking_id = b and g.user_id = auth.uid())
$$;

--
-- Name: is_booking_host(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_booking_host(b uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.bookings x where x.id = b and x.host_id = private.my_host_id())
$$;

--
-- Name: is_booking_owner(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_booking_owner(b uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.bookings x where x.id = b and x.user_id = auth.uid())
$$;

--
-- Name: is_conversation_member(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_conversation_member(c uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.conversation_members m where m.conversation_id = c and m.user_id = auth.uid() and m.left_at is null)
$$;

--
-- Name: is_finance(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_finance() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.has_role('admin') or private.has_role('admin_finance')
$$;

--
-- Name: is_new_guest(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_new_guest(p_user uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select not exists (select 1 from public.bookings where user_id = p_user and status in ('confirmed','completed','awaiting_friends'))
     and not exists (select 1 from public.booking_guests where user_id = p_user and status = 'checked_in')
     and not exists (select 1 from public.xp_events where user_id = p_user and source = 'check_in')
$$;

--
-- Name: is_squad_member(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_squad_member(s uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.squad_members m where m.squad_id = s and m.user_id = auth.uid())
$$;

--
-- Name: is_squad_owner(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_squad_owner(s uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.squads q where q.id = s and q.owner_id = auth.uid())
$$;

--
-- Name: is_staff(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_staff() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.has_role('admin') or private.has_role('admin_finance') or private.has_role('support')
$$;

--
-- Name: is_support(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.is_support() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select private.has_role('admin') or private.has_role('support')
$$;

--
-- Name: message_sender_ok(uuid, public.message_sender_type); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.message_sender_ok(c uuid, st public.message_sender_type) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: my_host_id(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.my_host_id() RETURNS uuid
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select h.id from public.hosts h where h.user_id = auth.uid() limit 1
$$;

--
-- Name: mystery_revealed(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.mystery_revealed(exp uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (
    select 1 from public.bookings b join public.slots s on s.id = b.slot_id
    where b.experience_id = exp and b.status in ('confirmed', 'completed') and now() >= s.starts_at - interval '24 hours'
      and (b.user_id = auth.uid()
           or exists (select 1 from public.booking_guests g where g.booking_id = b.id and g.user_id = auth.uid())))
$$;

--
-- Name: on_area_hold_change(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.on_area_hold_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  perform private.sync_area_status(new.id);
  return null;
end $$;

--
-- Name: on_area_quest_change(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.on_area_quest_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  if tg_op <> 'INSERT' then perform private.sync_area_status(old.area_id); end if;
  if tg_op <> 'DELETE' then perform private.sync_area_status(new.area_id); end if;
  return null;
end $$;

--
-- Name: on_block(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.on_block() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  delete from public.friendships
  where (user_a = new.blocker_id and user_b = new.blocked_id) or (user_a = new.blocked_id and user_b = new.blocker_id);
  update public.friend_requests set status = 'cancelled'
  where status = 'pending'
    and ((from_user_id = new.blocker_id and to_user_id = new.blocked_id) or (from_user_id = new.blocked_id and to_user_id = new.blocker_id));
  return new;
end $$;

--
-- Name: on_guest_checked_in(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.on_guest_checked_in() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare exp uuid; area uuid; r record;
begin
  if new.user_id is null or new.status <> 'checked_in' or old.status = 'checked_in' then return new; end if;
  select b.experience_id, nb.area_id into exp, area
  from public.bookings b join public.experiences e on e.id = b.experience_id
  left join public.neighbourhoods nb on nb.id = e.neighbourhood_id where b.id = new.booking_id;
  for r in select id from public.area_quests where experience_id = exp and is_live and kind in ('booked','seasonal') loop
    perform private.complete_area_quest(new.user_id, r.id, 'booking');
  end loop;
  -- Social: 3 or more friends attended on the same booking. Checked for everyone
  -- already in, because the last friend to arrive completes it for the others.
  if area is not null then
    for r in
      select me.user_id, aq.id quest from public.booking_guests me join public.area_quests aq on aq.area_id = area and aq.kind = 'social' and aq.is_live
      where me.booking_id = new.booking_id and me.status = 'checked_in' and me.user_id is not null
        and (select count(distinct o.user_id) from public.booking_guests o
             join public.friendships f on (f.user_a = me.user_id and f.user_b = o.user_id) or (f.user_b = me.user_id and f.user_a = o.user_id)
             where o.booking_id = new.booking_id and o.status = 'checked_in') >= 3
    loop
      perform private.complete_area_quest(r.user_id, r.quest, 'social');
    end loop;
  end if;
  return new;
end $$;

--
-- Name: on_passport_rules_change(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.on_passport_rules_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  perform private.sync_area_status(null);
  return null;
end $$;

--
-- Name: owns_experience(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.owns_experience(exp uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select exists (select 1 from public.experiences e where e.id = exp and e.host_id = private.my_host_id())
$$;

--
-- Name: referral_config(text, integer); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.referral_config(p_key text, p_default integer) RETURNS integer
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select coalesce((select (value #>> '{}')::integer from public.app_config where key = p_key), p_default)
$$;

--
-- Name: reward_allowed(uuid, uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.reward_allowed(p_rule uuid, p_user uuid) RETURNS boolean
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare r public.reward_rules; used integer; spent bigint; since timestamptz;
begin
  select * into r from public.reward_rules where id = p_rule and is_active;
  if not found then return false; end if;
  since := case r.period when 'per_day' then date_trunc('day', now()) when 'per_week' then date_trunc('week', now())
                         when 'per_month' then date_trunc('month', now()) else '-infinity'::timestamptz end;
  if r.period <> 'unlimited' then
    select count(*) into used from public.reward_grants where rule_id = p_rule and user_id = p_user and granted_at >= since;
    if used >= r.per_user_limit then return false; end if;
  end if;
  if r.kind = 'credits' and r.monthly_budget_paise is not null then
    select coalesce(sum(amount), 0) into spent from public.reward_grants
    where rule_id = p_rule and granted_at >= date_trunc('month', now());
    if spent + r.amount > r.monthly_budget_paise then return false; end if;
  end if;
  return true;
end $$;

--
-- Name: reward_referrer(); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.reward_referrer() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: slot_seat_price(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.slot_seat_price(p_slot uuid) RETURNS integer
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select coalesce(
    (select min(sd.deal_price_paise) from public.slot_discounts sd where sd.slot_id = p_slot and sd.is_active and now() between sd.starts_at and sd.ends_at),
    (select e.price_paise from public.slots s join public.experiences e on e.id = s.experience_id where s.id = p_slot))
$$;

--
-- Name: sync_area_status(uuid); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.sync_area_status(p_area uuid) RETURNS void
    LANGUAGE sql SECURITY DEFINER
    SET search_path TO ''
    AS $$
  update public.areas a set status = s.next
  from (
    select x.id, case when not x.is_held_back
        and (select count(*) from public.area_quests q where q.area_id = x.id and q.is_live and q.kind <> 'seasonal')
            >= (select (value ->> 'min_non_seasonal_to_go_live')::int from public.app_config where key = 'passport_rules')
      then 'live'::public.area_status else 'coming_soon'::public.area_status end as next
    from public.areas x where p_area is null or x.id = p_area
  ) s
  where a.id = s.id and a.status is distinct from s.next
$$;

--
-- Name: tags_text(text[]); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.tags_text(t text[]) RETURNS text
    LANGUAGE sql IMMUTABLE PARALLEL SAFE
    SET search_path TO ''
    AS $$ select coalesce(array_to_string(t, ' '), '') $$;

--
-- Name: try_uuid(text); Type: FUNCTION; Schema: private; Owner: -
--

CREATE FUNCTION private.try_uuid(t text) RETURNS uuid
    LANGUAGE plpgsql IMMUTABLE
    SET search_path TO ''
    AS $$
begin return t::uuid; exception when others then return null; end $$;

--
-- Name: approve_payout_batch(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.approve_payout_batch(p_batch uuid) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: area_for_experience(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.area_for_experience(p_experience uuid) RETURNS TABLE(area_id uuid, name text, required integer, done integer)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select a.id, a.name, (select (value ->> 'gold_at')::int from public.app_config where key = 'passport_rules'),
         (select count(*)::int from public.user_area_quest_completions c join public.area_quests x on x.id = c.quest_id
          where x.area_id = a.id and c.user_id = auth.uid())
  from public.area_quests q join public.areas a on a.id = q.area_id and a.status = 'live'
  where q.experience_id = p_experience and q.is_live order by q.sort_order limit 1
$$;

--
-- Name: complete_onboarding(text, text[], uuid, boolean); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.complete_onboarding(p_name text, p_interests text[], p_city uuid, p_deal_alerts boolean DEFAULT false) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: discover(text, uuid, numeric, numeric, text, jsonb, text, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.discover(p_rail text DEFAULT 'for_you'::text, p_city uuid DEFAULT NULL::uuid, p_lat numeric DEFAULT NULL::numeric, p_lng numeric DEFAULT NULL::numeric, p_query text DEFAULT NULL::text, p_filters jsonb DEFAULT '{}'::jsonb, p_cursor text DEFAULT NULL::text, p_limit integer DEFAULT NULL::integer) RETURNS jsonb
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare
  uid uuid := auth.uid();
  lim integer := least(coalesce(p_limit, private.cfg('page_size_default')::int), private.cfg('page_size_max')::int);
  c_score double precision; c_id uuid;
  tsq tsquery; q text := nullif(btrim(lower(coalesce(p_query, ''))), '');
  my_interests text[]; has_signal boolean;
  wk_from timestamptz; wk_to timestamptz;
  res jsonb; nxt text;
  max_per_host int := private.cfg('max_per_host_per_page')::int;
  w_int double precision := private.cfg('w_interest'); w_aff double precision := private.cfg('w_affinity');
  w_dist double precision := private.cfg('w_distance'); w_txt double precision := private.cfg('w_text');
  pen double precision := private.cfg('host_repeat_penalty');
  cat_pen double precision := private.cfg('category_repeat_penalty'); cat_free int := private.cfg('category_free_slots')::int;
  near_km double precision := coalesce((p_filters ->> 'max_km')::float8, private.cfg('near_me_km'));
begin
  if lim < 1 then lim := 1; end if;
  if p_rail not in ('for_you','near_weekend','trending','deals','new','quest','friends','collection','search','category') then
    raise exception 'unknown rail %', p_rail using errcode = '22023';
  end if;
  if p_cursor is not null then
    c_score := split_part(p_cursor, '|', 1)::float8; c_id := split_part(p_cursor, '|', 2)::uuid;
  end if;
  if q is not null then
    if length(q) > 120 then q := left(q, 120); end if;
    tsq := websearch_to_tsquery('simple'::regconfig, q);
  end if;
  select coalesce(p.interests, '{}') into my_interests from public.profiles p where p.id = uid;
  has_signal := uid is not null and (cardinality(coalesce(my_interests, '{}')) > 0
                 or exists (select 1 from public.user_category_affinity a where a.user_id = uid));
  -- the coming weekend (Asia/Kolkata): Friday 6 pm to Sunday midnight
  wk_from := (date_trunc('week', now() at time zone 'Asia/Kolkata') + interval '4 days 18 hours') at time zone 'Asia/Kolkata';
  if wk_from + interval '54 hours' < now() then wk_from := wk_from + interval '7 days'; end if;
  wk_to := wk_from + interval '54 hours';

  with aff as materialized (
    select a.category_id, a.score from public.user_category_affinity a where a.user_id = uid
  ), cand as materialized (
    select e.id, e.host_id, e.title, e.slug, e.category_id, e.neighbourhood_id, e.price_paise, e.rating_avg, e.rating_count,
           e.duration_minutes, e.good_for_solo, e.created_at, h.display_name host_name, h.is_star_host,
           es.base_score, es.next_slot_at, es.seats_left_14d, es.from_price_paise, es.has_deal, es.deal_ends_at,
           es.bookings_30d, es.freshness, g.km,
           case when tsq is null then 0
                else ts_rank_cd(e.search_tsv, tsq) + extensions.similarity(lower(e.title), q) end text_rank,
           case when e.category_id = any (coalesce(my_interests, '{}')) then 1 else 0 end interest,
           coalesce(aff.score, 0) affinity
    from public.experiences e
    join public.experience_scores es on es.experience_id = e.id
    join public.hosts h on h.id = e.host_id
    left join aff on aff.category_id = e.category_id
    cross join lateral (select case when p_lat is null or p_lng is null then null
                                    else private.haversine_km(p_lat, p_lng, e.meeting_lat, e.meeting_lng) end km) g
    where e.status = 'live'
      and (p_city is null or e.city_id = p_city)
      -- the caller's own listings are not recommended back to them
      and (uid is null or h.user_id <> uid)
      -- filters
      and (p_filters -> 'category_ids' is null or e.category_id in (select jsonb_array_elements_text(p_filters -> 'category_ids')))
      and (p_filters -> 'neighbourhood_ids' is null or e.neighbourhood_id in (select (jsonb_array_elements_text(p_filters -> 'neighbourhood_ids'))::uuid))
      and (p_filters ->> 'min_price_paise' is null or es.from_price_paise >= (p_filters ->> 'min_price_paise')::int)
      and (p_filters ->> 'max_price_paise' is null or es.from_price_paise <= (p_filters ->> 'max_price_paise')::int)
      and (p_filters -> 'difficulty' is null or e.difficulty::text in (select jsonb_array_elements_text(p_filters -> 'difficulty')))
      and (p_filters ->> 'good_for_solo' is null or e.good_for_solo = (p_filters ->> 'good_for_solo')::boolean)
      and (p_filters ->> 'beginner_friendly' is null or e.beginner_friendly = (p_filters ->> 'beginner_friendly')::boolean)
      and (p_filters ->> 'date_from' is null or e.id in (select s.experience_id from public.slots s where s.status = 'open'
             and s.starts_at >= ((p_filters ->> 'date_from')::date)::timestamp at time zone 'Asia/Kolkata'
             and s.starts_at < ((coalesce(p_filters ->> 'date_to', p_filters ->> 'date_from'))::date + 1)::timestamp at time zone 'Asia/Kolkata'
             and s.capacity > s.seats_booked + s.seats_held))
      and (p_filters ->> 'max_km' is null or g.km is null or g.km <= (p_filters ->> 'max_km')::float8)
      -- search: full-text or close spelling of the title
      and (tsq is null or e.search_tsv @@ tsq or extensions.similarity(lower(e.title), q) > 0.3
           or lower(e.title) like '%' || replace(replace(q, '%', ''), '_', '') || '%')
      -- rails (each list below is computed once per call)
      and (p_rail <> 'near_weekend' or ((g.km is null or g.km <= near_km) and e.id in (
             select s.experience_id from public.slots s where s.status = 'open'
             and s.starts_at between wk_from and wk_to and s.capacity > s.seats_booked + s.seats_held)))
      and (p_rail <> 'deals' or es.has_deal)
      and (p_rail <> 'new' or e.created_at > now() - interval '30 days')
      and (p_rail <> 'trending' or es.bookings_30d + es.views_7d > 0)
      and (p_rail <> 'collection' or e.id in (select ci.experience_id from public.collection_items ci
             join public.collections co on co.id = ci.collection_id
             where co.id = (p_filters ->> 'collection_id')::uuid and co.is_active
               and co.starts_at <= now() and (co.ends_at is null or co.ends_at > now())))
      and (p_rail <> 'quest' or e.id in (select aq.experience_id from public.area_quests aq
             join public.areas ar on ar.id = aq.area_id and ar.status = 'live'
             where aq.is_live and aq.experience_id is not null and (p_filters ->> 'area_id' is null or ar.id = (p_filters ->> 'area_id')::uuid)
               and (uid is null or not exists (select 1 from public.user_area_quest_completions c where c.quest_id = aq.id and c.user_id = uid))))
      and (p_rail <> 'friends' or (uid is not null and e.id in (select fb.experience_id from public.bookings fb
             join public.friendships f on (f.user_a = uid and f.user_b = fb.user_id) or (f.user_b = uid and f.user_a = fb.user_id)
             join public.profiles fp on fp.id = fb.user_id and fp.friends_can_see_trips
             where fb.status in ('confirmed','completed') and fb.created_at > now() - interval '90 days')))
  ), scored as materialized (
    select c.*,
      c.base_score
      + case when p_rail in ('for_you','search','category','near_weekend','quest','deals') and has_signal
             then w_int * c.interest + w_aff * c.affinity else 0 end
      + case when c.km is null then 0 else w_dist * greatest(0, 1 - c.km / 30.0) end
      + w_txt * c.text_rank
      + case p_rail when 'trending' then 0.5 * ln(1 + c.bookings_30d) / 5
                    when 'new' then 0.5 * c.freshness
                    when 'deals' then 0.3 * (1 - c.from_price_paise::float8 / nullif(c.price_paise, 0))
                    else 0 end
      + case when c.seats_left_14d = 0 then -0.5 else 0 end      -- sold out: push down, keep reachable
      as raw_score
    from cand c
  ), diversified as (
    -- a host's 3rd, 4th … listing loses a little each time, so one host cannot fill a page;
    -- on personalised rows the same happens per category, so a food fan still sees some other things
    select s.*, s.raw_score
             - pen * greatest(row_number() over (partition by s.host_id order by s.raw_score desc, s.id) - max_per_host, 0)
             - case when p_rail in ('for_you','near_weekend') and has_signal
                    then cat_pen * greatest(row_number() over (partition by s.category_id order by s.raw_score desc, s.id) - cat_free, 0)
                    else 0 end as score
    from scored s
  ), keyed as (
    select d.*, round(d.score::numeric, 6)::float8 as k from diversified d
  ), page as (
    select * from keyed
    where c_score is null or (k, id) < (c_score, c_id)
    order by k desc, id desc
    limit lim + 1
  )
  select jsonb_agg(jsonb_build_object(
      'id', p.id, 'slug', p.slug, 'title', p.title, 'category_id', p.category_id, 'neighbourhood_id', p.neighbourhood_id,
      'price_paise', p.price_paise, 'from_price_paise', p.from_price_paise, 'has_deal', p.has_deal, 'deal_ends_at', p.deal_ends_at,
      'rating_avg', p.rating_avg, 'rating_count', p.rating_count, 'duration_minutes', p.duration_minutes,
      'good_for_solo', p.good_for_solo, 'next_slot_at', p.next_slot_at, 'seats_left_14d', p.seats_left_14d,
      'distance_km', round(p.km::numeric, 1), 'host_name', p.host_name, 'is_star_host', p.is_star_host,
      'cover_url', (select ph.url from public.experience_photos ph where ph.experience_id = p.id order by ph.sort_order limit 1),
      'quest', (select jsonb_build_object('area_id', qf.area_id, 'name', qf.name, 'done', qf.done, 'required', qf.required)
                from public.area_for_experience(p.id) qf limit 1),
      'reason', case when p.text_rank > 0 then 'Matches your search'
                     when p.interest = 1 then 'Matches your interests'
                     when p.affinity >= 0.5 then 'Because you liked similar trips'
                     when p.km is not null and p.km < 5 then 'Near you'
                     when p.freshness > 0.5 then 'New on Elsewhrr'
                     when p.bookings_30d >= 5 then 'Popular this month' else null end
    ) order by p.k desc, p.id desc),
    case when (select count(*) from page) > lim then
      (select pp.k::text || '|' || pp.id::text from page pp order by pp.k desc, pp.id desc offset lim - 1 limit 1) end
  into res, nxt
  from (select * from page order by k desc, id desc limit lim) p;

  return jsonb_build_object('rail', p_rail, 'items', coalesce(res, '[]'::jsonb), 'next_cursor', nxt);
end $$;

--
-- Name: home_feed(uuid, numeric, numeric, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.home_feed(p_city uuid, p_lat numeric DEFAULT NULL::numeric, p_lng numeric DEFAULT NULL::numeric, p_per_row integer DEFAULT 10) RETURNS jsonb
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare rows jsonb := '[]'::jsonb; r jsonb; col record; uid uuid := auth.uid(); personal boolean;
begin
  personal := uid is not null and (
    exists (select 1 from public.profiles p where p.id = uid and cardinality(p.interests) > 0)
    or exists (select 1 from public.user_category_affinity a where a.user_id = uid));
  -- pinned admin collections first
  for col in select id, title, subtitle from public.collections
             where is_active and pinned and city_id = p_city and starts_at <= now() and (ends_at is null or ends_at > now())
             order by sort_order loop
    r := public.discover('collection', p_city, p_lat, p_lng, null, jsonb_build_object('collection_id', col.id), null, p_per_row);
    if jsonb_array_length(r -> 'items') > 0 then
      rows := rows || jsonb_build_array(jsonb_build_object('key', 'collection', 'title', col.title, 'subtitle', col.subtitle, 'collection_id', col.id) || r);
    end if;
  end loop;
  -- personalised and standard rows; new users get "Popular in the city" instead of "Picked for you"
  for col in select * from (values
      (1, 'near_weekend', 'Near you this weekend'),
      (2, case when personal then 'for_you' else 'trending' end, case when personal then 'Picked for you' else 'Popular in the city' end),
      (3, 'quest', 'Continue your quest'),
      (4, 'deals', 'Deals ending soon'),
      (5, 'friends', 'Your friends went'),
      (6, case when personal then 'trending' else 'for_you' end, case when personal then 'Trending in the city' else 'Something for everyone' end),
      (7, 'new', 'New and rising')) v(o, key, title) order by o loop
    if col.key = 'friends' and uid is null then continue; end if;
    r := public.discover(col.key, p_city, p_lat, p_lng, null, '{}'::jsonb, null, p_per_row);
    if jsonb_array_length(r -> 'items') > 0 then
      rows := rows || jsonb_build_array(jsonb_build_object('key', col.key, 'title', col.title) || r);
    end if;
  end loop;
  -- other active collections at the end
  for col in select id, title, subtitle from public.collections
             where is_active and not pinned and city_id = p_city and starts_at <= now() and (ends_at is null or ends_at > now())
             order by sort_order loop
    r := public.discover('collection', p_city, p_lat, p_lng, null, jsonb_build_object('collection_id', col.id), null, p_per_row);
    if jsonb_array_length(r -> 'items') > 0 then
      rows := rows || jsonb_build_array(jsonb_build_object('key', 'collection', 'title', col.title, 'subtitle', col.subtitle, 'collection_id', col.id) || r);
    end if;
  end loop;
  return jsonb_build_object('rows', rows, 'personalised', personal, 'generated_at', now());
end $$;

--
-- Name: host_reply_review(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.host_reply_review(p_review uuid, p_reply text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: mark_sos_safe(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.mark_sos_safe(p_alert uuid) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  update public.sos_alerts set status = 'safe', share_until = now(), resolved_at = now(), resolved_by = auth.uid(), updated_at = now()
  where id = p_alert and (user_id = auth.uid() or private.is_support()) and status = 'open';
  if not found then raise exception 'no open alert' using errcode = '22023'; end if;
end $$;

--
-- Name: my_referral_state(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.my_referral_state() RETURNS jsonb
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select jsonb_build_object(
    'can_redeem', auth.uid() is not null and r.id is null and private.is_new_guest(auth.uid()),
    'joined_with', split_part(p.full_name, ' ', 1),
    'reward_paise', r.reward_paise)
  from (select 1) one
  left join public.referrals r on r.invitee_id = auth.uid()
  left join public.profiles p on p.id = r.referrer_id
$$;

--
-- Name: my_session_state(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.my_session_state() RETURNS jsonb
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select jsonb_build_object(
    'signed_in', auth.uid() is not null,
    'onboarded', coalesce((select p.onboarded_at is not null from public.profiles p where p.id = auth.uid()), false),
    'start_screen', case when auth.uid() is null then 'welcome'
                         when coalesce((select p.onboarded_at is null from public.profiles p where p.id = auth.uid()), true) then 'profile_setup'
                         else 'home' end,
    'roles', coalesce((select jsonb_agg(r.role order by r.role) from public.user_roles r where r.user_id = auth.uid()), '[]'::jsonb),
    'host_id', private.my_host_id())
$$;

--
-- Name: passport_area(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.passport_area(p_area uuid) RETURNS jsonb
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select jsonb_build_object('id', a.id, 'slug', a.slug, 'name', a.name, 'region_label', a.region_label, 'description', a.description,
    'status', case when private.has_gold(a.id) then 'live' else a.status::text end,
    'completed', (select count(*) from public.user_area_quest_completions c join public.area_quests x on x.id = c.quest_id where x.area_id = a.id and c.user_id = auth.uid()),
    'tier', (select s.tier from public.user_area_stamps s where s.area_id = a.id and s.user_id = auth.uid()),
    'quests', case when a.status = 'live' or private.has_gold(a.id) then coalesce((select jsonb_agg(jsonb_build_object('id', q.id, 'kind', q.kind, 'title', q.title, 'meta', q.meta,
        'experience_slug', e.slug, 'lat', q.lat, 'lng', q.lng, 'radius_m', q.radius_m, 'season_months', q.season_months, 'sort', q.sort_order,
        'completed_at', c.completed_at, 'photo_path', c.photo_path) order by q.sort_order)
      from public.area_quests q left join public.experiences e on e.id = q.experience_id
      left join public.user_area_quest_completions c on c.quest_id = q.id and c.user_id = auth.uid()
      where q.area_id = a.id and q.is_live), '[]'::jsonb) else '[]'::jsonb end)
  from public.areas a where a.id = p_area
$$;

--
-- Name: passport_check_in(uuid, uuid, numeric, numeric, numeric, boolean, text, boolean, boolean); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.passport_check_in(p_user uuid, p_quest uuid, p_lat numeric, p_lng numeric, p_accuracy_m numeric, p_mocked boolean, p_photo text, p_public boolean DEFAULT false, p_consent boolean DEFAULT false) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare q public.area_quests; metres double precision; res jsonb;
begin
  perform pg_advisory_xact_lock(hashtextextended('check_in' || p_user::text, 0));
  if (select count(*) from public.passport_check_in_attempts where user_id = p_user and created_at > now() - interval '10 minutes') >= 10 then
    return jsonb_build_object('result', 'rate_limited');
  end if;
  select * into q from public.area_quests where id = p_quest and is_live and lat is not null and experience_id is null and kind in ('self_guided','seasonal');
  if not found then return jsonb_build_object('result', 'not_found'); end if;
  if coalesce(p_mocked, false) then res := jsonb_build_object('result', 'mocked');
  elsif p_accuracy_m is null or p_accuracy_m < 0 or p_accuracy_m > 100 then res := jsonb_build_object('result', 'low_accuracy');
  else
    metres := private.haversine_km(q.lat, q.lng, p_lat, p_lng) * 1000;
    if metres is null or metres > q.radius_m then res := jsonb_build_object('result', 'too_far', 'distance_m', round(metres::numeric));
    elsif p_photo is null or split_part(p_photo, '/', 1) <> p_user::text then res := jsonb_build_object('result', 'photo_needed');
    else res := private.complete_area_quest(p_user, p_quest, 'check_in', p_photo, p_public, p_consent);
    end if;
  end if;
  insert into public.passport_check_in_attempts (user_id, quest_id, result) values (p_user, p_quest, res ->> 'result');
  return res;
end $$;

--
-- Name: passport_city(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.passport_city(p_city text) RETURNS jsonb
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  with mine as (
    select aq.area_id, count(*)::int n, max(c.completed_at) last_at
    from public.user_area_quest_completions c join public.area_quests aq on aq.id = c.quest_id where c.user_id = auth.uid() group by 1
  ), rows as (
    select a.*, coalesce(m.n, 0) done, m.last_at, s.tier from public.areas a join public.cities ci on ci.id = a.city_id and ci.slug = p_city
    left join mine m on m.area_id = a.id left join public.user_area_stamps s on s.area_id = a.id and s.user_id = auth.uid()
  )
  select jsonb_build_object(
    'city', p_city,
    'rules', (select value from public.app_config where key = 'passport_rules'),
    'areas', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'slug', slug, 'status', case when tier = 'gold' then 'live' else status::text end, 'completed', done, 'tier', tier) order by sort_order) from rows), '[]'::jsonb),
    'recent_area_ids', coalesce((select jsonb_agg(slug order by last_at desc) from
        (select slug, last_at from rows where status = 'live' and done > 0 and tier is distinct from 'gold' order by last_at desc limit 3) t), '[]'::jsonb))
$$;

--
-- Name: raise_sos(uuid, numeric, numeric, integer, boolean, boolean, uuid[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.raise_sos(p_booking uuid, p_lat numeric, p_lng numeric, p_accuracy integer DEFAULT NULL::integer, p_notify_contacts boolean DEFAULT true, p_notify_team boolean DEFAULT true, p_contacts uuid[] DEFAULT '{}'::uuid[]) RETURNS uuid
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: redeem_referral_code(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.redeem_referral_code(p_code text) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: refresh_experience_scores(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.refresh_experience_scores() RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare n integer; m double precision := private.cfg('rating_prior_mean'); c double precision := private.cfg('rating_prior_weight');
        fresh_days double precision := private.cfg('new_listing_boost_days');
        wq double precision := private.cfg('w_quality'); wd double precision := private.cfg('w_demand');
        wr double precision := private.cfg('w_reliability'); wf double precision := private.cfg('w_freshness');
        wa double precision := private.cfg('w_availability'); ws double precision := private.cfg('star_host_boost');
begin
  with live as (
    select e.id, e.host_id, e.created_at, e.price_paise, coalesce(e.rating_avg, 0)::float8 r, coalesce(e.rating_count, 0) rc
    from public.experiences e where e.status = 'live' and not e.is_mystery
  ), b as (
    select experience_id, count(*) n from public.bookings
    where status in ('confirmed','completed') and created_at > now() - interval '30 days' group by 1
  ), v as (
    select experience_id, count(*) n from public.user_events
    where event_type in ('view','click','search_click') and created_at > now() - interval '7 days' group by 1
  ), s as (
    select experience_id, count(*) n from public.wishlists where created_at > now() - interval '30 days' group by 1
  ), sl as (
    select s.experience_id, min(s.starts_at) next_at,
           sum(greatest(s.capacity - s.seats_booked - s.seats_held, 0)) seats
    from public.slots s where s.status = 'open' and s.starts_at > now() and s.starts_at < now() + interval '14 days'
    group by 1
  ), d as (
    select s.experience_id, min(sd.deal_price_paise) price, min(sd.ends_at) ends
    from public.slot_discounts sd join public.slots s on s.id = sd.slot_id
    where sd.is_active and now() between sd.starts_at and sd.ends_at and s.status = 'open' and s.starts_at > now()
    group by 1
  ), raw as (
    select l.id,
      greatest(0, least(1, (((c * m + l.r * l.rc) / (c + l.rc)) - 3.0) / 2.0)) quality,
      ln(1 + coalesce(b.n, 0)) * 3 + ln(1 + coalesce(s.n, 0)) * 1.5 + ln(1 + coalesce(v.n, 0)) demand_raw,
      greatest(0, least(1, 1 - coalesce(h.cancellation_rate_bps, 0) / 2000.0))
        * case when coalesce(h.response_minutes_avg, 60) <= 60 then 1 when h.response_minutes_avg <= 240 then 0.85 else 0.7 end reliability,
      greatest(0, 1 - extract(epoch from now() - l.created_at) / 86400 / fresh_days) freshness,
      least(1, coalesce(sl.seats, 0) / 8.0) availability,
      coalesce(h.is_star_host, false) star,
      coalesce(b.n, 0) b30, coalesce(v.n, 0) v7, coalesce(s.n, 0) s30, sl.next_at, coalesce(sl.seats, 0) seats,
      least(l.price_paise, coalesce(d.price, l.price_paise)) from_price, d.price is not null has_deal, d.ends
    from live l
    join public.hosts h on h.id = l.host_id
    left join b on b.experience_id = l.id left join v on v.experience_id = l.id left join s on s.experience_id = l.id
    left join sl on sl.experience_id = l.id left join d on d.experience_id = l.id
  ), norm as (
    select r.*, case when max(demand_raw) over () > 0 then demand_raw / max(demand_raw) over () else 0 end demand
    from raw r
  )
  insert into public.experience_scores as es (experience_id, quality, demand, reliability, freshness, availability, base_score,
    bookings_30d, views_7d, saves_30d, next_slot_at, seats_left_14d, from_price_paise, has_deal, deal_ends_at, computed_at)
  select id, quality, demand, reliability, freshness, availability,
    wq * quality + wd * demand + wr * reliability + wf * freshness + wa * availability + case when star then ws else 0 end,
    b30, v7, s30, next_at, seats, from_price, has_deal, ends, now()
  from norm
  on conflict (experience_id) do update set quality = excluded.quality, demand = excluded.demand,
    reliability = excluded.reliability, freshness = excluded.freshness, availability = excluded.availability,
    base_score = excluded.base_score, bookings_30d = excluded.bookings_30d, views_7d = excluded.views_7d,
    saves_30d = excluded.saves_30d, next_slot_at = excluded.next_slot_at, seats_left_14d = excluded.seats_left_14d,
    from_price_paise = excluded.from_price_paise, has_deal = excluded.has_deal, deal_ends_at = excluded.deal_ends_at,
    computed_at = excluded.computed_at;
  get diagnostics n = row_count;
  delete from public.experience_scores es where not exists
    (select 1 from public.experiences e where e.id = es.experience_id and e.status = 'live' and not e.is_mystery);
  return n;
end $$;

--
-- Name: refresh_user_affinity(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.refresh_user_affinity() RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare n integer;
begin
  with sig as (
    select ue.user_id, e.category_id,
      case ue.event_type when 'impression' then 0.1 when 'view' then 1 when 'click' then 1.5 when 'search_click' then 2
                         when 'share' then 3 when 'skip' then -0.5 end
      * exp(-extract(epoch from now() - ue.created_at) / 86400 / 30) w
    from public.user_events ue join public.experiences e on e.id = ue.experience_id
    where ue.created_at > now() - interval '90 days'
    union all
    select w.user_id, e.category_id, 4 * exp(-extract(epoch from now() - w.created_at) / 86400 / 30)
    from public.wishlists w join public.experiences e on e.id = w.experience_id
    where w.created_at > now() - interval '90 days'
    union all
    select bk.user_id, e.category_id, 8 * exp(-extract(epoch from now() - bk.created_at) / 86400 / 60)
    from public.bookings bk join public.experiences e on e.id = bk.experience_id
    where bk.status in ('confirmed','completed') and bk.created_at > now() - interval '180 days'
  ), agg as (
    select user_id, category_id, greatest(sum(w), 0) s from sig group by 1, 2
  ), nrm as (
    select user_id, category_id, case when max(s) over (partition by user_id) > 0
           then s / max(s) over (partition by user_id) else 0 end score from agg
  )
  insert into public.user_category_affinity (user_id, category_id, score, updated_at)
  select user_id, category_id, score, now() from nrm where score > 0
  on conflict (user_id, category_id) do update set score = excluded.score, updated_at = excluded.updated_at;
  get diagnostics n = row_count;
  delete from public.user_category_affinity where updated_at < now() - interval '1 hour';
  return n;
end $$;

--
-- Name: reschedule_options(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.reschedule_options(p_booking uuid) RETURNS TABLE(slot_id uuid, starts_at timestamp with time zone, seats_left integer, seat_price_paise integer, price_diff_paise integer)
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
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

--
-- Name: set_host_status(uuid, public.host_live_status); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_host_status(p_slot uuid, p_status public.host_live_status) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  update public.slots s set host_status = p_status, host_status_at = now()
  where s.id = p_slot and private.owns_experience(s.experience_id) and s.status in ('open', 'full')
    and now() >= s.starts_at - interval '3 hours' and now() < s.ends_at;
  if not found then raise exception 'not your session, or more than 3 hours before it starts' using errcode = '42501'; end if;
end $$;

--
-- Name: update_sos_location(uuid, numeric, numeric, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_sos_location(p_alert uuid, p_lat numeric, p_lng numeric, p_accuracy integer DEFAULT NULL::integer) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  update public.sos_alerts set lat = p_lat, lng = p_lng, accuracy_m = p_accuracy, updated_at = now()
  where id = p_alert and user_id = auth.uid() and status = 'open' and now() < share_until;
  if not found then raise exception 'alert is closed' using errcode = '22023'; end if;
end $$;

--
-- Name: admin_audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_audit_log (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    admin_id uuid NOT NULL,
    action text NOT NULL,
    target_type text NOT NULL,
    target_id text NOT NULL,
    before jsonb,
    after jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: agreement_scopes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.agreement_scopes (
    agreement_id uuid NOT NULL,
    category_id text,
    experience_id uuid,
    CONSTRAINT agreement_scopes_check CHECK (((category_id IS NULL) <> (experience_id IS NULL)))
);

--
-- Name: app_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_config (
    key text NOT NULL,
    value jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: area_quests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.area_quests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    area_id uuid NOT NULL,
    kind public.area_quest_kind NOT NULL,
    title text NOT NULL,
    meta text DEFAULT ''::text NOT NULL,
    experience_id uuid,
    lat numeric,
    lng numeric,
    radius_m integer DEFAULT 150 NOT NULL,
    season_months integer[],
    sort_order integer NOT NULL,
    is_live boolean DEFAULT true NOT NULL,
    CONSTRAINT area_quests_radius_m_check CHECK (((radius_m >= 50) AND (radius_m <= 1000))),
    CONSTRAINT quest_place CHECK (((lat IS NULL) = (lng IS NULL))),
    CONSTRAINT quest_season CHECK ((((kind = 'seasonal'::public.area_quest_kind) = (season_months IS NOT NULL)) AND ((season_months IS NULL) OR ((cardinality(season_months) > 0) AND (season_months <@ ARRAY[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]))))),
    CONSTRAINT quest_self_guided CHECK (((kind <> 'self_guided'::public.area_quest_kind) OR (lat IS NOT NULL)))
);

--
-- Name: areas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.areas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    city_id uuid NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    short_name text NOT NULL,
    region_label text,
    description text,
    status public.area_status DEFAULT 'coming_soon'::public.area_status NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    map_version integer DEFAULT 1 NOT NULL,
    is_held_back boolean DEFAULT false NOT NULL,
    lat numeric,
    lng numeric,
    CONSTRAINT area_place CHECK (((lat IS NULL) = (lng IS NULL))),
    CONSTRAINT areas_lat_check CHECK (((lat >= ('-90'::integer)::numeric) AND (lat <= (90)::numeric))),
    CONSTRAINT areas_lng_check CHECK (((lng >= ('-180'::integer)::numeric) AND (lng <= (180)::numeric)))
);

--
-- Name: blocks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.blocks (
    blocker_id uuid NOT NULL,
    blocked_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT blocks_not_self CHECK ((blocker_id <> blocked_id))
);

--
-- Name: booking_changes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.booking_changes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    from_slot_id uuid NOT NULL,
    to_slot_id uuid NOT NULL,
    price_diff_paise integer NOT NULL,
    changed_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    by_host boolean DEFAULT false NOT NULL,
    payment_id uuid,
    hold_expires_at timestamp with time zone,
    applied_at timestamp with time zone
);

--
-- Name: booking_financials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.booking_financials (
    booking_id uuid NOT NULL,
    host_id uuid NOT NULL,
    commission_base_paise integer NOT NULL,
    commission_rate_bps integer NOT NULL,
    commission_rule public.commission_scope NOT NULL,
    commission_version_id uuid,
    commission_agreement_id uuid,
    commission_model public.commission_model DEFAULT 'percent'::public.commission_model NOT NULL,
    commission_fixed_paise_per_seat integer,
    commission_paise integer NOT NULL,
    commission_gst_paise integer DEFAULT 0 NOT NULL,
    host_share_paise integer NOT NULL,
    gateway_fee_paise integer DEFAULT 0 NOT NULL,
    gateway_fee_paid_by text DEFAULT 'platform'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    via_host_link boolean DEFAULT false NOT NULL,
    CONSTRAINT commission_source CHECK (((commission_agreement_id IS NOT NULL) OR (commission_version_id IS NOT NULL)))
);

--
-- Name: booking_guests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.booking_guests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    user_id uuid,
    name text NOT NULL,
    is_organiser boolean DEFAULT false NOT NULL,
    note text,
    status public.guest_status DEFAULT 'booked'::public.guest_status NOT NULL,
    checked_in_at timestamp with time zone,
    qr_token text NOT NULL
);

--
-- Name: bookings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bookings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text NOT NULL,
    user_id uuid NOT NULL,
    slot_id uuid NOT NULL,
    experience_id uuid NOT NULL,
    host_id uuid NOT NULL,
    guests integer NOT NULL,
    seat_price_paise integer NOT NULL,
    is_deal boolean DEFAULT false NOT NULL,
    subtotal_paise integer NOT NULL,
    promo_code_id uuid,
    promo_discount_paise integer DEFAULT 0 NOT NULL,
    promo_funded_by public.funded_by,
    total_paise integer NOT NULL,
    credits_used_paise integer DEFAULT 0 NOT NULL,
    is_split boolean DEFAULT false NOT NULL,
    hold_expires_at timestamp with time zone,
    status public.booking_status DEFAULT 'pending_payment'::public.booking_status NOT NULL,
    cancelled_at timestamp with time zone,
    cancel_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    cancellation_hours integer DEFAULT 24 NOT NULL,
    allow_cancellation boolean DEFAULT true NOT NULL,
    allow_date_change boolean DEFAULT true NOT NULL,
    whatsapp_reminder boolean DEFAULT false NOT NULL,
    CONSTRAINT bookings_guests_check CHECK (((guests >= 1) AND (guests <= 20)))
);

--
-- Name: broadcasts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.broadcasts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    city_id uuid,
    title text NOT NULL,
    body text NOT NULL,
    channel public.broadcast_channel DEFAULT 'push'::public.broadcast_channel NOT NULL,
    segment jsonb DEFAULT '{}'::jsonb NOT NULL,
    open_target text,
    scheduled_at timestamp with time zone NOT NULL,
    status public.broadcast_status DEFAULT 'draft'::public.broadcast_status NOT NULL,
    reach integer,
    opened integer,
    bookings integer,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT broadcast_quiet_hours CHECK (((EXTRACT(hour FROM (scheduled_at AT TIME ZONE 'Asia/Kolkata'::text)) >= (9)::numeric) AND (EXTRACT(hour FROM (scheduled_at AT TIME ZONE 'Asia/Kolkata'::text)) <= (20)::numeric))),
    CONSTRAINT broadcasts_body_check CHECK ((length(body) <= 200)),
    CONSTRAINT broadcasts_title_check CHECK ((length(title) <= 60))
);

--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id text NOT NULL,
    name text NOT NULL,
    icon text NOT NULL,
    min_price_paise integer DEFAULT 0 NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);

--
-- Name: cities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cities (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    state text NOT NULL,
    lat numeric NOT NULL,
    lng numeric NOT NULL,
    is_live boolean DEFAULT true NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);

--
-- Name: city_votes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.city_votes (
    user_id uuid NOT NULL,
    city_name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT city_votes_city_name_check CHECK (((length(city_name) >= 2) AND (length(city_name) <= 60)))
);

--
-- Name: collection_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.collection_items (
    collection_id uuid NOT NULL,
    experience_id uuid NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);

--
-- Name: collections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.collections (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    city_id uuid NOT NULL,
    title text NOT NULL,
    subtitle text,
    slug text NOT NULL,
    starts_at timestamp with time zone DEFAULT now() NOT NULL,
    ends_at timestamp with time zone,
    sort_order integer DEFAULT 0 NOT NULL,
    pinned boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: commission_notices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.commission_notices (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    rule_id uuid NOT NULL,
    host_id uuid NOT NULL,
    old_rate_bps integer NOT NULL,
    new_rate_bps integer NOT NULL,
    effective_from timestamp with time zone NOT NULL,
    notified_at timestamp with time zone,
    cancelled_at timestamp with time zone
);

--
-- Name: commission_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.commission_rules (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    scope public.commission_scope NOT NULL,
    category_id text,
    host_id uuid,
    rate_bps integer NOT NULL,
    reason text,
    version integer NOT NULL,
    effective_from timestamp with time zone NOT NULL,
    effective_to timestamp with time zone,
    created_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    vendor_type public.vendor_type,
    CONSTRAINT commission_rules_rate_bps_check CHECK (((rate_bps >= 0) AND (rate_bps <= 5000)))
);

--
-- Name: consents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.consents (
    user_id uuid NOT NULL,
    key text NOT NULL,
    granted boolean NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: conversation_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversation_members (
    conversation_id uuid NOT NULL,
    user_id uuid NOT NULL,
    muted boolean DEFAULT false NOT NULL,
    joined_at timestamp with time zone DEFAULT now() NOT NULL,
    left_at timestamp with time zone,
    last_read_at timestamp with time zone
);

--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid,
    host_id uuid,
    user_id uuid,
    ticket_id uuid,
    last_message_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    kind public.conversation_kind DEFAULT 'direct'::public.conversation_kind NOT NULL,
    slot_id uuid,
    title text,
    opens_at timestamp with time zone,
    closes_at timestamp with time zone,
    CONSTRAINT conversation_kind_shape CHECK ((((kind = 'direct'::public.conversation_kind) AND (user_id IS NOT NULL) AND (host_id IS NOT NULL)) OR ((kind = 'support'::public.conversation_kind) AND (user_id IS NOT NULL) AND (ticket_id IS NOT NULL)) OR ((kind = 'trip_group'::public.conversation_kind) AND (slot_id IS NOT NULL) AND (opens_at IS NOT NULL) AND (closes_at > opens_at))))
);

--
-- Name: credit_ledger; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.credit_ledger (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    amount_paise integer NOT NULL,
    reason public.credit_reason NOT NULL,
    booking_id uuid,
    note text,
    expires_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: data_export_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.data_export_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    status public.export_status DEFAULT 'requested'::public.export_status NOT NULL,
    file_url text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone
);

--
-- Name: deletion_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deletion_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    status public.deletion_status DEFAULT 'scheduled'::public.deletion_status NOT NULL,
    reason text,
    scheduled_for timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.devices (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    platform text NOT NULL,
    push_token text NOT NULL,
    app_version text,
    last_seen_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: disputes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.disputes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    payment_id uuid,
    kind text NOT NULL,
    amount_paise integer NOT NULL,
    status public.dispute_status DEFAULT 'open'::public.dispute_status NOT NULL,
    opened_at timestamp with time zone DEFAULT now() NOT NULL,
    closed_at timestamp with time zone,
    note text,
    CONSTRAINT disputes_kind_check CHECK ((kind = ANY (ARRAY['chargeback'::text, 'customer_complaint'::text, 'host_no_show'::text])))
);

--
-- Name: emergency_contacts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.emergency_contacts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    phone_e164 text NOT NULL,
    relation text,
    share_trip_plans boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: exchange_rates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.exchange_rates (
    currency text NOT NULL,
    inr_per_unit numeric NOT NULL,
    updated_at timestamp with time zone NOT NULL
);

--
-- Name: experience_photos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experience_photos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    experience_id uuid NOT NULL,
    url text NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    alt text
);

--
-- Name: experience_scores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experience_scores (
    experience_id uuid NOT NULL,
    quality real DEFAULT 0 NOT NULL,
    demand real DEFAULT 0 NOT NULL,
    reliability real DEFAULT 0 NOT NULL,
    freshness real DEFAULT 0 NOT NULL,
    availability real DEFAULT 0 NOT NULL,
    base_score real DEFAULT 0 NOT NULL,
    bookings_30d integer DEFAULT 0 NOT NULL,
    views_7d integer DEFAULT 0 NOT NULL,
    saves_30d integer DEFAULT 0 NOT NULL,
    next_slot_at timestamp with time zone,
    seats_left_14d integer DEFAULT 0 NOT NULL,
    from_price_paise integer,
    has_deal boolean DEFAULT false NOT NULL,
    deal_ends_at timestamp with time zone,
    computed_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: experience_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experience_versions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    experience_id uuid NOT NULL,
    version integer NOT NULL,
    snapshot jsonb NOT NULL,
    change_kind text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: experiences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiences (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    host_id uuid NOT NULL,
    city_id uuid NOT NULL,
    neighbourhood_id uuid,
    category_id text NOT NULL,
    title text NOT NULL,
    slug text NOT NULL,
    summary text NOT NULL,
    description text NOT NULL,
    inclusions text[] DEFAULT '{}'::text[] NOT NULL,
    what_to_bring text[] DEFAULT '{}'::text[] NOT NULL,
    tags text[] DEFAULT '{}'::text[] NOT NULL,
    duration_minutes integer NOT NULL,
    difficulty public.difficulty_level DEFAULT 'easy'::public.difficulty_level NOT NULL,
    min_age integer,
    max_group_size integer NOT NULL,
    price_paise integer NOT NULL,
    meeting_point_name text NOT NULL,
    meeting_lat numeric NOT NULL,
    meeting_lng numeric NOT NULL,
    cancellation_hours integer DEFAULT 24 NOT NULL,
    beginner_friendly boolean DEFAULT true NOT NULL,
    good_for_solo boolean DEFAULT false NOT NULL,
    is_mystery boolean DEFAULT false NOT NULL,
    status public.experience_status DEFAULT 'draft'::public.experience_status NOT NULL,
    live_version_id uuid,
    rating_avg numeric DEFAULT 0 NOT NULL,
    rating_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    net_price_paise integer,
    search_tsv tsvector GENERATED ALWAYS AS (((((setweight(to_tsvector('simple'::regconfig, COALESCE(title, ''::text)), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, private.tags_text(tags)), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(summary, ''::text)), 'C'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(meeting_point_name, ''::text)), 'C'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(description, ''::text)), 'D'::"char"))) STORED,
    draft_step smallint DEFAULT 1 NOT NULL,
    allow_cancellation boolean DEFAULT true NOT NULL,
    allow_date_change boolean DEFAULT true NOT NULL,
    safety_notes text,
    solo_safety_notes text,
    rain_plan text,
    CONSTRAINT experiences_draft_step_check CHECK (((draft_step >= 1) AND (draft_step <= 4)))
);

--
-- Name: faq_articles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.faq_articles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    topic text NOT NULL,
    title text NOT NULL,
    body_md text NOT NULL,
    action_label text,
    action_deep_link text,
    related_ids uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    is_popular boolean DEFAULT false NOT NULL,
    helpful_yes integer DEFAULT 0 NOT NULL,
    helpful_no integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: faq_votes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.faq_votes (
    article_id uuid NOT NULL,
    user_id uuid NOT NULL,
    helpful boolean NOT NULL
);

--
-- Name: feature_flags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feature_flags (
    key text NOT NULL,
    enabled boolean NOT NULL,
    description text
);

--
-- Name: friend_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.friend_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    from_user_id uuid NOT NULL,
    to_user_id uuid NOT NULL,
    status public.friend_request_status DEFAULT 'pending'::public.friend_request_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: friendships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.friendships (
    user_a uuid NOT NULL,
    user_b uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT friendships_check CHECK ((user_a < user_b))
);

--
-- Name: great_guest_awards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.great_guest_awards (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_guest_id uuid NOT NULL,
    host_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: host_applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.host_applications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    business_name text NOT NULL,
    city_id uuid NOT NULL,
    categories text[] NOT NULL,
    years_running integer DEFAULT 0 NOT NULL,
    instagram_url text,
    website_url text,
    about text NOT NULL,
    status public.host_application_status DEFAULT 'submitted'::public.host_application_status NOT NULL,
    trial_visit_at timestamp with time zone,
    admin_note text,
    decided_by uuid,
    decided_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: host_commission_agreements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.host_commission_agreements (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    host_id uuid NOT NULL,
    version integer NOT NULL,
    status public.agreement_status DEFAULT 'draft'::public.agreement_status NOT NULL,
    model public.commission_model NOT NULL,
    rate_bps integer,
    fixed_paise_per_seat integer,
    markup_bps integer,
    min_commission_paise integer,
    max_commission_paise integer,
    deal_rate_bps integer,
    star_host_eligible boolean DEFAULT true NOT NULL,
    gateway_fees_paid_by text DEFAULT 'platform'::text NOT NULL,
    goodwill_credit_charged_to_host boolean DEFAULT true NOT NULL,
    host_cancel_penalty_paise integer DEFAULT 0 NOT NULL,
    effective_from timestamp with time zone NOT NULL,
    effective_to timestamp with time zone,
    document_url text,
    sent_at timestamp with time zone,
    accepted_at timestamp with time zone,
    accepted_by uuid,
    created_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    note text,
    CONSTRAINT host_commission_agreements_check CHECK (((model <> 'percent'::public.commission_model) OR (rate_bps IS NOT NULL))),
    CONSTRAINT host_commission_agreements_check1 CHECK (((model <> 'fixed_per_seat'::public.commission_model) OR (fixed_paise_per_seat IS NOT NULL))),
    CONSTRAINT host_commission_agreements_check2 CHECK (((model <> 'percent_plus_fixed'::public.commission_model) OR ((rate_bps IS NOT NULL) AND (fixed_paise_per_seat IS NOT NULL)))),
    CONSTRAINT host_commission_agreements_check3 CHECK (((model <> 'net_rate_markup'::public.commission_model) OR (markup_bps IS NOT NULL))),
    CONSTRAINT host_commission_agreements_check4 CHECK (((max_commission_paise IS NULL) OR (min_commission_paise IS NULL) OR (max_commission_paise >= min_commission_paise))),
    CONSTRAINT host_commission_agreements_deal_rate_bps_check CHECK (((deal_rate_bps >= 0) AND (deal_rate_bps <= 5000))),
    CONSTRAINT host_commission_agreements_fixed_paise_per_seat_check CHECK ((fixed_paise_per_seat >= 0)),
    CONSTRAINT host_commission_agreements_gateway_fees_paid_by_check CHECK ((gateway_fees_paid_by = ANY (ARRAY['platform'::text, 'host'::text]))),
    CONSTRAINT host_commission_agreements_markup_bps_check CHECK (((markup_bps >= 0) AND (markup_bps <= 10000))),
    CONSTRAINT host_commission_agreements_max_commission_paise_check CHECK ((max_commission_paise >= 0)),
    CONSTRAINT host_commission_agreements_min_commission_paise_check CHECK ((min_commission_paise >= 0)),
    CONSTRAINT host_commission_agreements_rate_bps_check CHECK (((rate_bps >= 0) AND (rate_bps <= 5000)))
);

--
-- Name: host_ledger; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.host_ledger (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    host_id uuid NOT NULL,
    booking_id uuid,
    type public.ledger_entry_type NOT NULL,
    amount_paise integer NOT NULL,
    available_at timestamp with time zone NOT NULL,
    settlement_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    note text
);

--
-- Name: hosts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hosts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    display_name text NOT NULL,
    bio text,
    city_id uuid NOT NULL,
    is_star_host boolean DEFAULT false NOT NULL,
    star_host_since timestamp with time zone,
    rating_avg numeric DEFAULT 0 NOT NULL,
    rating_count integer DEFAULT 0 NOT NULL,
    response_minutes_avg integer,
    cancellation_rate_bps integer DEFAULT 0 NOT NULL,
    guests_hosted integer DEFAULT 0 NOT NULL,
    payout_account_ref text,
    onboarding_steps jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    vendor_type public.vendor_type DEFAULT 'individual'::public.vendor_type NOT NULL,
    gst_registered boolean DEFAULT false NOT NULL,
    gstin text,
    pan_verified boolean DEFAULT false NOT NULL,
    payout_status public.host_payout_status DEFAULT 'not_started'::public.host_payout_status NOT NULL
);

--
-- Name: legal_acceptances; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_acceptances (
    user_id uuid NOT NULL,
    document_id uuid NOT NULL,
    accepted_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: legal_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_documents (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    type public.legal_doc_type NOT NULL,
    version integer NOT NULL,
    title text NOT NULL,
    body_md text NOT NULL,
    published_at timestamp with time zone NOT NULL
);

--
-- Name: level_perks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.level_perks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    level_id integer NOT NULL,
    title text NOT NULL,
    description text NOT NULL
);

--
-- Name: levels; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.levels (
    id integer NOT NULL,
    name text NOT NULL,
    min_xp integer NOT NULL
);

--
-- Name: listing_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.listing_reviews (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    experience_id uuid NOT NULL,
    version_id uuid NOT NULL,
    level public.review_level NOT NULL,
    status public.listing_review_status DEFAULT 'pending'::public.listing_review_status NOT NULL,
    ai_flags jsonb DEFAULT '[]'::jsonb NOT NULL,
    requested_changes jsonb DEFAULT '[]'::jsonb NOT NULL,
    reviewer_id uuid,
    decided_at timestamp with time zone,
    reject_reason text,
    submitted_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    conversation_id uuid NOT NULL,
    sender_type public.message_sender_type NOT NULL,
    sender_id uuid,
    body text NOT NULL,
    attachment_url text,
    is_flagged boolean DEFAULT false NOT NULL,
    flag_reason text,
    read_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: referrals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.referrals (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    referrer_id uuid NOT NULL,
    invitee_phone_hash text,
    invitee_id uuid,
    status text DEFAULT 'invited'::text NOT NULL,
    reward_paise integer DEFAULT 20000 NOT NULL,
    reminded_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    invitee_device_hash text,
    blocked_reason text
);

--
-- Name: my_referrals; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.my_referrals WITH (security_invoker='false') AS
 SELECT id,
    status,
    reward_paise,
    reminded_at,
    created_at
   FROM public.referrals r
  WHERE (referrer_id = auth.uid());

--
-- Name: neighbourhoods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.neighbourhoods (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    city_id uuid NOT NULL,
    name text NOT NULL,
    polygon jsonb NOT NULL,
    area_id uuid
);

--
-- Name: notification_preferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notification_preferences (
    user_id uuid NOT NULL,
    trip_reminders boolean DEFAULT true NOT NULL,
    deals boolean DEFAULT true NOT NULL,
    friend_activity boolean DEFAULT true NOT NULL,
    quest_updates boolean DEFAULT true NOT NULL,
    whatsapp_offers boolean DEFAULT false NOT NULL,
    host_updates boolean DEFAULT true NOT NULL
);

--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    type public.notification_type NOT NULL,
    title text NOT NULL,
    body text NOT NULL,
    deep_link text NOT NULL,
    image_url text,
    read_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: passport_check_in_attempts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.passport_check_in_attempts (
    id bigint NOT NULL,
    user_id uuid NOT NULL,
    quest_id uuid NOT NULL,
    result text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: passport_check_in_attempts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.passport_check_in_attempts ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.passport_check_in_attempts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

--
-- Name: passport_reminders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.passport_reminders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    area_id uuid,
    quest_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    sent_at timestamp with time zone,
    CONSTRAINT reminder_one_target CHECK ((num_nonnulls(area_id, quest_id) = 1))
);

--
-- Name: payment_issues; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_issues (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    kind public.payment_issue_kind NOT NULL,
    booking_id uuid,
    refund_id uuid,
    title text NOT NULL,
    amount_paise integer NOT NULL,
    detail text NOT NULL,
    respond_by timestamp with time zone,
    status public.payment_issue_status DEFAULT 'open'::public.payment_issue_status NOT NULL,
    resolution text,
    resolved_by uuid,
    resolved_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: payment_methods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_methods (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    type public.payment_method_type NOT NULL,
    label text NOT NULL,
    gateway_token text NOT NULL,
    card_brand text,
    card_last4 text,
    card_expiry text,
    upi_handle text,
    is_default boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: payment_shares; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_shares (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    payer_user_id uuid,
    payer_name text NOT NULL,
    amount_paise integer NOT NULL,
    credits_used_paise integer DEFAULT 0 NOT NULL,
    status public.share_status DEFAULT 'pending'::public.share_status NOT NULL,
    payment_link_url text,
    paid_at timestamp with time zone,
    reminder_sent_at timestamp with time zone
);

--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    share_id uuid,
    gateway text DEFAULT 'razorpay'::text NOT NULL,
    gateway_order_id text NOT NULL,
    gateway_payment_id text,
    method public.payment_method_type,
    amount_paise integer NOT NULL,
    status public.payment_status DEFAULT 'created'::public.payment_status NOT NULL,
    failure_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    captured_at timestamp with time zone,
    currency text DEFAULT 'INR'::text NOT NULL,
    signature_verified boolean DEFAULT false NOT NULL,
    gateway_fee_paise integer,
    gateway_tax_paise integer,
    CONSTRAINT payments_gateway_tax_paise_check CHECK ((gateway_tax_paise >= 0))
);

--
-- Name: payout_batches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payout_batches (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    period_end date NOT NULL,
    status public.payout_batch_status DEFAULT 'draft'::public.payout_batch_status NOT NULL,
    prepared_by uuid NOT NULL,
    approved_by uuid,
    approved_at timestamp with time zone,
    sent_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT four_eyes CHECK (((approved_by IS NULL) OR (approved_by <> prepared_by)))
);

--
-- Name: price_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    experience_id uuid NOT NULL,
    price_paise integer NOT NULL,
    effective_from timestamp with time zone NOT NULL
);

--
-- Name: profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profiles (
    id uuid NOT NULL,
    full_name text NOT NULL,
    username text NOT NULL,
    phone_e164 text,
    email text,
    avatar_url text,
    about text,
    home_city_id uuid,
    interests text[] DEFAULT '{}'::text[] NOT NULL,
    language_code text DEFAULT 'en'::text NOT NULL,
    display_currency text DEFAULT 'INR'::text NOT NULL,
    xp integer DEFAULT 0 NOT NULL,
    level_id integer DEFAULT 1 NOT NULL,
    referral_code text NOT NULL,
    findable_by_phone boolean DEFAULT true NOT NULL,
    show_on_leaderboards boolean DEFAULT true NOT NULL,
    friends_can_see_trips boolean DEFAULT true NOT NULL,
    is_deleted boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    onboarded_at timestamp with time zone,
    joined_via_host_id uuid,
    host_link_opened_at timestamp with time zone
);

--
-- Name: promo_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promo_codes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text NOT NULL,
    title text NOT NULL,
    description text,
    type public.promo_type NOT NULL,
    percent_off integer,
    max_discount_paise integer,
    amount_off_paise integer,
    min_order_paise integer DEFAULT 0 NOT NULL,
    min_guests integer DEFAULT 1 NOT NULL,
    first_booking_only boolean DEFAULT false NOT NULL,
    stacks_with_deals boolean DEFAULT false NOT NULL,
    city_id uuid,
    category_id text,
    per_user_limit integer DEFAULT 1 NOT NULL,
    total_limit integer,
    used_count integer DEFAULT 0 NOT NULL,
    funded_by public.funded_by DEFAULT 'platform'::public.funded_by NOT NULL,
    budget_paise integer,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    host_share_bps integer,
    requires_entitlement boolean DEFAULT false NOT NULL,
    reserved_paise integer DEFAULT 0 NOT NULL,
    spent_paise integer DEFAULT 0 NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT promo_codes_host_share_bps_check CHECK (((host_share_bps >= 0) AND (host_share_bps <= 10000))),
    CONSTRAINT promo_deleted_is_off CHECK (((deleted_at IS NULL) OR (NOT is_active)))
);

--
-- Name: promo_entitlements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promo_entitlements (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    promo_code_id uuid NOT NULL,
    user_id uuid NOT NULL,
    source public.entitlement_source NOT NULL,
    source_ref uuid,
    uses_left integer DEFAULT 1 NOT NULL,
    expires_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: promo_host_optins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promo_host_optins (
    promo_code_id uuid NOT NULL,
    host_id uuid NOT NULL,
    accepted_at timestamp with time zone DEFAULT now() NOT NULL,
    withdrawn_at timestamp with time zone
);

--
-- Name: promo_redemptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promo_redemptions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    promo_code_id uuid NOT NULL,
    user_id uuid NOT NULL,
    booking_id uuid NOT NULL,
    discount_paise integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    status public.redemption_status DEFAULT 'reserved'::public.redemption_status NOT NULL,
    entitlement_id uuid,
    reserved_until timestamp with time zone,
    host_funded_paise integer DEFAULT 0 NOT NULL,
    platform_funded_paise integer DEFAULT 0 NOT NULL,
    released_reason text
);

--
-- Name: promo_scopes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promo_scopes (
    promo_code_id uuid NOT NULL,
    host_id uuid,
    experience_id uuid,
    CONSTRAINT promo_scopes_check CHECK (((host_id IS NULL) <> (experience_id IS NULL)))
);

--
-- Name: public_hosts; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.public_hosts WITH (security_invoker='false') AS
 SELECT id,
    display_name,
    bio,
    city_id,
    is_star_host,
    star_host_since,
    rating_avg,
    rating_count,
    response_minutes_avg,
    guests_hosted
   FROM public.hosts h;

--
-- Name: public_profiles; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.public_profiles WITH (security_invoker='false') AS
 SELECT id,
    full_name,
    username,
    avatar_url,
    about,
    home_city_id,
    level_id,
        CASE
            WHEN show_on_leaderboards THEN xp
            ELSE NULL::integer
        END AS xp
   FROM public.profiles p
  WHERE ((NOT is_deleted) AND (NOT private.is_blocked_between(auth.uid(), id)));

--
-- Name: reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviews (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    experience_id uuid NOT NULL,
    user_id uuid NOT NULL,
    rating integer NOT NULL,
    tags text[] DEFAULT '{}'::text[] NOT NULL,
    body text,
    photo_urls text[] DEFAULT '{}'::text[] NOT NULL,
    show_name boolean DEFAULT true NOT NULL,
    host_reply text,
    host_replied_at timestamp with time zone,
    helpful_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);

--
-- Name: public_reviews; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.public_reviews WITH (security_invoker='false') AS
 SELECT r.id,
    r.experience_id,
    r.rating,
    r.tags,
    r.body,
    r.photo_urls,
    r.host_reply,
    r.host_replied_at,
    r.helpful_count,
    r.created_at,
        CASE
            WHEN r.show_name THEN p.full_name
            ELSE NULL::text
        END AS reviewer_name,
        CASE
            WHEN r.show_name THEN p.avatar_url
            ELSE NULL::text
        END AS reviewer_avatar_url
   FROM ((public.reviews r
     JOIN public.profiles p ON ((p.id = r.user_id)))
     JOIN public.experiences e ON (((e.id = r.experience_id) AND (e.status = 'live'::public.experience_status))));

--
-- Name: reconciliation_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reconciliation_runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_date date NOT NULL,
    matched integer NOT NULL,
    mismatched integer NOT NULL,
    report jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: refunds; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refunds (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booking_id uuid NOT NULL,
    payment_id uuid,
    amount_paise integer NOT NULL,
    credits_returned_paise integer DEFAULT 0 NOT NULL,
    reason text NOT NULL,
    status public.refund_status DEFAULT 'pending'::public.refund_status NOT NULL,
    gateway_refund_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    processed_at timestamp with time zone
);

--
-- Name: reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reports (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    reporter_id uuid NOT NULL,
    target_type public.report_target NOT NULL,
    target_id uuid NOT NULL,
    reason text NOT NULL,
    details text,
    status text DEFAULT 'open'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: review_votes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review_votes (
    review_id uuid NOT NULL,
    user_id uuid NOT NULL
);

--
-- Name: reward_grants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reward_grants (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    rule_id uuid NOT NULL,
    user_id uuid NOT NULL,
    source_id uuid,
    amount integer,
    granted_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: reward_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reward_rules (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    trigger public.reward_trigger NOT NULL,
    kind public.reward_kind NOT NULL,
    amount integer,
    promo_code_id uuid,
    per_user_limit integer DEFAULT 1 NOT NULL,
    period public.reward_period DEFAULT 'once'::public.reward_period NOT NULL,
    monthly_budget_paise bigint,
    credit_expiry_days integer DEFAULT 90,
    is_active boolean DEFAULT true NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT reward_amount CHECK ((((kind = ANY (ARRAY['credits'::public.reward_kind, 'xp'::public.reward_kind])) AND (amount > 0)) OR ((kind = 'promo'::public.reward_kind) AND (promo_code_id IS NOT NULL))))
);

--
-- Name: settlements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settlements (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    host_id uuid NOT NULL,
    period_end date NOT NULL,
    amount_paise integer NOT NULL,
    status public.settlement_status DEFAULT 'draft'::public.settlement_status NOT NULL,
    gateway_transfer_id text,
    paid_at timestamp with time zone,
    statement_url text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    batch_id uuid
);

--
-- Name: slot_discounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.slot_discounts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slot_id uuid NOT NULL,
    percent_off integer NOT NULL,
    reference_price_paise integer NOT NULL,
    deal_price_paise integer NOT NULL,
    starts_at timestamp with time zone DEFAULT now() NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    created_by uuid NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT slot_discounts_percent_off_check CHECK (((percent_off >= 5) AND (percent_off <= 40)))
);

--
-- Name: slots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.slots (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    experience_id uuid NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    capacity integer NOT NULL,
    seats_booked integer DEFAULT 0 NOT NULL,
    seats_held integer DEFAULT 0 NOT NULL,
    status public.slot_status DEFAULT 'open'::public.slot_status NOT NULL,
    repeat_rule text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    cancelled_at timestamp with time zone,
    cancel_reason text,
    cancellation_excused boolean DEFAULT false NOT NULL,
    host_status public.host_live_status,
    host_status_at timestamp with time zone
);

--
-- Name: sos_alerts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sos_alerts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    booking_id uuid,
    lat numeric,
    lng numeric,
    accuracy_m integer,
    notify_contacts boolean DEFAULT true NOT NULL,
    notify_team boolean DEFAULT true NOT NULL,
    share_until timestamp with time zone DEFAULT (now() + '02:00:00'::interval) NOT NULL,
    status public.sos_status DEFAULT 'open'::public.sos_status NOT NULL,
    ticket_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    resolved_at timestamp with time zone,
    resolved_by uuid,
    contact_ids uuid[] DEFAULT '{}'::uuid[] NOT NULL
);

--
-- Name: squad_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.squad_members (
    squad_id uuid NOT NULL,
    user_id uuid NOT NULL,
    joined_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: squads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.squads (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    owner_id uuid NOT NULL,
    emoji text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: star_host_progress; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.star_host_progress (
    host_id uuid NOT NULL,
    rating_avg numeric NOT NULL,
    cancellation_rate_bps integer NOT NULL,
    reply_minutes_avg integer NOT NULL,
    guests_hosted integer NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: streaks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.streaks (
    user_id uuid NOT NULL,
    current_months integer DEFAULT 0 NOT NULL,
    best_months integer DEFAULT 0 NOT NULL,
    last_month date,
    freezes_left integer DEFAULT 1 NOT NULL
);

--
-- Name: support_tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_tickets (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    booking_id uuid,
    topic text NOT NULL,
    priority public.ticket_priority DEFAULT 'normal'::public.ticket_priority NOT NULL,
    status public.ticket_status DEFAULT 'open'::public.ticket_status NOT NULL,
    assigned_to uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    resolved_at timestamp with time zone
);

--
-- Name: swipe_skips; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.swipe_skips (
    user_id uuid NOT NULL,
    experience_id uuid NOT NULL,
    skipped_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: trivia_attempts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trivia_attempts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    question_id uuid NOT NULL,
    user_id uuid NOT NULL,
    chosen_index integer NOT NULL,
    is_correct boolean NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: trivia_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trivia_questions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    experience_id uuid NOT NULL,
    question text NOT NULL,
    options text[] NOT NULL,
    correct_index integer NOT NULL,
    explanation text NOT NULL,
    xp integer DEFAULT 10 NOT NULL
);

--
-- Name: trivia_questions_public; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.trivia_questions_public WITH (security_invoker='false') AS
 SELECT id,
    experience_id,
    question,
    options,
    xp
   FROM public.trivia_questions t;

--
-- Name: user_area_quest_completions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_area_quest_completions (
    user_id uuid NOT NULL,
    quest_id uuid NOT NULL,
    completed_at timestamp with time zone DEFAULT now() NOT NULL,
    source public.quest_completion_source NOT NULL,
    photo_path text,
    photo_public boolean DEFAULT false NOT NULL,
    people_consent boolean DEFAULT false NOT NULL,
    CONSTRAINT public_photo_needs_consent CHECK (((NOT photo_public) OR (people_consent AND (photo_path IS NOT NULL))))
);

--
-- Name: user_area_stamps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_area_stamps (
    user_id uuid NOT NULL,
    area_id uuid NOT NULL,
    tier public.stamp_tier NOT NULL,
    gold_at timestamp with time zone,
    reward_promo_id uuid,
    seen_celebration boolean DEFAULT false NOT NULL,
    CONSTRAINT gold_has_date CHECK (((tier = 'gold'::public.stamp_tier) = (gold_at IS NOT NULL)))
);

--
-- Name: user_category_affinity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_category_affinity (
    user_id uuid NOT NULL,
    category_id text NOT NULL,
    score real NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: user_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_events (
    id bigint NOT NULL,
    user_id uuid DEFAULT auth.uid() NOT NULL,
    experience_id uuid NOT NULL,
    event_type public.discovery_event NOT NULL,
    rail text,
    query text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_events_query_len CHECK (((query IS NULL) OR (length(query) <= 120)))
);

--
-- Name: user_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.user_events ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.user_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_roles (
    user_id uuid NOT NULL,
    role public.user_role NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: webhook_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webhook_events (
    id text NOT NULL,
    type text NOT NULL,
    payload jsonb NOT NULL,
    processed_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: weekend_drops; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.weekend_drops (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    city_id uuid NOT NULL,
    title text NOT NULL,
    body text NOT NULL,
    deep_link text NOT NULL,
    category_ids text[] DEFAULT '{}'::text[] NOT NULL,
    skip_recent_bookers boolean DEFAULT false NOT NULL,
    send_at timestamp with time zone NOT NULL,
    sent_at timestamp with time zone,
    recipients integer,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: wishlists; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wishlists (
    user_id uuid NOT NULL,
    experience_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: xp_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.xp_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    source public.xp_source NOT NULL,
    amount integer NOT NULL,
    ref_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: admin_audit_log admin_audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_audit_log
    ADD CONSTRAINT admin_audit_log_pkey PRIMARY KEY (id);

--
-- Name: app_config app_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_config
    ADD CONSTRAINT app_config_pkey PRIMARY KEY (key);

--
-- Name: area_quests area_quests_area_id_sort_order_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.area_quests
    ADD CONSTRAINT area_quests_area_id_sort_order_key UNIQUE (area_id, sort_order);

--
-- Name: area_quests area_quests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.area_quests
    ADD CONSTRAINT area_quests_pkey PRIMARY KEY (id);

--
-- Name: areas areas_city_id_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.areas
    ADD CONSTRAINT areas_city_id_slug_key UNIQUE (city_id, slug);

--
-- Name: areas areas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.areas
    ADD CONSTRAINT areas_pkey PRIMARY KEY (id);

--
-- Name: blocks blocks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blocks
    ADD CONSTRAINT blocks_pkey PRIMARY KEY (blocker_id, blocked_id);

--
-- Name: booking_changes booking_changes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_changes
    ADD CONSTRAINT booking_changes_pkey PRIMARY KEY (id);

--
-- Name: booking_financials booking_financials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_financials
    ADD CONSTRAINT booking_financials_pkey PRIMARY KEY (booking_id);

--
-- Name: booking_guests booking_guests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_guests
    ADD CONSTRAINT booking_guests_pkey PRIMARY KEY (id);

--
-- Name: booking_guests booking_guests_qr_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_guests
    ADD CONSTRAINT booking_guests_qr_token_key UNIQUE (qr_token);

--
-- Name: bookings bookings_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_code_key UNIQUE (code);

--
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (id);

--
-- Name: broadcasts broadcasts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.broadcasts
    ADD CONSTRAINT broadcasts_pkey PRIMARY KEY (id);

--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);

--
-- Name: cities cities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cities
    ADD CONSTRAINT cities_pkey PRIMARY KEY (id);

--
-- Name: cities cities_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cities
    ADD CONSTRAINT cities_slug_key UNIQUE (slug);

--
-- Name: city_votes city_votes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.city_votes
    ADD CONSTRAINT city_votes_pkey PRIMARY KEY (user_id);

--
-- Name: collection_items collection_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collection_items
    ADD CONSTRAINT collection_items_pkey PRIMARY KEY (collection_id, experience_id);

--
-- Name: collections collections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collections
    ADD CONSTRAINT collections_pkey PRIMARY KEY (id);

--
-- Name: collections collections_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collections
    ADD CONSTRAINT collections_slug_key UNIQUE (slug);

--
-- Name: commission_notices commission_notices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_notices
    ADD CONSTRAINT commission_notices_pkey PRIMARY KEY (id);

--
-- Name: commission_rules commission_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_rules
    ADD CONSTRAINT commission_rules_pkey PRIMARY KEY (id);

--
-- Name: consents consents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consents
    ADD CONSTRAINT consents_pkey PRIMARY KEY (user_id, key);

--
-- Name: conversation_members conversation_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversation_members
    ADD CONSTRAINT conversation_members_pkey PRIMARY KEY (conversation_id, user_id);

--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);

--
-- Name: credit_ledger credit_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_ledger
    ADD CONSTRAINT credit_ledger_pkey PRIMARY KEY (id);

--
-- Name: data_export_requests data_export_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.data_export_requests
    ADD CONSTRAINT data_export_requests_pkey PRIMARY KEY (id);

--
-- Name: deletion_requests deletion_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deletion_requests
    ADD CONSTRAINT deletion_requests_pkey PRIMARY KEY (id);

--
-- Name: devices devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_pkey PRIMARY KEY (id);

--
-- Name: disputes disputes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disputes
    ADD CONSTRAINT disputes_pkey PRIMARY KEY (id);

--
-- Name: emergency_contacts emergency_contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.emergency_contacts
    ADD CONSTRAINT emergency_contacts_pkey PRIMARY KEY (id);

--
-- Name: exchange_rates exchange_rates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exchange_rates
    ADD CONSTRAINT exchange_rates_pkey PRIMARY KEY (currency);

--
-- Name: experience_photos experience_photos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_photos
    ADD CONSTRAINT experience_photos_pkey PRIMARY KEY (id);

--
-- Name: experience_scores experience_scores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_scores
    ADD CONSTRAINT experience_scores_pkey PRIMARY KEY (experience_id);

--
-- Name: experience_versions experience_versions_experience_id_version_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_versions
    ADD CONSTRAINT experience_versions_experience_id_version_key UNIQUE (experience_id, version);

--
-- Name: experience_versions experience_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_versions
    ADD CONSTRAINT experience_versions_pkey PRIMARY KEY (id);

--
-- Name: experiences experiences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiences
    ADD CONSTRAINT experiences_pkey PRIMARY KEY (id);

--
-- Name: experiences experiences_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiences
    ADD CONSTRAINT experiences_slug_key UNIQUE (slug);

--
-- Name: faq_articles faq_articles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_articles
    ADD CONSTRAINT faq_articles_pkey PRIMARY KEY (id);

--
-- Name: faq_votes faq_votes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_votes
    ADD CONSTRAINT faq_votes_pkey PRIMARY KEY (article_id, user_id);

--
-- Name: feature_flags feature_flags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feature_flags
    ADD CONSTRAINT feature_flags_pkey PRIMARY KEY (key);

--
-- Name: friend_requests friend_requests_from_user_id_to_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friend_requests
    ADD CONSTRAINT friend_requests_from_user_id_to_user_id_key UNIQUE (from_user_id, to_user_id);

--
-- Name: friend_requests friend_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friend_requests
    ADD CONSTRAINT friend_requests_pkey PRIMARY KEY (id);

--
-- Name: friendships friendships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_pkey PRIMARY KEY (user_a, user_b);

--
-- Name: great_guest_awards great_guest_awards_booking_guest_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.great_guest_awards
    ADD CONSTRAINT great_guest_awards_booking_guest_id_key UNIQUE (booking_guest_id);

--
-- Name: great_guest_awards great_guest_awards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.great_guest_awards
    ADD CONSTRAINT great_guest_awards_pkey PRIMARY KEY (id);

--
-- Name: host_applications host_applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_applications
    ADD CONSTRAINT host_applications_pkey PRIMARY KEY (id);

--
-- Name: host_commission_agreements host_commission_agreements_host_id_version_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_commission_agreements
    ADD CONSTRAINT host_commission_agreements_host_id_version_key UNIQUE (host_id, version);

--
-- Name: host_commission_agreements host_commission_agreements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_commission_agreements
    ADD CONSTRAINT host_commission_agreements_pkey PRIMARY KEY (id);

--
-- Name: host_ledger host_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_ledger
    ADD CONSTRAINT host_ledger_pkey PRIMARY KEY (id);

--
-- Name: hosts hosts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hosts
    ADD CONSTRAINT hosts_pkey PRIMARY KEY (id);

--
-- Name: hosts hosts_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hosts
    ADD CONSTRAINT hosts_user_id_key UNIQUE (user_id);

--
-- Name: legal_acceptances legal_acceptances_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_acceptances
    ADD CONSTRAINT legal_acceptances_pkey PRIMARY KEY (user_id, document_id);

--
-- Name: legal_documents legal_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_documents
    ADD CONSTRAINT legal_documents_pkey PRIMARY KEY (id);

--
-- Name: legal_documents legal_documents_type_version_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_documents
    ADD CONSTRAINT legal_documents_type_version_key UNIQUE (type, version);

--
-- Name: level_perks level_perks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.level_perks
    ADD CONSTRAINT level_perks_pkey PRIMARY KEY (id);

--
-- Name: levels levels_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.levels
    ADD CONSTRAINT levels_pkey PRIMARY KEY (id);

--
-- Name: listing_reviews listing_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_reviews
    ADD CONSTRAINT listing_reviews_pkey PRIMARY KEY (id);

--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);

--
-- Name: neighbourhoods neighbourhoods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.neighbourhoods
    ADD CONSTRAINT neighbourhoods_pkey PRIMARY KEY (id);

--
-- Name: host_commission_agreements no_overlap_accepted; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_commission_agreements
    ADD CONSTRAINT no_overlap_accepted EXCLUDE USING gist (host_id WITH =, tstzrange(effective_from, COALESCE(effective_to, 'infinity'::timestamp with time zone)) WITH &&) WHERE ((status = 'accepted'::public.agreement_status));

--
-- Name: notification_preferences notification_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences
    ADD CONSTRAINT notification_preferences_pkey PRIMARY KEY (user_id);

--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);

--
-- Name: passport_check_in_attempts passport_check_in_attempts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_check_in_attempts
    ADD CONSTRAINT passport_check_in_attempts_pkey PRIMARY KEY (id);

--
-- Name: passport_reminders passport_reminders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_reminders
    ADD CONSTRAINT passport_reminders_pkey PRIMARY KEY (id);

--
-- Name: passport_reminders passport_reminders_user_id_area_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_reminders
    ADD CONSTRAINT passport_reminders_user_id_area_id_key UNIQUE (user_id, area_id);

--
-- Name: passport_reminders passport_reminders_user_id_quest_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_reminders
    ADD CONSTRAINT passport_reminders_user_id_quest_id_key UNIQUE (user_id, quest_id);

--
-- Name: payment_issues payment_issues_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_issues
    ADD CONSTRAINT payment_issues_pkey PRIMARY KEY (id);

--
-- Name: payment_methods payment_methods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_methods
    ADD CONSTRAINT payment_methods_pkey PRIMARY KEY (id);

--
-- Name: payment_shares payment_shares_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_shares
    ADD CONSTRAINT payment_shares_pkey PRIMARY KEY (id);

--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);

--
-- Name: payout_batches payout_batches_period_end_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payout_batches
    ADD CONSTRAINT payout_batches_period_end_key UNIQUE (period_end);

--
-- Name: payout_batches payout_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payout_batches
    ADD CONSTRAINT payout_batches_pkey PRIMARY KEY (id);

--
-- Name: price_history price_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_history
    ADD CONSTRAINT price_history_pkey PRIMARY KEY (id);

--
-- Name: profiles profiles_phone_e164_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_phone_e164_key UNIQUE (phone_e164);

--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);

--
-- Name: profiles profiles_referral_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_referral_code_key UNIQUE (referral_code);

--
-- Name: profiles profiles_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_username_key UNIQUE (username);

--
-- Name: promo_codes promo_codes_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_codes
    ADD CONSTRAINT promo_codes_code_key UNIQUE (code);

--
-- Name: promo_codes promo_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_codes
    ADD CONSTRAINT promo_codes_pkey PRIMARY KEY (id);

--
-- Name: promo_entitlements promo_entitlements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_entitlements
    ADD CONSTRAINT promo_entitlements_pkey PRIMARY KEY (id);

--
-- Name: promo_host_optins promo_host_optins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_host_optins
    ADD CONSTRAINT promo_host_optins_pkey PRIMARY KEY (promo_code_id, host_id);

--
-- Name: promo_redemptions promo_redemptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_redemptions
    ADD CONSTRAINT promo_redemptions_pkey PRIMARY KEY (id);

--
-- Name: reconciliation_runs reconciliation_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reconciliation_runs
    ADD CONSTRAINT reconciliation_runs_pkey PRIMARY KEY (id);

--
-- Name: reconciliation_runs reconciliation_runs_run_date_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reconciliation_runs
    ADD CONSTRAINT reconciliation_runs_run_date_key UNIQUE (run_date);

--
-- Name: referrals referrals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_pkey PRIMARY KEY (id);

--
-- Name: refunds refunds_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_pkey PRIMARY KEY (id);

--
-- Name: reports reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT reports_pkey PRIMARY KEY (id);

--
-- Name: review_votes review_votes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_votes
    ADD CONSTRAINT review_votes_pkey PRIMARY KEY (review_id, user_id);

--
-- Name: reviews reviews_booking_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_booking_id_key UNIQUE (booking_id);

--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);

--
-- Name: reward_grants reward_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_grants
    ADD CONSTRAINT reward_grants_pkey PRIMARY KEY (id);

--
-- Name: reward_grants reward_grants_rule_id_user_id_source_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_grants
    ADD CONSTRAINT reward_grants_rule_id_user_id_source_id_key UNIQUE (rule_id, user_id, source_id);

--
-- Name: reward_rules reward_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_rules
    ADD CONSTRAINT reward_rules_pkey PRIMARY KEY (id);

--
-- Name: settlements settlements_host_id_period_end_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements
    ADD CONSTRAINT settlements_host_id_period_end_key UNIQUE (host_id, period_end);

--
-- Name: settlements settlements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements
    ADD CONSTRAINT settlements_pkey PRIMARY KEY (id);

--
-- Name: slot_discounts slot_discounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slot_discounts
    ADD CONSTRAINT slot_discounts_pkey PRIMARY KEY (id);

--
-- Name: slots slots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slots
    ADD CONSTRAINT slots_pkey PRIMARY KEY (id);

--
-- Name: sos_alerts sos_alerts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sos_alerts
    ADD CONSTRAINT sos_alerts_pkey PRIMARY KEY (id);

--
-- Name: squad_members squad_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squad_members
    ADD CONSTRAINT squad_members_pkey PRIMARY KEY (squad_id, user_id);

--
-- Name: squads squads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squads
    ADD CONSTRAINT squads_pkey PRIMARY KEY (id);

--
-- Name: star_host_progress star_host_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.star_host_progress
    ADD CONSTRAINT star_host_progress_pkey PRIMARY KEY (host_id);

--
-- Name: streaks streaks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.streaks
    ADD CONSTRAINT streaks_pkey PRIMARY KEY (user_id);

--
-- Name: support_tickets support_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id);

--
-- Name: swipe_skips swipe_skips_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe_skips
    ADD CONSTRAINT swipe_skips_pkey PRIMARY KEY (user_id, experience_id);

--
-- Name: trivia_attempts trivia_attempts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trivia_attempts
    ADD CONSTRAINT trivia_attempts_pkey PRIMARY KEY (id);

--
-- Name: trivia_attempts trivia_attempts_question_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trivia_attempts
    ADD CONSTRAINT trivia_attempts_question_id_user_id_key UNIQUE (question_id, user_id);

--
-- Name: trivia_questions trivia_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trivia_questions
    ADD CONSTRAINT trivia_questions_pkey PRIMARY KEY (id);

--
-- Name: user_area_quest_completions user_area_quest_completions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_quest_completions
    ADD CONSTRAINT user_area_quest_completions_pkey PRIMARY KEY (user_id, quest_id);

--
-- Name: user_area_stamps user_area_stamps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_stamps
    ADD CONSTRAINT user_area_stamps_pkey PRIMARY KEY (user_id, area_id);

--
-- Name: user_category_affinity user_category_affinity_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_category_affinity
    ADD CONSTRAINT user_category_affinity_pkey PRIMARY KEY (user_id, category_id);

--
-- Name: user_events user_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_events
    ADD CONSTRAINT user_events_pkey PRIMARY KEY (id);

--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role);

--
-- Name: webhook_events webhook_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_events
    ADD CONSTRAINT webhook_events_pkey PRIMARY KEY (id);

--
-- Name: weekend_drops weekend_drops_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.weekend_drops
    ADD CONSTRAINT weekend_drops_pkey PRIMARY KEY (id);

--
-- Name: wishlists wishlists_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT wishlists_pkey PRIMARY KEY (user_id, experience_id);

--
-- Name: xp_events xp_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.xp_events
    ADD CONSTRAINT xp_events_pkey PRIMARY KEY (id);

--
-- Name: area_quests_experience_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX area_quests_experience_idx ON public.area_quests USING btree (experience_id) WHERE is_live;

--
-- Name: booking_changes_booking_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX booking_changes_booking_idx ON public.booking_changes USING btree (booking_id);

--
-- Name: booking_changes_payment_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX booking_changes_payment_idx ON public.booking_changes USING btree (payment_id);

--
-- Name: booking_financials_host_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX booking_financials_host_idx ON public.booking_financials USING btree (host_id);

--
-- Name: bookings_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bookings_created_idx ON public.bookings USING btree (created_at DESC, id);

--
-- Name: bookings_experience_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bookings_experience_idx ON public.bookings USING btree (experience_id, created_at DESC);

--
-- Name: bookings_host_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bookings_host_idx ON public.bookings USING btree (host_id, created_at DESC);

--
-- Name: bookings_slot_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bookings_slot_idx ON public.bookings USING btree (slot_id);

--
-- Name: bookings_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bookings_status_idx ON public.bookings USING btree (status, created_at DESC);

--
-- Name: bookings_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bookings_user_idx ON public.bookings USING btree (user_id, created_at DESC);

--
-- Name: check_in_attempts_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX check_in_attempts_user_idx ON public.passport_check_in_attempts USING btree (user_id, created_at);

--
-- Name: deletion_requests_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deletion_requests_created_idx ON public.deletion_requests USING btree (created_at DESC);

--
-- Name: experience_scores_base_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experience_scores_base_idx ON public.experience_scores USING btree (base_score DESC, experience_id);

--
-- Name: experiences_geo_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiences_geo_idx ON public.experiences USING btree (meeting_lat, meeting_lng) WHERE (status = 'live'::public.experience_status);

--
-- Name: experiences_live_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiences_live_idx ON public.experiences USING btree (city_id, category_id) WHERE (status = 'live'::public.experience_status);

--
-- Name: experiences_search_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiences_search_idx ON public.experiences USING gin (search_tsv);

--
-- Name: experiences_title_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiences_title_trgm_idx ON public.experiences USING gin (lower(title) extensions.gin_trgm_ops);

--
-- Name: host_ledger_host_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX host_ledger_host_idx ON public.host_ledger USING btree (host_id, available_at);

--
-- Name: host_ledger_settlement_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX host_ledger_settlement_idx ON public.host_ledger USING btree (settlement_id);

--
-- Name: listing_reviews_decided_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX listing_reviews_decided_idx ON public.listing_reviews USING btree (decided_at DESC) WHERE (decided_at IS NOT NULL);

--
-- Name: listing_reviews_experience_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX listing_reviews_experience_idx ON public.listing_reviews USING btree (experience_id);

--
-- Name: listing_reviews_waiting_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX listing_reviews_waiting_idx ON public.listing_reviews USING btree (submitted_at) WHERE (status = 'pending'::public.listing_review_status);

--
-- Name: neighbourhoods_area_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX neighbourhoods_area_idx ON public.neighbourhoods USING btree (area_id);

--
-- Name: one_group_per_slot; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX one_group_per_slot ON public.conversations USING btree (slot_id) WHERE (kind = 'trip_group'::public.conversation_kind);

--
-- Name: payment_issues_booking_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payment_issues_booking_idx ON public.payment_issues USING btree (booking_id);

--
-- Name: payment_issues_open_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payment_issues_open_idx ON public.payment_issues USING btree (created_at) WHERE (status <> 'resolved'::public.payment_issue_status);

--
-- Name: payment_issues_refund_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payment_issues_refund_idx ON public.payment_issues USING btree (refund_id);

--
-- Name: payments_booking_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_booking_idx ON public.payments USING btree (booking_id);

--
-- Name: referrals_one_per_invitee; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX referrals_one_per_invitee ON public.referrals USING btree (invitee_id) WHERE (invitee_id IS NOT NULL);

--
-- Name: refunds_booking_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refunds_booking_idx ON public.refunds USING btree (booking_id);

--
-- Name: reports_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reports_created_idx ON public.reports USING btree (status, created_at DESC);

--
-- Name: reward_grants_rule_month_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reward_grants_rule_month_idx ON public.reward_grants USING btree (rule_id, granted_at);

--
-- Name: settlements_paid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX settlements_paid_idx ON public.settlements USING btree (paid_at DESC) WHERE (paid_at IS NOT NULL);

--
-- Name: settlements_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX settlements_status_idx ON public.settlements USING btree (status, period_end DESC);

--
-- Name: slots_starts_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX slots_starts_idx ON public.slots USING btree (starts_at);

--
-- Name: slots_upcoming_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX slots_upcoming_idx ON public.slots USING btree (experience_id, starts_at) WHERE (status = 'open'::public.slot_status);

--
-- Name: sos_open_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sos_open_idx ON public.sos_alerts USING btree (status, created_at) WHERE (status = 'open'::public.sos_status);

--
-- Name: squad_members_one_squad; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX squad_members_one_squad ON public.squad_members USING btree (user_id);

--
-- Name: user_events_exp_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_events_exp_idx ON public.user_events USING btree (experience_id, created_at DESC);

--
-- Name: user_events_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_events_user_idx ON public.user_events USING btree (user_id, created_at DESC);

--
-- Name: weekend_drops_city_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX weekend_drops_city_idx ON public.weekend_drops USING btree (city_id, send_at);

--
-- Name: area_quests area_quests_sync; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER area_quests_sync AFTER INSERT OR DELETE OR UPDATE ON public.area_quests FOR EACH ROW EXECUTE FUNCTION private.on_area_quest_change();

--
-- Name: areas areas_sync; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER areas_sync AFTER INSERT OR UPDATE OF is_held_back ON public.areas FOR EACH ROW EXECUTE FUNCTION private.on_area_hold_change();

--
-- Name: blocks blocks_side_effects; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER blocks_side_effects AFTER INSERT ON public.blocks FOR EACH ROW EXECUTE FUNCTION private.on_block();

--
-- Name: conversations conversations_kind_default; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER conversations_kind_default BEFORE INSERT ON public.conversations FOR EACH ROW EXECUTE FUNCTION private.conversation_kind_default();

--
-- Name: booking_guests passport_on_check_in; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER passport_on_check_in AFTER UPDATE OF status ON public.booking_guests FOR EACH ROW EXECUTE FUNCTION private.on_guest_checked_in();

--
-- Name: app_config passport_rules_sync; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER passport_rules_sync AFTER UPDATE ON public.app_config FOR EACH ROW WHEN ((new.key = 'passport_rules'::text)) EXECUTE FUNCTION private.on_passport_rules_change();

--
-- Name: booking_guests referral_on_check_in; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER referral_on_check_in AFTER UPDATE OF status ON public.booking_guests FOR EACH ROW EXECUTE FUNCTION private.reward_referrer();

--
-- Name: admin_audit_log admin_audit_log_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_audit_log
    ADD CONSTRAINT admin_audit_log_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public.profiles(id);

--
-- Name: agreement_scopes agreement_scopes_agreement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agreement_scopes
    ADD CONSTRAINT agreement_scopes_agreement_id_fkey FOREIGN KEY (agreement_id) REFERENCES public.host_commission_agreements(id) ON DELETE CASCADE;

--
-- Name: agreement_scopes agreement_scopes_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agreement_scopes
    ADD CONSTRAINT agreement_scopes_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);

--
-- Name: agreement_scopes agreement_scopes_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agreement_scopes
    ADD CONSTRAINT agreement_scopes_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: area_quests area_quests_area_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.area_quests
    ADD CONSTRAINT area_quests_area_id_fkey FOREIGN KEY (area_id) REFERENCES public.areas(id);

--
-- Name: area_quests area_quests_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.area_quests
    ADD CONSTRAINT area_quests_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: areas areas_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.areas
    ADD CONSTRAINT areas_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: blocks blocks_blocked_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blocks
    ADD CONSTRAINT blocks_blocked_id_fkey FOREIGN KEY (blocked_id) REFERENCES public.profiles(id);

--
-- Name: blocks blocks_blocker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blocks
    ADD CONSTRAINT blocks_blocker_id_fkey FOREIGN KEY (blocker_id) REFERENCES public.profiles(id);

--
-- Name: booking_changes booking_changes_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_changes
    ADD CONSTRAINT booking_changes_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE CASCADE;

--
-- Name: booking_changes booking_changes_changed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_changes
    ADD CONSTRAINT booking_changes_changed_by_fkey FOREIGN KEY (changed_by) REFERENCES public.profiles(id);

--
-- Name: booking_changes booking_changes_from_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_changes
    ADD CONSTRAINT booking_changes_from_slot_id_fkey FOREIGN KEY (from_slot_id) REFERENCES public.slots(id);

--
-- Name: booking_changes booking_changes_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_changes
    ADD CONSTRAINT booking_changes_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id);

--
-- Name: booking_changes booking_changes_to_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_changes
    ADD CONSTRAINT booking_changes_to_slot_id_fkey FOREIGN KEY (to_slot_id) REFERENCES public.slots(id);

--
-- Name: booking_financials booking_financials_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_financials
    ADD CONSTRAINT booking_financials_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE CASCADE;

--
-- Name: booking_financials booking_financials_commission_agreement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_financials
    ADD CONSTRAINT booking_financials_commission_agreement_id_fkey FOREIGN KEY (commission_agreement_id) REFERENCES public.host_commission_agreements(id);

--
-- Name: booking_financials booking_financials_commission_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_financials
    ADD CONSTRAINT booking_financials_commission_version_id_fkey FOREIGN KEY (commission_version_id) REFERENCES public.commission_rules(id);

--
-- Name: booking_financials booking_financials_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_financials
    ADD CONSTRAINT booking_financials_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: booking_guests booking_guests_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_guests
    ADD CONSTRAINT booking_guests_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE CASCADE;

--
-- Name: booking_guests booking_guests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_guests
    ADD CONSTRAINT booking_guests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: bookings bookings_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: bookings bookings_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: bookings bookings_promo_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_promo_code_id_fkey FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id);

--
-- Name: bookings bookings_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_slot_id_fkey FOREIGN KEY (slot_id) REFERENCES public.slots(id);

--
-- Name: bookings bookings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: broadcasts broadcasts_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.broadcasts
    ADD CONSTRAINT broadcasts_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: broadcasts broadcasts_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.broadcasts
    ADD CONSTRAINT broadcasts_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: city_votes city_votes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.city_votes
    ADD CONSTRAINT city_votes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: collection_items collection_items_collection_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collection_items
    ADD CONSTRAINT collection_items_collection_id_fkey FOREIGN KEY (collection_id) REFERENCES public.collections(id) ON DELETE CASCADE;

--
-- Name: collection_items collection_items_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collection_items
    ADD CONSTRAINT collection_items_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: collections collections_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collections
    ADD CONSTRAINT collections_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: collections collections_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collections
    ADD CONSTRAINT collections_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: commission_notices commission_notices_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_notices
    ADD CONSTRAINT commission_notices_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: commission_notices commission_notices_rule_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_notices
    ADD CONSTRAINT commission_notices_rule_id_fkey FOREIGN KEY (rule_id) REFERENCES public.commission_rules(id);

--
-- Name: commission_rules commission_rules_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_rules
    ADD CONSTRAINT commission_rules_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);

--
-- Name: commission_rules commission_rules_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_rules
    ADD CONSTRAINT commission_rules_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: commission_rules commission_rules_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_rules
    ADD CONSTRAINT commission_rules_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: consents consents_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consents
    ADD CONSTRAINT consents_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: conversations conv_ticket_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conv_ticket_fk FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id);

--
-- Name: conversation_members conversation_members_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversation_members
    ADD CONSTRAINT conversation_members_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;

--
-- Name: conversation_members conversation_members_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversation_members
    ADD CONSTRAINT conversation_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: conversations conversations_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: conversations conversations_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: conversations conversations_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_slot_id_fkey FOREIGN KEY (slot_id) REFERENCES public.slots(id);

--
-- Name: conversations conversations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: credit_ledger credit_ledger_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_ledger
    ADD CONSTRAINT credit_ledger_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: credit_ledger credit_ledger_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_ledger
    ADD CONSTRAINT credit_ledger_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: data_export_requests data_export_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.data_export_requests
    ADD CONSTRAINT data_export_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: deletion_requests deletion_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deletion_requests
    ADD CONSTRAINT deletion_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: devices devices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: disputes disputes_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disputes
    ADD CONSTRAINT disputes_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: disputes disputes_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disputes
    ADD CONSTRAINT disputes_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id);

--
-- Name: emergency_contacts emergency_contacts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.emergency_contacts
    ADD CONSTRAINT emergency_contacts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: experience_photos experience_photos_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_photos
    ADD CONSTRAINT experience_photos_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: experience_scores experience_scores_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_scores
    ADD CONSTRAINT experience_scores_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: experience_versions experience_versions_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_versions
    ADD CONSTRAINT experience_versions_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: experiences experiences_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiences
    ADD CONSTRAINT experiences_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);

--
-- Name: experiences experiences_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiences
    ADD CONSTRAINT experiences_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: experiences experiences_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiences
    ADD CONSTRAINT experiences_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: experiences experiences_neighbourhood_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiences
    ADD CONSTRAINT experiences_neighbourhood_id_fkey FOREIGN KEY (neighbourhood_id) REFERENCES public.neighbourhoods(id);

--
-- Name: faq_votes faq_votes_article_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_votes
    ADD CONSTRAINT faq_votes_article_id_fkey FOREIGN KEY (article_id) REFERENCES public.faq_articles(id);

--
-- Name: faq_votes faq_votes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_votes
    ADD CONSTRAINT faq_votes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: friend_requests friend_requests_from_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friend_requests
    ADD CONSTRAINT friend_requests_from_user_id_fkey FOREIGN KEY (from_user_id) REFERENCES public.profiles(id);

--
-- Name: friend_requests friend_requests_to_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friend_requests
    ADD CONSTRAINT friend_requests_to_user_id_fkey FOREIGN KEY (to_user_id) REFERENCES public.profiles(id);

--
-- Name: friendships friendships_user_a_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_user_a_fkey FOREIGN KEY (user_a) REFERENCES public.profiles(id);

--
-- Name: friendships friendships_user_b_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_user_b_fkey FOREIGN KEY (user_b) REFERENCES public.profiles(id);

--
-- Name: great_guest_awards great_guest_awards_booking_guest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.great_guest_awards
    ADD CONSTRAINT great_guest_awards_booking_guest_id_fkey FOREIGN KEY (booking_guest_id) REFERENCES public.booking_guests(id);

--
-- Name: great_guest_awards great_guest_awards_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.great_guest_awards
    ADD CONSTRAINT great_guest_awards_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: host_applications host_applications_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_applications
    ADD CONSTRAINT host_applications_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: host_applications host_applications_decided_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_applications
    ADD CONSTRAINT host_applications_decided_by_fkey FOREIGN KEY (decided_by) REFERENCES public.profiles(id);

--
-- Name: host_applications host_applications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_applications
    ADD CONSTRAINT host_applications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: host_commission_agreements host_commission_agreements_accepted_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_commission_agreements
    ADD CONSTRAINT host_commission_agreements_accepted_by_fkey FOREIGN KEY (accepted_by) REFERENCES public.profiles(id);

--
-- Name: host_commission_agreements host_commission_agreements_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_commission_agreements
    ADD CONSTRAINT host_commission_agreements_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: host_commission_agreements host_commission_agreements_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_commission_agreements
    ADD CONSTRAINT host_commission_agreements_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: host_ledger host_ledger_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_ledger
    ADD CONSTRAINT host_ledger_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: host_ledger host_ledger_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_ledger
    ADD CONSTRAINT host_ledger_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: hosts hosts_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hosts
    ADD CONSTRAINT hosts_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: hosts hosts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hosts
    ADD CONSTRAINT hosts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: host_ledger ledger_settlement_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_ledger
    ADD CONSTRAINT ledger_settlement_fk FOREIGN KEY (settlement_id) REFERENCES public.settlements(id);

--
-- Name: legal_acceptances legal_acceptances_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_acceptances
    ADD CONSTRAINT legal_acceptances_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.legal_documents(id);

--
-- Name: legal_acceptances legal_acceptances_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_acceptances
    ADD CONSTRAINT legal_acceptances_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: level_perks level_perks_level_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.level_perks
    ADD CONSTRAINT level_perks_level_id_fkey FOREIGN KEY (level_id) REFERENCES public.levels(id);

--
-- Name: listing_reviews listing_reviews_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_reviews
    ADD CONSTRAINT listing_reviews_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: listing_reviews listing_reviews_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_reviews
    ADD CONSTRAINT listing_reviews_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.profiles(id);

--
-- Name: listing_reviews listing_reviews_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.listing_reviews
    ADD CONSTRAINT listing_reviews_version_id_fkey FOREIGN KEY (version_id) REFERENCES public.experience_versions(id);

--
-- Name: messages messages_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;

--
-- Name: neighbourhoods neighbourhoods_area_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.neighbourhoods
    ADD CONSTRAINT neighbourhoods_area_id_fkey FOREIGN KEY (area_id) REFERENCES public.areas(id);

--
-- Name: neighbourhoods neighbourhoods_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.neighbourhoods
    ADD CONSTRAINT neighbourhoods_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: notification_preferences notification_preferences_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences
    ADD CONSTRAINT notification_preferences_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: passport_check_in_attempts passport_check_in_attempts_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_check_in_attempts
    ADD CONSTRAINT passport_check_in_attempts_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.area_quests(id);

--
-- Name: passport_check_in_attempts passport_check_in_attempts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_check_in_attempts
    ADD CONSTRAINT passport_check_in_attempts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: passport_reminders passport_reminders_area_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_reminders
    ADD CONSTRAINT passport_reminders_area_id_fkey FOREIGN KEY (area_id) REFERENCES public.areas(id);

--
-- Name: passport_reminders passport_reminders_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_reminders
    ADD CONSTRAINT passport_reminders_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.area_quests(id);

--
-- Name: passport_reminders passport_reminders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.passport_reminders
    ADD CONSTRAINT passport_reminders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: payment_issues payment_issues_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_issues
    ADD CONSTRAINT payment_issues_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: payment_issues payment_issues_refund_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_issues
    ADD CONSTRAINT payment_issues_refund_id_fkey FOREIGN KEY (refund_id) REFERENCES public.refunds(id);

--
-- Name: payment_issues payment_issues_resolved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_issues
    ADD CONSTRAINT payment_issues_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES public.profiles(id);

--
-- Name: payment_methods payment_methods_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_methods
    ADD CONSTRAINT payment_methods_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: payment_shares payment_shares_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_shares
    ADD CONSTRAINT payment_shares_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE CASCADE;

--
-- Name: payment_shares payment_shares_payer_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_shares
    ADD CONSTRAINT payment_shares_payer_user_id_fkey FOREIGN KEY (payer_user_id) REFERENCES public.profiles(id);

--
-- Name: payments payments_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: payments payments_share_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_share_id_fkey FOREIGN KEY (share_id) REFERENCES public.payment_shares(id);

--
-- Name: payout_batches payout_batches_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payout_batches
    ADD CONSTRAINT payout_batches_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.profiles(id);

--
-- Name: payout_batches payout_batches_prepared_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payout_batches
    ADD CONSTRAINT payout_batches_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES public.profiles(id);

--
-- Name: price_history price_history_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_history
    ADD CONSTRAINT price_history_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: profiles profiles_home_city_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_home_city_fk FOREIGN KEY (home_city_id) REFERENCES public.cities(id);

--
-- Name: profiles profiles_joined_via_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_joined_via_host_id_fkey FOREIGN KEY (joined_via_host_id) REFERENCES public.hosts(id) ON DELETE SET NULL;

--
-- Name: promo_codes promo_codes_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_codes
    ADD CONSTRAINT promo_codes_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);

--
-- Name: promo_codes promo_codes_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_codes
    ADD CONSTRAINT promo_codes_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: promo_entitlements promo_entitlements_promo_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_entitlements
    ADD CONSTRAINT promo_entitlements_promo_code_id_fkey FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id);

--
-- Name: promo_entitlements promo_entitlements_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_entitlements
    ADD CONSTRAINT promo_entitlements_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: promo_host_optins promo_host_optins_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_host_optins
    ADD CONSTRAINT promo_host_optins_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: promo_host_optins promo_host_optins_promo_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_host_optins
    ADD CONSTRAINT promo_host_optins_promo_code_id_fkey FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id) ON DELETE CASCADE;

--
-- Name: promo_redemptions promo_redemptions_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_redemptions
    ADD CONSTRAINT promo_redemptions_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: promo_redemptions promo_redemptions_entitlement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_redemptions
    ADD CONSTRAINT promo_redemptions_entitlement_id_fkey FOREIGN KEY (entitlement_id) REFERENCES public.promo_entitlements(id);

--
-- Name: promo_redemptions promo_redemptions_promo_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_redemptions
    ADD CONSTRAINT promo_redemptions_promo_code_id_fkey FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id);

--
-- Name: promo_redemptions promo_redemptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_redemptions
    ADD CONSTRAINT promo_redemptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: promo_scopes promo_scopes_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_scopes
    ADD CONSTRAINT promo_scopes_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: promo_scopes promo_scopes_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_scopes
    ADD CONSTRAINT promo_scopes_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: promo_scopes promo_scopes_promo_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promo_scopes
    ADD CONSTRAINT promo_scopes_promo_code_id_fkey FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id) ON DELETE CASCADE;

--
-- Name: referrals referrals_invitee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_invitee_id_fkey FOREIGN KEY (invitee_id) REFERENCES public.profiles(id);

--
-- Name: referrals referrals_referrer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.referrals
    ADD CONSTRAINT referrals_referrer_id_fkey FOREIGN KEY (referrer_id) REFERENCES public.profiles(id);

--
-- Name: refunds refunds_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: refunds refunds_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refunds
    ADD CONSTRAINT refunds_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id);

--
-- Name: reports reports_reporter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT reports_reporter_id_fkey FOREIGN KEY (reporter_id) REFERENCES public.profiles(id);

--
-- Name: review_votes review_votes_review_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_votes
    ADD CONSTRAINT review_votes_review_id_fkey FOREIGN KEY (review_id) REFERENCES public.reviews(id) ON DELETE CASCADE;

--
-- Name: review_votes review_votes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_votes
    ADD CONSTRAINT review_votes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: reviews reviews_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: reviews reviews_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: reviews reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: reward_grants reward_grants_rule_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_grants
    ADD CONSTRAINT reward_grants_rule_id_fkey FOREIGN KEY (rule_id) REFERENCES public.reward_rules(id);

--
-- Name: reward_grants reward_grants_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_grants
    ADD CONSTRAINT reward_grants_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: reward_rules reward_rules_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_rules
    ADD CONSTRAINT reward_rules_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: reward_rules reward_rules_promo_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reward_rules
    ADD CONSTRAINT reward_rules_promo_code_id_fkey FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id);

--
-- Name: settlements settlements_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements
    ADD CONSTRAINT settlements_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.payout_batches(id);

--
-- Name: settlements settlements_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements
    ADD CONSTRAINT settlements_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: slot_discounts slot_discounts_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slot_discounts
    ADD CONSTRAINT slot_discounts_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: slot_discounts slot_discounts_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slot_discounts
    ADD CONSTRAINT slot_discounts_slot_id_fkey FOREIGN KEY (slot_id) REFERENCES public.slots(id) ON DELETE CASCADE;

--
-- Name: slots slots_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slots
    ADD CONSTRAINT slots_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: sos_alerts sos_alerts_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sos_alerts
    ADD CONSTRAINT sos_alerts_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: sos_alerts sos_alerts_resolved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sos_alerts
    ADD CONSTRAINT sos_alerts_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES public.profiles(id);

--
-- Name: sos_alerts sos_alerts_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sos_alerts
    ADD CONSTRAINT sos_alerts_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id);

--
-- Name: sos_alerts sos_alerts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sos_alerts
    ADD CONSTRAINT sos_alerts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: squad_members squad_members_squad_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squad_members
    ADD CONSTRAINT squad_members_squad_id_fkey FOREIGN KEY (squad_id) REFERENCES public.squads(id) ON DELETE CASCADE;

--
-- Name: squad_members squad_members_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squad_members
    ADD CONSTRAINT squad_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: squads squads_owner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.squads
    ADD CONSTRAINT squads_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES public.profiles(id);

--
-- Name: star_host_progress star_host_progress_host_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.star_host_progress
    ADD CONSTRAINT star_host_progress_host_id_fkey FOREIGN KEY (host_id) REFERENCES public.hosts(id);

--
-- Name: streaks streaks_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.streaks
    ADD CONSTRAINT streaks_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: support_tickets support_tickets_assigned_to_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES public.profiles(id);

--
-- Name: support_tickets support_tickets_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);

--
-- Name: support_tickets support_tickets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: swipe_skips swipe_skips_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe_skips
    ADD CONSTRAINT swipe_skips_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: swipe_skips swipe_skips_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe_skips
    ADD CONSTRAINT swipe_skips_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: trivia_attempts trivia_attempts_question_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trivia_attempts
    ADD CONSTRAINT trivia_attempts_question_id_fkey FOREIGN KEY (question_id) REFERENCES public.trivia_questions(id);

--
-- Name: trivia_attempts trivia_attempts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trivia_attempts
    ADD CONSTRAINT trivia_attempts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: trivia_questions trivia_questions_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trivia_questions
    ADD CONSTRAINT trivia_questions_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id);

--
-- Name: user_area_quest_completions user_area_quest_completions_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_quest_completions
    ADD CONSTRAINT user_area_quest_completions_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.area_quests(id);

--
-- Name: user_area_quest_completions user_area_quest_completions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_quest_completions
    ADD CONSTRAINT user_area_quest_completions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: user_area_stamps user_area_stamps_area_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_stamps
    ADD CONSTRAINT user_area_stamps_area_id_fkey FOREIGN KEY (area_id) REFERENCES public.areas(id);

--
-- Name: user_area_stamps user_area_stamps_reward_promo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_stamps
    ADD CONSTRAINT user_area_stamps_reward_promo_id_fkey FOREIGN KEY (reward_promo_id) REFERENCES public.promo_codes(id);

--
-- Name: user_area_stamps user_area_stamps_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_area_stamps
    ADD CONSTRAINT user_area_stamps_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: user_category_affinity user_category_affinity_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_category_affinity
    ADD CONSTRAINT user_category_affinity_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);

--
-- Name: user_category_affinity user_category_affinity_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_category_affinity
    ADD CONSTRAINT user_category_affinity_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: user_events user_events_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_events
    ADD CONSTRAINT user_events_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: user_events user_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_events
    ADD CONSTRAINT user_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: weekend_drops weekend_drops_city_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.weekend_drops
    ADD CONSTRAINT weekend_drops_city_id_fkey FOREIGN KEY (city_id) REFERENCES public.cities(id);

--
-- Name: weekend_drops weekend_drops_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.weekend_drops
    ADD CONSTRAINT weekend_drops_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id);

--
-- Name: wishlists wishlists_experience_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT wishlists_experience_id_fkey FOREIGN KEY (experience_id) REFERENCES public.experiences(id) ON DELETE CASCADE;

--
-- Name: wishlists wishlists_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT wishlists_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

--
-- Name: xp_events xp_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.xp_events
    ADD CONSTRAINT xp_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id);

--
-- Name: admin_audit_log; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.admin_audit_log ENABLE ROW LEVEL SECURITY;

--
-- Name: admin_audit_log admin_audit_log_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY admin_audit_log_read ON public.admin_audit_log FOR SELECT TO authenticated USING (private.is_admin());

--
-- Name: user_category_affinity affinity_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY affinity_read ON public.user_category_affinity FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_staff()));

--
-- Name: agreement_scopes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.agreement_scopes ENABLE ROW LEVEL SECURITY;

--
-- Name: agreement_scopes agreement_scopes_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY agreement_scopes_read ON public.agreement_scopes FOR SELECT TO authenticated USING (private.can_see_agreement(agreement_id));

--
-- Name: app_config; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.app_config ENABLE ROW LEVEL SECURITY;

--
-- Name: app_config app_config_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY app_config_admin_write ON public.app_config TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: app_config app_config_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY app_config_read ON public.app_config FOR SELECT TO anon, authenticated USING (true);

--
-- Name: area_quests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.area_quests ENABLE ROW LEVEL SECURITY;

--
-- Name: area_quests area_quests_admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY area_quests_admin ON public.area_quests TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: area_quests area_quests_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY area_quests_read ON public.area_quests FOR SELECT TO anon, authenticated USING ((is_live OR private.is_admin()));

--
-- Name: areas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.areas ENABLE ROW LEVEL SECURITY;

--
-- Name: areas areas_admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY areas_admin ON public.areas TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: areas areas_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY areas_read ON public.areas FOR SELECT TO anon, authenticated USING (true);

--
-- Name: blocks; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.blocks ENABLE ROW LEVEL SECURITY;

--
-- Name: blocks blocks_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blocks_own ON public.blocks TO authenticated USING ((blocker_id = auth.uid())) WITH CHECK (((blocker_id = auth.uid()) AND (blocked_id <> auth.uid())));

--
-- Name: booking_changes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.booking_changes ENABLE ROW LEVEL SECURITY;

--
-- Name: booking_changes booking_changes_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY booking_changes_read ON public.booking_changes FOR SELECT TO authenticated USING (private.can_see_booking(booking_id));

--
-- Name: booking_financials; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.booking_financials ENABLE ROW LEVEL SECURITY;

--
-- Name: booking_financials booking_financials_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY booking_financials_read ON public.booking_financials FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: booking_guests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.booking_guests ENABLE ROW LEVEL SECURITY;

--
-- Name: booking_guests booking_guests_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY booking_guests_read ON public.booking_guests FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.can_see_booking(booking_id)));

--
-- Name: bookings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

--
-- Name: bookings bookings_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY bookings_read ON public.bookings FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR (host_id = private.my_host_id()) OR private.is_booking_guest(id) OR private.is_staff()));

--
-- Name: broadcasts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.broadcasts ENABLE ROW LEVEL SECURITY;

--
-- Name: broadcasts broadcasts_admin_del; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY broadcasts_admin_del ON public.broadcasts FOR DELETE TO authenticated USING ((private.is_admin() AND (status = ANY (ARRAY['draft'::public.broadcast_status, 'scheduled'::public.broadcast_status]))));

--
-- Name: broadcasts broadcasts_admin_ins; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY broadcasts_admin_ins ON public.broadcasts FOR INSERT TO authenticated WITH CHECK (private.is_admin());

--
-- Name: broadcasts broadcasts_admin_upd; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY broadcasts_admin_upd ON public.broadcasts FOR UPDATE TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: broadcasts broadcasts_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY broadcasts_read ON public.broadcasts FOR SELECT TO authenticated USING (private.is_staff());

--
-- Name: categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

--
-- Name: categories categories_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY categories_admin_write ON public.categories TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: categories categories_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY categories_read ON public.categories FOR SELECT TO anon, authenticated USING (true);

--
-- Name: cities; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cities ENABLE ROW LEVEL SECURITY;

--
-- Name: cities cities_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cities_admin_write ON public.cities TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: cities cities_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cities_read ON public.cities FOR SELECT TO anon, authenticated USING (true);

--
-- Name: city_votes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.city_votes ENABLE ROW LEVEL SECURITY;

--
-- Name: city_votes city_votes_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY city_votes_own ON public.city_votes TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: collection_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.collection_items ENABLE ROW LEVEL SECURITY;

--
-- Name: collection_items collection_items_admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY collection_items_admin ON public.collection_items TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: collection_items collection_items_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY collection_items_read ON public.collection_items FOR SELECT TO anon, authenticated USING ((EXISTS ( SELECT 1
   FROM public.collections c
  WHERE ((c.id = collection_items.collection_id) AND ((c.is_active AND (c.starts_at <= now()) AND ((c.ends_at IS NULL) OR (c.ends_at > now()))) OR private.is_admin())))));

--
-- Name: collections; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.collections ENABLE ROW LEVEL SECURITY;

--
-- Name: collections collections_admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY collections_admin ON public.collections TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: collections collections_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY collections_read ON public.collections FOR SELECT TO anon, authenticated USING (((is_active AND (starts_at <= now()) AND ((ends_at IS NULL) OR (ends_at > now()))) OR private.is_admin()));

--
-- Name: commission_notices; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.commission_notices ENABLE ROW LEVEL SECURITY;

--
-- Name: commission_notices commission_notices_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY commission_notices_read ON public.commission_notices FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: commission_rules; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.commission_rules ENABLE ROW LEVEL SECURITY;

--
-- Name: commission_rules commission_rules_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY commission_rules_read ON public.commission_rules FOR SELECT TO authenticated USING (((host_id IS NULL) OR (host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: user_area_quest_completions completions_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY completions_read ON public.user_area_quest_completions FOR SELECT TO authenticated USING ((user_id = auth.uid()));

--
-- Name: consents; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.consents ENABLE ROW LEVEL SECURITY;

--
-- Name: consents consents_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY consents_insert ON public.consents FOR INSERT TO authenticated WITH CHECK ((user_id = auth.uid()));

--
-- Name: consents consents_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY consents_read ON public.consents FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_admin()));

--
-- Name: consents consents_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY consents_update ON public.consents FOR UPDATE TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: conversation_members; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.conversation_members ENABLE ROW LEVEL SECURITY;

--
-- Name: conversations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;

--
-- Name: conversations conversations_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY conversations_insert ON public.conversations FOR INSERT TO authenticated WITH CHECK (((user_id = auth.uid()) AND ((booking_id IS NULL) OR private.is_booking_owner(booking_id))));

--
-- Name: conversations conversations_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY conversations_read ON public.conversations FOR SELECT TO authenticated USING (private.can_see_conversation(id));

--
-- Name: credit_ledger; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.credit_ledger ENABLE ROW LEVEL SECURITY;

--
-- Name: credit_ledger credit_ledger_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY credit_ledger_read ON public.credit_ledger FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_finance()));

--
-- Name: data_export_requests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.data_export_requests ENABLE ROW LEVEL SECURITY;

--
-- Name: data_export_requests data_export_requests_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY data_export_requests_read ON public.data_export_requests FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_admin()));

--
-- Name: deletion_requests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.deletion_requests ENABLE ROW LEVEL SECURITY;

--
-- Name: deletion_requests deletion_requests_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY deletion_requests_read ON public.deletion_requests FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_admin()));

--
-- Name: devices; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.devices ENABLE ROW LEVEL SECURITY;

--
-- Name: devices devices_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY devices_own ON public.devices TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: disputes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.disputes ENABLE ROW LEVEL SECURITY;

--
-- Name: disputes disputes_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY disputes_read ON public.disputes FOR SELECT TO authenticated USING ((private.is_booking_host(booking_id) OR private.is_staff()));

--
-- Name: emergency_contacts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.emergency_contacts ENABLE ROW LEVEL SECURITY;

--
-- Name: emergency_contacts emergency_contacts_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY emergency_contacts_own ON public.emergency_contacts TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: exchange_rates; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.exchange_rates ENABLE ROW LEVEL SECURITY;

--
-- Name: exchange_rates exchange_rates_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY exchange_rates_admin_write ON public.exchange_rates TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: exchange_rates exchange_rates_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY exchange_rates_read ON public.exchange_rates FOR SELECT TO anon, authenticated USING (true);

--
-- Name: experience_photos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.experience_photos ENABLE ROW LEVEL SECURITY;

--
-- Name: experience_photos experience_photos_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experience_photos_read ON public.experience_photos FOR SELECT TO anon, authenticated USING ((private.experience_is_live(experience_id) OR private.owns_experience(experience_id) OR private.is_staff()));

--
-- Name: experience_photos experience_photos_write_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experience_photos_write_own ON public.experience_photos TO authenticated USING (private.experience_is_editable(experience_id)) WITH CHECK (private.experience_is_editable(experience_id));

--
-- Name: experience_scores; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.experience_scores ENABLE ROW LEVEL SECURITY;

--
-- Name: experience_scores experience_scores_staff; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experience_scores_staff ON public.experience_scores FOR SELECT TO authenticated USING (private.is_staff());

--
-- Name: experience_versions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.experience_versions ENABLE ROW LEVEL SECURITY;

--
-- Name: experience_versions experience_versions_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experience_versions_read ON public.experience_versions FOR SELECT TO authenticated USING ((private.owns_experience(experience_id) OR private.is_admin()));

--
-- Name: experiences; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.experiences ENABLE ROW LEVEL SECURITY;

--
-- Name: experiences experiences_admin_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experiences_admin_update ON public.experiences FOR UPDATE TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: experiences experiences_delete_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experiences_delete_own ON public.experiences FOR DELETE TO authenticated USING (((host_id = private.my_host_id()) AND (status = 'draft'::public.experience_status)));

--
-- Name: experiences experiences_insert_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experiences_insert_own ON public.experiences FOR INSERT TO authenticated WITH CHECK (((host_id = private.my_host_id()) AND (status = 'draft'::public.experience_status)));

--
-- Name: experiences experiences_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experiences_read ON public.experiences FOR SELECT TO anon, authenticated USING ((((status = 'live'::public.experience_status) AND ((NOT is_mystery) OR private.mystery_revealed(id))) OR (host_id = private.my_host_id()) OR private.is_staff()));

--
-- Name: experiences experiences_update_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experiences_update_own ON public.experiences FOR UPDATE TO authenticated USING (((host_id = private.my_host_id()) AND (status = ANY (ARRAY['draft'::public.experience_status, 'changes_requested'::public.experience_status])))) WITH CHECK (((host_id = private.my_host_id()) AND (status = ANY (ARRAY['draft'::public.experience_status, 'changes_requested'::public.experience_status]))));

--
-- Name: faq_articles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.faq_articles ENABLE ROW LEVEL SECURITY;

--
-- Name: faq_articles faq_articles_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY faq_articles_admin_write ON public.faq_articles TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: faq_articles faq_articles_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY faq_articles_read ON public.faq_articles FOR SELECT TO anon, authenticated USING (true);

--
-- Name: faq_votes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.faq_votes ENABLE ROW LEVEL SECURITY;

--
-- Name: faq_votes faq_votes_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY faq_votes_own ON public.faq_votes TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: feature_flags; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.feature_flags ENABLE ROW LEVEL SECURITY;

--
-- Name: feature_flags feature_flags_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY feature_flags_admin_write ON public.feature_flags TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: feature_flags feature_flags_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY feature_flags_read ON public.feature_flags FOR SELECT TO anon, authenticated USING (true);

--
-- Name: friend_requests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.friend_requests ENABLE ROW LEVEL SECURITY;

--
-- Name: friend_requests friend_requests_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY friend_requests_read ON public.friend_requests FOR SELECT TO authenticated USING (((from_user_id = auth.uid()) OR (to_user_id = auth.uid()) OR private.is_admin()));

--
-- Name: friendships; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;

--
-- Name: friendships friendships_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY friendships_read ON public.friendships FOR SELECT TO authenticated USING (((user_a = auth.uid()) OR (user_b = auth.uid()) OR private.is_admin()));

--
-- Name: great_guest_awards; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.great_guest_awards ENABLE ROW LEVEL SECURITY;

--
-- Name: great_guest_awards great_guest_awards_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY great_guest_awards_insert ON public.great_guest_awards FOR INSERT TO authenticated WITH CHECK (((host_id = private.my_host_id()) AND (EXISTS ( SELECT 1
   FROM (public.booking_guests g
     JOIN public.bookings b ON ((b.id = g.booking_id)))
  WHERE ((g.id = great_guest_awards.booking_guest_id) AND (b.host_id = private.my_host_id()))))));

--
-- Name: great_guest_awards great_guest_awards_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY great_guest_awards_read ON public.great_guest_awards FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR (EXISTS ( SELECT 1
   FROM public.booking_guests g
  WHERE ((g.id = great_guest_awards.booking_guest_id) AND (g.user_id = auth.uid())))) OR private.is_admin()));

--
-- Name: host_applications; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.host_applications ENABLE ROW LEVEL SECURITY;

--
-- Name: host_applications host_applications_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY host_applications_insert ON public.host_applications FOR INSERT TO authenticated WITH CHECK ((user_id = auth.uid()));

--
-- Name: host_applications host_applications_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY host_applications_read ON public.host_applications FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_admin()));

--
-- Name: host_commission_agreements; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.host_commission_agreements ENABLE ROW LEVEL SECURITY;

--
-- Name: host_commission_agreements host_commission_agreements_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY host_commission_agreements_read ON public.host_commission_agreements FOR SELECT TO authenticated USING ((private.is_finance() OR ((host_id = private.my_host_id()) AND (status <> 'draft'::public.agreement_status))));

--
-- Name: host_ledger; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.host_ledger ENABLE ROW LEVEL SECURITY;

--
-- Name: host_ledger host_ledger_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY host_ledger_read ON public.host_ledger FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: hosts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.hosts ENABLE ROW LEVEL SECURITY;

--
-- Name: hosts hosts_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY hosts_read ON public.hosts FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_staff()));

--
-- Name: hosts hosts_update_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY hosts_update_own ON public.hosts FOR UPDATE TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: legal_acceptances; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.legal_acceptances ENABLE ROW LEVEL SECURITY;

--
-- Name: legal_acceptances legal_acceptances_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY legal_acceptances_insert ON public.legal_acceptances FOR INSERT TO authenticated WITH CHECK ((user_id = auth.uid()));

--
-- Name: legal_acceptances legal_acceptances_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY legal_acceptances_read ON public.legal_acceptances FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_admin()));

--
-- Name: legal_documents; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.legal_documents ENABLE ROW LEVEL SECURITY;

--
-- Name: legal_documents legal_documents_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY legal_documents_admin_write ON public.legal_documents TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: legal_documents legal_documents_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY legal_documents_read ON public.legal_documents FOR SELECT TO anon, authenticated USING ((((published_at IS NOT NULL) AND (published_at <= now())) OR private.is_admin()));

--
-- Name: level_perks; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.level_perks ENABLE ROW LEVEL SECURITY;

--
-- Name: level_perks level_perks_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY level_perks_admin_write ON public.level_perks TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: level_perks level_perks_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY level_perks_read ON public.level_perks FOR SELECT TO anon, authenticated USING (true);

--
-- Name: levels; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.levels ENABLE ROW LEVEL SECURITY;

--
-- Name: levels levels_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY levels_admin_write ON public.levels TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: levels levels_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY levels_read ON public.levels FOR SELECT TO anon, authenticated USING (true);

--
-- Name: listing_reviews; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.listing_reviews ENABLE ROW LEVEL SECURITY;

--
-- Name: listing_reviews listing_reviews_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY listing_reviews_read ON public.listing_reviews FOR SELECT TO authenticated USING ((private.owns_experience(experience_id) OR private.is_admin()));

--
-- Name: conversation_members members_mute; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY members_mute ON public.conversation_members FOR UPDATE TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: conversation_members members_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY members_read ON public.conversation_members FOR SELECT TO authenticated USING (private.can_see_conversation(conversation_id));

--
-- Name: messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: messages messages_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY messages_insert ON public.messages FOR INSERT TO authenticated WITH CHECK (((sender_id = auth.uid()) AND private.message_sender_ok(conversation_id, sender_type) AND (NOT private.direct_chat_blocked(conversation_id))));

--
-- Name: messages messages_mark_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY messages_mark_read ON public.messages FOR UPDATE TO authenticated USING ((private.can_see_conversation(conversation_id) AND (sender_id IS DISTINCT FROM auth.uid()))) WITH CHECK (private.can_see_conversation(conversation_id));

--
-- Name: messages messages_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY messages_read ON public.messages FOR SELECT TO authenticated USING ((private.can_see_conversation(conversation_id) AND (NOT private.is_blocked_between(auth.uid(), sender_id))));

--
-- Name: neighbourhoods; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.neighbourhoods ENABLE ROW LEVEL SECURITY;

--
-- Name: neighbourhoods neighbourhoods_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY neighbourhoods_admin_write ON public.neighbourhoods TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: neighbourhoods neighbourhoods_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY neighbourhoods_read ON public.neighbourhoods FOR SELECT TO anon, authenticated USING (true);

--
-- Name: notification_preferences; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.notification_preferences ENABLE ROW LEVEL SECURITY;

--
-- Name: notification_preferences notification_preferences_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY notification_preferences_own ON public.notification_preferences TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: notifications; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

--
-- Name: notifications notifications_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY notifications_own ON public.notifications TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: swipe_skips own skips; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "own skips" ON public.swipe_skips TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

--
-- Name: passport_check_in_attempts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.passport_check_in_attempts ENABLE ROW LEVEL SECURITY;

--
-- Name: passport_reminders; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.passport_reminders ENABLE ROW LEVEL SECURITY;

--
-- Name: payment_issues; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payment_issues ENABLE ROW LEVEL SECURITY;

--
-- Name: payment_issues payment_issues_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payment_issues_read ON public.payment_issues FOR SELECT TO authenticated USING (private.is_finance());

--
-- Name: payment_methods; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;

--
-- Name: payment_methods payment_methods_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payment_methods_own ON public.payment_methods TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: payment_shares; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payment_shares ENABLE ROW LEVEL SECURITY;

--
-- Name: payment_shares payment_shares_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payment_shares_read ON public.payment_shares FOR SELECT TO authenticated USING (((payer_user_id = auth.uid()) OR private.is_booking_owner(booking_id) OR private.is_staff()));

--
-- Name: payments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;

--
-- Name: payments payments_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payments_read ON public.payments FOR SELECT TO authenticated USING ((private.is_booking_owner(booking_id) OR private.is_staff()));

--
-- Name: payout_batches; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payout_batches ENABLE ROW LEVEL SECURITY;

--
-- Name: payout_batches payout_batches_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payout_batches_read ON public.payout_batches FOR SELECT TO authenticated USING (private.is_finance());

--
-- Name: price_history; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.price_history ENABLE ROW LEVEL SECURITY;

--
-- Name: price_history price_history_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY price_history_read ON public.price_history FOR SELECT TO authenticated USING ((private.owns_experience(experience_id) OR private.is_admin()));

--
-- Name: profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: profiles profiles_read_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY profiles_read_own ON public.profiles FOR SELECT TO authenticated USING (((id = auth.uid()) OR private.is_support()));

--
-- Name: profiles profiles_update_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY profiles_update_own ON public.profiles FOR UPDATE TO authenticated USING ((id = auth.uid())) WITH CHECK ((id = auth.uid()));

--
-- Name: promo_codes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;

--
-- Name: promo_codes promo_codes_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_codes_admin_write ON public.promo_codes TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: promo_codes promo_codes_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_codes_read ON public.promo_codes FOR SELECT TO authenticated USING ((private.is_finance() OR (is_active AND (NOT requires_entitlement) AND ((starts_at IS NULL) OR (starts_at <= now())) AND ((ends_at IS NULL) OR (ends_at >= now()))) OR (EXISTS ( SELECT 1
   FROM public.promo_entitlements pe
  WHERE ((pe.promo_code_id = promo_codes.id) AND (pe.user_id = auth.uid())))) OR (is_active AND (private.my_host_id() IS NOT NULL))));

--
-- Name: promo_entitlements; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.promo_entitlements ENABLE ROW LEVEL SECURITY;

--
-- Name: promo_entitlements promo_entitlements_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_entitlements_read ON public.promo_entitlements FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_finance()));

--
-- Name: promo_host_optins; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.promo_host_optins ENABLE ROW LEVEL SECURITY;

--
-- Name: promo_host_optins promo_host_optins_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_host_optins_read ON public.promo_host_optins FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: promo_redemptions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.promo_redemptions ENABLE ROW LEVEL SECURITY;

--
-- Name: promo_redemptions promo_redemptions_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_redemptions_read ON public.promo_redemptions FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_finance()));

--
-- Name: promo_scopes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.promo_scopes ENABLE ROW LEVEL SECURITY;

--
-- Name: promo_scopes promo_scopes_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_scopes_admin_write ON public.promo_scopes TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: promo_scopes promo_scopes_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY promo_scopes_read ON public.promo_scopes FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: reconciliation_runs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.reconciliation_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: reconciliation_runs reconciliation_runs_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reconciliation_runs_read ON public.reconciliation_runs FOR SELECT TO authenticated USING (private.is_finance());

--
-- Name: referrals; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.referrals ENABLE ROW LEVEL SECURITY;

--
-- Name: referrals referrals_read_staff; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY referrals_read_staff ON public.referrals FOR SELECT TO authenticated USING (private.is_finance());

--
-- Name: refunds; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.refunds ENABLE ROW LEVEL SECURITY;

--
-- Name: refunds refunds_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY refunds_read ON public.refunds FOR SELECT TO authenticated USING ((private.is_booking_owner(booking_id) OR private.is_booking_host(booking_id) OR private.is_staff()));

--
-- Name: passport_reminders reminders_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reminders_own ON public.passport_reminders TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: reports; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;

--
-- Name: reports reports_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reports_insert ON public.reports FOR INSERT TO authenticated WITH CHECK ((reporter_id = auth.uid()));

--
-- Name: reports reports_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reports_read ON public.reports FOR SELECT TO authenticated USING (((reporter_id = auth.uid()) OR private.is_support()));

--
-- Name: reports reports_staff_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reports_staff_update ON public.reports FOR UPDATE TO authenticated USING (private.is_support()) WITH CHECK (private.is_support());

--
-- Name: review_votes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.review_votes ENABLE ROW LEVEL SECURITY;

--
-- Name: review_votes review_votes_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY review_votes_own ON public.review_votes TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: reviews; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

--
-- Name: reviews reviews_delete_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reviews_delete_own ON public.reviews FOR DELETE TO authenticated USING ((user_id = auth.uid()));

--
-- Name: reviews reviews_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reviews_insert ON public.reviews FOR INSERT TO authenticated WITH CHECK (((user_id = auth.uid()) AND (EXISTS ( SELECT 1
   FROM public.bookings b
  WHERE ((b.id = reviews.booking_id) AND (b.user_id = auth.uid()) AND (b.status = 'completed'::public.booking_status))))));

--
-- Name: reviews reviews_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reviews_read ON public.reviews FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.owns_experience(experience_id) OR private.is_staff()));

--
-- Name: reviews reviews_update_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reviews_update_own ON public.reviews FOR UPDATE TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: reward_grants; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.reward_grants ENABLE ROW LEVEL SECURITY;

--
-- Name: reward_grants reward_grants_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reward_grants_read ON public.reward_grants FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_staff()));

--
-- Name: reward_rules; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.reward_rules ENABLE ROW LEVEL SECURITY;

--
-- Name: reward_rules reward_rules_admin_del; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reward_rules_admin_del ON public.reward_rules FOR DELETE TO authenticated USING (private.is_admin());

--
-- Name: reward_rules reward_rules_admin_ins; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reward_rules_admin_ins ON public.reward_rules FOR INSERT TO authenticated WITH CHECK (private.is_admin());

--
-- Name: reward_rules reward_rules_admin_upd; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reward_rules_admin_upd ON public.reward_rules FOR UPDATE TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: reward_rules reward_rules_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reward_rules_read ON public.reward_rules FOR SELECT TO authenticated USING (private.is_staff());

--
-- Name: settlements; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.settlements ENABLE ROW LEVEL SECURITY;

--
-- Name: settlements settlements_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY settlements_read ON public.settlements FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_finance()));

--
-- Name: slot_discounts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.slot_discounts ENABLE ROW LEVEL SECURITY;

--
-- Name: slot_discounts slot_discounts_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY slot_discounts_read ON public.slot_discounts FOR SELECT TO anon, authenticated USING (((is_active AND ((now() >= starts_at) AND (now() <= ends_at)) AND (EXISTS ( SELECT 1
   FROM public.slots s
  WHERE ((s.id = slot_discounts.slot_id) AND private.experience_is_live(s.experience_id))))) OR (EXISTS ( SELECT 1
   FROM public.slots s
  WHERE ((s.id = slot_discounts.slot_id) AND private.owns_experience(s.experience_id)))) OR private.is_staff()));

--
-- Name: slots; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.slots ENABLE ROW LEVEL SECURITY;

--
-- Name: slots slots_delete_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY slots_delete_own ON public.slots FOR DELETE TO authenticated USING ((private.owns_experience(experience_id) AND (seats_booked = 0) AND (seats_held = 0)));

--
-- Name: slots slots_insert_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY slots_insert_own ON public.slots FOR INSERT TO authenticated WITH CHECK (private.owns_experience(experience_id));

--
-- Name: slots slots_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY slots_read ON public.slots FOR SELECT TO anon, authenticated USING (((private.experience_is_live(experience_id) AND (status = ANY (ARRAY['open'::public.slot_status, 'full'::public.slot_status]))) OR private.owns_experience(experience_id) OR private.is_staff()));

--
-- Name: slots slots_update_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY slots_update_own ON public.slots FOR UPDATE TO authenticated USING (private.owns_experience(experience_id)) WITH CHECK ((private.owns_experience(experience_id) AND (capacity >= (seats_booked + seats_held))));

--
-- Name: sos_alerts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.sos_alerts ENABLE ROW LEVEL SECURITY;

--
-- Name: sos_alerts sos_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY sos_read ON public.sos_alerts FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_support()));

--
-- Name: squad_members; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.squad_members ENABLE ROW LEVEL SECURITY;

--
-- Name: squad_members squad_members_delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squad_members_delete ON public.squad_members FOR DELETE TO authenticated USING (((user_id = auth.uid()) OR private.is_squad_owner(squad_id)));

--
-- Name: squad_members squad_members_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squad_members_insert ON public.squad_members FOR INSERT TO authenticated WITH CHECK ((private.is_squad_owner(squad_id) AND private.can_join_squad(squad_id, user_id)));

--
-- Name: squad_members squad_members_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squad_members_read ON public.squad_members FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_squad_member(squad_id) OR private.is_squad_owner(squad_id)));

--
-- Name: squads; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.squads ENABLE ROW LEVEL SECURITY;

--
-- Name: squads squads_delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squads_delete ON public.squads FOR DELETE TO authenticated USING ((owner_id = auth.uid()));

--
-- Name: squads squads_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squads_insert ON public.squads FOR INSERT TO authenticated WITH CHECK ((owner_id = auth.uid()));

--
-- Name: squads squads_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squads_read ON public.squads FOR SELECT TO authenticated USING (((owner_id = auth.uid()) OR private.is_squad_member(id)));

--
-- Name: squads squads_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY squads_update ON public.squads FOR UPDATE TO authenticated USING ((owner_id = auth.uid())) WITH CHECK ((owner_id = auth.uid()));

--
-- Name: user_area_stamps stamps_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY stamps_read ON public.user_area_stamps FOR SELECT TO authenticated USING ((user_id = auth.uid()));

--
-- Name: user_area_stamps stamps_seen; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY stamps_seen ON public.user_area_stamps FOR UPDATE TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: star_host_progress; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.star_host_progress ENABLE ROW LEVEL SECURITY;

--
-- Name: star_host_progress star_host_progress_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY star_host_progress_read ON public.star_host_progress FOR SELECT TO authenticated USING (((host_id = private.my_host_id()) OR private.is_admin()));

--
-- Name: streaks; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.streaks ENABLE ROW LEVEL SECURITY;

--
-- Name: streaks streaks_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY streaks_read ON public.streaks FOR SELECT TO authenticated USING ((user_id = auth.uid()));

--
-- Name: support_tickets; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.support_tickets ENABLE ROW LEVEL SECURITY;

--
-- Name: support_tickets support_tickets_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_tickets_insert ON public.support_tickets FOR INSERT TO authenticated WITH CHECK ((user_id = auth.uid()));

--
-- Name: support_tickets support_tickets_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_tickets_read ON public.support_tickets FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_support()));

--
-- Name: support_tickets support_tickets_staff_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_tickets_staff_update ON public.support_tickets FOR UPDATE TO authenticated USING (private.is_support()) WITH CHECK (private.is_support());

--
-- Name: swipe_skips; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.swipe_skips ENABLE ROW LEVEL SECURITY;

--
-- Name: trivia_attempts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.trivia_attempts ENABLE ROW LEVEL SECURITY;

--
-- Name: trivia_attempts trivia_attempts_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY trivia_attempts_read ON public.trivia_attempts FOR SELECT TO authenticated USING ((user_id = auth.uid()));

--
-- Name: trivia_questions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.trivia_questions ENABLE ROW LEVEL SECURITY;

--
-- Name: trivia_questions trivia_questions_admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY trivia_questions_admin ON public.trivia_questions TO authenticated USING (private.is_admin()) WITH CHECK (private.is_admin());

--
-- Name: user_area_quest_completions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_area_quest_completions ENABLE ROW LEVEL SECURITY;

--
-- Name: user_area_stamps; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_area_stamps ENABLE ROW LEVEL SECURITY;

--
-- Name: user_category_affinity; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_category_affinity ENABLE ROW LEVEL SECURITY;

--
-- Name: user_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_events ENABLE ROW LEVEL SECURITY;

--
-- Name: user_events user_events_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_events_insert ON public.user_events FOR INSERT TO authenticated WITH CHECK (((user_id = auth.uid()) AND ((event_type = 'search_click'::public.discovery_event) OR (query IS NULL))));

--
-- Name: user_events user_events_staff_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_events_staff_read ON public.user_events FOR SELECT TO authenticated USING (private.is_staff());

--
-- Name: user_roles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

--
-- Name: user_roles user_roles_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_roles_read ON public.user_roles FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR private.is_admin()));

--
-- Name: webhook_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.webhook_events ENABLE ROW LEVEL SECURITY;

--
-- Name: webhook_events webhook_events_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY webhook_events_read ON public.webhook_events FOR SELECT TO authenticated USING (private.is_finance());

--
-- Name: weekend_drops; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.weekend_drops ENABLE ROW LEVEL SECURITY;

--
-- Name: weekend_drops weekend_drops_delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY weekend_drops_delete ON public.weekend_drops FOR DELETE TO authenticated USING ((private.is_admin() AND (sent_at IS NULL)));

--
-- Name: weekend_drops weekend_drops_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY weekend_drops_insert ON public.weekend_drops FOR INSERT TO authenticated WITH CHECK (private.is_admin());

--
-- Name: weekend_drops weekend_drops_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY weekend_drops_read ON public.weekend_drops FOR SELECT TO authenticated USING (private.is_staff());

--
-- Name: wishlists; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;

--
-- Name: wishlists wishlists_own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY wishlists_own ON public.wishlists TO authenticated USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));

--
-- Name: xp_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.xp_events ENABLE ROW LEVEL SECURITY;

--
-- Name: xp_events xp_events_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY xp_events_read ON public.xp_events FOR SELECT TO authenticated USING ((user_id = auth.uid()));

--
-- Name: SCHEMA private; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA private TO anon;
GRANT USAGE ON SCHEMA private TO authenticated;
GRANT USAGE ON SCHEMA private TO service_role;

--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON SCHEMA public TO service_role;

--
-- Name: FUNCTION apply_reschedule(p_booking uuid, p_slot uuid, p_actor uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.apply_reschedule(p_booking uuid, p_slot uuid, p_actor uuid) FROM PUBLIC;

--
-- Name: FUNCTION broadcast_audience(p_broadcast uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.broadcast_audience(p_broadcast uuid) FROM PUBLIC;

--
-- Name: FUNCTION can_cancel(p_booking uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.can_cancel(p_booking uuid) FROM PUBLIC;

--
-- Name: FUNCTION can_join_squad(s uuid, u uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.can_join_squad(s uuid, u uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.can_join_squad(s uuid, u uuid) TO authenticated;

--
-- Name: FUNCTION can_move(p_booking uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.can_move(p_booking uuid) FROM PUBLIC;

--
-- Name: FUNCTION can_see_agreement(a uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.can_see_agreement(a uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.can_see_agreement(a uuid) TO anon;
GRANT ALL ON FUNCTION private.can_see_agreement(a uuid) TO authenticated;
GRANT ALL ON FUNCTION private.can_see_agreement(a uuid) TO service_role;

--
-- Name: FUNCTION can_see_booking(b uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.can_see_booking(b uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.can_see_booking(b uuid) TO anon;
GRANT ALL ON FUNCTION private.can_see_booking(b uuid) TO authenticated;
GRANT ALL ON FUNCTION private.can_see_booking(b uuid) TO service_role;

--
-- Name: FUNCTION can_see_conversation(c uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.can_see_conversation(c uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.can_see_conversation(c uuid) TO anon;
GRANT ALL ON FUNCTION private.can_see_conversation(c uuid) TO authenticated;
GRANT ALL ON FUNCTION private.can_see_conversation(c uuid) TO service_role;

--
-- Name: FUNCTION cfg(k text); Type: ACL; Schema: private; Owner: -
--

GRANT ALL ON FUNCTION private.cfg(k text) TO anon;
GRANT ALL ON FUNCTION private.cfg(k text) TO authenticated;

--
-- Name: FUNCTION complete_area_quest(p_user uuid, p_quest uuid, p_source public.quest_completion_source, p_photo text, p_public boolean, p_consent boolean); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.complete_area_quest(p_user uuid, p_quest uuid, p_source public.quest_completion_source, p_photo text, p_public boolean, p_consent boolean) FROM PUBLIC;

--
-- Name: FUNCTION direct_chat_blocked(c uuid); Type: ACL; Schema: private; Owner: -
--

GRANT ALL ON FUNCTION private.direct_chat_blocked(c uuid) TO anon;
GRANT ALL ON FUNCTION private.direct_chat_blocked(c uuid) TO authenticated;

--
-- Name: FUNCTION ensure_trip_group(p_slot uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.ensure_trip_group(p_slot uuid) FROM PUBLIC;

--
-- Name: FUNCTION experience_is_editable(exp uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.experience_is_editable(exp uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.experience_is_editable(exp uuid) TO anon;
GRANT ALL ON FUNCTION private.experience_is_editable(exp uuid) TO authenticated;
GRANT ALL ON FUNCTION private.experience_is_editable(exp uuid) TO service_role;

--
-- Name: FUNCTION experience_is_live(exp uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.experience_is_live(exp uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.experience_is_live(exp uuid) TO anon;
GRANT ALL ON FUNCTION private.experience_is_live(exp uuid) TO authenticated;
GRANT ALL ON FUNCTION private.experience_is_live(exp uuid) TO service_role;

--
-- Name: FUNCTION handle_new_user(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.handle_new_user() FROM PUBLIC;

--
-- Name: FUNCTION has_role(r public.user_role); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.has_role(r public.user_role) FROM PUBLIC;
GRANT ALL ON FUNCTION private.has_role(r public.user_role) TO anon;
GRANT ALL ON FUNCTION private.has_role(r public.user_role) TO authenticated;
GRANT ALL ON FUNCTION private.has_role(r public.user_role) TO service_role;

--
-- Name: FUNCTION haversine_km(lat1 numeric, lng1 numeric, lat2 numeric, lng2 numeric); Type: ACL; Schema: private; Owner: -
--

GRANT ALL ON FUNCTION private.haversine_km(lat1 numeric, lng1 numeric, lat2 numeric, lng2 numeric) TO anon;
GRANT ALL ON FUNCTION private.haversine_km(lat1 numeric, lng1 numeric, lat2 numeric, lng2 numeric) TO authenticated;

--
-- Name: FUNCTION is_admin(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_admin() FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_admin() TO anon;
GRANT ALL ON FUNCTION private.is_admin() TO authenticated;
GRANT ALL ON FUNCTION private.is_admin() TO service_role;

--
-- Name: FUNCTION is_blocked_between(a uuid, b uuid); Type: ACL; Schema: private; Owner: -
--

GRANT ALL ON FUNCTION private.is_blocked_between(a uuid, b uuid) TO anon;
GRANT ALL ON FUNCTION private.is_blocked_between(a uuid, b uuid) TO authenticated;

--
-- Name: FUNCTION is_booking_guest(b uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_booking_guest(b uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_booking_guest(b uuid) TO anon;
GRANT ALL ON FUNCTION private.is_booking_guest(b uuid) TO authenticated;
GRANT ALL ON FUNCTION private.is_booking_guest(b uuid) TO service_role;

--
-- Name: FUNCTION is_booking_host(b uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_booking_host(b uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_booking_host(b uuid) TO anon;
GRANT ALL ON FUNCTION private.is_booking_host(b uuid) TO authenticated;
GRANT ALL ON FUNCTION private.is_booking_host(b uuid) TO service_role;

--
-- Name: FUNCTION is_booking_owner(b uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_booking_owner(b uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_booking_owner(b uuid) TO anon;
GRANT ALL ON FUNCTION private.is_booking_owner(b uuid) TO authenticated;
GRANT ALL ON FUNCTION private.is_booking_owner(b uuid) TO service_role;

--
-- Name: FUNCTION is_conversation_member(c uuid); Type: ACL; Schema: private; Owner: -
--

GRANT ALL ON FUNCTION private.is_conversation_member(c uuid) TO anon;
GRANT ALL ON FUNCTION private.is_conversation_member(c uuid) TO authenticated;

--
-- Name: FUNCTION is_finance(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_finance() FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_finance() TO anon;
GRANT ALL ON FUNCTION private.is_finance() TO authenticated;
GRANT ALL ON FUNCTION private.is_finance() TO service_role;

--
-- Name: FUNCTION is_new_guest(p_user uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_new_guest(p_user uuid) FROM PUBLIC;

--
-- Name: FUNCTION is_squad_member(s uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_squad_member(s uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_squad_member(s uuid) TO anon;
GRANT ALL ON FUNCTION private.is_squad_member(s uuid) TO authenticated;
GRANT ALL ON FUNCTION private.is_squad_member(s uuid) TO service_role;

--
-- Name: FUNCTION is_squad_owner(s uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_squad_owner(s uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_squad_owner(s uuid) TO anon;
GRANT ALL ON FUNCTION private.is_squad_owner(s uuid) TO authenticated;
GRANT ALL ON FUNCTION private.is_squad_owner(s uuid) TO service_role;

--
-- Name: FUNCTION is_staff(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_staff() FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_staff() TO anon;
GRANT ALL ON FUNCTION private.is_staff() TO authenticated;
GRANT ALL ON FUNCTION private.is_staff() TO service_role;

--
-- Name: FUNCTION is_support(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.is_support() FROM PUBLIC;
GRANT ALL ON FUNCTION private.is_support() TO anon;
GRANT ALL ON FUNCTION private.is_support() TO authenticated;
GRANT ALL ON FUNCTION private.is_support() TO service_role;

--
-- Name: FUNCTION message_sender_ok(c uuid, st public.message_sender_type); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.message_sender_ok(c uuid, st public.message_sender_type) FROM PUBLIC;
GRANT ALL ON FUNCTION private.message_sender_ok(c uuid, st public.message_sender_type) TO anon;
GRANT ALL ON FUNCTION private.message_sender_ok(c uuid, st public.message_sender_type) TO authenticated;
GRANT ALL ON FUNCTION private.message_sender_ok(c uuid, st public.message_sender_type) TO service_role;

--
-- Name: FUNCTION my_host_id(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.my_host_id() FROM PUBLIC;
GRANT ALL ON FUNCTION private.my_host_id() TO anon;
GRANT ALL ON FUNCTION private.my_host_id() TO authenticated;
GRANT ALL ON FUNCTION private.my_host_id() TO service_role;

--
-- Name: FUNCTION mystery_revealed(exp uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.mystery_revealed(exp uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.mystery_revealed(exp uuid) TO anon;
GRANT ALL ON FUNCTION private.mystery_revealed(exp uuid) TO authenticated;

--
-- Name: FUNCTION on_guest_checked_in(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.on_guest_checked_in() FROM PUBLIC;

--
-- Name: FUNCTION owns_experience(exp uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.owns_experience(exp uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION private.owns_experience(exp uuid) TO anon;
GRANT ALL ON FUNCTION private.owns_experience(exp uuid) TO authenticated;
GRANT ALL ON FUNCTION private.owns_experience(exp uuid) TO service_role;

--
-- Name: FUNCTION referral_config(p_key text, p_default integer); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.referral_config(p_key text, p_default integer) FROM PUBLIC;

--
-- Name: FUNCTION reward_allowed(p_rule uuid, p_user uuid); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.reward_allowed(p_rule uuid, p_user uuid) FROM PUBLIC;

--
-- Name: FUNCTION reward_referrer(); Type: ACL; Schema: private; Owner: -
--

REVOKE ALL ON FUNCTION private.reward_referrer() FROM PUBLIC;

--
-- Name: FUNCTION slot_seat_price(p_slot uuid); Type: ACL; Schema: private; Owner: -
--

GRANT ALL ON FUNCTION private.slot_seat_price(p_slot uuid) TO anon;
GRANT ALL ON FUNCTION private.slot_seat_price(p_slot uuid) TO authenticated;

--
-- Name: FUNCTION approve_payout_batch(p_batch uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.approve_payout_batch(p_batch uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.approve_payout_batch(p_batch uuid) TO authenticated;

--
-- Name: FUNCTION area_for_experience(p_experience uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.area_for_experience(p_experience uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.area_for_experience(p_experience uuid) TO anon;
GRANT ALL ON FUNCTION public.area_for_experience(p_experience uuid) TO authenticated;

--
-- Name: FUNCTION complete_onboarding(p_name text, p_interests text[], p_city uuid, p_deal_alerts boolean); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.complete_onboarding(p_name text, p_interests text[], p_city uuid, p_deal_alerts boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION public.complete_onboarding(p_name text, p_interests text[], p_city uuid, p_deal_alerts boolean) TO authenticated;

--
-- Name: FUNCTION discover(p_rail text, p_city uuid, p_lat numeric, p_lng numeric, p_query text, p_filters jsonb, p_cursor text, p_limit integer); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.discover(p_rail text, p_city uuid, p_lat numeric, p_lng numeric, p_query text, p_filters jsonb, p_cursor text, p_limit integer) FROM PUBLIC;
GRANT ALL ON FUNCTION public.discover(p_rail text, p_city uuid, p_lat numeric, p_lng numeric, p_query text, p_filters jsonb, p_cursor text, p_limit integer) TO anon;
GRANT ALL ON FUNCTION public.discover(p_rail text, p_city uuid, p_lat numeric, p_lng numeric, p_query text, p_filters jsonb, p_cursor text, p_limit integer) TO authenticated;

--
-- Name: FUNCTION home_feed(p_city uuid, p_lat numeric, p_lng numeric, p_per_row integer); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.home_feed(p_city uuid, p_lat numeric, p_lng numeric, p_per_row integer) FROM PUBLIC;
GRANT ALL ON FUNCTION public.home_feed(p_city uuid, p_lat numeric, p_lng numeric, p_per_row integer) TO anon;
GRANT ALL ON FUNCTION public.home_feed(p_city uuid, p_lat numeric, p_lng numeric, p_per_row integer) TO authenticated;

--
-- Name: FUNCTION host_reply_review(p_review uuid, p_reply text); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.host_reply_review(p_review uuid, p_reply text) FROM PUBLIC;
GRANT ALL ON FUNCTION public.host_reply_review(p_review uuid, p_reply text) TO authenticated;

--
-- Name: FUNCTION mark_sos_safe(p_alert uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.mark_sos_safe(p_alert uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.mark_sos_safe(p_alert uuid) TO authenticated;

--
-- Name: FUNCTION my_referral_state(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.my_referral_state() FROM PUBLIC;
GRANT ALL ON FUNCTION public.my_referral_state() TO authenticated;

--
-- Name: FUNCTION my_session_state(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.my_session_state() FROM PUBLIC;
GRANT ALL ON FUNCTION public.my_session_state() TO authenticated;
GRANT ALL ON FUNCTION public.my_session_state() TO anon;

--
-- Name: FUNCTION passport_area(p_area uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.passport_area(p_area uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.passport_area(p_area uuid) TO anon;
GRANT ALL ON FUNCTION public.passport_area(p_area uuid) TO authenticated;

--
-- Name: FUNCTION passport_check_in(p_user uuid, p_quest uuid, p_lat numeric, p_lng numeric, p_accuracy_m numeric, p_mocked boolean, p_photo text, p_public boolean, p_consent boolean); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.passport_check_in(p_user uuid, p_quest uuid, p_lat numeric, p_lng numeric, p_accuracy_m numeric, p_mocked boolean, p_photo text, p_public boolean, p_consent boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION public.passport_check_in(p_user uuid, p_quest uuid, p_lat numeric, p_lng numeric, p_accuracy_m numeric, p_mocked boolean, p_photo text, p_public boolean, p_consent boolean) TO service_role;

--
-- Name: FUNCTION passport_city(p_city text); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.passport_city(p_city text) FROM PUBLIC;
GRANT ALL ON FUNCTION public.passport_city(p_city text) TO anon;
GRANT ALL ON FUNCTION public.passport_city(p_city text) TO authenticated;

--
-- Name: FUNCTION raise_sos(p_booking uuid, p_lat numeric, p_lng numeric, p_accuracy integer, p_notify_contacts boolean, p_notify_team boolean, p_contacts uuid[]); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.raise_sos(p_booking uuid, p_lat numeric, p_lng numeric, p_accuracy integer, p_notify_contacts boolean, p_notify_team boolean, p_contacts uuid[]) FROM PUBLIC;
GRANT ALL ON FUNCTION public.raise_sos(p_booking uuid, p_lat numeric, p_lng numeric, p_accuracy integer, p_notify_contacts boolean, p_notify_team boolean, p_contacts uuid[]) TO authenticated;

--
-- Name: FUNCTION redeem_referral_code(p_code text); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.redeem_referral_code(p_code text) FROM PUBLIC;
GRANT ALL ON FUNCTION public.redeem_referral_code(p_code text) TO authenticated;

--
-- Name: FUNCTION refresh_experience_scores(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.refresh_experience_scores() FROM PUBLIC;

--
-- Name: FUNCTION refresh_user_affinity(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.refresh_user_affinity() FROM PUBLIC;

--
-- Name: FUNCTION reschedule_options(p_booking uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.reschedule_options(p_booking uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.reschedule_options(p_booking uuid) TO authenticated;

--
-- Name: FUNCTION set_host_status(p_slot uuid, p_status public.host_live_status); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.set_host_status(p_slot uuid, p_status public.host_live_status) FROM PUBLIC;
GRANT ALL ON FUNCTION public.set_host_status(p_slot uuid, p_status public.host_live_status) TO authenticated;

--
-- Name: FUNCTION update_sos_location(p_alert uuid, p_lat numeric, p_lng numeric, p_accuracy integer); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.update_sos_location(p_alert uuid, p_lat numeric, p_lng numeric, p_accuracy integer) FROM PUBLIC;
GRANT ALL ON FUNCTION public.update_sos_location(p_alert uuid, p_lat numeric, p_lng numeric, p_accuracy integer) TO authenticated;

--
-- Name: TABLE admin_audit_log; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.admin_audit_log TO authenticated;

--
-- Name: TABLE agreement_scopes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.agreement_scopes TO authenticated;

--
-- Name: TABLE app_config; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.app_config TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.app_config TO authenticated;

--
-- Name: TABLE area_quests; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.area_quests TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.area_quests TO authenticated;

--
-- Name: TABLE areas; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.areas TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.areas TO authenticated;

--
-- Name: TABLE blocks; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.blocks TO authenticated;

--
-- Name: COLUMN blocks.blocker_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(blocker_id) ON TABLE public.blocks TO authenticated;

--
-- Name: COLUMN blocks.blocked_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(blocked_id) ON TABLE public.blocks TO authenticated;

--
-- Name: TABLE booking_changes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.booking_changes TO authenticated;

--
-- Name: TABLE booking_financials; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.booking_financials TO authenticated;

--
-- Name: TABLE booking_guests; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.booking_guests TO authenticated;

--
-- Name: TABLE bookings; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.bookings TO authenticated;

--
-- Name: TABLE broadcasts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.broadcasts TO authenticated;

--
-- Name: TABLE categories; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.categories TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.categories TO authenticated;

--
-- Name: TABLE cities; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.cities TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.cities TO authenticated;

--
-- Name: TABLE city_votes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE ON TABLE public.city_votes TO authenticated;

--
-- Name: COLUMN city_votes.city_name; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(city_name) ON TABLE public.city_votes TO authenticated;

--
-- Name: TABLE collection_items; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.collection_items TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.collection_items TO authenticated;

--
-- Name: TABLE collections; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.collections TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.collections TO authenticated;

--
-- Name: TABLE commission_notices; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.commission_notices TO authenticated;

--
-- Name: TABLE commission_rules; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.commission_rules TO authenticated;

--
-- Name: TABLE consents; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.consents TO authenticated;

--
-- Name: COLUMN consents.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.consents TO authenticated;

--
-- Name: COLUMN consents.key; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(key) ON TABLE public.consents TO authenticated;

--
-- Name: COLUMN consents.granted; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(granted),UPDATE(granted) ON TABLE public.consents TO authenticated;

--
-- Name: COLUMN consents.updated_at; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(updated_at) ON TABLE public.consents TO authenticated;

--
-- Name: TABLE conversation_members; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.conversation_members TO authenticated;

--
-- Name: COLUMN conversation_members.muted; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(muted) ON TABLE public.conversation_members TO authenticated;

--
-- Name: COLUMN conversation_members.last_read_at; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(last_read_at) ON TABLE public.conversation_members TO authenticated;

--
-- Name: TABLE conversations; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.conversations TO authenticated;

--
-- Name: COLUMN conversations.booking_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(booking_id) ON TABLE public.conversations TO authenticated;

--
-- Name: COLUMN conversations.host_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(host_id) ON TABLE public.conversations TO authenticated;

--
-- Name: COLUMN conversations.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.conversations TO authenticated;

--
-- Name: COLUMN conversations.ticket_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(ticket_id) ON TABLE public.conversations TO authenticated;

--
-- Name: TABLE credit_ledger; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.credit_ledger TO authenticated;

--
-- Name: TABLE data_export_requests; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.data_export_requests TO authenticated;

--
-- Name: TABLE deletion_requests; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.deletion_requests TO authenticated;

--
-- Name: TABLE devices; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.devices TO authenticated;

--
-- Name: COLUMN devices.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.devices TO authenticated;

--
-- Name: COLUMN devices.platform; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(platform) ON TABLE public.devices TO authenticated;

--
-- Name: COLUMN devices.push_token; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(push_token),UPDATE(push_token) ON TABLE public.devices TO authenticated;

--
-- Name: COLUMN devices.app_version; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(app_version),UPDATE(app_version) ON TABLE public.devices TO authenticated;

--
-- Name: COLUMN devices.last_seen_at; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(last_seen_at),UPDATE(last_seen_at) ON TABLE public.devices TO authenticated;

--
-- Name: TABLE disputes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.disputes TO authenticated;

--
-- Name: TABLE emergency_contacts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.emergency_contacts TO authenticated;

--
-- Name: COLUMN emergency_contacts.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.emergency_contacts TO authenticated;

--
-- Name: COLUMN emergency_contacts.name; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(name),UPDATE(name) ON TABLE public.emergency_contacts TO authenticated;

--
-- Name: COLUMN emergency_contacts.phone_e164; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(phone_e164),UPDATE(phone_e164) ON TABLE public.emergency_contacts TO authenticated;

--
-- Name: COLUMN emergency_contacts.relation; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(relation),UPDATE(relation) ON TABLE public.emergency_contacts TO authenticated;

--
-- Name: COLUMN emergency_contacts.share_trip_plans; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(share_trip_plans),UPDATE(share_trip_plans) ON TABLE public.emergency_contacts TO authenticated;

--
-- Name: TABLE exchange_rates; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.exchange_rates TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.exchange_rates TO authenticated;

--
-- Name: TABLE experience_photos; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.experience_photos TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.experience_photos TO authenticated;

--
-- Name: TABLE experience_scores; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.experience_scores TO authenticated;

--
-- Name: TABLE experience_versions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.experience_versions TO authenticated;

--
-- Name: TABLE experiences; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.experiences TO anon;
GRANT SELECT,DELETE ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.host_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(host_id) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.city_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(city_id),UPDATE(city_id) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.neighbourhood_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(neighbourhood_id),UPDATE(neighbourhood_id) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.category_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(category_id),UPDATE(category_id) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.title; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(title),UPDATE(title) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.slug; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(slug) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.summary; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(summary),UPDATE(summary) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.description; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(description),UPDATE(description) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.inclusions; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(inclusions),UPDATE(inclusions) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.what_to_bring; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(what_to_bring),UPDATE(what_to_bring) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.tags; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(tags),UPDATE(tags) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.duration_minutes; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(duration_minutes),UPDATE(duration_minutes) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.difficulty; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(difficulty),UPDATE(difficulty) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.min_age; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(min_age),UPDATE(min_age) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.max_group_size; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(max_group_size),UPDATE(max_group_size) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.price_paise; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(price_paise),UPDATE(price_paise) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.meeting_point_name; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(meeting_point_name),UPDATE(meeting_point_name) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.meeting_lat; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(meeting_lat),UPDATE(meeting_lat) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.meeting_lng; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(meeting_lng),UPDATE(meeting_lng) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.cancellation_hours; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(cancellation_hours),UPDATE(cancellation_hours) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.beginner_friendly; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(beginner_friendly),UPDATE(beginner_friendly) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.good_for_solo; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(good_for_solo),UPDATE(good_for_solo) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.is_mystery; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(is_mystery),UPDATE(is_mystery) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.net_price_paise; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(net_price_paise),UPDATE(net_price_paise) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.draft_step; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(draft_step) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.allow_cancellation; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(allow_cancellation),UPDATE(allow_cancellation) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.allow_date_change; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(allow_date_change),UPDATE(allow_date_change) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.safety_notes; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(safety_notes),UPDATE(safety_notes) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.solo_safety_notes; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(solo_safety_notes),UPDATE(solo_safety_notes) ON TABLE public.experiences TO authenticated;

--
-- Name: COLUMN experiences.rain_plan; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(rain_plan),UPDATE(rain_plan) ON TABLE public.experiences TO authenticated;

--
-- Name: TABLE faq_articles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.faq_articles TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.faq_articles TO authenticated;

--
-- Name: TABLE faq_votes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.faq_votes TO authenticated;

--
-- Name: TABLE feature_flags; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.feature_flags TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.feature_flags TO authenticated;

--
-- Name: TABLE friend_requests; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.friend_requests TO authenticated;

--
-- Name: TABLE friendships; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.friendships TO authenticated;

--
-- Name: TABLE great_guest_awards; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.great_guest_awards TO authenticated;

--
-- Name: COLUMN great_guest_awards.booking_guest_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(booking_guest_id) ON TABLE public.great_guest_awards TO authenticated;

--
-- Name: COLUMN great_guest_awards.host_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(host_id) ON TABLE public.great_guest_awards TO authenticated;

--
-- Name: TABLE host_applications; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.business_name; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(business_name) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.city_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(city_id) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.categories; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(categories) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.years_running; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(years_running) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.instagram_url; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(instagram_url) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.website_url; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(website_url) ON TABLE public.host_applications TO authenticated;

--
-- Name: COLUMN host_applications.about; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(about) ON TABLE public.host_applications TO authenticated;

--
-- Name: TABLE host_commission_agreements; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.host_commission_agreements TO authenticated;

--
-- Name: TABLE host_ledger; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.host_ledger TO authenticated;

--
-- Name: TABLE hosts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.hosts TO authenticated;

--
-- Name: COLUMN hosts.display_name; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(display_name) ON TABLE public.hosts TO authenticated;

--
-- Name: COLUMN hosts.bio; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(bio) ON TABLE public.hosts TO authenticated;

--
-- Name: COLUMN hosts.city_id; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(city_id) ON TABLE public.hosts TO authenticated;

--
-- Name: COLUMN hosts.onboarding_steps; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(onboarding_steps) ON TABLE public.hosts TO authenticated;

--
-- Name: TABLE legal_acceptances; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.legal_acceptances TO authenticated;

--
-- Name: COLUMN legal_acceptances.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.legal_acceptances TO authenticated;

--
-- Name: COLUMN legal_acceptances.document_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(document_id) ON TABLE public.legal_acceptances TO authenticated;

--
-- Name: TABLE legal_documents; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.legal_documents TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.legal_documents TO authenticated;

--
-- Name: TABLE level_perks; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.level_perks TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.level_perks TO authenticated;

--
-- Name: TABLE levels; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.levels TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.levels TO authenticated;

--
-- Name: TABLE listing_reviews; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.listing_reviews TO authenticated;

--
-- Name: TABLE messages; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.messages TO authenticated;

--
-- Name: COLUMN messages.conversation_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(conversation_id) ON TABLE public.messages TO authenticated;

--
-- Name: COLUMN messages.sender_type; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(sender_type) ON TABLE public.messages TO authenticated;

--
-- Name: COLUMN messages.sender_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(sender_id) ON TABLE public.messages TO authenticated;

--
-- Name: COLUMN messages.body; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(body) ON TABLE public.messages TO authenticated;

--
-- Name: COLUMN messages.attachment_url; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(attachment_url) ON TABLE public.messages TO authenticated;

--
-- Name: COLUMN messages.read_at; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(read_at) ON TABLE public.messages TO authenticated;

--
-- Name: TABLE referrals; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.referrals TO authenticated;

--
-- Name: TABLE my_referrals; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.my_referrals TO authenticated;

--
-- Name: TABLE neighbourhoods; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.neighbourhoods TO anon;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.neighbourhoods TO authenticated;

--
-- Name: TABLE notification_preferences; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,UPDATE ON TABLE public.notification_preferences TO authenticated;

--
-- Name: TABLE notifications; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.notifications TO authenticated;

--
-- Name: COLUMN notifications.read_at; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(read_at) ON TABLE public.notifications TO authenticated;

--
-- Name: TABLE passport_reminders; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.passport_reminders TO authenticated;

--
-- Name: COLUMN passport_reminders.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.passport_reminders TO authenticated;

--
-- Name: COLUMN passport_reminders.area_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(area_id) ON TABLE public.passport_reminders TO authenticated;

--
-- Name: COLUMN passport_reminders.quest_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(quest_id) ON TABLE public.passport_reminders TO authenticated;

--
-- Name: TABLE payment_issues; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.payment_issues TO authenticated;

--
-- Name: TABLE payment_methods; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.payment_methods TO authenticated;

--
-- Name: COLUMN payment_methods.label; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(label) ON TABLE public.payment_methods TO authenticated;

--
-- Name: COLUMN payment_methods.is_default; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(is_default) ON TABLE public.payment_methods TO authenticated;

--
-- Name: TABLE payment_shares; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.payment_shares TO authenticated;

--
-- Name: TABLE payments; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.payments TO authenticated;

--
-- Name: TABLE payout_batches; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.payout_batches TO authenticated;

--
-- Name: TABLE price_history; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.price_history TO authenticated;

--
-- Name: TABLE profiles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.full_name; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(full_name) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.username; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(username) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.avatar_url; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(avatar_url) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.about; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(about) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.home_city_id; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(home_city_id) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.interests; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(interests) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.language_code; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(language_code) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.display_currency; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(display_currency) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.findable_by_phone; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(findable_by_phone) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.show_on_leaderboards; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(show_on_leaderboards) ON TABLE public.profiles TO authenticated;

--
-- Name: COLUMN profiles.friends_can_see_trips; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(friends_can_see_trips) ON TABLE public.profiles TO authenticated;

--
-- Name: TABLE promo_codes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.promo_codes TO authenticated;

--
-- Name: TABLE promo_entitlements; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.promo_entitlements TO authenticated;

--
-- Name: TABLE promo_host_optins; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.promo_host_optins TO authenticated;

--
-- Name: TABLE promo_redemptions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.promo_redemptions TO authenticated;

--
-- Name: TABLE promo_scopes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.promo_scopes TO authenticated;

--
-- Name: TABLE public_hosts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.public_hosts TO anon;
GRANT SELECT ON TABLE public.public_hosts TO authenticated;

--
-- Name: TABLE public_profiles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.public_profiles TO authenticated;

--
-- Name: TABLE reviews; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.booking_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(booking_id) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.experience_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(experience_id) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.rating; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(rating),UPDATE(rating) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.tags; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(tags),UPDATE(tags) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.body; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(body),UPDATE(body) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.photo_urls; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(photo_urls),UPDATE(photo_urls) ON TABLE public.reviews TO authenticated;

--
-- Name: COLUMN reviews.show_name; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(show_name),UPDATE(show_name) ON TABLE public.reviews TO authenticated;

--
-- Name: TABLE public_reviews; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.public_reviews TO anon;
GRANT SELECT ON TABLE public.public_reviews TO authenticated;

--
-- Name: TABLE reconciliation_runs; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.reconciliation_runs TO authenticated;

--
-- Name: TABLE refunds; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.refunds TO authenticated;

--
-- Name: TABLE reports; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.reports TO authenticated;

--
-- Name: COLUMN reports.reporter_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(reporter_id) ON TABLE public.reports TO authenticated;

--
-- Name: COLUMN reports.target_type; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(target_type) ON TABLE public.reports TO authenticated;

--
-- Name: COLUMN reports.target_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(target_id) ON TABLE public.reports TO authenticated;

--
-- Name: COLUMN reports.reason; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(reason) ON TABLE public.reports TO authenticated;

--
-- Name: COLUMN reports.details; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(details) ON TABLE public.reports TO authenticated;

--
-- Name: COLUMN reports.status; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(status) ON TABLE public.reports TO authenticated;

--
-- Name: TABLE review_votes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.review_votes TO authenticated;

--
-- Name: COLUMN review_votes.review_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(review_id) ON TABLE public.review_votes TO authenticated;

--
-- Name: COLUMN review_votes.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.review_votes TO authenticated;

--
-- Name: TABLE reward_grants; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.reward_grants TO authenticated;

--
-- Name: TABLE reward_rules; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.reward_rules TO authenticated;

--
-- Name: TABLE settlements; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.settlements TO authenticated;

--
-- Name: TABLE slot_discounts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.slot_discounts TO anon;
GRANT SELECT ON TABLE public.slot_discounts TO authenticated;

--
-- Name: TABLE slots; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.slots TO anon;
GRANT SELECT,DELETE ON TABLE public.slots TO authenticated;

--
-- Name: COLUMN slots.experience_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(experience_id) ON TABLE public.slots TO authenticated;

--
-- Name: COLUMN slots.starts_at; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(starts_at) ON TABLE public.slots TO authenticated;

--
-- Name: COLUMN slots.ends_at; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(ends_at) ON TABLE public.slots TO authenticated;

--
-- Name: COLUMN slots.capacity; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(capacity),UPDATE(capacity) ON TABLE public.slots TO authenticated;

--
-- Name: COLUMN slots.repeat_rule; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(repeat_rule) ON TABLE public.slots TO authenticated;

--
-- Name: TABLE sos_alerts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.sos_alerts TO authenticated;

--
-- Name: TABLE squad_members; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.squad_members TO authenticated;

--
-- Name: COLUMN squad_members.squad_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(squad_id) ON TABLE public.squad_members TO authenticated;

--
-- Name: COLUMN squad_members.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.squad_members TO authenticated;

--
-- Name: TABLE squads; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.squads TO authenticated;

--
-- Name: COLUMN squads.name; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(name),UPDATE(name) ON TABLE public.squads TO authenticated;

--
-- Name: COLUMN squads.owner_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(owner_id) ON TABLE public.squads TO authenticated;

--
-- Name: COLUMN squads.emoji; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(emoji),UPDATE(emoji) ON TABLE public.squads TO authenticated;

--
-- Name: TABLE star_host_progress; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.star_host_progress TO authenticated;

--
-- Name: TABLE streaks; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.streaks TO authenticated;

--
-- Name: TABLE support_tickets; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.booking_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(booking_id) ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.topic; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(topic) ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.priority; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(priority) ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.status; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(status) ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.assigned_to; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(assigned_to) ON TABLE public.support_tickets TO authenticated;

--
-- Name: COLUMN support_tickets.resolved_at; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(resolved_at) ON TABLE public.support_tickets TO authenticated;

--
-- Name: TABLE swipe_skips; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.swipe_skips TO authenticated;

--
-- Name: TABLE trivia_attempts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.trivia_attempts TO authenticated;

--
-- Name: TABLE trivia_questions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.trivia_questions TO authenticated;

--
-- Name: TABLE trivia_questions_public; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.trivia_questions_public TO authenticated;

--
-- Name: TABLE user_area_quest_completions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.user_area_quest_completions TO authenticated;

--
-- Name: TABLE user_area_stamps; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.user_area_stamps TO authenticated;

--
-- Name: COLUMN user_area_stamps.seen_celebration; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(seen_celebration) ON TABLE public.user_area_stamps TO authenticated;

--
-- Name: TABLE user_category_affinity; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.user_category_affinity TO authenticated;

--
-- Name: TABLE user_events; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.user_events TO authenticated;

--
-- Name: COLUMN user_events.experience_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(experience_id) ON TABLE public.user_events TO authenticated;

--
-- Name: COLUMN user_events.event_type; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(event_type) ON TABLE public.user_events TO authenticated;

--
-- Name: COLUMN user_events.rail; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(rail) ON TABLE public.user_events TO authenticated;

--
-- Name: COLUMN user_events.query; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(query) ON TABLE public.user_events TO authenticated;

--
-- Name: TABLE user_roles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.user_roles TO authenticated;

--
-- Name: TABLE webhook_events; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.webhook_events TO authenticated;

--
-- Name: TABLE weekend_drops; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.city_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(city_id) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.title; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(title) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.body; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(body) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.deep_link; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(deep_link) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.category_ids; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(category_ids) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.skip_recent_bookers; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(skip_recent_bookers) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: COLUMN weekend_drops.send_at; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(send_at) ON TABLE public.weekend_drops TO authenticated;

--
-- Name: TABLE wishlists; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,DELETE ON TABLE public.wishlists TO authenticated;

--
-- Name: COLUMN wishlists.user_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(user_id) ON TABLE public.wishlists TO authenticated;

--
-- Name: COLUMN wishlists.experience_id; Type: ACL; Schema: public; Owner: -
--

GRANT INSERT(experience_id) ON TABLE public.wishlists TO authenticated;

--
-- Name: TABLE xp_events; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.xp_events TO authenticated;

--
-- PostgreSQL database dump complete
--

