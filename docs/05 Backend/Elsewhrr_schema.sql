-- 0001_init.sql  (Elsewhrr)  money = integer paise, rates = basis points (1800 = 18%)
create extension if not exists "pgcrypto";

-- ===== Enums =====
create type user_role            as enum ('customer','host','admin','admin_finance','support');
create type experience_status    as enum ('draft','in_review','changes_requested','live','paused','rejected','archived');
create type difficulty_level     as enum ('easy','moderate','hard');
create type review_level         as enum ('full','quick','auto','spot_check');
create type listing_review_status as enum ('pending','approved','changes_requested','rejected');
create type host_application_status as enum ('submitted','trial_scheduled','approved','rejected');
create type slot_status          as enum ('open','full','cancelled','completed');
create type booking_status       as enum ('pending_payment','awaiting_friends','confirmed','completed','cancelled_by_user','cancelled_by_host','expired');
create type guest_status         as enum ('booked','checked_in','no_show','cancelled');
create type share_status         as enum ('pending','paid','expired','refunded');
create type payment_status       as enum ('created','captured','failed','refunded','partially_refunded');
create type refund_status        as enum ('pending','processed','failed');
create type payout_status        as enum ('on_hold','scheduled','paid','reversed');
create type promo_type           as enum ('percent','fixed');
create type funded_by            as enum ('platform','host');
create type commission_scope     as enum ('default','star_host','deal','category','host');
create type credit_reason        as enum ('referral','host_cancellation','prize','refund_return','booking_use','expiry','admin_adjustment','welcome');
create type payment_method_type  as enum ('upi_app','upi_id','card','netbanking','wallet');
create type badge_category       as enum ('monsoon','food','heritage','trek','social');
create type badge_tier           as enum ('bronze','silver','gold');
create type quest_rule           as enum ('all','any_n');
create type friend_request_status as enum ('pending','accepted','ignored','cancelled');
create type notification_type    as enum ('trip','friend','deal','quest','payment','host','system');
create type ticket_status        as enum ('open','waiting_on_user','waiting_on_agent','resolved');
create type ticket_priority      as enum ('normal','high','safety');
create type message_sender_type  as enum ('user','host','agent','assistant','system');
create type report_target        as enum ('user','review','experience','message');
create type legal_doc_type       as enum ('terms','privacy','cancellation','community');
create type deletion_status      as enum ('scheduled','cancelled','completed');
create type export_status        as enum ('requested','processing','ready','failed');
create type xp_source            as enum ('check_in','review','trivia','guess_place','quest','referral','great_guest','streak');

-- ===== People and access =====
create table profiles (
  id uuid primary key,                         -- = auth.users.id
  full_name text not null,
  username text unique not null,               -- for friend search, lowercase
  phone_e164 text unique,                      -- verified phone
  email text,
  avatar_url text,
  about text,
  home_city_id uuid,
  interests text[] not null default '{}',
  language_code text not null default 'en',
  display_currency text not null default 'INR',
  xp integer not null default 0,
  level_id integer not null default 1,
  referral_code text unique not null,
  findable_by_phone boolean not null default true,
  show_on_leaderboards boolean not null default true,
  friends_can_see_trips boolean not null default true,
  is_deleted boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table user_roles (user_id uuid references profiles(id) on delete cascade, role user_role not null, granted_at timestamptz not null default now(), primary key (user_id, role));
create table devices (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id) on delete cascade, platform text not null, push_token text not null, app_version text, last_seen_at timestamptz not null default now());
create table emergency_contacts (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id) on delete cascade, name text not null, phone_e164 text not null, relation text, share_trip_plans boolean not null default false, created_at timestamptz not null default now());

-- ===== Places =====
create table cities (id uuid primary key default gen_random_uuid(), name text not null, slug text unique not null, state text not null, lat numeric not null, lng numeric not null, is_live boolean not null default true, sort_order integer not null default 0);
alter table profiles add constraint profiles_home_city_fk foreign key (home_city_id) references cities(id);
create table neighbourhoods (id uuid primary key default gen_random_uuid(), city_id uuid not null references cities(id), name text not null, polygon jsonb not null);  -- [[x,y],...] normalised 0..1 for the stylised map

