-- =====================================================================
-- 0004_rls.sql  (Elsewhrr)  Row level security, grants and safe views
--
-- Design: deny by default.
--   1. Row level security is switched on for every table in `public`.
--   2. Table privileges for `anon` and `authenticated` are removed, then
--      granted back one table and (where it matters) one column at a time.
--   3. Policies decide WHICH ROWS. Column grants decide WHICH COLUMNS.
--   4. Money, ledgers, webhooks and all state changes that need business
--      rules are written ONLY by Edge Functions using the service role
--      (which bypasses RLS). No client policy allows them.
--   5. Columns that must stay private are exposed through views
--      (public_profiles, public_hosts, public_reviews, my_referrals,
--      trivia_questions_public, guess_games_public).
--
-- Roles used (Supabase built-ins): anon, authenticated, service_role.
-- App roles (public.user_roles): customer, host, admin, admin_finance, support.
-- =====================================================================

-- ---------- 0. Private helper schema (not exposed through the API) ----------
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated, service_role;

-- ---------- 1. Helper functions (security definer, so they bypass RLS safely) ----------
create or replace function private.has_role(r public.user_role)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_roles ur where ur.user_id = auth.uid() and ur.role = r)
$$;

create or replace function private.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_role('admin')
$$;

-- finance = admin or admin_finance
create or replace function private.is_finance()
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_role('admin') or private.has_role('admin_finance')
$$;

-- support = admin or support
create or replace function private.is_support()
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_role('admin') or private.has_role('support')
$$;

-- staff = any of the three
create or replace function private.is_staff()
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_role('admin') or private.has_role('admin_finance') or private.has_role('support')
$$;

-- the caller's host id (null when the caller is not a host)
create or replace function private.my_host_id()
returns uuid language sql stable security definer set search_path = '' as $$
  select h.id from public.hosts h where h.user_id = auth.uid() limit 1
$$;

create or replace function private.experience_is_live(exp uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.experiences e where e.id = exp and e.status = 'live')
$$;

-- has the caller earned this badge? (used to reveal hidden badges to their owner)
create or replace function private.has_badge(b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_badges ub where ub.badge_id = b and ub.user_id = auth.uid())
$$;

create or replace function private.owns_experience(exp uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.experiences e where e.id = exp and e.host_id = private.my_host_id())
$$;

-- the host may edit an experience directly only while it is a draft or changes were requested;
-- edits to live listings go through the submit-listing Edge Function (review flow)
create or replace function private.experience_is_editable(exp uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.experiences e
    where e.id = exp and e.host_id = private.my_host_id()
      and e.status in ('draft', 'changes_requested')
  )
$$;

create or replace function private.is_booking_owner(b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bookings x where x.id = b and x.user_id = auth.uid())
$$;

create or replace function private.is_booking_host(b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bookings x where x.id = b and x.host_id = private.my_host_id())
$$;

create or replace function private.is_booking_guest(b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.booking_guests g where g.booking_id = b and g.user_id = auth.uid())
$$;

create or replace function private.can_see_booking(b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.is_booking_owner(b) or private.is_booking_host(b) or private.is_booking_guest(b) or private.is_staff()
$$;

create or replace function private.is_squad_owner(s uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.squads q where q.id = s and q.owner_id = auth.uid())
$$;

create or replace function private.is_squad_member(s uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.squad_members m where m.squad_id = s and m.user_id = auth.uid())
$$;

create or replace function private.can_see_conversation(c uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations v
    where v.id = c
      and (v.user_id = auth.uid()
           or v.host_id = private.my_host_id()
           or (v.ticket_id is not null and private.is_support()))
  )
$$;

-- who may post as which sender type in a conversation
create or replace function private.message_sender_ok(c uuid, st public.message_sender_type)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations v
    where v.id = c
      and ((st = 'user'  and v.user_id = auth.uid())
        or (st = 'host'  and v.host_id is not null and v.host_id = private.my_host_id())
        or (st = 'agent' and v.ticket_id is not null and private.is_support()))
  )
$$;

