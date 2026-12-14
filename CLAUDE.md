# Wanderture — project rules

Full spec: `BUILD_PROMPT.md` (source of truth). Decisions and deviations go in `DECISIONS.md`.
Flutter app for an Indian marketplace of offbeat local experiences. Runs **entirely on mock data + a mock payment gateway** (investor demo), fully offline, images bundled. Swapping to Supabase + Razorpay later must mean **writing new repository classes only**.

## Working rules
- Work through the milestones (BUILD_PROMPT §13) in order without stopping for approval. After each: `dart run build_runner build -d`, `flutter analyze` (zero issues), `flutter test`, fix everything, 5-line summary, **git commit**, continue.
- No placeholder screens, `TODO`s, "coming soon" pages (except disabled language rows), or commented-out code. Every button has a real destination.
- Never invent real API keys. No network calls at runtime. No Razorpay logo/branding, no copyrighted art.
- Large complete files; reuse shared components aggressively.

## Structure (mandatory)
```
lib/main.dart            ProviderScope, loads MockDatabase, runs app
lib/app/                 MaterialApp.router, go_router config, route names
lib/theme/               tokens: colors, text styles, radii, spacing, shadows, durations
lib/core/                money.dart (Paise), clock.dart (mockable Clock provider), result.dart (sealed AppResult<T>/AppFailure), ids, validators, extensions/
lib/domain/              PURE DART business rules, NO Flutter imports (pricing, commission, deals, reviews, gamification, promos, credits, refunds)
lib/data/models/         freezed models, ONE FILE PER TABLE; views/ = joined view-models (not tables)
lib/data/enums/          Dart enums matching Postgres enums (@JsonValue('snake_value'))
lib/data/repositories/   abstract interfaces only
lib/data/providers.dart  the ONLY place binding interfaces → mock implementations
lib/data/mock/           mock_database, seed/, repositories/, functions/ (mock Edge Functions), mock_payment_gateway, mock_auth, mock_ai, fault_injector
lib/features/<feature>/  screens + widgets + controllers
lib/admin/               responsive admin panel
lib/widgets/             shared design-system components
lib/l10n/                app_en.arb, app_hi.arb
supabase/migrations/0001_init.sql   schema from BUILD_PROMPT §5, exactly
```

## Layer boundaries (hard rules)
- **Screens/features never import `data/mock/`.** They reach repositories via Riverpod providers from `data/providers.dart` only.
- Business rules live only in `domain/`; called by mock functions (future Edge Functions), never directly by widgets.
- Mock functions re-read prices from the DB (never trust the client), use `domain/`, write inside `MockDatabase.transaction`.
- Repositories return `Future<AppResult<T>>` or `Stream<T>`; mocks add 300–900 ms latency and go through `FaultInjector`.
- Do not add tables. If unavoidable: add to SQL + models + note in DECISIONS.md.

## Money and time
- **All money is integer paise (`int`). Never `double` for money.** Rates are basis points (1800 = 18%).
- Format with `Money.format(paise)` → `₹2,877` (Indian grouping, no decimals unless non-zero paise). Customer-facing amounts are whole rupees.
- `floorToRupee(x)` = largest multiple of 100 ≤ x; commission = roundToRupee half-up.
- Timestamps stored UTC, shown Asia/Kolkata. Dates like "Sat 20 Dec · 6:00 am". Always use the `Clock` provider for "now" (demo time-travel).
- Seed data dates are relative to `Clock.now()`.

## Models
- Class = singular PascalCase of table; every column a camelCase field; `@JsonSerializable(fieldRename: FieldRename.snake)`.
- uuid/text → String; integer/bigint/*_paise/*_bps → int; numeric → double (never money); boolean → bool; timestamptz/date → DateTime (UTC); jsonb → typed class or Map; text[]/uuid[] → List<String>; nullable cols → nullable fields.
- JSON must round-trip what Supabase returns (snake_case, ISO-8601). Round-trip test for every model.
- MockDatabase tables are `Map<String, Model>` by PK; composite keys joined with `|`.

## Design tokens (lib/theme/ — no hard-coded colours/sizes in widgets)
- ink `#14171F`, muted `#5B6472`, line `#E6EAF0`, background `#F6F8FB`, sun `#FFC83D`, sunLight `#FFF1C7`, link `#1F6FD1`, skyLight `#E3F0FC`, success `#2E7A55`, danger `#A3261B`.
- Header gradient `#BCDCF7` → `#E7F2FC` + soft yellow glow at bottom.
- Badge tiers: bronze `#C98B4E`, silver `#B8C2CC`, gold `#F2B632`.
- Cards white, radius 24, shadow `0 6 20 rgba(20,40,80,0.06)`. Primary button ink bg/white text, radius 20, min height 52. Secondary white + 1px line border. Chips radius 999, sun when selected.
- **Text colour on every button, chip, input explicitly ink** (never platform blue).
- Font: Plus Jakarta Sans 400–800 bundled in `assets/fonts/` (no runtime fetching).
- Bottom nav: floating white pill, 4 items, active = ink pill with icon + label. Customer: Explore, Plan, Passport, Trips. Host: Today, Listings, Earnings, Profile. Admin: sidebar ≥ 840 dp, drawer below.
- Motion: 150 ms taps, 250 ms state changes, 350 ms page transitions (easeOutCubic/easeInCubic); stagger 40 ms first 8 items; respect `MediaQuery.disableAnimationsOf`.
- Breakpoints: compact < 600, medium 600–840, expanded > 840. Must work at 320 dp and 130% text scale. Tap targets ≥ 44, AA contrast, semantics on icon buttons/images.
- Every data screen uses `AsyncView` (skeleton ≥ 300 ms, 200 ms fade, empty/error/offline). No spinners except inside buttons.

## Demo facts
- OTP is `123456`. Demo controls: route `/demo` or triple long-press app version in Profile.
- Golden pricing case: 4 × ₹899 = ₹3,596; MONSOON20 −₹719; total ₹2,877; split 3 × ₹719 + organiser ₹720; platform-funded 18% → commission ₹647, host ₹2,949.

## Tooling notes
- `dart` on PATH is an old Homebrew SDK (3.3). Use Flutter's: `~/fvm/default/bin/dart run build_runner build` (or `flutter pub run build_runner build`).
- Models, enums and `lib/data/mock/table_registry.dart` are GENERATED from the SQL by `python3 tool/gen_models.py`. Edit the SQL/generator, then rerun it and build_runner.
- Model class renames that avoid Flutter SDK clashes: `categories` → `ExperienceCategory`, `badges` → `AppBadge`, `notifications` → `AppNotification`; enum `user_role` → `AppRole`; enum value `default` → `standard`. Badge widget = `BadgeMedal`.