-- ===== Hosts and listings =====
create table host_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id),
  business_name text not null, city_id uuid not null references cities(id),
  categories text[] not null, years_running integer not null default 0,
  instagram_url text, website_url text, about text not null,
  status host_application_status not null default 'submitted',
  trial_visit_at timestamptz, admin_note text, decided_by uuid references profiles(id), decided_at timestamptz,
  created_at timestamptz not null default now()
);
create table hosts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null references profiles(id),
  display_name text not null, bio text, city_id uuid not null references cities(id),
  is_star_host boolean not null default false, star_host_since timestamptz,
  rating_avg numeric not null default 0, rating_count integer not null default 0,
  response_minutes_avg integer, cancellation_rate_bps integer not null default 0, guests_hosted integer not null default 0,
  payout_account_ref text,                      -- Razorpay linked account id ONLY (no bank numbers)
  onboarding_steps jsonb not null default '{}', -- {"account":true,"id":true,"first_listing":false,...}
  created_at timestamptz not null default now()
);
create table categories (id text primary key, name text not null, icon text not null, min_price_paise integer not null default 0, sort_order integer not null default 0); -- ids: walks, treks, food, workshops, camping, water, nightlife, wellness
create table experiences (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  city_id uuid not null references cities(id),
  neighbourhood_id uuid references neighbourhoods(id),
  category_id text not null references categories(id),
  title text not null, slug text unique not null, summary text not null, description text not null,
  inclusions text[] not null default '{}', what_to_bring text[] not null default '{}', tags text[] not null default '{}',
  duration_minutes integer not null, difficulty difficulty_level not null default 'easy',
  min_age integer, max_group_size integer not null,
  price_paise integer not null,
  meeting_point_name text not null, meeting_lat numeric not null, meeting_lng numeric not null,
  cancellation_hours integer not null default 24,
  beginner_friendly boolean not null default true, good_for_solo boolean not null default false,
  is_mystery boolean not null default false,
  status experience_status not null default 'draft',
  live_version_id uuid,                         -- version customers see
  rating_avg numeric not null default 0, rating_count integer not null default 0,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table experience_photos (id uuid primary key default gen_random_uuid(), experience_id uuid not null references experiences(id) on delete cascade, url text not null, sort_order integer not null default 0, alt text);
create table experience_versions (id uuid primary key default gen_random_uuid(), experience_id uuid not null references experiences(id) on delete cascade, version integer not null, snapshot jsonb not null, change_kind text not null, created_at timestamptz not null default now(), unique (experience_id, version)); -- change_kind: new | big_edit | small_edit
create table listing_reviews (
  id uuid primary key default gen_random_uuid(),
  experience_id uuid not null references experiences(id), version_id uuid not null references experience_versions(id),
  level review_level not null, status listing_review_status not null default 'pending',
  ai_flags jsonb not null default '[]',         -- [{"code":"missing_what_to_bring","label":"...","severity":"warn"}]
  requested_changes jsonb not null default '[]',
  reviewer_id uuid references profiles(id), decided_at timestamptz, reject_reason text,
  submitted_at timestamptz not null default now()
);
create table slots (
  id uuid primary key default gen_random_uuid(),
  experience_id uuid not null references experiences(id) on delete cascade,
  starts_at timestamptz not null, ends_at timestamptz not null,
  capacity integer not null, seats_booked integer not null default 0, seats_held integer not null default 0,
  status slot_status not null default 'open', repeat_rule text,   -- e.g. 'weekly:SAT'
  created_at timestamptz not null default now()
);
create table slot_discounts (id uuid primary key default gen_random_uuid(), slot_id uuid not null references slots(id) on delete cascade, percent_off integer not null check (percent_off between 5 and 40), reference_price_paise integer not null, deal_price_paise integer not null, starts_at timestamptz not null default now(), ends_at timestamptz not null, created_by uuid not null references profiles(id), is_active boolean not null default true);
create table price_history (id uuid primary key default gen_random_uuid(), experience_id uuid not null references experiences(id) on delete cascade, price_paise integer not null, effective_from timestamptz not null);
create table wishlists (user_id uuid references profiles(id) on delete cascade, experience_id uuid references experiences(id) on delete cascade, created_at timestamptz not null default now(), primary key (user_id, experience_id));
create table waitlist (id uuid primary key default gen_random_uuid(), slot_id uuid not null references slots(id), user_id uuid not null references profiles(id), seats integer not null default 1, notified_at timestamptz, created_at timestamptz not null default now());

-- ===== Money =====
create table commission_rules (
  id uuid primary key default gen_random_uuid(),
  scope commission_scope not null, category_id text references categories(id), host_id uuid references hosts(id),
  rate_bps integer not null check (rate_bps between 0 and 5000),
  reason text, version integer not null,
  effective_from timestamptz not null, effective_to timestamptz,
  created_by uuid not null references profiles(id), created_at timestamptz not null default now()
);
create table commission_notices (id uuid primary key default gen_random_uuid(), rule_id uuid not null references commission_rules(id), host_id uuid not null references hosts(id), old_rate_bps integer not null, new_rate_bps integer not null, effective_from timestamptz not null, notified_at timestamptz, cancelled_at timestamptz);
create table promo_codes (
  id uuid primary key default gen_random_uuid(),
  code text unique not null, title text not null, description text,
  type promo_type not null, percent_off integer, max_discount_paise integer, amount_off_paise integer,
  min_order_paise integer not null default 0, min_guests integer not null default 1,
  first_booking_only boolean not null default false, stacks_with_deals boolean not null default false,
  city_id uuid references cities(id), category_id text references categories(id), quest_id uuid,
  per_user_limit integer not null default 1, total_limit integer, used_count integer not null default 0,
  funded_by funded_by not null default 'platform', budget_paise integer,
  starts_at timestamptz not null, ends_at timestamptz not null, is_active boolean not null default true
);
create table bookings (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,                    -- human id e.g. WT-7K2P9
  user_id uuid not null references profiles(id), slot_id uuid not null references slots(id), experience_id uuid not null references experiences(id), host_id uuid not null references hosts(id),
  guests integer not null check (guests between 1 and 20),
  seat_price_paise integer not null, is_deal boolean not null default false, subtotal_paise integer not null,
  promo_code_id uuid references promo_codes(id), promo_discount_paise integer not null default 0, promo_funded_by funded_by,
  total_paise integer not null, credits_used_paise integer not null default 0,
  commission_base_paise integer not null, commission_rate_bps integer not null, commission_rule commission_scope not null, commission_version_id uuid not null references commission_rules(id),
  commission_paise integer not null, host_share_paise integer not null,
  is_split boolean not null default false, hold_expires_at timestamptz,
  status booking_status not null default 'pending_payment',
  cancelled_at timestamptz, cancel_reason text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table booking_guests (id uuid primary key default gen_random_uuid(), booking_id uuid not null references bookings(id) on delete cascade, user_id uuid references profiles(id), name text not null, is_organiser boolean not null default false, note text, status guest_status not null default 'booked', checked_in_at timestamptz, qr_token text unique not null);
create table payment_shares (id uuid primary key default gen_random_uuid(), booking_id uuid not null references bookings(id) on delete cascade, payer_user_id uuid references profiles(id), payer_name text not null, amount_paise integer not null, credits_used_paise integer not null default 0, status share_status not null default 'pending', payment_link_url text, paid_at timestamptz, reminder_sent_at timestamptz);
create table payments (id uuid primary key default gen_random_uuid(), booking_id uuid not null references bookings(id), share_id uuid references payment_shares(id), gateway text not null default 'razorpay', gateway_order_id text not null, gateway_payment_id text, method payment_method_type, amount_paise integer not null, status payment_status not null default 'created', failure_reason text, created_at timestamptz not null default now(), captured_at timestamptz);
create table refunds (id uuid primary key default gen_random_uuid(), booking_id uuid not null references bookings(id), payment_id uuid references payments(id), amount_paise integer not null, credits_returned_paise integer not null default 0, reason text not null, status refund_status not null default 'pending', gateway_refund_id text, created_at timestamptz not null default now(), processed_at timestamptz);
create table payouts (id uuid primary key default gen_random_uuid(), host_id uuid not null references hosts(id), booking_id uuid not null references bookings(id), amount_paise integer not null, status payout_status not null default 'on_hold', release_at timestamptz not null, gateway_transfer_id text, paid_at timestamptz);
create table promo_redemptions (id uuid primary key default gen_random_uuid(), promo_code_id uuid not null references promo_codes(id), user_id uuid not null references profiles(id), booking_id uuid not null references bookings(id), discount_paise integer not null, created_at timestamptz not null default now());
create table credit_ledger (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id), amount_paise integer not null, reason credit_reason not null, booking_id uuid references bookings(id), note text, expires_at timestamptz, created_at timestamptz not null default now()); -- + earn, - spend; balance = sum of unexpired
create table payment_methods (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id) on delete cascade, type payment_method_type not null, label text not null, gateway_token text not null, card_brand text, card_last4 text, card_expiry text, upi_handle text, is_default boolean not null default false, created_at timestamptz not null default now()); -- token reference only, never full card numbers
create table exchange_rates (currency text primary key, inr_per_unit numeric not null, updated_at timestamptz not null);
create table webhook_events (id text primary key, type text not null, payload jsonb not null, processed_at timestamptz not null default now());

-- ===== Reviews =====
create table reviews (id uuid primary key default gen_random_uuid(), booking_id uuid unique not null references bookings(id), experience_id uuid not null references experiences(id), user_id uuid not null references profiles(id), rating integer not null check (rating between 1 and 5), tags text[] not null default '{}', body text, photo_urls text[] not null default '{}', show_name boolean not null default true, host_reply text, host_replied_at timestamptz, helpful_count integer not null default 0, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table review_votes (review_id uuid references reviews(id) on delete cascade, user_id uuid references profiles(id), primary key (review_id, user_id));

-- ===== Gamification =====
create table levels (id integer primary key, name text not null, min_xp integer not null);   -- 1 Newbie 0, 2 Wanderer 300, 3 Explorer 900, 4 Local Legend 2000, 5 City Insider 4000
create table level_perks (id uuid primary key default gen_random_uuid(), level_id integer not null references levels(id), title text not null, description text not null);
create table badges (id uuid primary key default gen_random_uuid(), slug text unique not null, name text not null, category badge_category not null, tier badge_tier not null, city_id uuid references cities(id), description text not null, is_hidden boolean not null default false, available_from timestamptz, available_to timestamptz);
create table quests (id uuid primary key default gen_random_uuid(), name text not null, city_id uuid not null references cities(id), description text not null, rule quest_rule not null default 'all', required_count integer not null, badge_id uuid not null references badges(id), reward_promo_id uuid references promo_codes(id), xp_reward integer not null default 200, starts_at timestamptz not null, ends_at timestamptz not null, is_active boolean not null default true);
alter table promo_codes add constraint promo_quest_fk foreign key (quest_id) references quests(id);
create table quest_items (quest_id uuid references quests(id) on delete cascade, experience_id uuid references experiences(id), sort_order integer not null default 0, primary key (quest_id, experience_id));
create table user_quest_progress (user_id uuid references profiles(id), quest_id uuid references quests(id), completed_experience_ids uuid[] not null default '{}', completed_at timestamptz, primary key (user_id, quest_id));
create table user_badges (user_id uuid references profiles(id), badge_id uuid references badges(id), earned_at timestamptz not null default now(), seen_celebration boolean not null default false, primary key (user_id, badge_id));
create table xp_events (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id), source xp_source not null, amount integer not null, ref_id uuid, created_at timestamptz not null default now());
create table streaks (user_id uuid primary key references profiles(id), current_months integer not null default 0, best_months integer not null default 0, last_month date, freezes_left integer not null default 1);
create table user_neighbourhoods (user_id uuid references profiles(id), neighbourhood_id uuid references neighbourhoods(id), first_visited_at timestamptz not null, primary key (user_id, neighbourhood_id));
create table squads (id uuid primary key default gen_random_uuid(), name text not null, owner_id uuid not null references profiles(id), emoji text, created_at timestamptz not null default now());
create table squad_members (squad_id uuid references squads(id) on delete cascade, user_id uuid references profiles(id), joined_at timestamptz not null default now(), primary key (squad_id, user_id));
create table trivia_questions (id uuid primary key default gen_random_uuid(), experience_id uuid not null references experiences(id), question text not null, options text[] not null, correct_index integer not null, explanation text not null, xp integer not null default 10);
create table trivia_attempts (id uuid primary key default gen_random_uuid(), question_id uuid not null references trivia_questions(id), user_id uuid not null references profiles(id), chosen_index integer not null, is_correct boolean not null, created_at timestamptz not null default now(), unique (question_id, user_id));
create table guess_games (id uuid primary key default gen_random_uuid(), city_id uuid not null references cities(id), image_url text not null, answer text not null, accepted_answers text[] not null, clues text[] not null, prize_credit_paise integer not null default 5000, week_start date not null);
create table guess_attempts (id uuid primary key default gen_random_uuid(), game_id uuid not null references guess_games(id), user_id uuid not null references profiles(id), guess text not null, clues_used integer not null, is_correct boolean not null, xp_awarded integer not null default 0, created_at timestamptz not null default now());
create table story_cards (id uuid primary key default gen_random_uuid(), experience_id uuid not null references experiences(id), title text not null, body text not null, image_url text);
create table user_story_cards (user_id uuid references profiles(id), story_card_id uuid references story_cards(id), unlocked_at timestamptz not null default now(), primary key (user_id, story_card_id));
create table phrases (id uuid primary key default gen_random_uuid(), experience_id uuid not null references experiences(id), phrase text not null, language text not null, meaning text not null, audio_url text);
create table great_guest_awards (id uuid primary key default gen_random_uuid(), booking_guest_id uuid unique not null references booking_guests(id), host_id uuid not null references hosts(id), created_at timestamptz not null default now());
create table star_host_progress (host_id uuid primary key references hosts(id), rating_avg numeric not null, cancellation_rate_bps integer not null, reply_minutes_avg integer not null, guests_hosted integer not null, updated_at timestamptz not null default now());
create table referrals (id uuid primary key default gen_random_uuid(), referrer_id uuid not null references profiles(id), invitee_phone_hash text, invitee_id uuid references profiles(id), status text not null default 'invited', reward_paise integer not null default 20000, reminded_at timestamptz, created_at timestamptz not null default now()); -- status: invited | joined | completed_first_trip | rewarded

