# Mock-app implementation specification

This is the main architecture and feature specification for the offline Flutter mock app. It is retained as a reference for implementation and maintenance. For behaviour already implemented, follow the code, tests and the latest `DECISIONS.md` entry; `DESIGN_SYSTEM.md` and `PAYMENTS_COMMISSION_ADDENDUM.md` override the relevant sections below.

---

You are a senior Flutter engineer. Build **Elsewhrr**, a complete, polished Flutter app for an Indian marketplace where people discover and book offbeat local experiences (heritage walks, treks, workshops, camping, group events) run by independent hosts. Elsewhrr earns a commission on each booking.

**This build runs entirely on mock data and a mock payment gateway**, because it will be shown to investors before the real backend exists. It must still feel like a real, finished product: every screen works, every button does something, every number adds up, and nothing crashes. The code must be structured so that swapping the mock layer for Supabase + Razorpay later means **writing new repository classes only**, with no changes to screens, models or business logic.

Design reference: the mockups at https://claude.ai/artifact/GMzYiU3v67A2AXeguWvZjg (ask me for screenshots if you can't open it). Match their layout, spacing, copy and tone.

## 0. How to work (speed rules)

- **Do not stop for approval between milestones.** Work through the milestones in section 13 in order. After each one, run `dart run build_runner build -d`, `flutter analyze` (zero warnings) and `flutter test`, fix everything, print a 5-line summary, then continue straight to the next milestone.
- Stop and ask me **only** if something blocks you completely (e.g. a missing asset you cannot create). Otherwise pick the simplest option that matches the mockups and record it in `DECISIONS.md`.
- Generate code in large, complete files. Do not write placeholder screens, `TODO`s, "coming soon" pages, or commented-out code. A button with no real destination is a bug.
- Reuse components aggressively (section 4) so 70+ screens stay consistent and fast to build.
- Never invent real API keys. No network calls are required for the app to work (it must run fully offline, with images bundled).

## 1. Tech stack and packages

Use the latest stable Flutter and Dart (null safety, Dart 3 records/patterns allowed). Pin package versions in `pubspec.yaml` to whatever resolves cleanly at build time.

| Purpose | Package |
|---|---|
| State management | `flutter_riverpod` + `riverpod_annotation` / `riverpod_generator` |
| Routing + deep links | `go_router` (typed routes) |
| Models | `freezed` + `freezed_annotation` + `json_serializable` + `json_annotation` |
| Local persistence of mock DB | `path_provider` + a JSON file (see section 6) |
| Secure token storage (future) | `flutter_secure_storage` (wire it in, store the mock session) |
| Animations | `flutter_animate`, `lottie` (bundle 2 Lottie files: confetti, success tick) |
| Shimmer | build your own `Skeleton` widget (section 4), no package |
| QR | `qr_flutter` (show) + `mobile_scanner` (scan, with a "Simulate scan" fallback button) |
| Images | `Image.asset` for bundled images; `cached_network_image` only for user-picked photos |
| Photo picking | `image_picker` |
| Share sheet | `share_plus`; story-image generation via `RepaintBoundary.toImage` |
| Links / maps / calls | `url_launcher` |
| Calendar | `add_2_calendar` |
| Haptics | `HapticFeedback` (built in) |
| Dates / money format | `intl` |
| Localisation | `flutter_localizations` + ARB files (`gen-l10n`) |
| IDs | `uuid` |
| Tests | `flutter_test`, `mocktail`, golden tests with `alchemist` or built-in `matchesGoldenFile` |

Fonts: **Plus Jakarta Sans** 400/500/600/700/800 bundled in `assets/fonts/` (download from Google Fonts once and commit). Do not use runtime font fetching.

## 2. Project structure (mandatory)