create or replace function private.can_see_agreement(a uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.host_commission_agreements g
    where g.id = a
      and (private.is_finance()
           or (g.host_id = private.my_host_id() and g.status <> 'draft'))
  )
$$;

revoke all on all functions in schema private from public;
grant execute on all functions in schema private to anon, authenticated, service_role;

-- ---------- 2. Row level security on every table + deny-by-default privileges ----------
do $$
declare t record;
begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
end $$;

revoke all on all tables in schema public from anon, authenticated;
alter default privileges in schema public revoke all on tables from anon, authenticated;

-- =====================================================================
-- 3. REFERENCE AND PUBLIC CONTENT
--    Anyone can read; only admins can change.
-- =====================================================================
do $$
declare t text;
begin
  foreach t in array array[
    'app_config','categories','cities','neighbourhoods','exchange_rates','feature_flags',
    'faq_articles','levels','level_perks','quest_items','story_cards'
  ] loop
    execute format('grant select on public.%I to anon, authenticated', t);
    execute format('create policy %I on public.%I for select to anon, authenticated using (true)', t || '_read', t);
    execute format('grant insert, update, delete on public.%I to authenticated', t);
    execute format('create policy %I on public.%I for all to authenticated using (private.is_admin()) with check (private.is_admin())', t || '_admin_write', t);
  end loop;
end $$;

-- badges: hidden badges are visible only to people who earned them
grant select on public.badges to anon, authenticated;
grant insert, update, delete on public.badges to authenticated;
create policy badges_read on public.badges for select to anon, authenticated
  using (
    not is_hidden
    or private.is_admin()
    or private.has_badge(id)
  );
create policy badges_admin_write on public.badges for all to authenticated
  using (private.is_admin()) with check (private.is_admin());

-- legal documents: only published versions are public
grant select on public.legal_documents to anon, authenticated;
grant insert, update, delete on public.legal_documents to authenticated;
create policy legal_documents_read on public.legal_documents for select to anon, authenticated
  using ((published_at is not null and published_at <= now()) or private.is_admin());
create policy legal_documents_admin_write on public.legal_documents for all to authenticated
  using (private.is_admin()) with check (private.is_admin());

-- quests: only active quests are public
grant select on public.quests to anon, authenticated;
grant insert, update, delete on public.quests to authenticated;
create policy quests_read on public.quests for select to anon, authenticated
  using (is_active or private.is_admin());
create policy quests_admin_write on public.quests for all to authenticated
  using (private.is_admin()) with check (private.is_admin());

-- trivia and guess games hold the correct answers: admin only on the tables,
-- the app reads the answer-free views defined in section 12
grant select, insert, update, delete on public.trivia_questions to authenticated;
create policy trivia_questions_admin on public.trivia_questions for all to authenticated
  using (private.is_admin()) with check (private.is_admin());
grant select, insert, update, delete on public.guess_games to authenticated;
create policy guess_games_admin on public.guess_games for all to authenticated
  using (private.is_admin()) with check (private.is_admin());

-- FAQ votes: your own votes
grant select, insert, update, delete on public.faq_votes to authenticated;
create policy faq_votes_own on public.faq_votes for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- =====================================================================
-- 4. USERS, IDENTITY AND PRIVACY
-- =====================================================================

-- profiles: private row. Others see only the public_profiles view.
-- Rows are created by the sign-up trigger (service role); clients cannot insert or delete.
-- Clients may change ONLY the listed columns (xp, level, roles, referral code etc. are server-owned).
grant select on public.profiles to authenticated;
grant update (full_name, username, avatar_url, about, home_city_id, interests, language_code,
              display_currency, findable_by_phone, show_on_leaderboards, friends_can_see_trips)
  on public.profiles to authenticated;
create policy profiles_read_own on public.profiles for select to authenticated
  using (id = auth.uid() or private.is_support());
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

-- user_roles: read your own roles; nobody but the service role can grant roles
grant select on public.user_roles to authenticated;
create policy user_roles_read on public.user_roles for select to authenticated
  using (user_id = auth.uid() or private.is_admin());