-- ===== Social =====
create table friend_requests (id uuid primary key default gen_random_uuid(), from_user_id uuid not null references profiles(id), to_user_id uuid not null references profiles(id), status friend_request_status not null default 'pending', created_at timestamptz not null default now(), unique (from_user_id, to_user_id));
create table friendships (user_a uuid references profiles(id), user_b uuid references profiles(id), created_at timestamptz not null default now(), primary key (user_a, user_b), check (user_a < user_b));
create table blocks (blocker_id uuid references profiles(id), blocked_id uuid references profiles(id), created_at timestamptz not null default now(), primary key (blocker_id, blocked_id));
create table reports (id uuid primary key default gen_random_uuid(), reporter_id uuid not null references profiles(id), target_type report_target not null, target_id uuid not null, reason text not null, details text, status text not null default 'open', created_at timestamptz not null default now());

-- ===== Messaging, notifications, support =====
create table conversations (id uuid primary key default gen_random_uuid(), booking_id uuid references bookings(id), host_id uuid references hosts(id), user_id uuid not null references profiles(id), ticket_id uuid, last_message_at timestamptz, created_at timestamptz not null default now());
create table messages (id uuid primary key default gen_random_uuid(), conversation_id uuid not null references conversations(id) on delete cascade, sender_type message_sender_type not null, sender_id uuid, body text not null, attachment_url text, is_flagged boolean not null default false, flag_reason text, read_at timestamptz, created_at timestamptz not null default now());
create table notifications (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id) on delete cascade, type notification_type not null, title text not null, body text not null, deep_link text not null, image_url text, read_at timestamptz, created_at timestamptz not null default now());
create table notification_preferences (user_id uuid primary key references profiles(id) on delete cascade, trip_reminders boolean not null default true, deals boolean not null default true, friend_activity boolean not null default true, quest_updates boolean not null default true, whatsapp_offers boolean not null default false, host_updates boolean not null default true);
create table support_tickets (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id), booking_id uuid references bookings(id), topic text not null, priority ticket_priority not null default 'normal', status ticket_status not null default 'open', assigned_to uuid references profiles(id), created_at timestamptz not null default now(), resolved_at timestamptz);
alter table conversations add constraint conv_ticket_fk foreign key (ticket_id) references support_tickets(id);
create table faq_articles (id uuid primary key default gen_random_uuid(), topic text not null, title text not null, body_md text not null, action_label text, action_deep_link text, related_ids uuid[] not null default '{}', is_popular boolean not null default false, helpful_yes integer not null default 0, helpful_no integer not null default 0, updated_at timestamptz not null default now());
create table faq_votes (article_id uuid references faq_articles(id), user_id uuid references profiles(id), helpful boolean not null, primary key (article_id, user_id));

-- ===== Legal, privacy, platform =====
create table legal_documents (id uuid primary key default gen_random_uuid(), type legal_doc_type not null, version integer not null, title text not null, body_md text not null, published_at timestamptz not null, unique (type, version));
create table legal_acceptances (user_id uuid references profiles(id), document_id uuid references legal_documents(id), accepted_at timestamptz not null default now(), primary key (user_id, document_id));
create table consents (user_id uuid references profiles(id), key text not null, granted boolean not null, updated_at timestamptz not null default now(), primary key (user_id, key)); -- keys: personalised_recs, analytics, marketing
create table data_export_requests (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id), status export_status not null default 'requested', file_url text, created_at timestamptz not null default now(), completed_at timestamptz);
create table deletion_requests (id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles(id), status deletion_status not null default 'scheduled', reason text, scheduled_for timestamptz not null, created_at timestamptz not null default now());
create table admin_audit_log (id uuid primary key default gen_random_uuid(), admin_id uuid not null references profiles(id), action text not null, target_type text not null, target_id text not null, before jsonb, after jsonb, created_at timestamptz not null default now());
create table feature_flags (key text primary key, enabled boolean not null, description text);
create table app_config (key text primary key, value jsonb not null, updated_at timestamptz not null default now());
-- app_config keys: deal_window_hours=72, deal_max_percent=40, deal_reference_days=30, split_hold_minutes=120, seat_hold_minutes=15,
-- payout_release_hours=24, min_app_version, maintenance_mode, gateway_fees_paid_by ('platform'|'host'), commission_notice_days=30, deal_alerts_per_day=1

-- RLS: enable on every table (policies written in a later migration once Supabase is connected).


-- =====================================================================
-- 0002_payments_commission.sql
-- =====================================================================
-- ===== Vendor types =====
create type vendor_type as enum ('individual','small_business','agency','venue','ngo');
alter table hosts add column vendor_type vendor_type not null default 'individual';
alter table hosts add column gst_registered boolean not null default false;
alter table hosts add column gstin text;
alter table hosts add column pan_verified boolean not null default false;

-- ===== Commission agreements (one per negotiated deal with a vendor) =====
create type commission_model as enum ('percent','fixed_per_seat','percent_plus_fixed','net_rate_markup');
create type agreement_status as enum ('draft','sent','accepted','superseded','terminated');

create table host_commission_agreements (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  version integer not null,
  status agreement_status not null default 'draft',
  model commission_model not null,
  rate_bps integer check (rate_bps between 0 and 5000),          -- percent and percent_plus_fixed
  fixed_paise_per_seat integer check (fixed_paise_per_seat >= 0), -- fixed_per_seat and percent_plus_fixed
  markup_bps integer check (markup_bps between 0 and 10000),      -- net_rate_markup: customer price = net × (1 + markup)
  min_commission_paise integer check (min_commission_paise >= 0), -- per booking floor (optional)
  max_commission_paise integer check (max_commission_paise >= 0), -- per booking cap (optional)
  deal_rate_bps integer check (deal_rate_bps between 0 and 5000), -- optional; null = same as rate_bps
  star_host_eligible boolean not null default true,               -- may the Star Host rate lower this agreement?
  gateway_fees_paid_by text not null default 'platform' check (gateway_fees_paid_by in ('platform','host')),
  goodwill_credit_charged_to_host boolean not null default true,  -- see G21
  host_cancel_penalty_paise integer not null default 0,
  effective_from timestamptz not null,
  effective_to timestamptz,
  document_url text,                                              -- signed PDF
  sent_at timestamptz, accepted_at timestamptz, accepted_by uuid references profiles(id),
  created_by uuid not null references profiles(id), created_at timestamptz not null default now(),
  note text,
  unique (host_id, version),
  check (model <> 'percent' or rate_bps is not null),
  check (model <> 'fixed_per_seat' or fixed_paise_per_seat is not null),
  check (model <> 'percent_plus_fixed' or (rate_bps is not null and fixed_paise_per_seat is not null)),
  check (model <> 'net_rate_markup' or markup_bps is not null),
  check (max_commission_paise is null or min_commission_paise is null or max_commission_paise >= min_commission_paise)
);

