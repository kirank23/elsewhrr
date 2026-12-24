# Legacy full-app build prompt

Historical full-app planning prompt. The current mock implementation uses `Elsewhrr-flutter-mock-build-prompt.md`; follow the code, tests, `DECISIONS.md`, `DESIGN_SYSTEM.md` and the payment addendum for current behaviour. Do not use this file to reopen completed work.

---

You are a senior full-stack engineer. Build **Elsewhrr**, a marketplace app where people in Indian cities discover and book offbeat local experiences (heritage walks, treks, workshops, camping, group events) run by independent hosts. Elsewhrr takes a commission on each booking. The business already runs these experiences offline and has existing customers, so quality and trust matter more than speed.

Design reference: the mockups at https://claude.ai/artifact/GMzYiU3v67A2AXeguWvZjg (ask me for screenshots if you can't open it). Match the layout, spacing and tone; improve anything that is unclear.

## 0. How to work

- Work in **phases** (section 10). At the end of each phase: run all tests, list what you built, list anything you assumed, and **stop for my review**.
- Before writing code for a phase, write a short plan (screens, tables, endpoints, tests) and wait for my OK.
- Never invent API keys, never commit secrets. Use `.env` files and a `.env.example`.
- If something is ambiguous, pick the simplest option that matches the mockups and note it in your summary.
- Do not leave TODOs, commented-out code or placeholder screens in a finished phase.

## 1. Tech stack

- **Mobile app (customers + hosts):** Flutter (latest stable), Dart null-safety, one codebase for iOS and Android. Hosts use the same app; host features appear when the user has the `host` role.
- **State management:** Riverpod. **Routing:** go_router with deep links (`elsewhrr://` and https universal links).
- **Backend:** Supabase (Postgres, Auth, Storage, Edge Functions, Realtime). All business logic that touches money, XP or badges runs in **Edge Functions or Postgres functions**, never only on the client.
- **Admin panel:** Next.js (App Router) + TypeScript + Tailwind + shadcn/ui, deployed on Vercel, using the same Supabase project.
- **Payments:** Razorpay (section 4).
- **Monitoring:** Sentry (app + admin + edge functions), PostHog or Firebase Analytics for product events.
- **Push notifications:** Firebase Cloud Messaging. **WhatsApp messages:** via a WhatsApp Business API provider (behind an interface so it can be swapped).

## 2. Design system

- Font: **Plus Jakarta Sans** (400–800). Bundle it with the app; do not fetch at runtime.
- Colours: ink `#14171F`, muted text `#5B6472`, line `#E6EAF0`, background `#F6F8FB`, sun yellow `#FFC83D`, sun light `#FFF1C7`, link blue `#1F6FD1`, sky light `#E3F0FC`, success `#2E7A55`, danger `#A3261B`.
- Header style: soft sky gradient (`#BCDCF7` → `#E7F2FC`) with a warm yellow glow at the bottom.
- Cards: white, radius 24, shadow `0 6 20 rgba(20,40,80,0.06)`. Buttons: radius 18–24, primary is ink with white text, min height 52.
- Bottom navigation: a floating white pill with 4 icons; the active tab is an ink pill showing icon + label. Customer tabs: Explore, Plan, Passport, Trips. Host tabs: Today, Listings, Earnings, Profile.
- Put every colour, radius, spacing and text style in a single `theme/` folder as tokens. No hard-coded colours in widgets.
- Every text pair must meet WCAG AA contrast (4.5:1 for body text). Every tap target is at least 44×44.

## 3. Authentication

- **Customers and hosts: phone number + OTP** (the default for Indian users). Use Supabase Auth phone login with an Indian SMS provider (MSG91 or similar) through Supabase's custom SMS hook. Offer **WhatsApp OTP** as the first choice with SMS as fallback.
- Also offer **Sign in with Google**, and **Sign in with Apple on iOS** (required by App Store rules when offering other social logins).
- OTP screen: auto-read the SMS code on Android (SMS Retriever API), 30-second resend timer, max 5 attempts then a 10-minute cool-down, clear error messages.
- After first login: a 2-step profile (name, city). No email required.
- **Hosts:** same login. "Become a host" creates a `host_application`. The `host` role is granted only when an admin approves it. Bank/KYC details are collected by Razorpay during linked-account onboarding; **never store bank account numbers, PAN or Aadhaar in our database.**
- **Admins:** separate login on the admin panel with email + password + **TOTP two-factor**, role `admin` checked server-side on every request.
- Store tokens in secure storage (Keychain / Keystore). Refresh sessions silently; on expiry, return the user to the screen they were on after login.
- Enable **Row Level Security on every table**. Write tests proving a customer cannot read another customer's bookings and a host cannot read another host's earnings.

