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