-- devices (push tokens)
grant select, delete on public.devices to authenticated;
grant insert (user_id, platform, push_token, app_version, last_seen_at) on public.devices to authenticated;
grant update (push_token, app_version, last_seen_at) on public.devices to authenticated;
create policy devices_own on public.devices for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- emergency contacts: strictly private to the user
grant select, delete on public.emergency_contacts to authenticated;
grant insert (user_id, name, phone_e164, relation, share_trip_plans) on public.emergency_contacts to authenticated;
grant update (name, phone_e164, relation, share_trip_plans) on public.emergency_contacts to authenticated;
create policy emergency_contacts_own on public.emergency_contacts for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- notification preferences
grant select, insert, update on public.notification_preferences to authenticated;
create policy notification_preferences_own on public.notification_preferences for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- notifications: read, mark as read, delete. Created only by the server.
grant select, delete on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;
create policy notifications_own on public.notifications for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- blocks: you manage the blocks you create
grant select, delete on public.blocks to authenticated;
grant insert (blocker_id, blocked_id) on public.blocks to authenticated;
create policy blocks_own on public.blocks for all to authenticated
  using (blocker_id = auth.uid()) with check (blocker_id = auth.uid() and blocked_id <> auth.uid());

-- reports: file a report, read your own; staff read and update all
grant select on public.reports to authenticated;
grant insert (reporter_id, target_type, target_id, reason, details) on public.reports to authenticated;
grant update (status) on public.reports to authenticated;
create policy reports_read on public.reports for select to authenticated
  using (reporter_id = auth.uid() or private.is_support());
create policy reports_insert on public.reports for insert to authenticated
  with check (reporter_id = auth.uid());
create policy reports_staff_update on public.reports for update to authenticated
  using (private.is_support()) with check (private.is_support());

-- DPDP requests: read your own; create them only through the Edge Functions
grant select on public.data_export_requests to authenticated;
create policy data_export_requests_read on public.data_export_requests for select to authenticated
  using (user_id = auth.uid() or private.is_admin());
grant select on public.deletion_requests to authenticated;
create policy deletion_requests_read on public.deletion_requests for select to authenticated
  using (user_id = auth.uid() or private.is_admin());

-- consents and legal acceptances: your own records
grant select on public.consents to authenticated;
grant insert (user_id, key, granted) on public.consents to authenticated;
grant update (granted, updated_at) on public.consents to authenticated;
create policy consents_read on public.consents for select to authenticated
  using (user_id = auth.uid() or private.is_admin());
create policy consents_insert on public.consents for insert to authenticated
  with check (user_id = auth.uid());
create policy consents_update on public.consents for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select on public.legal_acceptances to authenticated;
grant insert (user_id, document_id) on public.legal_acceptances to authenticated;
create policy legal_acceptances_read on public.legal_acceptances for select to authenticated
  using (user_id = auth.uid() or private.is_admin());
create policy legal_acceptances_insert on public.legal_acceptances for insert to authenticated
  with check (user_id = auth.uid());

-- =====================================================================
-- 5. FRIENDS AND SQUADS
--    The friend graph changes only through Edge Functions (send-friend-request etc.).
-- =====================================================================
grant select on public.friend_requests to authenticated;
create policy friend_requests_read on public.friend_requests for select to authenticated
  using (from_user_id = auth.uid() or to_user_id = auth.uid() or private.is_admin());

grant select on public.friendships to authenticated;
create policy friendships_read on public.friendships for select to authenticated
  using (user_a = auth.uid() or user_b = auth.uid() or private.is_admin());

grant select, delete on public.squads to authenticated;
grant insert (name, owner_id, emoji) on public.squads to authenticated;
grant update (name, emoji) on public.squads to authenticated;
create policy squads_read on public.squads for select to authenticated
  using (owner_id = auth.uid() or private.is_squad_member(id));
create policy squads_insert on public.squads for insert to authenticated
  with check (owner_id = auth.uid());
create policy squads_update on public.squads for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy squads_delete on public.squads for delete to authenticated
  using (owner_id = auth.uid());

grant select, delete on public.squad_members to authenticated;
grant insert (squad_id, user_id) on public.squad_members to authenticated;
create policy squad_members_read on public.squad_members for select to authenticated
  using (user_id = auth.uid() or private.is_squad_member(squad_id) or private.is_squad_owner(squad_id));
