# Decisions and deviations

Running log of choices made while building Wanderture. `BUILD_PROMPT.md` remains the source of truth; anything here that differs from it is deliberate.

## Milestone 1: Foundation

### Structure and tooling
- **Models are generated from the SQL.** `tool/gen_models.py` parses `supabase/migrations/0001_init.sql` and writes `lib/data/enums/enums.dart`, one freezed model per table in `lib/data/models/`, and `lib/data/mock/table_registry.dart` (table specs, typed `db.<table>` getters, `Tables.<name>` constants). Edit the SQL or the generator, then rerun it and `build_runner`. This keeps models and schema identical.
- **Renames to avoid Flutter SDK clashes:** table `categories` → `ExperienceCategory`, `badges` → `AppBadge`, `notifications` → `AppNotification`; enum `user_role` → `AppRole`; enum value `default` → `standard` (JSON value stays `"default"`). The badge widget is `BadgeMedal`.
- **Typed routes without code generation.** `lib/app/routes.dart` holds every path as a constant or builder (`Routes.experience(slug)`), so links are type-checked without adding `go_router_builder`. `Routes.fromDeepLink` maps `wanderture://…` and `https://wanderture.in/…` links to in-app locations.
- **Domain layer pulled forward.** Pricing, commission, credits, refunds, deals, reviews, promos and gamification rules were written in Milestone 1 (not 2) because the seed builds real bookings through the same engines, so every seeded number is consistent. Milestone 2 adds the exhaustive unit tests.
- **Date formatting uses intl's built-in `en_US` symbols** with the Asia/Kolkata (+05:30, no DST) offset applied manually. This avoids depending on `initializeDateFormatting`, so the mock backend and tests never crash on uninitialised locale data.
- **Flutter SDK cache repair.** The local SDK cache was missing `flutter_tester`; `flutter precache --force --universal` restored it. No project change.

### Mock layer
- **One `MockBackend`** owns the database, demo clock, fault injector and session. Mock repositories share it, and `MockFunctions` (the future Edge Functions) receive it too. Only `lib/data/providers.dart` and `lib/main.dart` import `data/mock/`.
- **Persistence:** a JSON file in app documents (`wanderture_mock_db.json`, atomic write via a temp file). Saves are debounced to 400 ms. **On web the store is in-memory**, because there is no documents directory; reloading the page re-seeds.
- **Seed ids are deterministic** (UUID v5 from `kind:key`), so deep links to seeded rows survive a reset.
- **Seed dates are relative to the clock** at the moment of seeding. Demo time travel shifts `DemoClock.offset`, which is persisted with the fault settings.
- **The squad quest is derived, not stored.** It means "experiences completed with ≥ 3 squad members on the booking", computed from bookings and guests. No table was added.
- **Activity badges** (first bite, story seeker, street-food scholar, etc.) are awarded by `domain/gamification/badge_rules.dart` on check-in. Quest badges come from quest completion.
- **Mystery clues and popular searches** live in the seed text (`seed_text.dart`), because the schema has no column for them.
- **Support "typing" indicators** are in-memory (not persisted); they are transient UI state.
- **Webhook timing:** `verify-payment` schedules `payment.captured` after 800 ms (success) or 5 s (pending). Refunds go from pending to processed after 2 s. Delays are fields on the functions so tests can zero them.
- **"Pay remaining":** the organiser can pay all pending friend shares in one gateway order. A captured payment with no `share_id` on a split booking marks every pending share paid.
- **Date change keeps the original price.** Moving a confirmed booking to another session of the same experience is free and re-uses the stored price and commission; it closes at the cancellation cut-off.
- **Host "Block day"** cancels only empty sessions that day. Sessions with guests must be cancelled one by one so guests are refunded.
- **Unexpected exceptions** inside mock repositories become a friendly `server` failure, and are logged with a stack trace in debug.

