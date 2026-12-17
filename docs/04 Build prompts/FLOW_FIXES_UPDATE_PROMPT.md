# Prompt for Claude Code: apply the app flow fixes to the Flutter app

Paste this into Claude Code in the Elsewhrr Flutter repo. The app already runs on mock data. This update renames the app to Elsewhrr, adds the logo and 24 screens, and fixes flows found in the 17 Dec review (`APP_FLOW_AUDIT.md`). Follow `DESIGN_SYSTEM.md` and the existing widgets; the design canvas "Elsewhrr app · Gen Z refresh" (row "Flow fixes", screens 72 to 95) is the visual source. Screen images are in `02 Screens/images/` of the project zip; logo files are in `08 Logo/`.

## Rules
1. Keep the guest and host code apart (no cross-imports). Admin pages stay in the web admin.
2. Mock data only for now; add each new mock to the existing mock repositories so the backend can replace them later with the functions named below.
3. Money in paise, shown with Indian grouping (₹1,23,456).
4. Every button must go somewhere or do something. Add a test that walks the router and fails on any route without a screen.
5. Write each change to `DECISIONS.md`. Run `flutter analyze` and the tests after each step.

## Step 1: entry and accounts
- After OTP call the mock of `my_session_state()`: `profile_setup` for new users, `home` for returning users.
- Welcome: add "Look around first" (opens Home signed out). Ask for sign-in only when booking, saving, messaging or joining a squad, then return the user to where they were.
- Profile setup: the "Trip reminders and deals" switch defaults to OFF; send it as `deal_alerts` (marketing is opt-in).

## Step 2: booking
- Experience "Slide to book", Reviews "Book" and Friend profile "Join" open **Pick date** (`PickDate`): dates, times, seats left, deal price, guests 1 to 12, waitlist when full.
- Checkout "Slide to pay" opens **Payment status** (`PaymentStatus`) with states `processing`, `pending` (UPI approval, seats held with a countdown) and `failed` (retry, other method). The booking is confirmed by the backend, never by the app.
- If split pay is on, go to **Waiting for friends** (`SplitWaiting`) until everyone has paid, then Booking confirmed. Add **Friend pays their share** (`FriendPay`) for the invite link.
- Manage booking: "Change date" opens **Change date** (`Reschedule`) using `reschedule_options()`; "Cancel and refund" ends on **Booking cancelled** (`BookingCancelled`). Invoice is a download button.

## Step 3: safety, messages, privacy
- Trip day: SOS opens **Emergency help** (`SosSheet`): "Call 112" uses the phone dialler first; "Send alert" calls `raise_sos()`; share location updates while open; "I'm safe" calls `mark_sos_safe()`. "Go" opens Google Maps directions; "Ravi" opens the guest chat.
- Add **Messages** (`Inbox`) and **Chat with host** (`GuestChat`) for guests; link from Profile (Support section), Trip day and Manage booking. Trip group chats appear in the inbox from 6 pm the evening before.
- Reviews and chats: "Report" opens **Report** with an optional block. Settings: "Blocked people" opens **Blocked people** with unblock.
- Data and privacy rows become buttons (export request, connected accounts).

## Step 4: discovery
- Home header: notifications bell; a search bar under the headline opening Search.
- Add the "Picked for you" row (See all), "Continue your quest" card and "Mystery Saturday" card; "Your December, wrapped" opens Story cards.
- **See all** (`SeeAll`): sort chips, Filters, reason line on cards, one "Sponsored" card at position 3, infinite scroll of 20 using `next_cursor` (see `DISCOVERY_RANKING_ADDENDUM.md`).

## Step 5: host
- Dashboard: "Listings" opens **My listings** (`HostListings`, statuses live, in review, changes asked, draft, paused); "Say thanks" opens **Reviews** (`HostReviews`, reply editable 48 hours).
- New listing flow: step 1 `HostListingBasics` → step 2 (existing AI writer) → step 3 `HostListingPhotos` → step 4 `HostListingPrice` (live "You get per guest" = price − fee − 18% GST on the fee) → submit → Host next steps. Save `draft_step` on every Next.
- Host next steps: step 5 opens **Payout setup** (`HostPayout`), which hands off to Razorpay; never collect bank or PAN numbers in the app. Guide, photo shoot and rules buttons go to FAQ, support chat and terms.
- Calendar: "Cancel this session" opens **Cancel a session** (`HostCancelSession`).
- Earnings: "Download statement" is a download button. Dashboard text: "after fees and GST".

## Step 6: admin web
- One shared admin menu: Overview, Payment issues, Host applications, Listing reviews, Bookings and users, Payouts, Commission and fees, Quests, Home and ranking, Weekend drop broadcast.
- Overview: remove "Payments to verify" (manual UTR matching); show the "Needs attention" tiles.
- Add pages **Payment issues**, **Host applications**, **Payouts** (approve needs a second finance person), **Home and ranking**, **Weekend drop** (no sends between 9 pm and 9 am; only opted-in users).

## Step 7: rename to Elsewhrr and add the logo
- Rename the app everywhere to **Elsewhrr**: app display name (Android `android:label`, iOS `CFBundleDisplayName`), package description, splash text, every string in the app ("Your contacts on Elsewhrr", "Elsewhrr support", "Elsewhrr credits", "Elsewhrr commission", "Elsewhrr team", "Elsewhrr safety team", "Elsewhrr assistant"), deep links `elsewhrr://` and share links on `https://elsewhrr.com`. Search the whole project for the old name (any case) and leave zero hits. Do not change the Android application ID or iOS bundle ID if the app is already on a store; otherwise use `com.elsewhrr.app`.
- Copy the SVGs from `08 Logo` into `assets/brand/` and add `flutter_svg`. Follow `DESIGN_SYSTEM.md` section 2a:
  - Welcome: replace the text headline with `elsewhrr-logo-horizontal.svg` at 58 px tall (semantics label "Elsewhrr").
  - Splash: `elsewhrr-logo-stacked.svg` centred.
  - Admin web sidebar: `elsewhrr-wordmark-white.svg` + "Admin".
  - Story cards: `elsewhrr-wordmark.svg`.
  - Support/team chat avatar: `elsewhrr-icon.svg`.
- App icon: export a 1024 px PNG from `elsewhrr-app-icon.svg` and run `flutter_launcher_icons` (Android adaptive icon background `#A9D4FF`). Favicon for the admin web: `elsewhrr-favicon.svg`.

## Done when
- A search for the old app name returns nothing; the logo shows on Welcome, splash, admin sidebar and story cards; the new app icon appears on device.
- Every route resolves; the router test passes; no `TODO` buttons remain.
- Golden or screenshot tests exist for the 24 new screens.
- The flows in `APP_FLOW_AUDIT.md` sections 1 to 5 can be clicked through end to end on mock data.