-- Which listings an agreement covers. No rows = covers all of the host's listings.
create table agreement_scopes (
  agreement_id uuid not null references host_commission_agreements(id) on delete cascade,
  category_id text references categories(id),
  experience_id uuid references experiences(id),
  check ((category_id is null) <> (experience_id is null))
);

-- No two ACCEPTED agreements for the same host may overlap in time (G5).
create extension if not exists btree_gist;
alter table host_commission_agreements add constraint no_overlap_accepted
  exclude using gist (host_id with =, tstzrange(effective_from, coalesce(effective_to, 'infinity')) with &&)
  where (status = 'accepted');
-- In the mock DB, enforce the same rule in the repository and unit-test it.

-- Net-rate listings (agencies): host sets the net price, customer price is derived.
alter table experiences add column net_price_paise integer;     -- set only for net_rate_markup hosts

-- Platform rules keep working for hosts without an agreement.
alter type commission_scope add value 'vendor_type';
alter type commission_scope add value 'agreement';
alter table commission_rules add column vendor_type vendor_type;

-- Booking snapshot: store exactly what was charged.
alter table bookings alter column commission_version_id drop not null;
alter table bookings add column commission_agreement_id uuid references host_commission_agreements(id);
alter table bookings add column commission_model commission_model not null default 'percent';
alter table bookings add column commission_fixed_paise_per_seat integer;
alter table bookings add column commission_gst_paise integer not null default 0;
alter table bookings add column gateway_fee_paise integer not null default 0;
alter table bookings add column gateway_fee_paid_by text not null default 'platform';
alter table bookings add constraint commission_source check (commission_agreement_id is not null or commission_version_id is not null);

-- ===== Promos =====
alter type funded_by add value 'shared';
alter table promo_codes add column host_share_bps integer check (host_share_bps between 0 and 10000); -- for 'shared'
alter table promo_codes add column requires_entitlement boolean not null default false;              -- G7
alter table promo_codes add column reserved_paise integer not null default 0;                        -- running total for budget checks
alter table promo_codes add column spent_paise integer not null default 0;

create table promo_scopes (                                   -- G11; no rows = city/category columns only
  promo_code_id uuid not null references promo_codes(id) on delete cascade,
  host_id uuid references hosts(id),
  experience_id uuid references experiences(id),
  check ((host_id is null) <> (experience_id is null))
);

create table promo_host_optins (                              -- G10
  promo_code_id uuid not null references promo_codes(id) on delete cascade,
  host_id uuid not null references hosts(id),
  accepted_at timestamptz not null default now(),
  withdrawn_at timestamptz,
  primary key (promo_code_id, host_id)
);

create type entitlement_source as enum ('quest','referral','admin','support','campaign');
create table promo_entitlements (                             -- G7, G12
  id uuid primary key default gen_random_uuid(),
  promo_code_id uuid not null references promo_codes(id),
  user_id uuid not null references profiles(id),
  source entitlement_source not null, source_ref uuid,
  uses_left integer not null default 1,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create type redemption_status as enum ('reserved','consumed','released');
alter table promo_redemptions add column status redemption_status not null default 'reserved';
alter table promo_redemptions add column entitlement_id uuid references promo_entitlements(id);
alter table promo_redemptions add column reserved_until timestamptz;
alter table promo_redemptions add column host_funded_paise integer not null default 0;
alter table promo_redemptions add column platform_funded_paise integer not null default 0;
alter table promo_redemptions add column released_reason text;

-- ===== Referral fraud signals =====
alter table referrals add column invitee_device_hash text;
alter table referrals add column blocked_reason text;

-- ===== Payments =====
alter type payment_status add value 'authorized';
alter type payment_status add value 'late_captured';           -- captured after the hold expired (G14)
alter table payments add column currency text not null default 'INR';
alter table payments add column signature_verified boolean not null default false;
alter table payments add column gateway_fee_paise integer;

create type dispute_status as enum ('open','won','lost','closed');
create table disputes (                                       -- G19
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references bookings(id),
  payment_id uuid references payments(id),
  kind text not null check (kind in ('chargeback','customer_complaint','host_no_show')),
  amount_paise integer not null,
  status dispute_status not null default 'open',
  opened_at timestamptz not null default now(), closed_at timestamptz, note text
);

-- ===== Host ledger and weekly settlement (G6, G19, G20) =====
create type ledger_entry_type as enum (
  'booking_gross','commission','commission_gst','tcs','tds','gateway_fee',
  'host_funded_discount','refund_reversal','commission_reversal','goodwill_charge',
  'host_cancel_penalty','chargeback','adjustment','payout');
create table host_ledger (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  booking_id uuid references bookings(id),
  type ledger_entry_type not null,
  amount_paise integer not null,                -- + owed to host, − owed by host
  available_at timestamptz not null,            -- when it becomes payable (slot end + payout_release_hours)
  settlement_id uuid,
  created_at timestamptz not null default now(),
  note text
);
create type settlement_status as enum ('draft','processing','paid','failed','carried_forward');
create table settlements (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  period_end date not null,                     -- the Friday
  amount_paise integer not null,                -- sum of entries; if negative, nothing is paid and it carries forward
  status settlement_status not null default 'draft',
  gateway_transfer_id text, paid_at timestamptz,
  statement_url text,
  created_at timestamptz not null default now(),
  unique (host_id, period_end)
);
alter table host_ledger add constraint ledger_settlement_fk foreign key (settlement_id) references settlements(id);
-- The old `payouts` table becomes a view over settlements for the host app. Keep the model for screens that use it.

-- ===== Reconciliation (G25) =====
create table reconciliation_runs (id uuid primary key default gen_random_uuid(), run_date date not null unique, matched integer not null, mismatched integer not null, report jsonb not null, created_at timestamptz not null default now());

-- New app_config keys:
-- commission_gst_bps=1800, tcs_bps=50, tds_bps=10, tds_threshold_paise=50000000,
-- promo_reservation_minutes=match seat hold, promo_validate_rate_limit_per_min=10,
-- dispute_window_hours=24, payout_day='FRI', referral_reward_after='check_in',
-- split_unpaid_policy='release_and_platform_absorbs', late_capture_policy='reconfirm_or_refund'


-- ============================================================
-- 0003_financials_drop_payouts
-- ============================================================
-- =====================================================================
-- 0003_financials_drop_payouts.sql
-- Run after 0001 and 0002, before the RLS migration.
-- 1. Moves the commission and fee snapshot off `bookings` into `booking_financials`,
--    so guests (who can read their own booking row) never see what the host is charged.
-- 2. Drops the legacy per-booking `payouts` table. Host money is tracked by
--    `host_ledger` (every entry) and `settlements` (weekly Friday batches).
-- =====================================================================

create table booking_financials (
  booking_id uuid primary key references bookings(id) on delete cascade,
  host_id uuid not null references hosts(id),          -- copied from the booking so hosts can be filtered without a join
  commission_base_paise integer not null,
  commission_rate_bps integer not null,
  commission_rule commission_scope not null,
  commission_version_id uuid references commission_rules(id),
  commission_agreement_id uuid references host_commission_agreements(id),
  commission_model commission_model not null default 'percent',
  commission_fixed_paise_per_seat integer,
  commission_paise integer not null,
  commission_gst_paise integer not null default 0,
  host_share_paise integer not null,
  gateway_fee_paise integer not null default 0,
  gateway_fee_paid_by text not null default 'platform',
  created_at timestamptz not null default now(),
  constraint commission_source check (commission_agreement_id is not null or commission_version_id is not null)
);
create index booking_financials_host_idx on booking_financials(host_id);

-- Copy any existing rows, then remove the columns from bookings.
insert into booking_financials (booking_id, host_id, commission_base_paise, commission_rate_bps, commission_rule, commission_version_id,
  commission_agreement_id, commission_model, commission_fixed_paise_per_seat, commission_paise, commission_gst_paise, host_share_paise,
  gateway_fee_paise, gateway_fee_paid_by)
select id, host_id, commission_base_paise, commission_rate_bps, commission_rule, commission_version_id,
  commission_agreement_id, commission_model, commission_fixed_paise_per_seat, commission_paise, commission_gst_paise, host_share_paise,
  gateway_fee_paise, gateway_fee_paid_by
from bookings;

alter table bookings
  drop column commission_base_paise, drop column commission_rate_bps, drop column commission_rule,
  drop column commission_version_id, drop column commission_agreement_id, drop column commission_model,
  drop column commission_fixed_paise_per_seat, drop column commission_paise, drop column commission_gst_paise,
  drop column host_share_paise, drop column gateway_fee_paise, drop column gateway_fee_paid_by;

-- Legacy table: nothing references it.
drop table payouts;
drop type payout_status;


-- ============================================================
-- 0004_rls
-- ============================================================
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


-- ============================================================
-- 0005_storage
-- ============================================================
-- =====================================================================
-- 0005_storage.sql  Supabase Storage buckets and access rules
-- Run after 0004_rls.sql. Supabase already enables RLS on storage.objects.
-- Path convention: the FIRST folder of every file name decides who owns it.
--   avatars/<user_id>/...            experience-photos/<host_id>/...
--   review-photos/<user_id>/...      chat-attachments/<conversation_id>/...
--   host-kyc/<user_id>/...           agreements/<host_id>/...
--   statements/<host_id>/...         invoices/<user_id>/...
--   exports/<user_id>/...            content-assets/...  (admin only, public read)
-- The service role (Edge Functions) bypasses all of this.
-- =====================================================================

-- Buckets: public ones are readable by URL without signing in. Private ones need a signed URL or a signed-in read.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('avatars',            'avatars',            true,   2097152, array['image/jpeg','image/png','image/webp']),
  ('experience-photos',  'experience-photos',  true,   8388608, array['image/jpeg','image/png','image/webp']),
  ('review-photos',      'review-photos',      true,   5242880, array['image/jpeg','image/png','image/webp']),
  ('content-assets',     'content-assets',     true,  10485760, array['image/jpeg','image/png','image/webp','image/svg+xml','audio/mpeg','audio/mp4']),
  ('chat-attachments',   'chat-attachments',   false,  5242880, array['image/jpeg','image/png','image/webp','application/pdf']),
  ('host-kyc',           'host-kyc',           false, 10485760, array['image/jpeg','image/png','application/pdf']),
  ('agreements',         'agreements',         false, 10485760, array['application/pdf']),
  ('statements',         'statements',         false, 10485760, array['application/pdf','text/csv']),
  ('invoices',           'invoices',           false,  5242880, array['application/pdf']),
  ('exports',            'exports',            false, 52428800, array['application/zip','application/json'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Safe uuid parse: returns null for a folder that is not a uuid, so the policy simply says no.
create or replace function private.try_uuid(t text)
returns uuid language plpgsql immutable set search_path = '' as $$
begin return t::uuid; exception when others then return null; end $$;

-- Is the first folder of this file name the caller's own user id?
create or replace function private.folder_is_me(name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select (storage.foldername(name))[1] = auth.uid()::text
$$;

-- Is the first folder of this file name the caller's own host id?
create or replace function private.folder_is_my_host(name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.my_host_id() is not null and (storage.foldername(name))[1] = private.my_host_id()::text
$$;

-- Is the first folder a conversation the caller can see?
create or replace function private.folder_is_my_conversation(name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.try_uuid((storage.foldername(name))[1]) is not null
     and private.can_see_conversation(private.try_uuid((storage.foldername(name))[1]))
$$;

-- ---- public buckets: anyone reads (the bucket is public), owners write their own folder -------------
create policy st_avatars_read on storage.objects for select to anon, authenticated using (bucket_id = 'avatars');
create policy st_avatars_write on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and private.folder_is_me(name));
create policy st_avatars_update on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and private.folder_is_me(name))
  with check (bucket_id = 'avatars' and private.folder_is_me(name));
create policy st_avatars_delete on storage.objects for delete to authenticated
  using (bucket_id = 'avatars' and private.folder_is_me(name));

create policy st_review_photos_read on storage.objects for select to anon, authenticated using (bucket_id = 'review-photos');
create policy st_review_photos_write on storage.objects for insert to authenticated
  with check (bucket_id = 'review-photos' and private.folder_is_me(name));
create policy st_review_photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'review-photos' and private.folder_is_me(name));

-- Listing photos: the host uploads into their own folder; admin can manage all.
create policy st_experience_photos_read on storage.objects for select to anon, authenticated using (bucket_id = 'experience-photos');
create policy st_experience_photos_write on storage.objects for insert to authenticated
  with check (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()));
create policy st_experience_photos_update on storage.objects for update to authenticated
  using (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()))
  with check (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()));