## 4. Payments (Razorpay)

- Use **Razorpay Standard Checkout** (UPI intent apps, UPI QR, cards, netbanking, wallets) with the **Orders API**:
  1. App calls an Edge Function `create-order` with the booking draft.
  2. The function re-calculates the price on the server (never trust client prices), holds the seats for 15 minutes, creates a Razorpay order and returns the order id.
  3. App opens Razorpay checkout.
  4. App sends the result to `verify-payment`, which checks the signature.
  5. **The Razorpay webhook (`payment.captured`, `payment.failed`, `refund.processed`, `transfer.processed`) is the source of truth.** Booking status changes only from verified webhook events. Make every webhook handler idempotent (store processed event ids).
- **Host payouts with Razorpay Route:** each approved host gets a Linked Account. Create transfers on the order for the host's share (price minus commission), **on hold until the experience is completed** (host QR check-in + 24 hours), then release. Commission stays in Elsewhrr's account automatically. Commission rate is per host (default 18%, Star Hosts 15%) and stored in the database.
- **Split with friends:** the organiser picks guests; each friend gets their own Razorpay Payment Link for their share (sent by WhatsApp/SMS). Seats are held for 2 hours. When all shares are paid the booking confirms. If time runs out, the organiser can pay the rest or the unpaid seats are released and those friends are refunded automatically.
- **Refunds:** follow the experience's cancellation policy (default: free up to 24 hours before). Refunds and transfer reversals go through the Razorpay API, with the status shown to the user.
- **Pilot fallback:** keep a feature flag for manual UPI QR + UTR entry with an admin verification queue (already in the mockups), for use only until Razorpay is live.
- Generate a GST-ready invoice PDF per booking. Admin can export bookings, commission and payouts as CSV for the accountant.
- Test everything in Razorpay **test mode** first, including failures, late webhooks, double taps and app kills mid-payment.

## 5. Features

