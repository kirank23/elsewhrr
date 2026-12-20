# Decisions and deviations

This is the implementation log for the current mock app. Code and tests are the final authority; within this file, the newest applicable entry wins. Prompt text is historical whenever it conflicts with a later decision here.

## Motion phase 1 (20 December 2026)

- Added a small shared motion layer under `lib/core/motion/`: specification durations/curves, throttled haptics, motion settings, `PressableSticker`, `SlapIn`, `RiseIn`, and `RollingNumber`.
- Motion settings are local app state exposed through Riverpod and surfaced in Account settings. Haptics default on; reduce motion is independent and also honours the platform `disableAnimations` flag.
- Reused Flutter's animation primitives rather than adding another animation dependency. Existing widgets remain unchanged to avoid changing established visual behaviour; new widgets are the migration path for buttons, chips and list entries.
- The haptics wrapper delegates to `HapticFeedback`, which is safely a no-op on platforms without a haptic implementation, and centrally enforces the 80 ms throttle.

## Motion phase 4 — stub swap

- Stub swap uses the existing repository/provider boundary. The mock stores
  reciprocal connections and pending scans in the local mock store; no
  Supabase client or backend call is introduced.
- Mock QR payloads are base64 JSON plus a deterministic checksum and are
  explicitly not security. The production `stub-token` edge function must
  replace this with a real signed token.
- Profile → Stubs is the durable entry point. Scanner errors remain text, and
  offline scans are confirmed only after replay, so privacy and consent are
  not implied by the animation.

## Motion phase 2 (20 December 2026)

- Added reusable `TicketTear` and `StampDrop` widgets. They use the shared motion settings, can be skipped by tapping, and fire the appropriate throttled haptic at completion.
- TicketTear is used for the booking-confirmed ticket and host check-in result. StampDrop is used for bronze/silver tier sheets and the gold celebration stamp.
- Existing success visuals remain intact inside the new wrappers; TicketTear and StampDrop provide the paper-object transition without adding a new animation package.

## Motion phase 3 (20 December 2026)

- Passport area fills now use a fixed six-map-unit dot grid: live unstarted areas show faint paper dots, progress grows the sky dot radius, and gold areas retain the sun fill with a two-unit misprint outline.
- Added a shared `printedPercent` calculation that excludes coming-soon areas and a Passport summary chip for the result.
- The map detects newly completed quests and runs a clipped ink spread from the area label using the shared hero token. The existing backend and check-in providers are unchanged.
- “Share my print” captures the existing map boundary and shares a PNG through the already-used `share_plus` integration. It is a small icon in the map's bottom-left corner, so it is available only when the map is shown, and it sits outside the captured boundary so it never appears in the picture.

Milestones 1 to 7 followed the mock build prompt; later entries record flow fixes and current discovery behaviour. Anything here that differs from an older prompt is deliberate.

## Milestone 1: Foundation

### Structure and tooling
- **Models are generated from the SQL.** `tool/gen_models.py` parses `supabase/migrations/0001_init.sql` and writes `lib/data/enums/enums.dart`, one freezed model per table in `lib/data/models/`, and `lib/data/mock/table_registry.dart` (table specs, typed `db.<table>` getters, `Tables.<name>` constants). Edit the SQL or the generator, then rerun it and `build_runner`. This keeps models and schema identical.
- **Renames to avoid Flutter SDK clashes:** table `categories` → `ExperienceCategory`, `badges` → `AppBadge`, `notifications` → `AppNotification`; enum `user_role` → `AppRole`; enum value `default` → `standard` (JSON value stays `"default"`). The badge widget is `BadgeMedal`.
- **Typed routes without code generation.** `lib/app/routes.dart` holds every path as a constant or builder (`Routes.experience(slug)`), so links are type-checked without adding `go_router_builder`. `Routes.fromDeepLink` maps `elsewhrr://…` and `https://elsewhrr.com/…` links to in-app locations.
- **Domain layer pulled forward.** Pricing, commission, credits, refunds, deals, reviews, promos and gamification rules were written in Milestone 1 (not 2) because the seed builds real bookings through the same engines, so every seeded number is consistent. Milestone 2 adds the exhaustive unit tests.
- **Date formatting uses intl's built-in `en_US` symbols** with the Asia/Kolkata (+05:30, no DST) offset applied manually. This avoids depending on `initializeDateFormatting`, so the mock backend and tests never crash on uninitialised locale data.
- **Flutter SDK cache repair.** The local SDK cache was missing `flutter_tester`; `flutter precache --force --universal` restored it. No project change.

### Mock layer
- **One `MockBackend`** owns the database, demo clock, fault injector and session. Mock repositories share it, and `MockFunctions` (the future Edge Functions) receive it too. Only `lib/data/providers.dart` and `lib/main.dart` import `data/mock/`.
- **Persistence:** a JSON file in app documents (`elsewhrr_mock_db.json`, atomic write via a temp file). Saves are debounced to 400 ms. **On web the store is in-memory**, because there is no documents directory; reloading the page re-seeds.
- **Seed ids are deterministic** (UUID v5 from `kind:key`), so deep links to seeded rows survive a reset.
- **Seed dates are relative to the clock** at the moment of seeding. Demo time travel shifts `DemoClock.offset`, which is persisted with the fault settings.
- **The squad quest is derived, not stored.** It means "experiences completed with ≥ 3 squad members on the booking", computed from bookings and guests. No table was added.
- **Activity badges** (first bite, story seeker, street-food scholar, etc.) are awarded by `domain/gamification/badge_rules.dart` on check-in. Quest badges come from quest completion.
- **Mystery clues and popular searches** live in the seed text (`seed_text.dart`), because the schema has no column for them.
- **Support "typing" indicators** are in-memory (not persisted); they are transient UI state.
- **Webhook timing:** `verify-payment` schedules `payment.captured` after 800 ms (success) or 15 s (pending). Refunds go from pending to processed after 2 s. Delays are fields on the functions so tests can zero them.
- **"Pay remaining":** the organiser can pay all pending friend shares in one gateway order. A captured payment with no `share_id` on a split booking marks every pending share paid.
- **Date change:** replaced in the flow fixes update, Step 2 (the price difference is now charged or refunded).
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