create policy st_experience_photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()));

-- Quiz, story, phrase and badge art: admin writes, everyone reads.
create policy st_content_assets_read on storage.objects for select to anon, authenticated using (bucket_id = 'content-assets');
create policy st_content_assets_admin on storage.objects for all to authenticated
  using (bucket_id = 'content-assets' and private.is_admin())
  with check (bucket_id = 'content-assets' and private.is_admin());

-- ---- private buckets ----------------------------------------------------------------------------
-- Chat attachments: both sides of a conversation (and support for ticket chats) can read and add. No edits or deletes.
create policy st_chat_read on storage.objects for select to authenticated
  using (bucket_id = 'chat-attachments' and private.folder_is_my_conversation(name));
create policy st_chat_write on storage.objects for insert to authenticated
  with check (bucket_id = 'chat-attachments' and private.folder_is_my_conversation(name));

-- Host KYC documents: the applicant uploads and can read their own. Support and admin read (not finance). Nobody edits or deletes from the app,
-- so a document cannot be swapped after review (a new upload is a new file name).
create policy st_kyc_read on storage.objects for select to authenticated
  using (bucket_id = 'host-kyc' and (private.folder_is_me(name) or private.is_support()));
create policy st_kyc_write on storage.objects for insert to authenticated
  with check (bucket_id = 'host-kyc' and private.folder_is_me(name));

-- Signed agreement PDFs: the host reads their own, finance reads all. Written by the server only.
create policy st_agreements_read on storage.objects for select to authenticated
  using (bucket_id = 'agreements' and (private.folder_is_my_host(name) or private.is_finance()));

-- Settlement statements: same rule as agreements.
create policy st_statements_read on storage.objects for select to authenticated
  using (bucket_id = 'statements' and (private.folder_is_my_host(name) or private.is_finance()));

-- Guest GST invoices: the booking owner reads their own, support and admin read all. Written by the server only.
create policy st_invoices_read on storage.objects for select to authenticated
  using (bucket_id = 'invoices' and (private.folder_is_me(name) or private.is_support()));

-- Data exports: only the person who asked. Written by the server only.
create policy st_exports_read on storage.objects for select to authenticated
  using (bucket_id = 'exports' and private.folder_is_me(name));


-- ============================================================
-- 0006_discovery
-- ============================================================
-- =====================================================================
-- 0006_discovery.sql  Discovery, ranking, personalisation, pagination,
--                     rule-based quests and reward rules
-- Run after 0005_storage.sql. Designed for 10,000+ live activities.
--
-- What it adds
--   1. Search: full-text index on listings + typo-tolerant title search (pg_trgm)
--   2. experience_scores: an hourly score per listing (quality, demand, reliability,
--      freshness, availability) refreshed by refresh_experience_scores()
--   3. user_events + user_category_affinity: what each user views, saves, books,
--      turned into a per-category interest score by refresh_user_affinity()
--   4. collections (admin-curated rows) and sponsored_placements (labelled ads)
--   5. Rule-based quests ("any 3 food walks in South Mumbai") and auto-drafted quests
--   6. reward_rules + reward_grants: reward budgets and per-user limits
--   7. discover(), home_feed(): ranked, personalised, cursor-paginated lists
-- Tuning lives in app_config key 'ranking' (weights), editable by admin.
-- =====================================================================

create schema if not exists extensions;
create extension if not exists pg_trgm with schema extensions;