create policy squad_members_insert on public.squad_members for insert to authenticated
  with check (private.is_squad_owner(squad_id));
create policy squad_members_delete on public.squad_members for delete to authenticated
  using (user_id = auth.uid() or private.is_squad_owner(squad_id));

-- =====================================================================
-- 6. HOSTS AND LISTINGS
-- =====================================================================

-- hosts: the full row (payout reference, GSTIN, KYC flags) is private to the host and staff.
-- The public sees the public_hosts view. Hosts may edit only the listed columns.
grant select on public.hosts to authenticated;
grant update (display_name, bio, city_id, onboarding_steps) on public.hosts to authenticated;
create policy hosts_read on public.hosts for select to authenticated
  using (user_id = auth.uid() or private.is_staff());
create policy hosts_update_own on public.hosts for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- host applications: apply, read your own; decisions are made by admin functions
grant select on public.host_applications to authenticated;
grant insert (user_id, business_name, city_id, categories, years_running, instagram_url, website_url, about)
  on public.host_applications to authenticated;
create policy host_applications_read on public.host_applications for select to authenticated
  using (user_id = auth.uid() or private.is_admin());
create policy host_applications_insert on public.host_applications for insert to authenticated
  with check (user_id = auth.uid());

-- experiences: the public sees live listings; the host sees and edits their own;
-- status, rating and live version are server-owned
grant select on public.experiences to anon, authenticated;
grant insert (host_id, city_id, neighbourhood_id, category_id, title, slug, summary, description, inclusions,
              what_to_bring, tags, duration_minutes, difficulty, min_age, max_group_size, price_paise,
              meeting_point_name, meeting_lat, meeting_lng, cancellation_hours, beginner_friendly,
              good_for_solo, is_mystery, net_price_paise)
  on public.experiences to authenticated;
grant update (city_id, neighbourhood_id, category_id, title, summary, description, inclusions, what_to_bring,
              tags, duration_minutes, difficulty, min_age, max_group_size, price_paise, meeting_point_name,
              meeting_lat, meeting_lng, cancellation_hours, beginner_friendly, good_for_solo, is_mystery,
              net_price_paise)
  on public.experiences to authenticated;
grant delete on public.experiences to authenticated;
create policy experiences_read on public.experiences for select to anon, authenticated
  using (status = 'live' or host_id = private.my_host_id() or private.is_staff());
create policy experiences_insert_own on public.experiences for insert to authenticated
  with check (host_id = private.my_host_id() and status = 'draft');
create policy experiences_update_own on public.experiences for update to authenticated
  using (host_id = private.my_host_id() and status in ('draft', 'changes_requested'))
  with check (host_id = private.my_host_id() and status in ('draft', 'changes_requested'));
create policy experiences_delete_own on public.experiences for delete to authenticated
  using (host_id = private.my_host_id() and status = 'draft');
create policy experiences_admin_update on public.experiences for update to authenticated
  using (private.is_admin()) with check (private.is_admin());

grant select on public.experience_versions to authenticated;
create policy experience_versions_read on public.experience_versions for select to authenticated
  using (private.owns_experience(experience_id) or private.is_admin());

grant select on public.experience_photos to anon, authenticated;
grant insert, update, delete on public.experience_photos to authenticated;
create policy experience_photos_read on public.experience_photos for select to anon, authenticated
  using (private.experience_is_live(experience_id) or private.owns_experience(experience_id) or private.is_staff());
create policy experience_photos_write_own on public.experience_photos for all to authenticated
  using (private.experience_is_editable(experience_id)) with check (private.experience_is_editable(experience_id));

grant select on public.phrases to anon, authenticated;
grant insert, update, delete on public.phrases to authenticated;
create policy phrases_read on public.phrases for select to anon, authenticated
  using (private.experience_is_live(experience_id) or private.owns_experience(experience_id) or private.is_staff());
create policy phrases_write_own on public.phrases for all to authenticated
  using (private.experience_is_editable(experience_id)) with check (private.experience_is_editable(experience_id));