### Customer
- **Home:** city picker, search with voice input, category chips, "Plan my weekend" entry, "This weekend" picks, current quest progress, "Join a group" events.
- **Plan my weekend (AI):** four editable tiles (Who, When, Budget, Vibe) plus optional free text or voice. An Edge Function calls an LLM with **only real, available slots from the database** and returns 3 ranked plans with reasons. Never show an experience that has no open slot. Consider the weather forecast.
- **Experience details:** photo gallery, host card, quick facts, date strip + slot picker, waitlist when full, packing list, cancellation policy, which quest it counts toward, sticky book bar.
- **Checkout:** guest count, split with friends, quest discounts applied automatically, Razorpay payment.
- **Trips:** upcoming and past bookings; trip-day screen with meeting point (opens Google/Apple Maps), timeline, packing checklist, group chat link, call host, SOS button (calls 112 and shares live location with emergency contacts).
- **Reminders:** day-before packing reminder, 2 hours before, and a post-trip review prompt.
- Wishlist, reviews with photos, referral codes (₹200 / ₹200, credited only after the friend's first completed experience).

### Host
- Next-steps onboarding checklist (account → ID → first listing → trial visit → payout setup → live).
- Dashboard: earnings after commission, next payout, quick actions, next session with guest notes, QR check-in scanner, reviews to reply to, AI pricing/slot tips.
- AI listing writer: host types or speaks rough notes and gets an editable title, description, inclusions and tags. Flag missing info (what to bring, cancellation policy).
- Slots calendar, guest list, messages, payouts history.

### Listing review (admin approval)
- A listing is visible to customers only when `status = live`. Approval publishes it instantly.
- Review levels, decided automatically on submit:
  - **New host, first listing:** full review + trial visit (part of host onboarding). Target 2–5 days.
  - **New listing from an approved host:** quick review. Target under 12 hours.
  - **Big edit** (meeting point/location, category, duration, difficulty, safety-related text or route): goes back to quick review; **the last approved version stays live** until the edit is approved. Store listing versions (`experience_versions`) so the live version and the pending version both exist.
  - **Small edit** (typos, photos order, description wording, adding slots): live instantly, added to a "recently changed" list for admins.
  - **Star Hosts:** new listings and edits go live instantly; a random sample (e.g. 1 in 5) goes to "spot checks".
- **AI pre-check** on every submission (Edge Function): flags missing info (what to bring, cancellation policy, meeting point), low-quality or mismatched photos, price more than 35% above or below similar listings in the same city and category, and safety words (river crossing, cliff, night trek, alcohol, swimming). Results are stored with the review and shown to the admin as a short checklist. The AI only flags; it never approves or rejects.
- Admin review screen: queue sorted by waiting time, filters (new / big edit / spot check), anything waiting over 8 hours is highlighted, one-click approve, "ask for changes" (sends the selected flags to the host as a checklist), reject with reason. Every decision is written to `admin_audit_log`.
- Host sees the status on the listing ("In review · usually under 12 hours") and gets a WhatsApp/push message on approval or when changes are needed.

### Last-minute deals (filling unsold seats)
- Hosts can discount **specific slots** (not the whole listing) from the dashboard: "Fill empty seats" → pick slots → pick 10/20/30/40% → see customer price and their earnings per seat → start.
- Rules (enforced on the server, values stored in `app_config` so they can change):
  - Only for slots starting within the next **72 hours**.
  - Maximum **40%** off, and never below the category's minimum price.
  - The crossed-out price must be the listing's **normal price for the past 30 days** (store price history). Reject a deal if the price was raised in the last 30 days.
  - No admin review needed for deals within these rules.
  - If a listing has deals on more than 50% of its slots in a month, flag it to admins.
- Commission is calculated on the price the customer actually pays. Support an optional lower commission on deals per host (e.g. for Star Hosts).
- Customer side: a "Last-minute deals" section (Tonight / Tomorrow / This weekend), deal badge and crossed-out price on cards, and a push/WhatsApp alert to users who wishlisted that experience (max 1 deal alert per user per day). Deals count toward quests and badges like normal bookings.
- Label deals honestly: no fake countdowns or invented "only X left" numbers; seats left must be the real number.
- Price is always recalculated on the server at checkout; if a deal ended while the customer was paying, honour it if the order was created before it ended.

### Account, profile and settings
- **Welcome → Login (phone + WhatsApp/SMS OTP, Google, Apple) → OTP → Profile setup** (name, city, interests, notification and location permission primers shown before the system prompts).
- **Profile tab** (opened from the avatar on Home): level, badges, friends count; quick tiles (Friends, Invite, Wishlist, Payments); Emergency contacts; Notifications; Account and privacy; Language and city; Become a host / Switch to host mode; Help and support; Terms; Privacy policy; Log out; app version.
- **Edit profile:** photo, name, unique **username** (used for friend search), about, verified phone (change requires OTP), optional email for invoices, interests.
- **Account and privacy:** notification toggles per type (trip reminders, deals, friend activity, WhatsApp offers), privacy toggles (leaderboards, friends can see badges/trips, findable by phone), blocked people, language, home city, **Download my data**, **Delete account**, log out.
- **Delete account** (required by App Store and Play Store): shows what is deleted; requires cancelling or auto-cancelling upcoming bookings with refunds per policy; credits are forfeited; invoices/payment records retained only as long as the law requires (confirm the period with the accountant/lawyer); confirm with OTP; deletion completes after a grace period during which logging in cancels it. Create a `deletion_requests` row and process it with a scheduled job; anonymise reviews rather than breaking booking history.
- **Help and support:** searchable FAQs (managed from admin), help for the latest booking, chat/WhatsApp/email, **Report a safety issue** (high-priority ticket to admin).
- **Legal:** Terms, Privacy, Cancellations, Community rules, rendered from admin-managed content with a "last updated" date. Record which version each user accepted.
- **Emergency contacts:** up to 3; used by SOS; optional automatic sharing of trip plans.

### Help center, FAQs and support chat
- **Help center:** search, help for the latest booking, topic grid (bookings and refunds, payments/promos/credits, quests, safety, account and privacy, hosting), popular questions, chat entry, report a safety issue.
- **FAQ articles:** managed in admin (`faq_articles` with topic, body, last updated, related articles), "Was this helpful?" votes stored, deep links to the right action (e.g. "Cancel a booking").
- **Support chat:** starts with an assistant that offers topic chips and booking pickers and answers from FAQs + the user's own booking/refund data (server-side only). Hands off to a human agent ("Priya from support joined") on request, low confidence or anything about safety or money disputes. Support agents work from an admin inbox. Users can attach screenshots. Store as `support_tickets` + `messages`.

### Reviews
- **Experience reviews screen:** average rating, star distribution, top tags with counts, filters (most recent, with photos, solo travellers), review cards with host replies, "helpful" votes, report. Only guests who checked in can review. Hosts can reply once per review.
- **My reviews:** reviews waiting to be written + reviews written (editable for 30 days).

### Data and privacy
- Plain-language summary of what is stored, phone permission status with links to system settings (location, contacts, camera, notifications), consent toggles (personalised recommendations, analytics, marketing) stored with timestamps in `consents`, connected accounts (Google, Apple), **download my data** (async export emailed), privacy policy, delete account.

### Language and currency
- **Language:** English first; architecture ready for Hindi, Marathi, Gujarati, Kannada, Tamil, Bengali via ARB translation files. Host-written content shows a "Translate" option.
- **Currency:** display-only conversion (USD, EUR, GBP, AED, SGD) using a daily exchange rate cached on the server; **all charges are in INR** and the UI must say so wherever a converted price appears.

### Promo codes, credits and saved payment methods
- **Promo codes:** enter a code or pick from available ones; types: fixed amount, percentage with a cap, first booking only, minimum order, group size, city/category limits, per-user and total usage limits, start/end dates. **One promo per booking**; quest rewards appear as auto-applied promos. Validate only on the server at order creation; return a clear reason when a code fails. Tables: `promo_codes`, `promo_redemptions`.
- **Credits:** a wallet ledger (`credit_ledger`: amount, reason, source, expires_at). Sources: referrals, host-cancellation goodwill, prizes. Credits are applied automatically at checkout (user can turn off), used oldest-expiring first, can't be withdrawn, and return to the wallet when a booking paid with them is cancelled. Show expiring credits.
- **Saved payment methods:** UPI apps/IDs and cards saved **only as Razorpay tokens** (as RBI card-on-file rules require); we store the token reference, brand, last 4 digits and expiry, never full card numbers. Default method, remove method. Checkout shows the default method with "Change".
- **Checkout** shows: applied promo (change), payment method (change), use credits toggle, then "Pay ₹X with <method>".

### Pricing engine (one server function, used by checkout, refunds, invoices and tests)
All amounts in integer paise. Run these steps in this exact order:
1. **Seat price** = the slot's deal price if a last-minute deal is active, else the listing price.
2. **Subtotal** = seat price × guests.
3. **Promo** (max one per booking). Check eligibility first: dates, first-booking-only, minimum order (against the subtotal), guest count, city/category, per-user and total usage limits, and `stacks_with_deals` (default false, so promos don't apply to deal-priced slots unless the promo allows it).
   - Percentage: `discount = min(floor_to_rupee(subtotal × pct), cap)`
   - Fixed: `discount = min(amount, subtotal)`
4. **Total** = subtotal − promo discount.
5. **Split shares** (if split pay): `share = floor_to_rupee(total ÷ payers)`; every friend pays `share`; the organiser pays `total − share × (payers − 1)` so shares always add up to the total.
6. **Credits** apply only to the paying user's own share: `credits_used = min(balance, their_share)`, oldest-expiring first. A share reduced to ₹0 skips the payment gateway.
7. **Host payout** depends on who funds the promo (`promo_codes.funded_by`):
   - `platform` (default; quest rewards, welcome offers, credits): commission and host share are calculated on the **subtotal**, so the host is not affected and Elsewhrr absorbs the discount.
   - `host` (host opted into a campaign): commission and host share are calculated on the **total** actually paid.
   - `commission_rate` comes from the commission rules (see "Commission and fees"); `commission = round(base × commission_rate)`, `host_share = base − commission`.
   - Credits are always platform-funded.
8. **Guardrails:** each platform-funded campaign has a budget; alert admins when a booking's platform-funded discount + credits exceed its commission (Elsewhrr loses money on that booking) and report it in analytics.
9. **Refunds:** each payer gets back what they paid in cash; credits go back to the wallet; the promo is restored if still valid. On a partial cancellation (some guests), re-run steps 2–5 on the new guest count; if the promo no longer qualifies (e.g. minimum order), the lost discount is taken from the refund, and the screen shows this before the user confirms.
10. Prices shown to customers include taxes; how GST applies to commission and to host services must be confirmed with the accountant before launch.

Worked example to use as a test case: 4 guests × ₹899 = ₹3,596; MONSOON20 (20%, cap ₹750) = −₹719; total ₹2,877; split = three friends ₹719, organiser ₹720. Platform-funded: commission ₹647, host ₹2,949, Elsewhrr nets −₹72 before gateway fees. Host-funded: commission ₹518, host ₹2,359. Deal example: 4 × ₹629 = ₹2,516, no promo stacking, commission ₹453, host ₹2,063.

### Commission and fees (admin-controlled)
- Nothing about commission is hard-coded. All rates live in tables and are edited from the **admin "Commission and fees" page**:
  - **Default rate** (e.g. 18%), **Star Host rate** (e.g. 15%), **last-minute deal rate** (default: same as the host's rate, or a set %).
  - **Category rates** (e.g. treks 15%, workshops 20%, venues 12%).
  - **Special host rates** with reason, start date and optional end date (e.g. "10% launch offer for 3 months").
  - Toggles: **who pays payment gateway fees** (Elsewhrr or host) and **notify hosts before increases**, with a notice period stored in `app_config` to match the host agreement.
- **Priority when working out a booking's rate:** active special host rate → Star Host rate (if the host currently has Star Host status) → category rate → default rate. If a deal rate is set, it applies to deal-priced slots instead.
- **Effective dates:** every change is saved as a new version with `effective_from`; nothing edits an old rate. Changes apply only to bookings created on or after that time. The pricing engine stores the **exact rate, which rule it came from and the rate version** on each booking (`bookings.commission_rate_bps`, `commission_rule`, `commission_version_id`), so payouts, refunds and invoices for old bookings never change.
- **Scheduled changes** show as a banner with view and cancel actions until they take effect. Increases can't take effect sooner than the notice period.
- **Host notices:** when a change affecting a host is scheduled, send WhatsApp + in-app notifications, and show it on the host's Commission screen. Record that the host was notified.
- **"Check a booking" tool** in admin: pick a host and amount, see the rate used, which rule it came from, commission and host share.
- **Change history** with who, what, old → new, and effective date (written to `admin_audit_log`). Only users with an `admin_finance` role can change rates; others see the page read-only.
- **Host app – Commission and fees screen** (linked from Earnings): current rate and where it comes from, any scheduled change, an example booking breakdown, who pays gateway fees, how promos are funded, the path to the lower Star Host rate, deal rate, link to the host agreement, and rate history.

### Friends and social graph
- Friends list with tabs (Friends / Requests), search, accept/ignore requests.
- **Add friends:** search by name or @username, from contacts (send only hashed phone numbers to the server to match; never store the user's contact list), scan QR, my QR, "people you went with" suggestions.
- **Invite:** referral code + share sheet (WhatsApp, Instagram, copy link), invite status list (invited → joined → completed first trip → credit earned), reminders (max 1 per invite).
- **Friend's profile:** respects their privacy settings; add/remove friend, plan something together, badges, upcoming public trips, block and report.
- Friend activity feeds into notifications and squads. Blocking hides both users from each other everywhere.

### Notifications inbox
- In-app inbox with filters (All, Trips, Friends, Deals), unread dots, deep links to the right screen. Every push/WhatsApp message also creates an inbox item. Settings gear opens notification preferences.

### Booking lifecycle (additions)
- **Search results + Filters sheet:** when, price range, duration, difficulty, only available seats, beginner-friendly, good for solo; sort; active filter chips.
- **Booking confirmed** screen: add to calendar, bring a friend, what's next.
- **My trips:** Upcoming / Past / Cancelled; pending friend payments with hold timer; "rate it" prompt after trips.
- **Manage booking:** price breakdown, guests, change date (if host allows), invoice, message host, help, **cancel with exact refund amount** per policy.
- **Write a review:** stars, tags, text, photos, name visibility; +XP once per booking.
- **Wishlist** with new-date and deal alerts. **Payments and invoices** with credits balance and invoice downloads.

### Host tools (additions)
- **Become a host** application form → Host next steps.
- **Calendar and slots:** week strip, slots per day with seats booked, add slot, repeat weekly, block a day, link to deals.
- **Guest check-in:** QR scanner, guest list with notes, manual check-in fallback, no-show marking after 30 minutes.
- **Earnings and payouts:** next payout, on-hold amount, paid this month, payout history, refunds deducted, statement download.
- **Messages:** inbox per booking + chat thread with quick replies (send meeting point, running late). Phone numbers stay hidden; flag messages that share phone numbers or ask for off-platform payment.

### App-wide states
- Loading (shimmer skeleton per screen), empty states, offline banner with cached content, error with retry, **force update / maintenance** screen driven by `app_config`.

### Admin (web)
- **Bookings and users:** search by booking ID, phone or name; refund requests outside policy; account deletion requests; safety and user reports.
- Overview KPIs, payment verification queue (pilot only), host applications with checklist, payouts, listings moderation, bookings, refunds, weekly "weekend drop" broadcast, analytics.
- **Quest builder:** name, city, dates, pick experiences (suggested by matching city + theme tags), rule ("any 3 of 4" / "all"), reward, badge category + tier, live badge preview.

## 6. Gamification and trivia

Rule for everything here: **XP and badges come from verified real-world actions** (host QR check-in), plus small, capped amounts from trivia. Nothing rewards simply opening the app. No fake scarcity or countdown pressure.

- **Badges:** hexagon game-style badges (see the "Quest badge system" board). Rendered as one parametric widget: `Badge(category, tier, city, state, progress)`. Categories: monsoon, food, heritage, trek, social. Tiers: bronze, silver, gold. States: locked, in progress (colour fills from the bottom like water), earned. Hidden badges show "???" until earned. Seasonal badges can only be earned within their dates.
- **City quests:** a collection of 3–6 experiences in one city with a rule and reward, built in the admin quest builder. Progress updates when a check-in is recorded.
- **Celebration screen:** when a badge is earned or a level goes up, show a full-screen celebration: badge scales in with a bounce, confetti (Lottie or Rive), XP counter animates, haptic feedback, "Share to Instagram" (generates a story image of the badge) and "Keep exploring".
- **Explorer levels:** Newbie → Wanderer → Explorer → Local Legend → City Insider with real perks (store perks in a table so they can change without an app update).
- **Monthly streak:** one completed experience per calendar month. One free "freeze" per year.
- **Neighbourhood map:** stylised map of the city's neighbourhoods (data-driven polygons or tiles). Explored = green, suggested next = yellow dashed. A suggestion card links to an experience in the next neighbourhood.
- **Squads:** up to 8 friends, squad quests ("3 group outings this month"), everyone gets the badge + reward.
- **Leaderboard:** friends and neighbourhood only, monthly reset. No global ranking.
- **Mystery experience:** a bookable product with clues; revealed at a set time the night before; free swap before a cut-off.
- **Trip trivia:** 3 questions unlocked the day before an experience, written by hosts/admin per experience. Instant right/wrong feedback, short explanation, small XP, capped per day.
- **Guess the place:** weekly game, blurred image that sharpens with each clue, fewer XP per clue used, small credit prize. Server-side answer checking with fuzzy matching.
- **Story cards + local phrase:** unlocked after check-in; collected in the passport; phrase has audio.
- **Great Guest badge:** hosts can give it after a session.
- **Star Host (hosts):** criteria (rating ≥ 4.8, < 2% cancellations, replies < 2 hours, 50 guests), shown as progress, with lower commission and ranking boost when achieved.

## 7. Quality requirements (must pass for every screen)

### Loading, empty, error, offline
- Every screen that loads data has **four states: loading, loaded, empty, error**, and handles **offline**.
- **Loading = shimmer skeletons** that match the real layout (same card sizes and positions), not spinners. Use one reusable `Skeleton` widget set with a single shimmer animation (1.2 s loop, left to right, respects reduce-motion by showing a static grey). Show skeletons for at least 300 ms to avoid flicker, and switch to content with a 200 ms fade.
- Spinners only inside buttons while an action runs; the button is disabled during the action to prevent double taps.
- Empty states: friendly message + one clear action (e.g. "No trips yet · Find something this weekend").
- Errors: human message + Retry. Never show raw error text or stack traces.
- Offline: banner at top, cached data still visible (cache the last home feed, trips and passport), actions queue or explain they need internet.
- Pull-to-refresh on lists; infinite scroll with a skeleton row at the end.
- Images: cached, blur-up placeholders, fixed aspect ratios so layout never jumps.

### Animation
- Standard durations: 150 ms (taps), 250 ms (state changes), 350 ms (page transitions). Curves: easeOutCubic in, easeInCubic out.
- Shared-element (Hero) transition from experience card image to details page.
- Animate progress bars, badge fills, XP counters and tab changes. Buttons scale to 0.97 on press.
- Respect the system "reduce motion" setting everywhere (`MediaQuery.disableAnimations`).
- Keep 60 fps on a mid-range Android phone; profile the celebration and map screens.

### Screen sizes and devices
- Support phones from **320 to 430 dp wide**, tablets (600–1024 dp, two-column layouts on list/detail screens), landscape, and foldables.
- Use `LayoutBuilder` breakpoints (compact < 600, medium 600–840, expanded > 840). No fixed heights on anything containing text.
- Must work with **system text size up to 130%** without overflow or clipping.
- Respect safe areas, notches, the iOS home indicator and Android gesture bar. The floating bottom nav must never cover content (add bottom padding to scroll views).
- Test matrix (emulators/simulators + golden tests): iPhone SE (3rd gen), iPhone 15, iPhone 15 Pro Max, Pixel 4a, a 360×640 Android, Samsung Galaxy S23, iPad 10th gen, Galaxy Z Fold (folded and unfolded).

### Accessibility
- Screen reader labels on every icon button and image. Logical focus order. Contrast AA. Badges have text alternatives describing state.

### Testing ("bug free" means proven by tests)
- **Unit tests:** commission rule priority (every combination of host / Star Host / category / default / deal), effective-date boundaries (a booking one second before vs after a change), old bookings unchanged after a rate change, the pricing engine worked example in section 5 (exact rupee results), split rounding for 2–8 payers, partial cancellations, promo validation (every rule and failure reason), credit ledger (expiry order, refunds returning credits, never negative), currency display conversion, pricing, commission, split shares (rounding must always add up to the total), refunds, deal rules (72-hour window, max discount, 30-day reference price, deal ending mid-payment), review-level decisions for each edit type, XP rules, streak rules, quest progress, level thresholds.
- **Widget tests:** each screen in loading, loaded, empty, error and offline states.
- **Golden tests:** key screens at 3 phone sizes + 1 tablet size, at 100% and 130% text scale.
- **Integration tests:** sign up → browse → book → pay (Razorpay test mode) → check-in → badge earned → celebration.
- **Backend tests:** RLS policies, webhook idempotency, double-payment protection, seat-hold expiry, concurrent bookings for the last seat.
- **CI (GitHub Actions):** analyze/lint (strict), format check, all tests, build Android + iOS. A phase is not done unless CI is green.
- Sentry with source maps/dSYMs; no unhandled exceptions in a 10-minute manual test of each phase.

### Security and privacy
- RLS on every table; service role key only in Edge Functions.
- Validate every input server-side. Rate-limit OTP, guesses, trivia and AI endpoints.
- No sensitive personal data (bank, PAN, Aadhaar, card numbers) stored by us.
- Privacy policy + account deletion inside the app (App Store and Play Store requirement).

## 8. Data model (starting point; refine in your plan)

`profiles`, `user_roles`, `cities`, `neighbourhoods`, `hosts`, `host_applications`, `experiences`, `experience_versions`, `listing_reviews`, `experience_photos`, `slots`, `slot_discounts`, `price_history`, `bookings`, `booking_guests`, `payment_shares`, `payments`, `refunds`, `payouts`, `reviews`, `wishlists`, `waitlist`, `quests`, `quest_items`, `user_quest_progress`, `badges`, `user_badges`, `xp_events`, `levels`, `level_perks`, `streaks`, `user_neighbourhoods`, `squads`, `squad_members`, `trivia_questions`, `trivia_attempts`, `guess_games`, `guess_attempts`, `story_cards`, `user_story_cards`, `phrases`, `great_guest_awards`, `star_host_progress`, `referrals`, `notifications`, `notification_preferences`, `devices` (push tokens), `friendships`, `friend_requests`, `blocks`, `reports`, `emergency_contacts`, `conversations`, `messages`, `support_tickets`, `faq_articles`, `faq_votes`, `review_votes`, `consents`, `data_export_requests`, `promo_codes`, `promo_redemptions`, `credit_ledger`, `payment_methods` (Razorpay token references only), `exchange_rates`, `commission_rules` (scope: default / star_host / deal / category / host, rate_bps, reason, effective_from, effective_to, version, created_by), `commission_notices`, `legal_documents`, `legal_acceptances`, `deletion_requests`, `webhook_events`, `feature_flags`, `app_config`.

Money is stored as **integer paise**, never floats. All timestamps in UTC, displayed in the user's time zone (default Asia/Kolkata).

## 9. Screen inventory (build all of these; keep names identical in code, analytics and tests)

**Account:** Welcome · Login · OTP · Profile setup · Profile · Edit profile · Account settings · Data and privacy · Language · Currency · Delete account · Terms and policies · Emergency contacts
**Help:** Help center · FAQ article · Support chat
**Money:** Payment methods · Promo codes · Credits · Payments and invoices
**Reviews:** Experience reviews · My reviews
**Discover and book:** Home · Search results · Filters · Plan my weekend · Experience details · Checkout (split pay) · Booking confirmed · Last-minute deals · Mystery experience
**Trips:** My trips · Trip day · Manage or cancel booking · Write a review · Trip trivia · Story cards
**Social:** Friends · Add friends · Invite · Friend's profile · Squad and leaderboard · Notifications
**Passport and games:** Passport (quests) · Badge celebration · Levels and streak · Neighbourhood map · Guess the place · Wishlist · Payments and invoices
**Host:** Become a host · Host next steps · Host dashboard · AI listing writer · Calendar and slots · Fill empty seats · Guest check-in · Earnings and payouts · Commission and fees · Messages · Chat thread · Star Host
**Admin (web):** Overview · Payments to verify · Host applications · Listing reviews · Quest builder · Payouts · Commission and fees · Bookings and users · Broadcast · Analytics
**States (every data screen):** Loading (shimmer) · Empty · Offline · Error · Force update / maintenance

Before starting a phase, list which of these screens it covers and check every navigation link between them works (no dead ends; every screen has a way back).

## 10. Phases

1. **Foundation:** project setup, theme tokens, skeleton/empty/error/offline components, force update, navigation, auth (all methods), profile, edit profile, account settings, data and privacy, language, currency display, delete account, legal pages, help center + FAQs + support chat, emergency contacts, notifications inbox, CI, Sentry.
2. **Core marketplace:** cities, experiences, slots, home, search, details, wishlist, host onboarding + next steps, host listing (with AI writer), listing versions, review levels, AI pre-check, admin listing reviews + host approvals, search results + filters, wishlist, become a host, host calendar and slots.
3. **Booking and payments:** checkout, Razorpay orders + webhooks, split with friends, refunds, Route linked accounts and transfers, trips, trip day, QR check-in, reminders, last-minute deals (host "Fill empty seats", customer deals section, price history, wishlist alerts), commission rules engine + admin Commission and fees page + host Commission screen, promo codes, credits wallet, saved payment methods (Razorpay tokens), booking confirmed, my trips, manage/cancel booking, reviews (write, experience reviews, my reviews, host replies), payments and invoices, host guest check-in, host earnings and payouts, admin payments/payouts/exports, admin bookings and users.
4. **AI planner:** Plan my weekend with real availability and weather.
5. **Quests and badges:** badge widget, quest builder, progress, celebration screen, levels, streaks, passport.
6. **Social and trivia:** friends, add friends (contacts, QR, username), invites and referrals, friend profiles, blocking and reports, host–guest messaging, squads, leaderboard, neighbourhood map, mystery experience, trip trivia, guess the place, story cards, phrases, Great Guest, Star Host.
7. **Hardening:** full device matrix, performance profiling, accessibility pass, store listings, privacy policy, release builds.

At the end of each phase, give me: what was built, how to run it, test results, screenshots on a small phone and a large phone, and open questions.