-- ---------------------------------------------------------------------
-- 1. Search indexes
-- ---------------------------------------------------------------------
-- array_to_string is not marked immutable; for text[] it is safe, so wrap it for the generated column.
create or replace function private.tags_text(t text[]) returns text language sql immutable parallel safe set search_path = ''
  as $$ select coalesce(array_to_string(t, ' '), '') $$;

-- 'simple' config: no English stemming, so Hindi/Marathi words and place names match as typed.
alter table experiences add column search_tsv tsvector generated always as (
  setweight(to_tsvector('simple'::regconfig, coalesce(title, '')), 'A') ||
  setweight(to_tsvector('simple'::regconfig, private.tags_text(tags)), 'B') ||
  setweight(to_tsvector('simple'::regconfig, coalesce(summary, '')), 'C') ||
  setweight(to_tsvector('simple'::regconfig, coalesce(meeting_point_name, '')), 'C') ||
  setweight(to_tsvector('simple'::regconfig, coalesce(description, '')), 'D')
) stored;
create index experiences_search_idx on experiences using gin (search_tsv);
create index experiences_title_trgm_idx on experiences using gin (lower(title) extensions.gin_trgm_ops);
create index experiences_live_idx on experiences (city_id, category_id) where status = 'live';
create index experiences_geo_idx on experiences (meeting_lat, meeting_lng) where status = 'live';
create index slots_upcoming_idx on slots (experience_id, starts_at) where status = 'open';

-- ---------------------------------------------------------------------
-- 2. Ranking settings (admin can tune without a release)
-- ---------------------------------------------------------------------
insert into app_config (key, value) values ('ranking', jsonb_build_object(
  'w_quality', 0.30, 'w_demand', 0.25, 'w_reliability', 0.15, 'w_freshness', 0.15, 'w_availability', 0.15,
  'star_host_boost', 0.05,
  'w_interest', 0.25, 'w_affinity', 0.30, 'w_distance', 0.20, 'w_text', 1.50,
  'rating_prior_mean', 4.3, 'rating_prior_weight', 10,
  'new_listing_boost_days', 30,
  'max_per_host_per_page', 2, 'host_repeat_penalty', 0.15,
  'category_free_slots', 6, 'category_repeat_penalty', 0.03,
  'near_me_km', 15, 'page_size_default', 20, 'page_size_max', 50
)) on conflict (key) do nothing;

-- ---------------------------------------------------------------------
-- 3. Per-listing scores (no client access; read through discover())
-- ---------------------------------------------------------------------
create table experience_scores (
  experience_id uuid primary key references experiences(id) on delete cascade,
  quality real not null default 0,        -- 0..1, rating adjusted for how many reviews it has
  demand real not null default 0,         -- 0..1, recent bookings, saves and views vs the busiest listing
  reliability real not null default 0,    -- 0..1, host cancellations and reply speed
  freshness real not null default 0,      -- 0..1, temporary boost for new listings
  availability real not null default 0,   -- 0..1, open seats in the next 14 days
  base_score real not null default 0,     -- weighted sum, same for every user
  bookings_30d integer not null default 0,
  views_7d integer not null default 0,
  saves_30d integer not null default 0,
  next_slot_at timestamptz,
  seats_left_14d integer not null default 0,
  from_price_paise integer,               -- lowest price incl. live deals
  has_deal boolean not null default false,
  deal_ends_at timestamptz,
  computed_at timestamptz not null default now()
);
create index experience_scores_base_idx on experience_scores (base_score desc, experience_id);

-- ---------------------------------------------------------------------
-- 4. Behaviour tracking and interest scores
-- ---------------------------------------------------------------------
create type discovery_event as enum ('impression','view','click','share','skip','search_click');

-- Append-only. Bookings and saves are not logged here: they are read from bookings and wishlists.
-- Partition by month (or archive rows older than 180 days) once it passes a few million rows.
create table user_events (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references profiles(id) on delete cascade,
  experience_id uuid not null references experiences(id) on delete cascade,
  event_type discovery_event not null,
  rail text,                       -- which row or screen it came from: for_you, trending, search …
  query text,                      -- search text, only for search_click
  created_at timestamptz not null default now(),
  constraint user_events_query_len check (query is null or length(query) <= 120)
);
create index user_events_exp_idx on user_events (experience_id, created_at desc);
create index user_events_user_idx on user_events (user_id, created_at desc);

create table user_category_affinity (
  user_id uuid not null references profiles(id) on delete cascade,
  category_id text not null references categories(id),
  score real not null,             -- 0..1, the user's strongest category = 1
  updated_at timestamptz not null default now(),
  primary key (user_id, category_id)
);

-- ---------------------------------------------------------------------
-- 5. Curated rows and sponsored placements
-- ---------------------------------------------------------------------
create table collections (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references cities(id),
  title text not null,                       -- e.g. "Monsoon treks"
  subtitle text,
  slug text not null unique,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  sort_order integer not null default 0,     -- lower = higher on the home page
  pinned boolean not null default false,     -- pinned rows sit above the personalised rows
  is_active boolean not null default true,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now()
);
create table collection_items (
  collection_id uuid not null references collections(id) on delete cascade,
  experience_id uuid not null references experiences(id) on delete cascade,
  sort_order integer not null default 0,
  primary key (collection_id, experience_id)
);

-- Paid promotion. Always labelled in the app; never mixed into organic ranking.
create table sponsored_placements (
  id uuid primary key default gen_random_uuid(),
  experience_id uuid not null references experiences(id) on delete cascade,
  city_id uuid not null references cities(id),
  rails text[] not null default array['for_you','search'],
  label text not null default 'Sponsored',
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  daily_cap integer,                          -- max impressions a day (enforced by the Edge Function)
  price_paise integer,                        -- what the host pays; finance reads it
  is_active boolean not null default true,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  constraint sponsored_dates check (ends_at > starts_at)
);
create index sponsored_live_idx on sponsored_placements (city_id, starts_at, ends_at) where is_active;

-- ---------------------------------------------------------------------
-- 6. Rule-based quests
-- ---------------------------------------------------------------------
-- 'curated' quests keep using quest_items. 'rule' quests match any live listing that fits,
-- so new listings join quests automatically. Auto-drafted quests stay inactive until an admin approves.
create type quest_kind as enum ('curated','rule');
alter table quests
  add column kind quest_kind not null default 'curated',
  add column match_category_ids text[],          -- null = any category
  add column match_neighbourhood_ids uuid[],     -- null = anywhere in the city
  add column match_tags text[],                  -- listing must have at least one of these tags
  add column match_min_rating numeric(2,1),
  add column match_max_price_paise integer,
  add column is_auto boolean not null default false,
  add column approved_by uuid references profiles(id),
  add column approved_at timestamptz,
  add constraint quest_rule_has_criteria check (kind = 'curated' or
    match_category_ids is not null or match_neighbourhood_ids is not null or match_tags is not null),
  add constraint quest_rule_count check (kind = 'curated' or (rule = 'any_n' and required_count >= 1));

-- Does this listing count toward this quest?
create or replace function private.experience_matches_quest(q public.quests, e public.experiences)
returns boolean language sql stable security definer set search_path = '' as $$
  select q.is_active
     and (q.starts_at is null or q.starts_at <= now())
     and (q.ends_at is null or q.ends_at > now())
     and e.city_id = q.city_id
     and case when q.kind = 'curated' then
           exists (select 1 from public.quest_items qi where qi.quest_id = q.id and qi.experience_id = e.id)
         else
           (q.match_category_ids is null or e.category_id = any (q.match_category_ids))
           and (q.match_neighbourhood_ids is null or e.neighbourhood_id = any (q.match_neighbourhood_ids))
           and (q.match_tags is null or e.tags && q.match_tags)
           and (q.match_min_rating is null or coalesce(e.rating_avg, 0) >= q.match_min_rating)
           and (q.match_max_price_paise is null or e.price_paise <= q.match_max_price_paise)
         end
$$;