grant select on public.listing_reviews to authenticated;
create policy listing_reviews_read on public.listing_reviews for select to authenticated
  using (private.owns_experience(experience_id) or private.is_admin());

grant select on public.price_history to authenticated;
create policy price_history_read on public.price_history for select to authenticated
  using (private.owns_experience(experience_id) or private.is_admin());

grant select on public.star_host_progress to authenticated;
create policy star_host_progress_read on public.star_host_progress for select to authenticated
  using (host_id = private.my_host_id() or private.is_admin());

-- slots: the public sees open and full slots of live listings.
-- A host can add slots and change capacity (never below seats already sold or held) and delete slots with no bookings.
-- Cancelling a slot with bookings goes through host-cancel-session.
grant select on public.slots to anon, authenticated;
grant insert (experience_id, starts_at, ends_at, capacity, repeat_rule) on public.slots to authenticated;
grant update (capacity) on public.slots to authenticated;
grant delete on public.slots to authenticated;
create policy slots_read on public.slots for select to anon, authenticated
  using (
    (private.experience_is_live(experience_id) and status in ('open', 'full'))
    or private.owns_experience(experience_id)
    or private.is_staff()
  );
create policy slots_insert_own on public.slots for insert to authenticated
  with check (private.owns_experience(experience_id));
create policy slots_update_own on public.slots for update to authenticated
  using (private.owns_experience(experience_id))
  with check (private.owns_experience(experience_id) and capacity >= seats_booked + seats_held);
create policy slots_delete_own on public.slots for delete to authenticated
  using (private.owns_experience(experience_id) and seats_booked = 0 and seats_held = 0);

-- deals: public sees active deals on live slots; creation goes through create-deal
grant select on public.slot_discounts to anon, authenticated;
create policy slot_discounts_read on public.slot_discounts for select to anon, authenticated
  using (
    (is_active and now() between starts_at and ends_at
       and exists (select 1 from public.slots s where s.id = slot_discounts.slot_id
                   and private.experience_is_live(s.experience_id)))
    or exists (select 1 from public.slots s where s.id = slot_discounts.slot_id and private.owns_experience(s.experience_id))
    or private.is_staff()
  );

-- waitlist: your own entries
grant select, delete on public.waitlist to authenticated;
grant insert (slot_id, user_id, seats) on public.waitlist to authenticated;
create policy waitlist_own on public.waitlist for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- wishlists
grant select, delete on public.wishlists to authenticated;
grant insert (user_id, experience_id) on public.wishlists to authenticated;
create policy wishlists_own on public.wishlists for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- =====================================================================
-- 7. BOOKINGS AND PAYMENTS
--    Every write here is done by Edge Functions with the service role.
-- =====================================================================
grant select on public.bookings to authenticated;
create policy bookings_read on public.bookings for select to authenticated
  using (user_id = auth.uid() or host_id = private.my_host_id() or private.is_booking_guest(id) or private.is_staff());

grant select on public.booking_guests to authenticated;
create policy booking_guests_read on public.booking_guests for select to authenticated
  using (user_id = auth.uid() or private.can_see_booking(booking_id));

-- payments contain gateway ids and fees: guest (own bookings) and staff only, never the host
grant select on public.payments to authenticated;
create policy payments_read on public.payments for select to authenticated
  using (private.is_booking_owner(booking_id) or private.is_staff());

grant select on public.payment_shares to authenticated;
create policy payment_shares_read on public.payment_shares for select to authenticated
  using (payer_user_id = auth.uid() or private.is_booking_owner(booking_id) or private.is_staff());

grant select on public.refunds to authenticated;
create policy refunds_read on public.refunds for select to authenticated
  using (private.is_booking_owner(booking_id) or private.is_booking_host(booking_id) or private.is_staff());

-- saved payment methods are gateway tokens: read, relabel, set default, delete. Added only via the server.
grant select, delete on public.payment_methods to authenticated;
grant update (label, is_default) on public.payment_methods to authenticated;
create policy payment_methods_own on public.payment_methods for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- webhook events: raw gateway payloads. Finance and admin may read; nobody writes except the service role.
grant select on public.webhook_events to authenticated;
create policy webhook_events_read on public.webhook_events for select to authenticated
  using (private.is_finance());