### Seed data choices
- **MONSOON20 has `per_user_limit` 3** so Rohan can still use it in the live demo after the seeded Koli booking.
- **The seeded Koli split hold is longer than 120 minutes.** It ends 2 hours before the walk, or at least 3 hours from seeding, so the demo doesn't expire while presenting. New split bookings still get exactly 120 minutes.
- **The golden pricing case needs a non-deal Koli session.** MONSOON20 doesn't stack with deals, so the integration test and demo script pick a Koli session without the 30% deal.
- **Review counts:** the experience header shows the lifetime `rating_count` (e.g. 212 for Ravi's walk) while the list shows the seeded recent reviews.
- **Star Host criteria** (`domain/hosts/star_host_rules.dart`): rating ≥ 4.8, cancellations ≤ 1%, average reply ≤ 10 min, 3,000 guests hosted; progress is the mean of the four capped ratios. Ravi sits at 82%.
- **Two pending host applications:** one `submitted`, one `trial_scheduled`.
- **The loss guard** lists committed bookings (paid or awaiting friends) where platform-funded discount + credits exceed commission.

### Images still needed
No licensed photos were available, so every experience shows a painted gradient + category icon placeholder (`ExperienceImage` / `ImagePlaceholder`). Drop JPEGs (≤ 1200 px wide, < 200 KB) into `assets/images/experiences/` with these names and they are picked up automatically (optional extra gallery shots: `<slug>-2.jpg`, `<slug>-3.jpg`):

```
koli-village-sunrise-walk.jpg          koli-fish-market-at-dawn.jpg
pottery-wheel-bandra.jpg               kalavantin-sunrise-trek.jpg
waterfall-rappel-karjat.jpg            monsoon-food-crawl-mohammed-ali-road.jpg
stargazing-camp-karjat.jpg             kayaking-powai-lake.jpg
new-years-eve-camping-pawna.jpg        mystery-saturday-south-bombay.jpg
art-deco-kala-ghoda-walk.jpg           girgaon-wadis-heritage-walk.jpg
dharavi-makers-tour.jpg                juhu-sunrise-yoga.jpg
sinhagad-night-trek.jpg                peshwa-heritage-walk-shaniwar-wada.jpg
pune-misal-trail.jpg                   mulshi-backwater-kayaking.jpg
warli-painting-workshop.jpg            rajmachi-firefly-camping.jpg
malleshwaram-breakfast-trail.jpg       basavanagudi-bull-temple-walk.jpg
cubbon-park-forest-bathing.jpg         savandurga-sunrise-trek.jpg
kumbara-gundi-pottery.jpg              indiranagar-craft-beer-walk.jpg
old-delhi-food-walk.jpg                mehrauli-archaeological-walk.jpg
lodhi-art-district-cycle.jpg           nizamuddin-sufi-night.jpg
hauz-khas-block-printing.jpg           amber-fort-sunrise-walk.jpg
sanganer-block-printing.jpg            nahargarh-sunset-trek.jpg
jaipur-bazaar-food-trail.jpg           amber-elephant-ride.jpg
fontainhas-latin-quarter-walk.jpg      divar-island-cycling.jpg
chorao-mangrove-kayaking.jpg           goan-home-cooking-assagao.jpg
```

## Milestone 2: Domain logic

- **Streak freezes refresh per calendar year.** Each year you get one fresh freeze, applied when the next check-in or display falls in a later year than the last check-in. Before this fix, a freeze could only be restored by a January check-in, so a Dec → Feb gap broke the streak even though the year's freeze was unused.
- **Seasonal badge window** is checked on IST month (June–September) instead of exact dates, so the seed's monsoon dates stay valid every year.
- **Partial-cancellation refunds go to the organiser** (cash first, then credits). When a promo stops qualifying, the lost discount is shown before confirming. Friends who already paid keep their shares; the organiser absorbs the change.
- **Domain tests share fixtures** (`test/domain/fixtures.dart`) that build models with sensible defaults, so each test states only what it is about.

## Milestone 3: Customer core

- **Offline data:** `features/common/fetch.dart` keeps the last good result of each one-shot request (per user, in memory). When the backend reports offline, screens show that result with the offline banner. Streams read the local mock cache and keep working offline. With no saved data, the offline error state shows.
- **No automatic provider retries.** Riverpod 3 retries failed providers by default, which would hide the error state the spec requires. `ProviderScope(retry: noAutoRetry)` turns it off, so failures show `ErrorState` with Retry.
- **`AppCard` paints its colour on a `Material`,** so list tiles, checkboxes and ink ripples inside cards render correctly.
- **The experience card image flexes** inside fixed-height strips and grid cells, so 130% text never overflows a card.
- **Search categories use a query parameter** (`/search?cat=treks`) rather than route `extra`, so they survive deep links and reloads. The Hero scope is passed as `extra` (cosmetic only).
- **Terms and Privacy are public routes,** so they open from Login before sign-in.
- **Retrying a failed payment** from Checkout, Manage booking or the pending screen asks the backend for a new gateway order on the **same booking**. The seat hold stays, and no second booking is created. Inside the payment sheet, "Try again" reuses the same order id. The Pay button is disabled while a payment is in flight.
- **Mystery "free swap"** cancels the mystery booking with a full refund (always before the reveal, so inside policy) and sends the user to Explore to pick again.
- **Invoices** are generated with `pdf` + `printing` using the bundled Plus Jakarta Sans. Amounts are written as "INR 2,877" so the PDF doesn't depend on the font having a ₹ glyph. GSTIN, HSN/SAC and GST lines read "to be added".
- **Call host** uses a masked-number placeholder (`tel:+918000000000`) behind a confirm dialog explaining masking. A real relay number comes with telephony integration.
- **Profile setup primers:** turning off notifications switches off the marketing preferences (deals, friend activity, quests, WhatsApp offers). The location primer only records consent, because no location plugin is bundled for the offline demo.
- **Tests** run every customer screen at 320 dp with 130% text (no overflow), on a 1024 dp tablet (two-pane trips, grid search), as a new user (empty states), offline, and with an injected error. The golden pricing case is also checked through the Checkout UI.

## Milestone 4: Account, help and social

- **Contacts are a repository too.** `ContactsRepository.readContacts()` (new interface, no new table) returns the address book; the mock returns a fixed demo book (10 Wanderture users + 3 strangers). The screen hashes each number on device with `core/phone_hash.dart` (SHA-256 of E.164) and sends only hashes to `match-contacts`. A real build swaps in a contacts plugin behind the same interface.
- **Review tags live in `domain/reviews/review_tags.dart`** (moved out of seed text), so the Write-a-review chips and the seed draw from one list.
- **Currency is display-only.** `Money.estimate` gives "≈ US$10.81" and `CurrencyEstimate` shows it under the book-bar price and the checkout total when the profile's display currency isn't INR. Every charge, invoice and stored amount stays in INR paise.
- **Language** switches the whole app between English and Hindi through `profiles.language_code` (the app locale watches it). Account-area strings are in both ARB files; Marathi, Tamil, Telugu, Kannada and Bengali are disabled "coming soon" rows, as the spec allows.
- **Demo entry:** three long-presses on the version line in Profile open `/demo`, with haptic ticks in between. There's deliberately no toast, because it would cover the version text and swallow the next press.
- **Flagged chat messages are delivered, not blocked or masked.** Phone numbers, UPI ids and "pay me directly" phrases get `is_flagged` + `flag_reason`. Both sides see a warning under the bubble, and the sender also gets a toast.
- **Support chat:** quick-reply chips until the first message; "Attach a booking" picks from your trips and links it to the ticket. "Talk to a person" hands over to Priya with a typing indicator. A resolved ticket replaces the composer with a "Back to help" button.
- **Messages** open in two panes at ≥ 840 dp (list + thread). Opening a thread marks the other side's messages read.
- **Friends' tabs use chips** (Friends / Requests · n), matching My trips, instead of a Material TabBar.
- **Delete account** shows real consequences from `deletionImpact` (upcoming bookings with links, credits, badges, host listings, the 8-year invoice retention). The OTP (`123456`) schedules deletion 14 days out; "Keep my account" cancels it.
- **Shared widgets added:** `MarkdownText` (headings, lists, bold, for FAQs and legal text), `ChatBubble` / `TypingIndicator` / `ChatComposer`, `CountBadge`, `ReportSheet` (people and reviews). `AppTextField`'s label is now optional.
- **The code is now `dart format -l 160` throughout.** Earlier milestones had only partly been formatted, so this milestone's diff also has formatting-only changes in files it otherwise doesn't touch.
- **Tests** cover every M4 route at 320 dp with 130% text, a tablet, a new user's empty states and host mode, plus flows: Hindi relabels Profile; triple long-press opens demo controls; assistant reply then Priya handoff; accepting a friend request; the 3-contact limit; deletion with its 14-day grace and cancel; currency estimate; and a flagged phone number in a host chat. Two layout bugs were fixed along the way: the experience host card row overflowed at narrow widths (now a `Wrap`), and the version toast blocked the demo gesture.

## Milestone 5: Gamification

- **Lottie files are original and generated.** `tool/gen_lottie.py` writes `assets/lottie/confetti.json` (42 brand-coloured pieces falling with sway and spin, seeded so it's reproducible) and `success_tick.json` (green circle pops, then a white tick draws on with a trim path). `AppLottie` plays once. With reduce motion on, decorative confetti is skipped and the tick shows its final frame. A test parses both files, because the widget's error builder would otherwise hide a broken one.
- **Celebrations are global.** `CelebrationListener` (wrapped around the router in `MaterialApp.builder`) watches pending celebrations and pushes `/celebration/:badgeId` once per badge, in customer mode only. It also works on the demo screen (the spec's flow is "Demo: host checks in → celebration"). It re-checks on every route change, so a badge earned on a blocked screen (login, setup, maintenance) still gets celebrated.
- **The celebration marks itself seen on first show** (`seen_celebration`) and keeps its data locally, so it doesn't disappear when the pending list updates. Opening the route for an already-seen badge (a deep link) shows it from the Passport with no XP count-up. The "Share to Instagram story" image is a 9:16 card rendered off-screen at 3× (1080×1920) and shared as a PNG.
- **`QuestProgressVm.covers`** (optional, default empty) carries each quest experience's cover photo, so the quest screen shows real images.
- **Neighbourhood map** draws the seed's normalised polygons with a `CustomPainter`: explored areas `mapExplored` green, the suggested area sun-yellow with a dashed outline, the selected area outlined in ink. Tapping hit-tests the polygon paths. A list of neighbourhoods below the map is the accessible alternative, and its rows select areas too.
- **Guess the place:** blur goes 18 → 12 → 7 → 3 with each clue and clears on solve. The XP shown (50/40/30/20) matches `XpRules.guessPlace`. Fuzzy matching stays server-side, in the `submit-guess` mock function.
- **Trivia:** questions already answered (from `trivia_attempts`) are restored, so the quiz resumes where you left it. The daily XP cap comes from the server (`xpLeftToday`).
- **The streak strip** shows the last 6 IST months, filled back from `streaks.last_month` for `current_months`.
- **Booking confirmed** now plays the success-tick Lottie instead of a static icon.
- **Fixed** the Levels header row, which overflowed at 320 dp with 130% text (now a `Wrap`). `SectionHeader` inside already-padded lists now passes `padding: EdgeInsets.zero` (Passport and the M4 social screens).
- **Tests:** every Passport and game route at 320 dp with 130% text; tablet with reduce motion; empty states for a new user; Monsoon Trail at 2 of 4; a new badge celebrates exactly once; the demo check-in raises XP and refreshes the Passport; trivia awards 10 XP; Guess accepts a close spelling at the 2-clue price; map selection.