-- Every (quest, listing) pair for a city in one set-based query (used by the quest row of the feed).
create or replace function private.quest_matches(p_city uuid)
returns table (quest_id uuid, experience_id uuid) language sql stable security definer set search_path = '' as $$
  select q.id, qi.experience_id
  from public.quests q join public.quest_items qi on qi.quest_id = q.id
  join public.experiences e on e.id = qi.experience_id and e.status = 'live'
  where q.kind = 'curated' and q.is_active and (p_city is null or q.city_id = p_city)
    and (q.starts_at is null or q.starts_at <= now()) and (q.ends_at is null or q.ends_at > now())
  union all
  select q.id, e.id
  from public.quests q join public.experiences e on e.city_id = q.city_id and e.status = 'live'
  where q.kind = 'rule' and q.is_active and (p_city is null or q.city_id = p_city)
    and (q.starts_at is null or q.starts_at <= now()) and (q.ends_at is null or q.ends_at > now())
    and (q.match_category_ids is null or e.category_id = any (q.match_category_ids))
    and (q.match_neighbourhood_ids is null or e.neighbourhood_id = any (q.match_neighbourhood_ids))
    and (q.match_tags is null or e.tags && q.match_tags)
    and (q.match_min_rating is null or coalesce(e.rating_avg, 0) >= q.match_min_rating)
    and (q.match_max_price_paise is null or e.price_paise <= q.match_max_price_paise)
$$;

-- Quests a listing counts toward, with the caller's progress (for "Counts toward your quest" on cards)
create or replace function public.quests_for_experience(p_experience uuid)
returns table (quest_id uuid, name text, required integer, done integer, xp_reward integer)
language sql stable security definer set search_path = '' as $$
  select q.id, q.name,
         case when q.rule = 'all' and q.kind = 'curated'
              then (select count(*)::int from public.quest_items qi where qi.quest_id = q.id)
              else q.required_count end,
         coalesce(cardinality(p.completed_experience_ids), 0),
         q.xp_reward
  from public.experiences e
  join public.quests q on private.experience_matches_quest(q, e)
  left join public.user_quest_progress p on p.quest_id = q.id and p.user_id = auth.uid()
  where e.id = p_experience and e.status = 'live'
    and (p.completed_at is null)
  order by q.ends_at nulls last
  limit 3
$$;

-- p_badge: the badge these quests award (e.g. a generic "Neighbourhood explorer" badge).
-- Draft one quest per (neighbourhood, category) that has at least p_min live listings and no quest yet.
-- Drafts are inactive; an admin reviews and switches them on in the Quest builder.
create or replace function public.draft_auto_quests(p_city uuid, p_badge uuid, p_min integer default 5, p_days integer default 90)
returns integer language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  if not (private.is_admin() or auth.role() = 'service_role') then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  insert into public.quests (name, city_id, description, rule, required_count, badge_id, starts_at, ends_at, xp_reward, kind,
                             match_category_ids, match_neighbourhood_ids, is_auto, is_active)
  select c.name || ' in ' || nb.name, p_city,
         'Try ' || least(3, count(*))::text || ' ' || lower(c.name) || ' experiences in ' || nb.name || '.',
         'any_n', least(3, count(*))::int, p_badge, now(), now() + make_interval(days => p_days), 150, 'rule',
         array[c.id], array[nb.id], true, false
  from public.experiences e
  join public.categories c on c.id = e.category_id
  join public.neighbourhoods nb on nb.id = e.neighbourhood_id
  where e.city_id = p_city and e.status = 'live'
    and not exists (select 1 from public.quests q where q.kind = 'rule' and q.city_id = p_city
                    and q.match_category_ids = array[c.id] and q.match_neighbourhood_ids = array[nb.id])
  group by c.id, c.name, nb.id, nb.name
  having count(*) >= p_min;
  get diagnostics n = row_count;
  return n;
end $$;

-- ---------------------------------------------------------------------
-- 7. Reward rules, budgets and per-user limits
-- ---------------------------------------------------------------------
create type reward_trigger as enum ('quest_complete','level_up','first_booking','review_posted','referral','streak','manual');
create type reward_kind as enum ('credits','xp','badge','promo');
create type reward_period as enum ('once','per_day','per_week','per_month','unlimited');

create table reward_rules (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  trigger reward_trigger not null,
  quest_id uuid references quests(id),            -- only for quest_complete; null = any quest
  kind reward_kind not null,
  amount integer,                                 -- paise for credits, points for xp
  badge_id uuid references badges(id),
  promo_code_id uuid references promo_codes(id),
  per_user_limit integer not null default 1,      -- grants per user per period
  period reward_period not null default 'once',
  monthly_budget_paise bigint,                    -- cap on credits granted per calendar month; null = no cap
  credit_expiry_days integer default 90,
  is_active boolean not null default true,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  constraint reward_amount check ((kind in ('credits','xp') and amount > 0) or (kind = 'badge' and badge_id is not null)
                                  or (kind = 'promo' and promo_code_id is not null))
);

create table reward_grants (
  id uuid primary key default gen_random_uuid(),
  rule_id uuid not null references reward_rules(id),
  user_id uuid not null references profiles(id),
  source_id uuid,                     -- the quest, booking or review that earned it
  amount integer,
  granted_at timestamptz not null default now(),
  unique (rule_id, user_id, source_id)
);
create index reward_grants_rule_month_idx on reward_grants (rule_id, granted_at);

-- Server-only: may this rule pay this user now? Checks the per-user limit and the monthly budget.
create or replace function private.reward_allowed(p_rule uuid, p_user uuid)
returns boolean language plpgsql stable security definer set search_path = '' as $$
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

-- ---------------------------------------------------------------------
-- 8. Score refresh jobs (pg_cron: scores hourly, affinity nightly)
-- ---------------------------------------------------------------------
-- No SET clause on purpose: it lets Postgres inline this into the ranking query (built-in functions only).
create or replace function private.haversine_km(lat1 numeric, lng1 numeric, lat2 numeric, lng2 numeric)
returns double precision language sql immutable parallel safe as $$
  select 6371 * 2 * pg_catalog.asin(pg_catalog.sqrt(
    pg_catalog.power(pg_catalog.sin(pg_catalog.radians((lat2 - lat1)::float8) / 2), 2) +
    pg_catalog.cos(pg_catalog.radians(lat1::float8)) * pg_catalog.cos(pg_catalog.radians(lat2::float8))
    * pg_catalog.power(pg_catalog.sin(pg_catalog.radians((lng2 - lng1)::float8) / 2), 2)))
$$;

create or replace function private.cfg(k text)
returns double precision language sql stable security definer set search_path = '' as $$
  select (value ->> k)::double precision from public.app_config where key = 'ranking'
$$;

create or replace function public.refresh_experience_scores()
returns integer language plpgsql security definer set search_path = '' as $$
declare n integer; m double precision := private.cfg('rating_prior_mean'); c double precision := private.cfg('rating_prior_weight');
        fresh_days double precision := private.cfg('new_listing_boost_days');
        wq double precision := private.cfg('w_quality'); wd double precision := private.cfg('w_demand');
        wr double precision := private.cfg('w_reliability'); wf double precision := private.cfg('w_freshness');
        wa double precision := private.cfg('w_availability'); ws double precision := private.cfg('star_host_boost');