-- Commission and fee snapshot of each booking. Guests (and their friends) never see it.
-- The host sees what they were charged; finance and admin see all.
grant select on public.booking_financials to authenticated;
create policy booking_financials_read on public.booking_financials for select to authenticated
  using (host_id = private.my_host_id() or private.is_finance());

-- =====================================================================
-- 8. COMMISSION, LEDGER AND SETTLEMENT
-- =====================================================================
-- a host sees the global and category rules plus their own, never another host's negotiated rule
grant select on public.commission_rules to authenticated;
create policy commission_rules_read on public.commission_rules for select to authenticated
  using (host_id is null or host_id = private.my_host_id() or private.is_finance());

grant select on public.commission_notices to authenticated;
create policy commission_notices_read on public.commission_notices for select to authenticated
  using (host_id = private.my_host_id() or private.is_finance());

-- agreements: the host sees theirs once sent (never drafts); finance and admin see all
grant select on public.host_commission_agreements to authenticated;
create policy host_commission_agreements_read on public.host_commission_agreements for select to authenticated
  using (private.is_finance() or (host_id = private.my_host_id() and status <> 'draft'));

grant select on public.agreement_scopes to authenticated;
create policy agreement_scopes_read on public.agreement_scopes for select to authenticated
  using (private.can_see_agreement(agreement_id));

grant select on public.host_ledger to authenticated;
create policy host_ledger_read on public.host_ledger for select to authenticated
  using (host_id = private.my_host_id() or private.is_finance());

grant select on public.settlements to authenticated;
create policy settlements_read on public.settlements for select to authenticated
  using (host_id = private.my_host_id() or private.is_finance());

grant select on public.disputes to authenticated;
create policy disputes_read on public.disputes for select to authenticated
  using (private.is_booking_host(booking_id) or private.is_staff());

grant select on public.reconciliation_runs to authenticated;
create policy reconciliation_runs_read on public.reconciliation_runs for select to authenticated
  using (private.is_finance());

-- =====================================================================
-- 9. PROMOS, CREDITS AND REFERRALS
-- =====================================================================
-- promo codes: public codes (no entitlement needed, active, in date), codes you hold an entitlement for,
-- hosts see active campaigns to opt in, finance and admin see all
grant select on public.promo_codes to authenticated;
grant insert, update, delete on public.promo_codes to authenticated;
create policy promo_codes_read on public.promo_codes for select to authenticated
  using (
    private.is_finance()
    or (is_active and not requires_entitlement
        and (starts_at is null or starts_at <= now()) and (ends_at is null or ends_at >= now()))
    or exists (select 1 from public.promo_entitlements pe where pe.promo_code_id = promo_codes.id and pe.user_id = auth.uid())
    or (is_active and private.my_host_id() is not null)
  );
create policy promo_codes_admin_write on public.promo_codes for all to authenticated
  using (private.is_admin()) with check (private.is_admin());

grant select on public.promo_scopes to authenticated;
grant insert, update, delete on public.promo_scopes to authenticated;
create policy promo_scopes_read on public.promo_scopes for select to authenticated
  using (host_id = private.my_host_id() or private.is_finance());
create policy promo_scopes_admin_write on public.promo_scopes for all to authenticated
  using (private.is_admin()) with check (private.is_admin());

-- host opt-ins change through optin-promo / optout-promo
grant select on public.promo_host_optins to authenticated;
create policy promo_host_optins_read on public.promo_host_optins for select to authenticated
  using (host_id = private.my_host_id() or private.is_finance());

grant select on public.promo_entitlements to authenticated;
create policy promo_entitlements_read on public.promo_entitlements for select to authenticated
  using (user_id = auth.uid() or private.is_finance());

grant select on public.promo_redemptions to authenticated;
create policy promo_redemptions_read on public.promo_redemptions for select to authenticated
  using (user_id = auth.uid() or private.is_finance());