```
lib/
  main.dart                      # boots ProviderScope, loads MockDatabase, runs app
  app/                           # MaterialApp.router, go_router config, route names
  theme/                         # tokens: colors, text styles, radii, spacing, shadows, durations
  core/
    money.dart                   # Paise type + formatting
    clock.dart                   # Clock provider (mockable; demo time-travel uses it)
    result.dart                  # sealed AppResult<T> / AppFailure
    ids.dart, validators.dart, extensions/
  domain/                        # PURE DART business logic, no Flutter imports
    pricing/pricing_engine.dart
    commission/commission_resolver.dart
    deals/deal_rules.dart
    reviews/review_level_decider.dart
    gamification/xp_rules.dart, quest_progress.dart, streak_rules.dart, level_rules.dart
    promos/promo_validator.dart
    credits/credit_allocator.dart
    refunds/refund_calculator.dart
  data/
    models/                      # freezed models, ONE FILE PER TABLE (section 5)
    enums/                       # Dart enums matching Postgres enums
    repositories/                # abstract interfaces only, e.g. ExperienceRepository
    mock/
      mock_database.dart         # in-memory tables + JSON persistence
      seed/                      # seed builders (section 7)
      repositories/              # MockExperienceRepository implements ExperienceRepository
      functions/                 # mock "Edge Functions" (section 8)
      mock_payment_gateway.dart  # Razorpay look-alike (section 9)
      mock_auth.dart
      mock_ai.dart
      fault_injector.dart        # latency, errors, offline (demo controls)
  features/
    <feature>/                   # screens + widgets + controllers per feature
  admin/                         # admin panel (responsive, runs on web/tablet/phone)
  widgets/                       # shared design-system components (section 4)
  l10n/                          # app_en.arb (+ app_hi.arb with real Hindi for 20 core strings)
supabase/
  migrations/0001_init.sql       # the schema in section 5, exactly
test/
  domain/ … (unit) features/ … (widget) goldens/ …
integration_test/
  demo_flow_test.dart
DECISIONS.md
DEMO_SCRIPT.md
```

Rules:
- Screens **never** import anything from `data/mock/`. They talk to repositories through Riverpod providers only. A single file `data/providers.dart` binds every repository interface to its mock implementation; later this file is the only place that changes.
- All business rules live in `domain/` and are called by the mock functions, never by widgets directly. (In production these become Edge Functions / Postgres functions.)
- All money is **integer paise** (`int`). Never use `double` for money anywhere. Format with `Money.format(paise)` → `₹2,877` (Indian grouping, no decimals unless non-zero paise).
- All timestamps are stored in UTC and shown in Asia/Kolkata.

## 3. Design system

- Colours: ink `#14171F`, muted `#5B6472`, line `#E6EAF0`, background `#F6F8FB`, sun yellow `#FFC83D`, sun light `#FFF1C7`, link blue `#1F6FD1`, sky light `#E3F0FC`, success `#2E7A55`, danger `#A3261B`. Header gradient `#BCDCF7` → `#E7F2FC` with a soft yellow glow at the bottom.
- Cards: white, radius 24, shadow `0 6 20 rgba(20,40,80,0.06)`. Primary button: ink background, white text, radius 20, min height 52. Secondary button: white with 1px line border. Chips: radius 999, yellow (`#FFC83D`) when selected, white with border when not. **Text colour on every button, chip and input is explicitly set to ink** (never inherit platform blue on iOS).
- Bottom nav: floating white pill with 4 items; the active item is an ink pill with icon + label. Customer tabs: **Explore, Plan, Passport, Trips**. Host tabs: **Today, Listings, Earnings, Profile**. Admin uses a left sidebar on wide screens and a drawer on phones.
- Every colour, radius, spacing, shadow, duration and text style is a token in `theme/`. No hard-coded colours or sizes in widgets.
- WCAG AA contrast; tap targets ≥ 44×44; semantics labels on every icon button and image.
- **Brand:** the app is called **Elsewhrr** (lowercase "elsewhrr" only in the logo). Logo files are SVG in `assets/brand/` (copy them from `08 Logo`), drawn with `flutter_svg`; `DESIGN_SYSTEM.md` section 2a says which file goes where. Never retype the logo in a live font. App icon: export a 1024 px PNG from `elsewhrr-app-icon.svg` and set it with `flutter_launcher_icons`.

## 4. Shared components (build first, use everywhere)

`AppScaffold` (header gradient, safe areas, bottom padding for the floating nav), `FloatingPillNav`, `TopBar` (back, title, actions), `AppButton` (primary/secondary/ghost/danger, built-in loading spinner and disabled state, 0.97 press scale, haptic), `AppChip`, `AppCard`, `ExperienceCard` (image with Hero, title, date·time·price, deal badge, quest tag), `PriceText` (shows crossed-out reference price for deals), `SectionHeader` (title + "See all"), `AvatarStack`, `RatingStars`, `ProgressBar` (animated), `Badge` (section 11), `Skeleton` + `SkeletonList`/`SkeletonCard`/`SkeletonText` (shimmer 1.2 s loop left-to-right, static grey when reduce-motion is on), `AsyncView<T>` (renders loading → skeleton for min 300 ms, data → 200 ms fade, empty → `EmptyState`, error → `ErrorState` with Retry, offline → cached data + `OfflineBanner`), `EmptyState` (illustration + message + one action), `ErrorState`, `OfflineBanner`, `BottomSheetX` (rounded 28, drag handle), `ConfirmDialog`, `Toast`/snackbar, `OtpField` (6 boxes, paste support), `SearchField`, `ToggleRow`, `SettingsRow`, `KeyValueRow` (for price breakdowns), `StatTile`, `QrCard`, `EmptyIllustration` (SVG/CustomPainter, no copyrighted art).