begin
  with live as (
    select e.id, e.host_id, e.created_at, e.price_paise, coalesce(e.rating_avg, 0)::float8 r, coalesce(e.rating_count, 0) rc
    from public.experiences e where e.status = 'live'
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
    (select 1 from public.experiences e where e.id = es.experience_id and e.status = 'live');
  return n;
end $$;

-- Interest per category from the last 90 days, newer actions count more (30-day half-life feel).
create or replace function public.refresh_user_affinity()
returns integer language plpgsql security definer set search_path = '' as $$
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

-- ---------------------------------------------------------------------
-- 9. discover(): one ranked, personalised, cursor-paginated list
-- ---------------------------------------------------------------------
-- p_rail: for_you | near_weekend | trending | deals | new | quest | friends | collection | search | category
-- p_filters (all optional): {"category_ids":[], "neighbourhood_ids":[], "min_price_paise":0, "max_price_paise":0,
--   "date_from":"2026-12-19", "date_to":"2026-12-21", "difficulty":["easy"], "good_for_solo":true,
--   "beginner_friendly":true, "max_km":10, "collection_id":"…", "quest_id":"…"}
-- p_cursor: next_cursor from the previous page (null for page 1). Pages never repeat or skip items
-- while scores are unchanged; scores refresh hourly, so a long scroll can see small shifts.
-- Returns {"items":[…], "next_cursor": text|null, "sponsored": item|null}
create or replace function public.discover(
  p_rail text default 'for_you', p_city uuid default null, p_lat numeric default null, p_lng numeric default null,
  p_query text default null, p_filters jsonb default '{}'::jsonb, p_cursor text default null, p_limit integer default null)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  lim integer := least(coalesce(p_limit, private.cfg('page_size_default')::int), private.cfg('page_size_max')::int);
  c_score double precision; c_id uuid;
  tsq tsquery; q text := nullif(btrim(lower(coalesce(p_query, ''))), '');
  my_interests text[]; has_signal boolean;
  wk_from timestamptz; wk_to timestamptz;
  res jsonb; nxt text; spon jsonb;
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
      and (p_rail <> 'quest' or e.id in (select qm.experience_id from private.quest_matches(p_city) qm
             where (p_filters ->> 'quest_id' is null or qm.quest_id = (p_filters ->> 'quest_id')::uuid)
               and (uid is null or not exists (select 1 from public.user_quest_progress up where up.quest_id = qm.quest_id
                    and up.user_id = uid and (up.completed_at is not null or qm.experience_id = any (up.completed_experience_ids))))))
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
      'quest', (select jsonb_build_object('id', qf.quest_id, 'name', qf.name, 'done', qf.done, 'required', qf.required)
                from public.quests_for_experience(p.id) qf limit 1),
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

  -- one sponsored card per page, never on curated, friends or quest rows, never a repeat of an organic card
  if p_rail in ('for_you','search','category') then
    select jsonb_build_object('id', e.id, 'slug', e.slug, 'title', e.title, 'price_paise', e.price_paise,
             'rating_avg', e.rating_avg, 'label', sp.label, 'placement_id', sp.id,
             'cover_url', (select ph.url from public.experience_photos ph where ph.experience_id = e.id order by ph.sort_order limit 1))
    into spon
    from public.sponsored_placements sp join public.experiences e on e.id = sp.experience_id and e.status = 'live'
    where sp.is_active and now() between sp.starts_at and sp.ends_at and p_rail = any (sp.rails)
      and (p_city is null or sp.city_id = p_city)
      and (tsq is null or e.search_tsv @@ tsq)
      and not (coalesce(res, '[]'::jsonb) @> jsonb_build_array(jsonb_build_object('id', e.id)))
    order by md5(sp.id::text || coalesce(p_cursor, '') || now()::date::text)
    limit 1;
  end if;

  return jsonb_build_object('rail', p_rail, 'items', coalesce(res, '[]'::jsonb), 'next_cursor', nxt, 'sponsored', spon);
end $$;

-- ---------------------------------------------------------------------
-- 10. home_feed(): the first page of every row, in order, empty rows dropped
-- ---------------------------------------------------------------------
create or replace function public.home_feed(p_city uuid, p_lat numeric default null, p_lng numeric default null,
                                            p_per_row integer default 10)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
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

-- ---------------------------------------------------------------------
-- 11. Access rules for everything above (deny by default, as in 0004)
-- ---------------------------------------------------------------------
alter table experience_scores enable row level security;
alter table user_events enable row level security;
alter table user_category_affinity enable row level security;
alter table collections enable row level security;
alter table collection_items enable row level security;
alter table sponsored_placements enable row level security;
alter table reward_rules enable row level security;
alter table reward_grants enable row level security;
revoke all on experience_scores, user_events, user_category_affinity, collections, collection_items,
              sponsored_placements, reward_rules, reward_grants from anon, authenticated;

-- scores: staff only (the app reads them through discover())
grant select on experience_scores to authenticated;
create policy experience_scores_staff on experience_scores for select to authenticated using (private.is_staff());

-- events: a signed-in user adds their own; nobody edits; staff read
grant insert (experience_id, event_type, rail, query) on user_events to authenticated;
grant select on user_events to authenticated;
create policy user_events_insert on user_events for insert to authenticated
  with check (user_id = auth.uid() and (event_type = 'search_click' or query is null));
create policy user_events_staff_read on user_events for select to authenticated using (private.is_staff());

-- interest scores: the user sees their own (for "why am I seeing this" and privacy export); staff read
grant select on user_category_affinity to authenticated;
create policy affinity_read on user_category_affinity for select to authenticated
  using (user_id = auth.uid() or private.is_staff());

-- collections: everyone reads active ones; admin writes
grant select on collections, collection_items to anon, authenticated;
grant insert, update, delete on collections, collection_items to authenticated;
create policy collections_read on collections for select to anon, authenticated
  using ((is_active and starts_at <= now() and (ends_at is null or ends_at > now())) or private.is_admin());
create policy collections_admin on collections for all to authenticated using (private.is_admin()) with check (private.is_admin());
create policy collection_items_read on collection_items for select to anon, authenticated
  using (exists (select 1 from collections c where c.id = collection_id
         and ((c.is_active and c.starts_at <= now() and (c.ends_at is null or c.ends_at > now())) or private.is_admin())));
create policy collection_items_admin on collection_items for all to authenticated using (private.is_admin()) with check (private.is_admin());

-- sponsored: admin writes, finance reads, the host reads their own (shown through discover() to everyone else)
grant select, insert, update, delete on sponsored_placements to authenticated;
create policy sponsored_read on sponsored_placements for select to authenticated
  using (private.is_admin() or private.is_finance() or private.owns_experience(experience_id));
create policy sponsored_admin_ins on sponsored_placements for insert to authenticated with check (private.is_admin());
create policy sponsored_admin_upd on sponsored_placements for update to authenticated using (private.is_admin()) with check (private.is_admin());
create policy sponsored_admin_del on sponsored_placements for delete to authenticated using (private.is_admin());

-- reward rules: admin writes, finance and support read; grants: own read, written by the server only
grant select, insert, update, delete on reward_rules to authenticated;
create policy reward_rules_read on reward_rules for select to authenticated using (private.is_staff());
create policy reward_rules_admin_ins on reward_rules for insert to authenticated with check (private.is_admin());
create policy reward_rules_admin_upd on reward_rules for update to authenticated using (private.is_admin()) with check (private.is_admin());
create policy reward_rules_admin_del on reward_rules for delete to authenticated using (private.is_admin());
grant select on reward_grants to authenticated;
create policy reward_grants_read on reward_grants for select to authenticated using (user_id = auth.uid() or private.is_staff());

-- new quest columns: admin writes already covered by quests_admin_write (0004)

-- functions: lock down, then open what the app calls
revoke all on function public.refresh_experience_scores(), public.refresh_user_affinity() from public, anon, authenticated;
revoke all on function public.discover(text, uuid, numeric, numeric, text, jsonb, text, integer) from public;
revoke all on function public.home_feed(uuid, numeric, numeric, integer) from public;
revoke all on function public.quests_for_experience(uuid) from public;
revoke all on function public.draft_auto_quests(uuid, uuid, integer, integer) from public, anon;
revoke all on function private.reward_allowed(uuid, uuid) from public, anon, authenticated;
grant execute on function public.discover(text, uuid, numeric, numeric, text, jsonb, text, integer) to anon, authenticated;
grant execute on function public.home_feed(uuid, numeric, numeric, integer) to anon, authenticated;
grant execute on function public.quests_for_experience(uuid) to anon, authenticated;
grant execute on function public.draft_auto_quests(uuid, uuid, integer, integer) to authenticated;   -- the function itself checks admin
grant execute on function private.haversine_km(numeric, numeric, numeric, numeric), private.cfg(text), private.quest_matches(uuid),
                         private.experience_matches_quest(public.quests, public.experiences) to anon, authenticated;

-- ---------------------------------------------------------------------
-- 12. Schedules (Supabase: enable pg_cron first; skipped where pg_cron is absent)
-- ---------------------------------------------------------------------
do $$ begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule('refresh-experience-scores', '7 * * * *', 'select public.refresh_experience_scores()');
    perform cron.schedule('refresh-user-affinity', '23 2 * * *', 'select public.refresh_user_affinity()');
    perform cron.schedule('trim-user-events', '41 3 * * *', $c$delete from public.user_events where created_at < now() - interval '180 days'$c$);
  end if;
end $$;

-- safety net: every public table still has RLS on
do $$ declare t text; begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity loop
    raise exception 'RLS is off on public.%', t;
  end loop;
end $$;


-- ============================================================
-- 0007_flow_fixes
-- ============================================================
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