grant select on public.credit_ledger to authenticated;
create policy credit_ledger_read on public.credit_ledger for select to authenticated
  using (user_id = auth.uid() or private.is_finance());

-- referrals hold the invitee's phone and device hashes: never readable by the client.
-- The referrer uses the my_referrals view; finance and admin may read the table.
grant select on public.referrals to authenticated;
create policy referrals_read_staff on public.referrals for select to authenticated
  using (private.is_finance());

-- =====================================================================
-- 10. GAMIFICATION (all progress is written by the server)
-- =====================================================================
grant select on public.xp_events to authenticated;
create policy xp_events_read on public.xp_events for select to authenticated using (user_id = auth.uid());

grant select on public.streaks to authenticated;
create policy streaks_read on public.streaks for select to authenticated using (user_id = auth.uid());

grant select on public.user_badges to authenticated;
grant update (seen_celebration) on public.user_badges to authenticated;
create policy user_badges_read on public.user_badges for select to authenticated using (user_id = auth.uid());
create policy user_badges_update on public.user_badges for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select on public.user_neighbourhoods to authenticated;
create policy user_neighbourhoods_read on public.user_neighbourhoods for select to authenticated using (user_id = auth.uid());

grant select on public.user_quest_progress to authenticated;
create policy user_quest_progress_read on public.user_quest_progress for select to authenticated using (user_id = auth.uid());

grant select on public.user_story_cards to authenticated;
create policy user_story_cards_read on public.user_story_cards for select to authenticated using (user_id = auth.uid());

-- answers are checked by submit-trivia / submit-guess; clients can only read their own attempts
grant select on public.trivia_attempts to authenticated;
create policy trivia_attempts_read on public.trivia_attempts for select to authenticated using (user_id = auth.uid());
grant select on public.guess_attempts to authenticated;
create policy guess_attempts_read on public.guess_attempts for select to authenticated using (user_id = auth.uid());

-- Great Guest award: a host can award a guest of one of their own bookings
grant select on public.great_guest_awards to authenticated;
grant insert (booking_guest_id, host_id) on public.great_guest_awards to authenticated;
create policy great_guest_awards_read on public.great_guest_awards for select to authenticated
  using (host_id = private.my_host_id()
         or exists (select 1 from public.booking_guests g where g.id = great_guest_awards.booking_guest_id and g.user_id = auth.uid())
         or private.is_admin());
create policy great_guest_awards_insert on public.great_guest_awards for insert to authenticated
  with check (
    host_id = private.my_host_id()
    and exists (select 1 from public.booking_guests g
                join public.bookings b on b.id = g.booking_id
                where g.id = booking_guest_id and b.host_id = private.my_host_id())
  );

-- =====================================================================
-- 11. REVIEWS, MESSAGING AND SUPPORT
-- =====================================================================
-- reviews: the table shows the author's identity, so the public reads the public_reviews view.
-- Only someone with a completed booking can review it. Host replies are written by an Edge Function.
grant select, delete on public.reviews to authenticated;
grant insert (booking_id, experience_id, user_id, rating, tags, body, photo_urls, show_name) on public.reviews to authenticated;
grant update (rating, tags, body, photo_urls, show_name) on public.reviews to authenticated;
create policy reviews_read on public.reviews for select to authenticated
  using (user_id = auth.uid() or private.owns_experience(experience_id) or private.is_staff());
create policy reviews_insert on public.reviews for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.bookings b
                where b.id = booking_id and b.user_id = auth.uid() and b.status = 'completed')
  );
create policy reviews_update_own on public.reviews for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy reviews_delete_own on public.reviews for delete to authenticated
  using (user_id = auth.uid());

grant select, delete on public.review_votes to authenticated;
grant insert (review_id, user_id) on public.review_votes to authenticated;
create policy review_votes_own on public.review_votes for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- support tickets: users open and read their own; support and admin work them
grant select on public.support_tickets to authenticated;
grant insert (user_id, booking_id, topic) on public.support_tickets to authenticated;
grant update (status, priority, assigned_to, resolved_at) on public.support_tickets to authenticated;
create policy support_tickets_read on public.support_tickets for select to authenticated
  using (user_id = auth.uid() or private.is_support());