- **Contacts are a repository too.** `ContactsRepository.readContacts()` (new interface, no new table) returns the address book; the mock returns a fixed demo book (10 Elsewhrr users + 3 strangers). The screen hashes each number on device with `core/phone_hash.dart` (SHA-256 of E.164) and sends only hashes to `match-contacts`. A real build swaps in a contacts plugin behind the same interface.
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

## Milestone 6: Host and admin

- **One onboarding checklist.** Seed hosts used `account / id / payout / first_listing / trial_visit`, but approving an application wrote a different set of keys (`profile / payout_account / first_slots / safety_briefing`). `domain/hosts/onboarding_steps.dart` is now the one list. Approval starts a host at `OnboardingSteps.afterApproval`, with account, ID and trial visit done, because the trial visit happens before approval.
- **Applicants can see Next steps.** The router sent anyone without the host role from `/host/next-steps` back to the apply form, so applicants could never see their status. That route is now open to them, like `/host/apply`.
- **Widgets never run pricing rules.** The host Commission screen needs "on a ₹1,000 booking you earn …". `HostCommissionVm` now carries `exampleCommissionPaise` and `exampleScheduledCommissionPaise`, which the mock computes with `PricingEngine.commission`. The screen only displays them.
- **The payout account step** asks for a UPI ID (format-checked) and marks the `payout` step done. No account number is stored, since the schema has no column for one.
- **Check-in:** "Scan QR" (mobile_scanner) shows only on Android and iOS. "Simulate scan" checks in the next booked guest using their real QR token, so it goes through the same `check-in` function as a scan. You can check guests in by name. "No-show" appears 30 minutes after the start. The star button gives a Great Guest award to checked-in guests.
- **Earnings statement PDF** reuses the invoice PDF's bundled Plus Jakarta Sans fonts and "INR" formatting, both now public on `InvoicePdf`. It is shared through `Printing.sharePdf` and says it's a demo statement.
- **The Star Host screen** uses a plain gold star disc instead of `BadgeMedal`, because medals belong to badge categories and Star Host isn't one.
- **Admin frame:** `AdminPage` / `AdminBody` / `AdminGrid` / `AdminRow` plus `adminAction()` (runs the call, shows a toast, returns success). Top-level admin screens show the drawer button below 840 dp. Detail screens get a back button instead. Every admin mutation already writes `admin_audit_log` in the mock layer. The tests check this for listing approval and support replies.
- **Role gating in the UI matches the mock:** commission changes, payout release and manual refunds show only for `admin_finance`. Others see a short read-only note. Support-only staff (Priya) can still use the inbox, tickets and bookings search.
- **Listing review detail** puts changed fields first and shows the old value struck through above the new one. "Request changes" sends `{field, note}` pairs, and the host sees those notes on the Listings card. Thumbnails use the category art for each experience, because the version snapshot has no image list.
- **Charts:** Overview shows 30-day GMV and bookings as fl_chart bars with tooltips, and each chart card has a text summary for screen readers. Analytics uses simple progress bars for the top experiences.
- **The support inbox** opens two panes when there's room next to the sidebar. Safety tickets come first, then ones needing a reply, then high priority, then oldest. Canned replies are one-tap chips.
- **`SkeletonList` now clips** (non-scrolling `SingleChildScrollView`) rather than overflowing when a long placeholder list meets a short viewport.
- **Tests:** every host route (Ravi, host mode) and every admin route (Asha) at 320 dp with 130% text and at 1280 × 800. Flows covered:
  - Simulate scan checks in a guest.
  - The AI writer fills the title.
  - Fill empty seats publishes a deal.
  - Kabir applies and lands on Next steps.
  - Approve makes a listing live and audits it.
  - The commission calculator shows the locked rule.
  - Priya sees commission and payouts read-only.
  - An agent reply is stored and audited.

  Fixed along the way: overflows at 320 dp on the Listings card footer, the host applications header and checklist, and the payouts action row.

## Milestone 7: Demo polish

- **The web build is fully offline.** Flutter web normally fetches CanvasKit and missing glyphs from Google. Release builds use `--no-web-resources-cdn`, and the app bundles Noto Sans Devanagari (Hindi, Marathi) plus small subsets for the Tamil, Telugu, Kannada and Bengali language names and the few emoji we show (all OFL). A walk through 13 screens in Chrome with every outside host blocked made no outside requests. If copy adds a new emoji or script, extend the subset in `assets/fonts/` and `AppText.fallback`.
- **Seed bookings are never dated in the future.** Bookings for sessions weeks away used to get a `created_at` after "now", so the Overview GMV tile and its chart disagreed. The tiles and charts now use the same 30 IST days, and tests check both.
- **Card shadows sit behind the card.** `StatTile` and `ExperienceCard` painted their shadow on top of their own white surface, which made them look grey. The header glow now fades out instead of ending in a hard line.
- **`TimeTravel`** is an interface that both `DemoClock` and the tests' `FixedClock` implement, so demo flows behave the same in tests.
- **"Friend pays"** acts on the newest split booking, the one just made in the demo.
- **Error boundary:** `ErrorWidget.builder` shows a quiet placeholder instead of the red box. Uncaught errors are logged.
- **Deep links:** `elsewhrr://` is registered on Android and iOS, and `https://elsewhrr.com` on Android. Verified web links need `assetlinks.json` / `apple-app-site-association` hosted on the real domain.
- **App ids:** Android is `com.elsewhrr.app`. iOS and macOS keep the template id until there is an Apple developer team. Release APKs are signed with the debug key, which is fine for sideloading but not for the Play Store.
- **Goldens** are generated on macOS. CI runs them on a macOS runner and everything else on Linux.
- **Performance:** `integration_test/performance_test.dart` records frame times while scrolling Explore, Experience, Passport and Search. On a Pixel 6a emulator in profile mode, the 90th percentile UI build time was 3.9–5.0 ms (budget 16.7 ms). The emulator renders in software, so raster time, and therefore 60 fps, still needs checking on a real mid-range phone.
- **Screenshots** of 10 key screens on a 360 × 800 phone and an 820 × 1180 tablet are in `docs/screenshots/`, taken from the web release build.