Every data screen uses `AsyncView`. No spinners except inside buttons.

## 5. Data model: Postgres schema = Dart models

Write the SQL below **exactly** to `supabase/migrations/0001_init.sql`. Then create one freezed model per table in `lib/data/models/`, with:
- class name = singular PascalCase of the table (`experiences` → `Experience`, `booking_guests` → `BookingGuest`),
- every column as a field, same name in camelCase, `@JsonKey(name: 'snake_case')` via `@JsonSerializable(fieldRename: FieldRename.snake)`,
- types: `uuid`/`text` → `String`, `integer`/`bigint`/`*_paise`/`*_bps` → `int`, `numeric` → `double` (never for money), `boolean` → `bool`, `timestamptz` → `DateTime` (UTC), `date` → `DateTime` (date only), `jsonb` → typed freezed class or `Map<String, dynamic>`, `text[]` → `List<String>`, nullable columns → nullable fields, Postgres enums → Dart enums with `@JsonValue('snake_value')`,
- `fromJson`/`toJson` that round-trip exactly what Supabase would return (snake_case keys, ISO-8601 timestamps).

Add a unit test that, for every model, builds an instance from seed data, calls `toJson()` → `fromJson()` and checks equality.

Also add view-models that join data for screens (e.g. `ExperienceCardVm`, `BookingDetailVm`, `HostDashboardVm`) in `lib/data/models/views/`. These are **not** tables; mark them clearly.

Do not add tables. If you truly need one, add it to both the SQL and the models and note it in `DECISIONS.md`.

```sql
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
```

## 6. Mock backend layer

### MockDatabase
- Holds every table as `Map<String, Model>` keyed by primary key (composite keys joined with `|`).
- On first launch, builds seed data (section 7) and saves it to `<app documents>/elsewhrr_mock_db.json`. On later launches, loads that file, so **bookings, reviews, badges etc. survive app restarts**. Version the file (`schemaVersion`); if it doesn't match, re-seed.
- Exposes typed table accessors and `transaction(fn)` so multi-table writes (e.g. create booking + hold seats + create shares) succeed or fail together.
- Emits change streams per table so screens update live (e.g. a friend paying updates Checkout and My trips instantly). Repositories expose `Stream`s where the real app would use Supabase Realtime (booking status, messages, notifications, admin queues).
- **Reset demo data** (in Demo controls) wipes the file and re-seeds.

### Repositories
One abstract interface per domain in `data/repositories/`: `AuthRepository`, `ProfileRepository`, `CityRepository`, `ExperienceRepository`, `SlotRepository`, `BookingRepository`, `PaymentRepository`, `PromoRepository`, `CreditRepository`, `ReviewRepository`, `WishlistRepository`, `HostRepository`, `ListingReviewRepository`, `CommissionRepository`, `GamificationRepository`, `SocialRepository`, `MessagingRepository`, `NotificationRepository`, `SupportRepository`, `LegalRepository`, `PrivacyRepository`, `ConfigRepository`, `AdminRepository`. Methods return `Future<AppResult<T>>` or `Stream<T>`. Mock implementations add **300–900 ms random latency** (so shimmer is visible) and go through `FaultInjector`.

### FaultInjector (for showing states in the demo)
Settings in Demo controls: latency (off / normal / slow 3 s), **simulate errors** (next request fails), **simulate offline** (all requests fail with an offline error; screens show cached data + banner), **force update screen**, **maintenance screen**.

### Demo controls screen
Hidden entry: long-press the app version in Profile 3 times, or route `/demo`. Contains:
- **Switch user:** Rohan (customer), Ravi (host), Asha (admin with `admin_finance`), Kabir (new user, empty states everywhere).
- **Time travel:** +1 hour, +1 day, set to "experience day 5:45 am" for the next booking (uses the `Clock` provider; holds and deals respect it).
- **Trigger events:** friend pays their share, all friends pay, a split hold expires, host checks Rohan in (→ XP + quest progress + badge celebration), host cancels a session (→ refund + goodwill credit + notification), new deal on a wishlisted experience (→ notification), listing approved by admin, a new support reply arrives.
- Fault injector settings, **Reset demo data**, and a link to `DEMO_SCRIPT.md` content rendered in-app.

## 7. Seed data (realistic, consistent with the mockups)

All seed builders compute dates **relative to `Clock.now()`** so slots, deals and "tomorrow" are always valid whatever day the demo runs.