create policy support_tickets_insert on public.support_tickets for insert to authenticated
  with check (user_id = auth.uid());
create policy support_tickets_staff_update on public.support_tickets for update to authenticated
  using (private.is_support()) with check (private.is_support());

-- conversations: between a guest and the host of a booking, or a guest and support (ticket)
grant select on public.conversations to authenticated;
grant insert (booking_id, host_id, user_id, ticket_id) on public.conversations to authenticated;
create policy conversations_read on public.conversations for select to authenticated
  using (user_id = auth.uid() or host_id = private.my_host_id() or (ticket_id is not null and private.is_support()));
create policy conversations_insert on public.conversations for insert to authenticated
  with check (
    user_id = auth.uid()
    and (booking_id is null or private.is_booking_owner(booking_id))
  );

-- messages: participants only. Clients cannot set the moderation flags (is_flagged, flag_reason).
grant select on public.messages to authenticated;
grant insert (conversation_id, sender_type, sender_id, body, attachment_url) on public.messages to authenticated;
grant update (read_at) on public.messages to authenticated;
create policy messages_read on public.messages for select to authenticated
  using (private.can_see_conversation(conversation_id));
create policy messages_insert on public.messages for insert to authenticated
  with check (
    sender_id = auth.uid()
    and private.message_sender_ok(conversation_id, sender_type)
  );
create policy messages_mark_read on public.messages for update to authenticated
  using (private.can_see_conversation(conversation_id) and sender_id is distinct from auth.uid())
  with check (private.can_see_conversation(conversation_id));

-- admin audit log: admins read; only the server writes
grant select on public.admin_audit_log to authenticated;
create policy admin_audit_log_read on public.admin_audit_log for select to authenticated
  using (private.is_admin());

-- =====================================================================
-- 12. SAFE VIEWS (run with the view owner's rights; each one filters itself)
-- =====================================================================
create or replace view public.public_profiles with (security_invoker = false) as
  select p.id, p.full_name, p.username, p.avatar_url, p.about, p.home_city_id, p.level_id,
         case when p.show_on_leaderboards then p.xp end as xp
  from public.profiles p
  where not p.is_deleted;
grant select on public.public_profiles to authenticated;

create or replace view public.public_hosts with (security_invoker = false) as
  select h.id, h.display_name, h.bio, h.city_id, h.is_star_host, h.star_host_since,
         h.rating_avg, h.rating_count, h.response_minutes_avg, h.guests_hosted
  from public.hosts h;
grant select on public.public_hosts to anon, authenticated;

create or replace view public.public_reviews with (security_invoker = false) as
  select r.id, r.experience_id, r.rating, r.tags, r.body, r.photo_urls,
         r.host_reply, r.host_replied_at, r.helpful_count, r.created_at,
         case when r.show_name then p.full_name end as reviewer_name,
         case when r.show_name then p.avatar_url end as reviewer_avatar_url
  from public.reviews r
  join public.profiles p on p.id = r.user_id
  join public.experiences e on e.id = r.experience_id and e.status = 'live';
grant select on public.public_reviews to anon, authenticated;

create or replace view public.my_referrals with (security_invoker = false) as
  select r.id, r.status, r.reward_paise, r.reminded_at, r.created_at
  from public.referrals r
  where r.referrer_id = auth.uid();
grant select on public.my_referrals to authenticated;

create or replace view public.trivia_questions_public with (security_invoker = false) as
  select t.id, t.experience_id, t.question, t.options, t.xp from public.trivia_questions t;
grant select on public.trivia_questions_public to authenticated;

create or replace view public.guess_games_public with (security_invoker = false) as
  select g.id, g.city_id, g.image_url, g.clues, g.prize_credit_paise, g.week_start from public.guess_games g;
grant select on public.guess_games_public to authenticated;

-- =====================================================================
-- 13. SAFETY NET: fail the migration if any table was left without RLS
-- =====================================================================
do $$
declare missing text;
begin
  select string_agg(c.relname, ', ') into missing
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;
  if missing is not null then
    raise exception 'RLS is not enabled on: %', missing;
  end if;
end $$;