## Flow fixes update (brief: `docs/04 Build prompts/FLOW_FIXES_UPDATE_PROMPT.md`)

### Step 1: entry and accounts
- **`my_session_state()` is a mock function** (`MySessionStateFn`), returning `welcome`, `profile_setup` or `home`. Every sign-in builds its `AppSession` from it, and the router opens the matching screen. "Onboarded" means the profile has a name, because the mock schema has no `onboarded_at` column yet; `complete_onboarding()` sets both together. Admins and hosts in host mode still land on their own home.
- **The app starts at `/`,** which sends signed-out people to Welcome. It used to start on Explore, which visitors can now open.
- **Visitors can browse** Explore, Plan, Search, experiences and reviews, deals, Mystery, quests and Help (`Routes.isBrowsable`). Passport and Trips open with a "Log in" state. Any other page goes to Login with `from`, and opens after sign-in.
- **`requireSignIn` (`lib/app/sign_in.dart`)** puts Login on top of the current page and closes it afterwards, so the page, the picked date and the back stack are kept. It covers booking, saving and messaging, plus the waitlist, "Helpful", "Report" and FAQ votes, which also need an account.
- **After sign-in:** a save is completed. Booking and messaging return to the same page for another tap, as the brief says "return the user to where they were".
- **`WishlistRepository.add`** saves without ever removing. Using `toggle` after sign-in would have removed something a returning user had already saved.
- **The router doesn't refresh browsable pages on sign-in or sign-out.** The refresh restored the sign-in screens while they were closing.
- **Deal alerts are opt-in.** `completeSetup(dealAlerts:)` defaults to false, sets `notification_preferences.deals` and records the `marketing` consent. New accounts start with deals off. The switch no longer turns off friend activity and quest updates, and its text now says what it covers. Seeded demo users keep their settings.
- **Profile setup is one page, as designed** (chosen by the product owner; it was three steps). It adds an optional photo, picked with the same helper as Edit profile (`pickAvatar`). Both switches start off: the design shows them on, but the brief makes deal alerts opt-in and location follows the same rule. The location choice isn't stored yet, as before, because the app has no location plugin. Back shows only when there's a page to return to.
- **Router walk test:** reads every route from the router and fails on one without a screen, or on a new `:param` with no sample.
- **Restored `DEMO_SCRIPT.md` and this file from git.** Both were deleted in the working tree. The app bundles `DEMO_SCRIPT.md`, so nothing could build without it.

### Rename to Elsewhrr (pulled forward from Step 7)
- **New name everywhere:** app name on every platform, in-app text, deep links (`elsewhrr://`, `https://elsewhrr.com`), web page, PDFs, CI, and the Dart package (`package:elsewhrr/`). The app ID is `com.elsewhrr.app` on Android, iOS and macOS; nothing was on a store yet.
- **Stored demo data starts fresh**, because the data file and session key carry the new name.
- **Booking codes start with `EL-`** and invoices with `EL/`. The designs in `docs/` still show `WT-`.
- **The logo, app icon and favicon are still to come** in Step 7.

### Step 2: booking
- **Payment status is one route per payment,** `/payment/<order id>`, for the booking, a friend's share, paying for friends and a date change. It replaces `/booking/<code>/pending`. It only shows what the backend says. "I've approved it" changes the words on screen, not the booking.
- **Split deadline (chosen by the product owner):** at the deadline unpaid seats are dropped and everyone who paid is confirmed, at the share they paid. Before it, the organiser can pay for a friend or drop a seat, and a friend can give up theirs. If that breaks a group discount, the platform covers it. FAQ and terms say the same.
- **Date change (chosen by the product owner):** the difference is charged or refunded, at most 2 changes a booking, up to the free-cancellation cut-off. A dearer session holds its seats for 15 minutes and the booking moves only once the difference is paid.
- **Waitlist:** freed seats are offered to the first person whose group fits and held for them for 30 minutes.
- **Stray payments go back.** A payment that arrives twice, or after the seats were released, is refunded in full.
- **Backend differences to carry over:** `booking_changes` also has `payment_id`, `hold_expires_at` and `applied_at`; `waitlist` has `status` and `offer_expires_at`. The mock needs them to hold seats while someone pays.
- **"Link opened" is not shown** on Waiting for friends, although the design has it: nothing records it. It shows "link ready to pay" or when the friend was nudged.
- **Slide to book opens Pick date.** A "Pick a date" button below does the same without dragging. Mystery and Plan still go straight to Checkout, because they have already picked a session.
- **Manage booking** keeps the guest list, Remove guests and trip-day buttons, which the design leaves out, and asks once more before cancelling.