- **Cities (6):** Mumbai (primary, most content), Pune, Bengaluru, Delhi, Jaipur, Goa. 6–10 neighbourhoods each with stylised polygons (Mumbai: Colaba, Fort, Worli, Bandra, Dharavi, Powai, Girgaon, Byculla, Juhu, Andheri).
- **Categories (8):** walks, treks, food, workshops, camping, water, nightlife, wellness, with icons and min prices.
- **Hosts (14):** including **Ravi** (Koli village walks, Mumbai, rating 4.9, 212 reviews, not yet Star Host, at 82% of Star Host criteria), and one Star Host per city. Include 2 pending host applications and 1 host in onboarding (for admin + Host next steps).
- **Experiences (40):** Mumbai 14, Pune 6, Bengaluru 6, Delhi 5, Jaipur 5, Goa 4. Must include these Mumbai listings with these prices: **Koli village sunrise walk** (Worli Koliwada, ₹899, 3 h, easy, max 12, host Ravi), **Pottery wheel in Bandra** (₹1,299), **Kalavantin sunrise trek**, **Waterfall rappel, Karjat**, **Monsoon food crawl, Mohammed Ali Rd**, **Stargazing camp, Karjat**, **Kayaking at Powai lake**, **New Year's Eve camping** (group event, 31 Dec, 14 going, 6 solo), plus a mystery experience. Write real, specific descriptions (3–5 sentences), inclusions, what to bring, tags. Statuses: 34 live, 2 in_review (one new, one big edit with the old version still live), 1 changes_requested, 1 draft, 1 paused, 1 rejected.
- **Slots:** for every live experience, slots for the next 21 days following a realistic weekly pattern, some full, some with 1–5 seats left. Past slots for the last 60 days (completed).
- **Deals:** 6 active slot discounts within the next 72 h, including Koli walk 30% off tomorrow 6 am (₹899 → ₹629, 5 left), Pottery 20%, Stargazing camp 20%, Kayaking 20%. Each has 30-day price history at the reference price.
- **Users (25):** **Rohan** (main demo customer, Mumbai, Level 3 Explorer, 4 badges, 7 completed experiences, ₹600 credit with ₹200 expiring in 9 days, referral code ROHAN200), friends **Aditi, Sahil, Neha** (accepted), 2 incoming friend requests, 6 "people you went with" suggestions, Kabir (brand-new user).
- **Rohan's bookings:** upcoming Koli village walk tomorrow 6 am × 4 guests split (Aditi paid, Sahil and Neha link sent) with MONSOON20; New Year's Eve camping × 3 with 2 friends still to pay and hold expiring in 1h20m; completed Kayaking at Powai lake (24 days ago, with Sahil and Neha, review pending); 6 more completed; 1 cancelled with refund.
- **Promo codes:** MONSOON20 (20%, cap ₹750, platform-funded, Mumbai Monsoon Trail reward), WELCOME150 (₹150 fixed, first booking, min ₹500), GROUP4 (10%, min 4 guests, cap ₹400), POTTERY100 (host-funded ₹100, workshops), one expired code, one fully used code.
- **Commission rules:** default 18%, Star Host 15%, category treks 15%, workshops 20%, special host rate for one Pune host 10% (launch offer, ends in 60 days), deal rate = host's rate, one **scheduled** change (default 18% → 19% effective in 30 days, with notices sent), and 2 older versions in history.
- **Gamification:** 5 levels with perks, 15 badges (5 categories × 3 tiers, plus city variants and 2 hidden/seasonal), quests: **Mumbai Monsoon Trail** (Koli walk, Kalavantin trek, Waterfall rappel, Monsoon food crawl; rule all; reward gold badge + MONSOON20; Rohan has 2 of 4 done), **Old Bombay** (completed), one Pune and one Goa quest. Trivia: 3 questions for each of 10 experiences. 1 weekly Guess-the-place game. Story cards and a Marathi/Koli phrase for 8 experiences. A squad "Weekend Wanderers" (Rohan, Aditi, Sahil, Neha) with a squad quest 2/3. Monthly streak 5 months.
- **Content:** 30 FAQ articles across 6 topics (real answers consistent with the policies in this prompt), 4 legal documents (Terms, Privacy, Cancellation, Community rules) with plausible, clearly-labelled sample text, 20 notifications for Rohan, 3 support tickets (one safety), host and customer message threads, 150 reviews with realistic Indian names, tags and host replies.
- **Images:** bundle 40 compressed JPEGs (max 1200 px wide, under 200 KB each) in `assets/images/experiences/` named by experience slug. If you cannot obtain licensed photos, generate tasteful gradient + category-icon placeholders with `CustomPainter` and list the image files I need to add in `DECISIONS.md`; the code must pick up real files automatically when I drop them in.

## 8. Mock "Edge Functions" (business logic entry points)

Implement in `data/mock/functions/`, each as a class with one `call()` method, named exactly like the future Edge Functions. Each one validates input, re-reads prices from the DB (never trusts the client), uses `domain/` services and writes inside a `transaction`:

`quote-price`, `create-order` (holds seats 15 min, or 120 min for split), `verify-payment`, `payment-webhook` (idempotent by event id in `webhook_events`), `create-split-links`, `expire-holds` (runs every 30 s on a timer in mock mode), `cancel-booking` (refund via `refund_calculator`), `host-cancel-session`, `check-in-guest` (QR token → status, XP, quest progress, neighbourhood, story card unlock, badge award, celebration flag), `release-payouts` (24 h after check-in), `submit-listing` (decides review level + AI pre-check), `admin-review-listing`, `create-deal`, `validate-promo`, `apply-credits`, `award-xp`, `submit-trivia`, `submit-guess`, `send-friend-request`, `match-contacts` (receives SHA-256 hashes only), `request-data-export`, `request-account-deletion`, `update-commission-rule`, `support-assistant-reply`.

## 9. Mock payment gateway (looks and behaves like Razorpay)

- `PaymentGateway` interface (`openCheckout(order) → PaymentOutcome`), implemented by `MockPaymentGateway`. Later a `RazorpayPaymentGateway` will implement the same interface.
- Mock checkout is a full-height bottom sheet styled as a generic payment sheet (**do not use Razorpay's logo or branding**; title "Secure payment · Test mode"). It shows amount, merchant "Elsewhrr", and methods: UPI apps (Google Pay, PhonePe, Paytm as text labels with generic icons), UPI ID, saved cards (token, last 4), netbanking (list of banks), wallets.
- After choosing a method: a 1.5 s processing animation, then **outcome picker visible only in demo mode** (Success / Failure / Pending), defaulting to Success after 3 s if untouched.
  - Success → `payment.captured` webhook event fires after 800 ms → booking confirmed → Booking confirmed screen.
  - Failure → friendly error with "Try again" and "Change method"; seats remain held until hold expiry.
  - Pending → "Waiting for confirmation from your bank" screen; webhook arrives after 5 s.
- Double-tap protection: the Pay button disables and the same order id is reused on retry. Killing the app mid-payment and reopening shows the booking in My trips as "Payment pending" and resolves when the webhook fires.
- Saved card details are stored only as a fake token (`tok_mock_xxx`), brand, last 4 and expiry. **No screen ever accepts a full card number**; adding a card opens the mock sheet, which returns a token.
- Split pay: each friend gets a fake payment link (`https://elsewhrr.com/pay/<token>`) shared via `share_plus`; in Demo controls "friend pays" marks the share paid via a webhook event.
- Refunds create a `refunds` row (pending → processed after 2 s) and notification.
- Invoices: generate a PDF invoice per booking with the `pdf` + `printing` packages (GST fields as placeholders labelled "GSTIN to be added").

## 10. Business rules (implement exactly; unit-test every one)

### Pricing engine (`domain/pricing/pricing_engine.dart`, pure function, integer paise)
1. **Seat price** = active deal price for the slot if a deal is active at order time, else experience price.
2. **Subtotal** = seat price × guests.
3. **Promo** (max one). Check: active dates, first-booking-only, min order vs subtotal, min guests, city/category, per-user and total limits, `stacks_with_deals` (default false). Return a specific failure reason for each rule (`expired`, `min_order`, `first_booking_only`, `min_guests`, `wrong_city`, `wrong_category`, `limit_reached`, `not_with_deals`, `not_found`).
   - Percent: `discount = min(floorToRupee(subtotal × pct / 100), cap)`
   - Fixed: `discount = min(amount, subtotal)`
4. **Total** = subtotal − discount.
5. **Split:** `share = floorToRupee(total ÷ payers)`; each friend pays `share`; organiser pays `total − share × (payers − 1)`.
6. **Credits** only on the paying user's own share: `min(balance, theirShare)`, oldest-expiring first. A share of ₹0 skips the gateway.
7. **Commission base:** platform-funded promo (and credits, always) → base = subtotal; host-funded promo → base = total. `commission = roundToRupee(base × rate_bps / 10000)` (half up, result in paise that is a multiple of 100), `host_share = base − commission`. `floorToRupee(x)` = largest multiple of 100 paise ≤ x. All customer-facing amounts are whole rupees.
8. Store on the booking: seat price, subtotal, promo, total, credits, base, rate_bps, commission rule scope, commission rule id (version), commission, host share.
9. **Refund calculator:** full refund if cancelled ≥ `cancellation_hours` before start, else 0 (host cancellation always full refund + ₹200 goodwill credit). Each payer gets back their cash; credits return to the ledger with original expiry (or 30 days if already expired). Partial cancellation re-runs steps 2–5 for the new guest count; if the promo no longer qualifies, the lost discount is deducted from the refund and shown before confirming.
10. **Loss guard:** flag (admin analytics) any booking where platform-funded discount + credits > commission.

**Golden test cases (must pass exactly):**
- 4 × ₹899 = ₹3,596; MONSOON20 → −₹719; total ₹2,877; split 3 friends × ₹719 + organiser ₹720. Platform-funded at 18%: commission ₹647, host ₹2,949, platform net −₹72.
- Same, host-funded: commission ₹518, host ₹2,359.
- Deal 4 × ₹629 = ₹2,516, no promo (doesn't stack): commission ₹453, host ₹2,063.
- Split rounding for 2–8 payers on 20 random totals always sums to the total.

### Commission resolver
Priority: active special **host** rule → **star_host** (if host is Star Host) → **category** → **default**. For deal-priced slots, a **deal** rule (if set) replaces the result. A rule applies when `effective_from ≤ booking.created_at < effective_to (or null)`. Changing a rule creates a new version row; never edit old rows. Bookings keep their stored rate forever. Increases cannot start sooner than `commission_notice_days`. Test boundaries one second either side of `effective_from`.

### Deal rules
Only slots starting within `deal_window_hours` (72); max `deal_max_percent` (40); deal price ≥ category minimum; reference price = the experience's price for the whole last 30 days (reject if the price was raised in that window); flag listings with deals on > 50% of slots in a month. A deal that ends while a customer is paying is honoured if the order was created before it ended. No fake countdowns; "seats left" is always the real number.

### Listing review levels
New host's first listing → `full` (2–5 days, trial visit). Approved host's new listing → `quick` (target < 12 h). Big edit (meeting point/location, category, duration, difficulty, safety text) → `quick`, **old version stays live**. Small edit (wording, photo order, adding slots) → `auto`, live instantly, logged for admin. Star Host → `auto`, with 1 in 5 sampled to `spot_check`. AI pre-check (mock, rule-based) flags: missing what-to-bring, missing cancellation policy, missing meeting point, price > 35% above/below the city+category median, safety words (river crossing, cliff, night trek, alcohol, swimming). AI only flags; never approves.

### Gamification
XP only from verified actions: check-in +100, review +30 (once per booking), trivia +10 per correct (max 30/day), guess-the-place 50/40/30/20 by clues used, quest completion = quest `xp_reward`, referral completed +100, Great Guest +50. Level from `levels.min_xp`. Monthly streak: ≥ 1 check-in per calendar month (Asia/Kolkata), 1 freeze per year auto-used. Quest progress updates only on check-in. Badge celebration shows once (`seen_celebration`).

## 11. Screens (build every one, wired to mock data)

Use these exact screen names in code (`XxxScreen`), routes and tests. Every screen supports loading (shimmer), loaded, empty, error and offline.

**Account:** Welcome · Login (phone, "Continue with WhatsApp" / SMS, Google, Apple on iOS only) · OTP (mock code **123456**; any other code fails; 30 s resend timer; 5 attempts then 10-min cool-down) · Profile setup (name, city, interests, notification + location primers) · Profile · Edit profile (photo, name, unique @username with live availability check, about, phone change via OTP, email, interests) · Account settings · Data and privacy · Language (English, Hindi working; others listed "coming soon" as disabled rows, which is allowed here) · Currency (display-only conversion with "You'll be charged in INR" note) · Delete account (consequences, upcoming bookings handled, OTP confirm, 14-day grace) · Terms and policies · Emergency contacts (max 3).
**Help:** Help center · FAQ article (helpful vote, action button deep link) · Support chat (assistant answers from FAQs + user's bookings with topic chips and booking picker; "Talk to a person" hands off to "Priya from support" after a typing indicator; photo attachment).
**Money:** Payment methods (saved UPI/cards as tokens, set default, remove) · Promo codes (enter code with live validation messages, available codes list) · Credits (balance, expiring soon, ledger) · Payments and invoices (PDF invoice open/share).
**Reviews:** Experience reviews (average, distribution, tag counts, filters, host replies, helpful, report) · My reviews (to write + written, editable 30 days).
**Discover and book:** Home (city picker, search, category chips, Plan my weekend card, This weekend, current quest progress, Join a group, Last-minute deals strip) · Search results · Filters (sheet) · Plan my weekend (Who/When/Budget/Vibe tiles + free text; mock AI returns 3 plans **only from real open slots**, with reasons, 1.2 s "thinking" animation) · Experience details (gallery with Hero, host card, quick facts, date strip + slots, waitlist when full, what to bring, cancellation policy, quest tag, reviews preview, sticky book bar) · Checkout (guests stepper, split with friends picker, promo, payment method, credits toggle, live price breakdown, "Pay ₹X with <method>") · Booking confirmed (add to calendar, bring a friend, what's next) · Last-minute deals (Tonight / Tomorrow / This weekend) · Mystery experience (clues, reveal time, free swap before cut-off) · Wishlist.
**Trips:** My trips (Upcoming / Past / Cancelled; pending friend payments with live hold countdown; "Rate it +30 XP") · Trip day (meeting point → opens maps, timeline, packing checklist, QR ticket, call host, chat, SOS: confirm sheet → dials 112 + "location shared with emergency contacts" toast) · Manage booking (breakdown, guests, change date, invoice, message host, cancel with exact refund) · Write a review · Trip trivia · Story cards.
**Social:** Friends (Friends / Requests) · Add friends (search @username, contacts match with hashing, my QR, scan QR, people you went with) · Invite (code, share, status list) · Friend's profile (privacy-aware) · Squad and leaderboard (friends + neighbourhood, monthly) · Notifications (filters, unread, deep links).
**Passport and games:** Passport (quests + badges + referral card) · Badge celebration (full screen, bounce, confetti Lottie, XP counter, haptic, "Share to Instagram" story image, "Keep exploring") · Levels and streak · Neighbourhood map (CustomPainter polygons, explored = green, suggested = yellow dashed, suggestion card) · Guess the place (blur reduces per clue, fuzzy answer match).
**Host (same app, host mode switch in Profile):** Become a host (application form) · Host next steps (checklist) · Host dashboard (earnings after commission, next payout, quick actions, next session with guest notes, empty-seats nudge, new review) · Listings list · Listing editor + AI listing writer (rough notes → title, summary, description, inclusions, tags, missing-info flags) with status pill ("In review · usually under 12 hours") · Calendar and slots (week strip, add slot, repeat weekly, block day) · Fill empty seats (pick slots, 10/20/30/40%, live customer price and earning per seat, rule errors) · Guest check-in (QR scanner + "Simulate scan", list, manual check-in, no-show after 30 min, give Great Guest) · Earnings and payouts (next payout, on hold, paid this month, history, refunds deducted, statement PDF) · Commission and fees (current rate + source rule, scheduled change banner, example breakdown, gateway fee payer, promo funding explanation, Star Host path, rate history) · Messages · Chat thread (quick replies; flags phone numbers / "pay me directly") · Star Host (progress on 4 criteria).
**Admin (route `/admin`, responsive: sidebar ≥ 840 dp, drawer below; works on web, tablet and phone):** Overview (KPIs: GMV, bookings, take rate, active hosts, pending reviews, with simple charts drawn with CustomPainter or `fl_chart`) · Listing reviews (queue sorted by wait, filters new / big edit / spot check, > 8 h highlighted, side-by-side old vs new version diff, AI flags checklist, approve / ask for changes / reject with reason) · Host applications (checklist, schedule trial visit, approve → host role) · Quest builder (name, city, dates, pick experiences, rule, reward, badge category + tier, live badge preview) · Bookings and users (search by code/phone/name, booking detail with full price + commission breakdown, manual refund, deletion requests, reports) · Payouts (on hold / scheduled / paid, release) · Commission and fees (default, Star Host, deal, category and special host rates; effective-date picker; notice-period enforcement; scheduled change banner with cancel; "Check a booking" calculator; change history; read-only unless `admin_finance`) · Promo codes (create/edit/pause, usage, budget burn) · Support inbox (tickets, safety first, reply as agent) · FAQs and legal content editor · Broadcast ("weekend drop" notification composer with preview) · Analytics (loss-making bookings list, deal usage, top experiences). Every admin action writes `admin_audit_log`.
**States:** Loading · Empty · Offline · Error · Force update · Maintenance.
**Demo controls** (section 6).

Navigation: no dead ends; every screen has a back route; deep links `elsewhrr://experience/<slug>`, `/booking/<code>`, `/quest/<id>`, `/friend/<username>`, `/pay/<token>` work from notifications.

## 12. Quality bar

- **Animations:** 150 ms taps, 250 ms state changes, 350 ms page transitions (easeOutCubic / easeInCubic); Hero from experience card to details; animated progress bars, badge water-fill, XP counters, tab pill; staggered list entrance (40 ms per item, first 8 only). Respect reduce-motion (`MediaQuery.disableAnimationsOf`). 60 fps on a mid-range Android in profile mode.
- **Badge widget:** `Badge(category, tier, city, label, state, size, progress)`; chunky hexagon, tier rim colour (bronze `#C98B4E`, silver `#B8C2CC`, gold `#F2B632`), category icon centre, city ribbon; states locked (grey, padlock), progress (colour fills from the bottom like water with a gentle wave), earned (full colour + shine sweep on first view). Drawn with `CustomPainter`, crisp at 40–200 px.
- **Responsive:** phones 320–430 dp, tablets 600–1024 dp (two-pane list/detail for Search, My trips, Messages, Admin), landscape, foldables. `LayoutBuilder` breakpoints: compact < 600, medium 600–840, expanded > 840. No fixed heights on text containers. Works at **130% text scale** with no overflow. Safe areas everywhere; floating nav never covers content.
- **Forms:** inline validation, keyboard types (phone pad, email), `TextInputAction.next`, keyboard never hides the focused field or the primary button.
- **Errors:** human messages only; never show exceptions. A global error boundary (`FlutterError.onError` + `runZonedGuarded`) logs and shows a friendly screen instead of a red screen.
- **Performance:** `const` widgets, `ListView.builder`/slivers, image `cacheWidth`, no rebuilding whole screens on small state changes (`select`).
- **Accessibility:** semantics labels, focus order, AA contrast, badge state described in words.
- **Copy:** Indian English, friendly and short, ₹ amounts with Indian digit grouping, dates like "Sat 20 Dec · 6:00 am".

### Tests (required, keep them fast)
- **Unit:** every rule in section 10 including the golden cases; model JSON round-trip for every model; promo failure reasons; credit allocation and refund return; commission priority and effective-date boundaries; deal rules; review level decisions; XP, level, streak, quest progress.
- **Widget:** each screen renders loaded, empty, error and offline without overflow at 320 dp and 130% text.
- **Golden:** Home, Experience details, Checkout, Passport, Host dashboard, Admin commission at 360×800, 430×932 and 820×1180.
- **Integration (`integration_test/demo_flow_test.dart`):** login with 123456 → Home → Koli walk → Checkout 4 guests split + MONSOON20 → pay (success) → Booking confirmed → My trips → Demo: host checks in → Badge celebration → Passport shows progress 3/4.
- CI: GitHub Actions workflow running build_runner, analyze, format check, tests, and building an Android APK and a web build.

## 13. Milestones (build in this order without stopping)

1. **Foundation:** packages, structure, theme tokens, all shared components, `Clock`, `Money`, `AppResult`, all enums + all models + SQL file + JSON round-trip tests, MockDatabase + seed + persistence, FaultInjector, repositories (interfaces + mocks) and providers, router with every route registered (screens may be empty shells only until their milestone, but all must exist by the end of milestone 6).
2. **Domain logic:** pricing engine, commission resolver, promo validator, credit allocator, refund calculator, deal rules, review level decider, gamification rules, with all unit tests green.
3. **Customer core:** auth flow, profile setup, Home, Search, Filters, Experience details, Wishlist, Plan my weekend, Last-minute deals, Mystery, Checkout, mock payment gateway, split pay, Booking confirmed, My trips, Trip day, Manage booking, refunds, invoices, Payments and invoices, Promo codes, Credits, Payment methods.
4. **Account, help and social:** Profile, Edit profile, settings, data and privacy, language (en + hi), currency, delete account, legal, emergency contacts, Help center, FAQ, Support chat, Notifications, Friends, Add friends, Invite, Friend's profile, Squad and leaderboard, Reviews (write, experience, my reviews).
5. **Gamification:** Badge widget, Passport, celebration, Levels and streak, Neighbourhood map, Trip trivia, Guess the place, Story cards, check-in effects end to end.
6. **Host + Admin:** all host screens and all admin screens, listing review flow with versions, commission admin with scheduled changes and notices, quest builder, payouts release, audit log.
7. **Demo polish:** Demo controls, state screens, deep links, responsive and 130% text pass, golden + widget + integration tests, CI, performance check, `DEMO_SCRIPT.md` (a 7-minute investor walkthrough: customer books a split-pay deal → host checks in → badge celebration → host sees earnings after commission → admin approves a listing and changes commission with a scheduled date), and a release APK + web build.

## 14. Definition of done

- `flutter analyze` has zero issues; all tests pass; the app runs on Android, iOS and web from a clean clone with `flutter pub get && dart run build_runner build -d && flutter run`.
- Every screen in section 11 is reachable, uses seed data, and shows correct loading / empty / error / offline states.
- Every number shown (prices, splits, commission, payouts, credits, XP) comes from `domain/` and matches the golden cases.
- No real network calls, no real payment SDK, no secrets, no copyrighted logos.
- Replacing `data/providers.dart` bindings with Supabase/Razorpay implementations would require no changes in `features/`, `domain/` or `data/models/`.
- Final message to me: how to run, the demo login (any 10-digit number, OTP 123456), how to open Demo controls, test results, screenshots of 10 key screens on a small phone and a tablet, and the list in `DECISIONS.md`.