### Step 3: safety, messages, privacy
- **Folder:** the project now lives in `elsewhrr/`.
- **Emergency help is a page,** `/booking/<code>/sos`. "Call 112" opens the dialler straight away, with no confirm step and without waiting for data. The old sheet, which called and shared in one tap, is gone.
- **The alert tells only the people ticked.** `raise_sos()` in the backend docs only has "all contacts, yes or no", so the app's `sos_alerts` also stores `contact_ids`. **Carry this over:** otherwise someone unticked would still get the SMS.
- **Location** goes out every 30 seconds while an alert is open, on any screen, until "I'm safe" or 2 hours. The phone's location is a mock, and no SMS is sent. An alert still goes out when no location is found. Sharing in the background, with the app closed, needs a location plugin later.
- **Trip groups** open at 6 pm IST the evening before and close a day after the trip ends. They are made by the 30-second mock job, for confirmed bookings only. Cancelling or moving date takes you out. After closing they stay readable.
- **Backend differences for groups:** `conversation_members` also has `last_read_at`, and the host is a member. One read mark per message can't count unread for a whole group.
- **Guest and host chats are separate screens** (`InboxScreen`, `GuestChatScreen`; `HostMessagesScreen`, `HostChatScreen`). They share only the row and bubble widgets. Support chats now show in the guest inbox, as designed.
- **Report is one page** for reviews, messages and people. The flag in a chat reports the host's last message; in a group you pick whose. Press and hold a message to report that one.
- **Blocking works both ways:** profiles, search, leaderboard and messages are hidden, and neither can write. The guest can still get help from support. Reviews by people you blocked are hidden from you but still count in the rating. "From a review" and "from a chat" come from the report sent at the same time; there is no extra column.
- **Data and privacy:** permission rows say what each is for and open the phone's settings (new package `app_settings`), because the app can't read the real state yet. The design's "Emailed to you within [X] days" is a placeholder, so the file is offered in the app instead, as JSON, and can be asked for again after 7 days. Google or Apple can't be disconnected when it is the only way to log in.
- **Trip day** keeps its ticket, trivia and Call button, which the design leaves out or moves.
- **Fixed on the way:** ticked boxes showed no tick (also in checkout, payouts and the quest builder), the Reviews bottom bar was drawn twice, and referral codes and the support avatar still used the old name's initials.

### Step 4: discovery
- **Home now matches the design** (confirmed after the first review). Removed: category chips, the plan card, the "This weekend", "Last-minute deals" and "Join a group" strips, and the wishlist heart. Each is still reachable: categories in the search filters, Plan in its tab, the weekend list from the last swipe card, deals from "See last-minute deals", and the wishlist in Profile.
- **Swipe deck:** up to 10 cards open this weekend for the chosen mood, in ranked order. Left or the cross moves on, right goes back. Only the heart saves, so a swipe can't do it by mistake. The design's video length badge is left out, as listings have no video yet.
- **"Who's going" names only friends** who let friends see their trips. Everyone else is a number. "Solo" counts bookings for one person. The backend's `discover()` doesn't return these yet.
- **Moods are simple rules** on category, tags, solo-friendly and price (`lib/domain/discovery/mood.dart`), so new listings join by themselves. The backend has no mood field or filter yet.
- **"Under ₹500"** has no free or ₹250 listings as drawn, because every category has a higher minimum price. The row hides when a city has nothing that cheap.
- **Headline** says "this Saturday", and "this Sunday" on Sundays.
- **One ranked list.** `discover()` in the mock follows the backend's scoring, reasons and `score|id` cursor (`lib/domain/discovery/ranking.dart`). It covers four rows: for you, near you this weekend, quest, trending. Weights are constants until the admin page in Step 6. Search keeps its own simple order for now.
- **See all** is `/see-all/<row>` and open to visitors, who get "Popular in <city>" instead of "Picked for you". Turning off "Personalised suggestions" in Data and privacy does the same.
- **Backend gap: sorting.** `discover()` has no sort option. Nearest, Price and Top rated need a `p_sort`, with the cursor holding the sorted value.
- **Nearest** asks for the phone's location only when tapped, and keeps it until the app closes. Distances show after that. The mock location is near the next trip.
- **Sponsored:** one card, third, first page only, "for you" row only. It follows the filters (the backend's version doesn't yet) and never repeats a card on that page. A list that fits on one page shows no ad, because the listing is already in it. New table in the app schema: `sponsored_placements`, as in the backend.
- **Not built: the behaviour log** (`user_events`). Interests come from sign-up choices, bookings and saves only. It needs the privacy notice wording first.
- **Weekend row** is now Friday 6 pm to Sunday midnight, as in the addendum. The search filter and planner still mean Saturday and Sunday.
- **Quest card** opens the listings that still count toward it, and says "Start a quest" when nothing is done yet.
- **Wrapped** uses finished trips from this month, or last month when there are none, and hides when there are neither. A sunrise is a trip starting between 4 and 7 am. The card opens Story cards; its "Share to your story" button opens the phone's share sheet with the month's numbers as text.
- **Demo data:** 14 more live Mumbai listings (28 in all listed for Mumbai), so the list has a second page. Data version 5, so saved demo data starts fresh.

### Step 5: host
- **GST on our fee (chosen by the product owner):** 18% GST is taken off the host's share everywhere, so a ₹899 seat pays ₹708. It has its own line in the price step, commission page, earnings, statement and admin booking page. There is no column for it: it is the base minus the fee minus the host's share.
- **Cancellation rules (chosen by the product owner):** Flexible (24 hours, then nothing), Moderate (3 days, then 50% back) and Strict (7 days, then nothing). On a late cancel the host is paid for the part that isn't refunded. Before this, a late cancel paid the host nothing.
- **A booking keeps the rule it was made with.** `bookings` also stores `cancellation_hours` and `late_refund_percent`. Listings with an older rule show it as "Your current rule" until the host picks one of the three.
- **Offering another date (chosen by the product owner):** guests have 24 hours to move for free, less if the new session is sooner (2 hours before it starts). Their seats are held until then. No answer, or no, is a full refund plus the ₹200 credit. `booking_changes.by_host` marks these.
- **Payout day (chosen by the product owner):** Fridays at 10 am, for sessions that ended at least 24 hours earlier. Nothing is paid until Razorpay has verified the host.
- **Payout setup has no text fields.** "Continue to Razorpay" opens a stand-in that only asks how the check ends. The old UPI form is gone.
- **Listing steps:** drafts save on every Next (`draft_step`). Edits to a live listing save only when submitted, so guests never see half an edit. New listings need 5 photos. Photos can't be added in the web demo. Video isn't built.
- **Small edits still go live at once,** as before. Meeting point, length, difficulty, age, category, safety notes and the rain plan are checked first, while the current version stays live.
- **Weather cancellations count until an admin excuses them** (`slots.cancellation_excused`). The admin control belongs to Step 6. Blocking a day no longer counts as a cancellation.
- **Star Host impact** shows the real rate before and after, with the 1% limit.
- **"You earned in December"** counts only sessions that have run. The Earnings page's "This month" also includes booked sessions still to come, and says so.
- **Trial visit:** the applicant picks one of the next four weekend mornings at 9 am.
- **Review bars** show only the reviews stored in the demo, and say so when the total is higher.
- **Backend fields to carry over:** `experiences.late_refund_percent`, `safety_notes`, `rain_plan`; the booking fields above; `booking_changes.by_host`.
- **Space around the screen edges (reported by the product owner):** pages that draw behind the status bar now keep their buttons below the camera, and every page and sheet ends above the phone's own navigation bar. Fixed once in `AppScaffold` and the sheets. `test/features/safe_area_test.dart` checks the customer, host and admin screens.
- **Demo data:** Ravi has one listing in each state. Data version 6, so saved demo data starts fresh.

### Feedback list, part 1: faster booking and quick fixes

Where this differs from the design in docs/, the newer feedback wins.

- "Slide to book" and "Slide to pay" are gone (`SlideToPay` is deleted). Both are plain buttons.
- The Experience and Reviews buttons say "Check dates" and name no date until one is picked. With one or two sessions, the date is picked on the Experience screen and "Book · ₹899" opens Checkout for one guest, so both screens show the same price.
- Checkout is price, then pay. Pay with, Split with friends, Promo code, Credits and Note for the host are one-line rows that open on tap, one at a time. Splitting adds a seat for each friend if needed.
- One cancellation wording: "Free cancellation until Fri 6 am" for a session, "until 24 hours before" when no date is picked (`CancellationPolicy`).
- ~~`PriceText` always says "incl. taxes"; the booking screens say "includes all taxes".~~ Removed on 20 December: tax is left to the invoice.
- Profile setup no longer asks about location. It is asked for when "Nearest" is tapped.

### Calmer headings (product owner's edit, 17 Dec)

- Page titles have no highlighted word, headings are smaller and stickers sit straight by default. `TopBar.highlight` is kept but does nothing. This replaces the highlighted titles in the design. The tests find a title with or without the highlight.

### Feedback list, part 2: Home for people who know what they want

- **This weekend** opens as a list, with a List / Swipe switch. The choice lasts until the app closes. The moods belong to the swipe view.
- **Quick filters:** Today, Tomorrow, Under ₹500 and Near me. Today and Tomorrow replace the weekend; the other two can be added to any of them. Near me means within 15 km, closest first, and is the only thing on Home that asks for the location.
- The list shows 4, then "Show more" opens the rest in place, so the filters are kept.
- **Order:** This weekend, Picked for you, Last-minute deals, Mystery Saturday, quest, Wrapped. "Picked for you" leaves out what the list already shows.
- **"Broke but bored?" is gone** from Home: the Under ₹500 filter does the same. It is still a mood in the swipe view. Deals are now one card.
- **Wrapped** shows only in the last 3 days of a month and the first 3 of the next (`WrappedWindow`), for months with a finished trip. Story cards stay in Passport.
- **Backend:** nothing new. The list uses `discover()` with dates and a top price, plus the `p_sort` gap already noted in Step 4.

### Feedback list, part 3: Mumbai info

- **Distance and travel time** start from where the person is now (product owner's change, 17 Dec; it replaces picking a station). Cards say "12 km away · ~45 min by train". The distance is a straight line.
- **Asking for the location:** only on a tap ("Use my location", "Near me", "Nearest", "See how far it is from you"). After that it's fetched each time the app opens and on pull to refresh. "Turn off" on Home stops it. Only the choice is stored, never the position. Until it's shared, cards name the nearest station.
- **The position is simulated:** Andheri West, or the meeting point on trip day. `LocationRepository.current()` is the one place to add real GPS, with the iOS and Android permission texts.
- **Times** are worked out on the phone (`lib/domain/travel`): typical train times between 49 stations, 8 minutes for each change, and a walk or an auto at both ends. Road is used when it's quicker, or when trains aren't running (1 am to 4:15 am). Rounded to 5 minutes, always "about" or "~". Station positions and times are approximate: check them before launch.
- **Filters:** neighbourhood, and "Near a station" (750 m in a straight line, about 10 minutes' walk). Both work in Search and every "See all" list.
- **Mystery Saturday gives nothing away:** no travel time or distance, and place filters leave it out.
- **Rain plan:** the Experience screen has a "Monsoon plan" tag and an "If it rains" box with what it means for the guest. Cards carry a short rain line from June to September only. New walks, treks, camping and water listings can't be submitted without a plan; live ones aren't blocked.
- **Demo data:** Mumbai meeting points now have realistic positions (they were random offsets from the city centre) and outdoor listings have rain plans. Data version 8, so saved demo data starts fresh.
- **Backend to carry over:** a `stations` table, and `p_neighbourhood_ids` and `p_near_station` for `discover()` and search.

### Feedback list, part 4: trust on the Experience screen

- **"Before you book"** is one block near the top: map, meeting point, what's included, what to bring, age, rain and cancellation. The separate sections further down are gone.
- **The map is drawn on the phone** from the station list, to scale, with no streets. "Open maps" opens Google Maps. Mystery Saturday shows no map and no link; before, its link gave the place away.
- **New listings** start at the city centre because the listing flow has no map picker yet, so they show no map or distance until they have a real position.
- **"Your host and safety"** lists only checks the host has passed (ID, trial visit), then the host's notes. `experiences.solo_safety_notes` is new: "For women and solo guests", written by the host and checked by an admin like the other safety notes. If it's empty, nothing is shown. Not in the backend schema yet.

### Feedback list, part 5: after booking

- **"Your trip" on Home** from midnight the day before until the trip ends: time, meeting point with Directions, what to bring, the host's status, the ticket and the group chat. It's for confirmed bookings the person is going on, so a split still waiting for friends doesn't show. The group chat button says when it opens (6 pm the evening before).
- **Host's live status:** "On my way", "Running late" or "I'm here", on the host's Today card and the check-in screen, from 3 hours before the start until the end. Guests see it on Home and Trip day with the time it was set. "Running late" also sends guests a notification. New: `slots.host_status`, `slots.host_status_at` and the `host_live_status` type.
- **WhatsApp reminder, on by default:** a switch at checkout ("No offers"), and in Manage booking until it is sent. New: `bookings.whatsapp_reminder`. In the app it's a notification for everyone going; the WhatsApp message itself is for the backend to send, and nothing is sent in the demo. Pre-ticked consent for WhatsApp messages should be checked with counsel before launch.
- **When:** 6 pm the evening before, with the group chat. Booked after that: 2 hours before. Later still: none, and checkout doesn't offer it. Trip reminders turned off in Settings stop the in-app one (`send-trip-reminders`, a new background job).
- **Calendar, on by default:** after paying, the phone's calendar opens with the trip filled in, once, after the celebration. A phone can't add an event without the guest saving it or giving calendar permission, so it opens ready to save. "Add to calendar" is also in Manage booking. Added the iOS calendar and contacts texts and the Android calendar query the plugin needs; the iPhone app would have crashed without them.
- **Mystery Saturday:** Trip day and the trip card don't show the meeting point or Directions until the reveal. Before, Trip day linked to the secret place.
- **Demo data:** Rohan's Koli walk has the WhatsApp reminder on. Data version 9, so saved demo data starts fresh.

### Feedback list, part 6: fewer games at launch

- **On at launch:** quests and monthly streaks. Each quest still gives its own badge when finished, with the celebration, because that is the quest's reward.
- **Off at launch,** each a feature flag (`LaterGame` in `lib/domain/gamification/launch_games.dart`): XP and levels, the badge collection, trip trivia, Guess the place, the neighbourhood map, story cards, squads and leaderboards, and monthly Wrapped. Turning one on brings it back everywhere it was. Demo controls has a switch for each; the admin control belongs to Step 6.
- **Nothing is lost meanwhile:** XP, activity badges, neighbourhood visits and story cards are still recorded, quietly. Turning a game on later shows everything earned so far, without a flood of pop-ups or notifications.
- **What people see instead:** Passport shows the streak, credits, quests and the invite card. The streak page shows only the streak. Profile shows trips, month streak and credits. "+30 XP" and "+100 XP" are gone from buttons and messages. An old link to a game that is off says "Coming later".
- **Check-in** no longer opens a badge pop-up unless it finishes a quest. The demo script is updated.
- **Demo data:** one notification about reaching Level 3 is gone and two others are reworded. Data version 10, so saved demo data starts fresh.
- **Backend:** the flags are rows in `feature_flags`, off by default. Functions that notify about levels or activity badges check them.

### Step 6: admin web

- **One menu, in the brief's order:** Overview, Payment issues, Host applications, Listing reviews, Bookings and users, Payouts, Commission and fees, Quests, Home and ranking, Weekend drop broadcast. Promo codes, Support inbox, FAQs and legal, Analytics and Audit log already worked, so they stay under "More" at the bottom (chosen by the product owner). Payment issues and Host applications show a count.
- **Overview:** there was no "Payments to verify" tile to remove; bookings were already confirmed by the webhook. "Needs attention" now has four tiles that open their pages: payment issues (with the next dispute date), host applications (oldest), listings to review (how many are edits to live listings) and Friday payouts (ready and waiting). Open safety tickets still show as a fifth tile when there are any.
- **Payment issues (new):** only exceptions Razorpay can't settle by itself: a refund the bank rejected, a dispute, money that arrived after the seat hold ended, and a settlement that doesn't match the ledger. Each kind has its own actions (retry the refund or give credits; send check-in proof or accept and refund; offer another date; fetch from Razorpay; mark done). Late payments are logged by the webhook when it returns the money. Below the list are the latest webhook events. Acting needs the finance role, and every action goes to the audit log. New: `payment_issues` table and its two types. Not in the backend schema yet.
- **A dispute holds that booking's payout** until it's settled. Accepting it refunds the guest and reverses the payout.
- **Payouts need a second finance person.** The page shows the coming Friday's batch, one row per host: gross, fee, GST on the fee, payout, and status (ready, waiting for KYC, or money held for a dispute). The first finance admin's approval moves nothing; the second, from a different person, lets it go on Friday at 10 am as before. The Friday job now pays only approved payouts. New: `payouts.approved_by`. Demo data adds Farah Shaikh, a second finance admin, to Switch user. The old "release" button that paid out straight away is gone.
- **Home and ranking (new):** the ranking weights are sliders from 0 to 0.5, saved to `app_config` → `ranking_weights` and used by Home and See all from then on (before, they were constants). Reset goes back to the defaults. Each save is audited. Sponsored placements are listed with pause and resume. The design also shows curated rows, auto-drafted quests and reward budgets; those need tables the app doesn't have yet, so they are not built.
- **Weekend drop (replaces Broadcast):** only people who turned deal alerts on (before, people with no setting were included too), at most one deal alert per person a day, optional interests and "no booking in the last 14 days". Send times are Friday 6 pm, Saturday 10 am and Sunday 10 am; nothing can be scheduled between 9 pm and 9 am, and a drop that falls due then waits for 9 am. "Send a test to me" sends it only to the admin. Push only: WhatsApp and SMS need registered templates. New: `weekend_drops` table and a background job. "Opened" shows a dash for the two seeded drops, because the demo has no record of those sends.
- **Games at launch:** switches for each game on the Quests page, audited (Part 6 said they belonged here).
- **Weather cancellations:** on a booking whose session the host cancelled, an admin can mark it "Excuse: official weather warning" so it doesn't count against the host.
- **Shared admin table:** a table on wide screens, stacked labelled cards below 760 px, so every new page works on a phone.
- **Demo data:** four payment issues (one of each kind), webhook events, two past weekend drops and Farah. Data version 11, so saved demo data starts fresh.
- **Tests:** `test/features/admin_web_test.dart` (two-person payouts, dispute hold, credits for a failed refund, late payment, weekend drop rules, ranking weights, switches, the menu and the pages). Goldens for the five admin pages at 1280 px and on a phone.


### Step 7: logo, app icon and favicon
- **The rename was already done** in the earlier rename work; a search for the old name finds nothing outside `docs/`. Two "a Elsewhrr" slips are now "an Elsewhrr".
- **Logo files** are copied from `docs/08 Logo` to `assets/brand/` and drawn with `flutter_svg` through one widget, `BrandLogo(BrandMark.x, height:)`, which keeps each file's proportions and says "Elsewhrr" to screen readers.
- **One change to the copies:** the dashed tear line had no `fill`, so it defaulted to black. Browsers draw nothing for that, but Flutter draws a hairline through the dashes. The copies in `assets/brand/` add `fill="none"` to that one line; they look the same as the originals in a browser. `docs/` is unchanged.
- **Where the logo shows:** Welcome (horizontal, 58 px, in place of the text headline), splash (stacked, centred), admin sidebar (white wordmark + "Admin"), the opened story card (wordmark next to the unlock date), and the avatar for Elsewhrr support and the assistant (the ticket on sky). Assistant messages are now signed "Elsewhrr assistant" so they get that avatar; Priya keeps her initials because she is a person.
- **Splash:** the app had none; `main()` loaded data behind the blank native screen. It now shows `SplashApp` first, loads, then starts the app. The native launch screens (Android, iOS) and the web page background use the same sky colour `#A9D4FF`, so nothing flashes white.
- **App icon:** `tool/brand/export_icons_test.dart` renders `elsewhrr-app-icon.svg` to a 1024 px PNG, plus a foreground-only copy shrunk to fit Android's adaptive-icon safe circle. `flutter_launcher_icons.yaml` builds the icons for Android (adaptive, background `#A9D4FF`, monochrome for themed icons), iOS, web, macOS and Windows. The PNGs sit in `assets/brand/icon/`, which is not bundled with the app.
- **Undone:** flutter_launcher_icons also rewrote an unrelated iOS build setting (a known bug in the tool); the project keeps its old value.
- **Favicon:** `web/favicon.svg` from `elsewhrr-favicon.svg`, with the PNG as a fallback for older browsers.
- **Not checked:** the icon on a real phone and an iOS build.

### "Done when" check for the flow fixes brief
- **Old name:** no hits outside `docs/`. **Logo:** on Welcome, splash, admin sidebar and story cards. **App icon:** generated, but not yet seen on a phone.
- **Routes:** the router test visits every route; no TODO buttons. The two empty `onTap`s left are on chips that are already selected.
- **The 24 new screens** all have goldens. Added in this check: the seven host screens from Step 5 (My listings, Reviews, listing steps 1, 3 and 4, Payout setup, Cancel a session) and admin Host applications.
- **APP_FLOW_AUDIT.md sections 1 to 5:** every item has a widget test that taps through it on mock data. Added in this check: Next steps' host guide, photo shoot and rules buttons (#27), and approving and rejecting a host application (#30). #11 (the sign-up trigger) is a backend item; the mock creates the profile at sign-up.
- **Differs from the audit:** #30 says Analytics was folded into Overview; it stays under "More" in the admin menu, as chosen in Step 6. #31's auto-drafted quests and reward budgets are not built (no tables for them yet).

### Passport area map (PASSPORT_MAP_AGENT_INSTRUCTIONS.md)
- **Removed:** activity badges, city quests that gave a badge, Guess the place, Neighbourhood map and Story cards, with their tables, screens, routes and switches. The monthly Wrapped card on Home now opens Passport.
- **Squad stays, and is on at launch.** Its goal is "3 trips together" with no badge. The XP leaderboard shows only while XP is on. Its Passport card has a drawn, moving picture in the Welcome style. A member without a squad sees "No squad yet" instead of an error.
- **Passport layout:** the map and its sheet fill the first screen; the squad, streak, credits and invite cards are below. From 700 px wide, the sheet moves beside the map. The sheet never overlaps the map, so the camera needs no allowance for it.
- **Visitors can use the map** without an account; a card asks them to log in to collect stamps.
- **Pins:** Ghatkopar shows 11, not 12, because "Bring 3 friends" has no single place. A cluster is drawn as two stacked circles, so "5 quests" isn't read as quest 5. At full zoom, a cluster opens its first quest.
- **Booked quests without a listing** offer "Remind me" instead of "See times".
- **A finished area stays open and gold** for the person who finished it, even if it later closes for others.
- **Friends don't see each other's stamps.** Stamps are private in the database rules, so the friend page no longer has a badges row.
- **Offline check-ins wait in memory only.** Each one holds a position, which must not be written to the phone, so they are lost if the app is closed. The message says to keep the app open.
- **Trips from before this feature don't count** toward areas. Seeded old gold stamps have no reward code.
- **Gold reward:** a single-use ₹200 code only its owner can use. Gold also gives 200 XP, hidden while XP is off.
- **Home** shows the area closest to its next stamp, and opens the listings that still count toward it.
- **Admin:** the old quest builder is now "Passport and games": open or close an area, and add, edit or retire its quests.
- **Demo:** Demo controls → Passport → "I'm at the quest" lets check-in work from anywhere with a sample picture.
- **Top-left city on Home** says Mumbai from the first frame instead of "Choose city".

### My trips: moving pictures on empty tabs
- **One picture a tab,** drawn in the Welcome style by the same painter: a taxi with luggage (Upcoming), photos on a string (Past), a sailing boat (Cancelled). The cards fan out when a tab opens. Visitors who aren't logged in see the taxi.
- **Reduced motion:** the cards and pictures stay still.
- **Past** no longer mentions story cards, which were removed with the Passport area map.

### Everything a little smaller
- **About 8% smaller across the app,** set in the theme tokens: text, page and card padding, corners, icons, avatars, buttons, chips and the floating nav. Cards and photos that set their own size were reduced to match.
- **Kept the same:** 44 px touch areas, small map labels, stamps, QR codes, PDFs and phone text scaling. The smallest shared text is 11 px (10 px on stickers).

### Fifteen changes (20 December)
- **Toasts sit just above the bottom bar.** Bars inside a page (Pick a date, chats) report their height, so a toast never covers their button.
- **Streaks are off** behind a "Monthly streaks" switch in the admin panel. Months are still counted, so nobody loses one if it comes back.
- **Home's headline** has five answers and five lines for each weekday (`day_phrases.dart`). A person sees the same pair all day, a different one next week, and not the same as their friends. Visitors get a random pair each launch.
- **Filters:** "What?", "Where?", "When?"; under ₹5,000; difficulty, beginner friendly, women-only, kid friendly and wheelchair friendly appear only once a listing in the city says so. Areas without a listing are hidden.
- **Where** stays our own list of neighbourhoods. Hosts pick one, and we work out "near a station" from the meeting point.
- **Empty pages** use the moving cards from My trips everywhere. New scenes: a post box (messages, notifications), a till (payments) and a stall (hosting). Other icons bob over moving hills.
- **Passport areas open by themselves** with their first quest that can be done all year, and say "Coming soon" until then. An admin can hold one back. The quests for bronze, silver, gold and opening are set in the admin panel. Making a stamp easier gives it at once to people who already have enough, gold reward included.
- **Listings not on the map yet** are offered in the admin panel as one-tap quests. Their pin is filled in only when the listing has a real position.
- **Squads are private.** You start one, add friends (they are told, and can leave), and can be in one at a time, 10 people at most. No nearby or public squads: meeting strangers needs safety rules first.
- **Badges:** bronze is a swinging medal, silver a flipping shield, gold a trophy in turning light. Winning bronze or silver opens a small celebration; gold keeps its own screen.
- **Profile photos** are cropped in the app to a 512 px square, without a new plugin.
- **Friend QR** is a "friend pass" card with your photo in the middle. The code has extra spare data so it still scans.
- **Profile:** Become a host is royal blue with a moving stall.
- **Offers for you** uses smaller cards. Admin > Offers and promo codes sets each code's first and last day, minimum order, uses per person and in total, whether it works with deals, and whether it shows on Home. A code works until 11:59 pm on its last day. The last-minute deals card has its own switch. Both are kept in `app_config.home_offers`; hosts still set the deals themselves.
- **Prices don't mention taxes.** Tax wording comes back with the invoice. Fees and GST in host and admin screens stay.
- **Hosts set the exact meeting spot** with "I'm there now" (needs a reading within 50 m) or by pasting the numbers from Google Maps. No pin on our own map: it has no streets, so it could be 100 m out, and only Mumbai has one. New listings can't be submitted without a spot; live ones can still be edited. A changed spot goes to review, and the reviewer gets a Google Maps link.
- **No spot means the listing holds the city centre.** `MeetingSpot.isSet` is the only test for that: such a listing shows no station, never matches "Near a station", and directions search for the place's name. The real `submit-listing` must make the same checks (`MeetingSpot.check`), and the "near a station" filter must skip them.
- **The meeting point is public** on the listing, before booking. The form used to say otherwise; it now asks hosts to pick a public place.
- **Discount coupons are scratch cards** on Promo codes and Home, until scratched once per person. The foil hides only the offer, never the last day, and "Show it without scratching" is always there. Everyone gets the same coupon: nothing is drawn by chance. Shown openly: codes marked "Bank or card offer" in the admin panel, used codes, Gold rewards and last-minute deals. A code typed at checkout works either way. The backend needs a place for scratched codes per person.
- **"Bank or card offer" only changes how a code looks.** Limiting a code to a bank's cards needs Razorpay Offers, so don't run one before that.
- **Cancelling and changing dates are the host's choice.** The last listing step has a cancellation rule (Flexible, Moderate, Strict or No cancellation) and a "Guests can change their date" switch. Once the time passes, a paid booking can't be cancelled, moved or made smaller: the buttons go, and the server refuses. This replaces half back on Moderate. A booking keeps the rules it was made with, and guests see them before paying.
- **Always possible:** giving up seats that aren't confirmed yet (whoever paid gets it all back), a full refund when the host cancels, and deleting an account (the booking ends without a refund).
- **Log out** is a red outline again. Notifications has a "Mark as read" button instead of the ticks.
- **Tags on photos** are see-through ("Matches your interests", New, seats left, Solo-friendly). Discounts are a coral price tag.
- **Swipe shares the day and the price with the list,** and nothing else: the moods do the rest, and more filters would leave a card or two.
- **Skipped cards stay away for two weeks,** in every mood, also after a restart. Undo forgets the skip. Once every card in a mood is skipped, "Show them again" brings them back. Skips don't change the ranking.
- **Saved demo data starts fresh** (data version 14).
