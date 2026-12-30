# Elsewhrr · Design system (current)

Source of truth for the app's look and feel. The base design canvas "Elsewhrr app · Gen Z refresh" contains 71 screens; the flow-fix work added screens 72–95, and the repository now contains 96 screen previews. Use this file for rules and the previews for layout reference.

How this file relates to the build prompt (`Elsewhrr-flutter-mock-build-prompt.md`):
- It **replaces section 3 (Design system)** of the build prompt, and the font line in section 1 (Plus Jakarta Sans is no longer used).
- It **overrides the visual details** of section 4 (shared components) and the badge and animation bullets of section 12. Component names, behaviour and the `AsyncView` rules in section 4 stay as written.
- It **replaces the mockup link** at the top of the build prompt. Use the Gen Z refresh canvas above, not the older mockups.
- **Everything else in the build prompt stands**: tech stack, folder structure, Postgres schema and models, mock layer, business rules, tests, milestones, Demo controls.
- `DECISIONS.md` (capital letters) stays your running log of choices you make while building, exactly as the build prompt says. This file is a spec, not that log; never write your log entries here.

When this file and the canvas disagree, this file wins. When this file and the build prompt disagree on anything visual, this file wins. Note every such conflict in `DECISIONS.md`.

How to use this file:
- Read it fully before touching any UI code.
- Build the tokens and shared widgets (sections 2–4) first, then restyle screens (section 6).
- Never hard-code a colour, font size, radius or shadow in a screen. Use the tokens.

---

## 1. Design direction

| # | Decision | Why |
|---|----------|-----|
| D-01 | Light, bright, playful. Sky-blue gradient headers, marigold accents, ink (near-black) text and outlines. | Our users are 18–30 in Mumbai. It should feel like a weekend, not a bank. |
| D-02 | "Sticker" language: small tilted labels with a hard ink shadow. | Gives personality without heavy illustration work. |
| D-03 | Chunky outlines: important cards and buttons get a 2px ink border plus a hard 3–4px ink drop shadow (no blur). | Tactile, "pressable" feel; sets us apart from BookMyShow and District. |
| D-04 | One highlighted word per headline, set on a marigold block and tilted −2°. | Signature brand move. Use it once per screen, not more. |
| D-05 | Photos and videos are tall vertical cards (roughly 3:4 or 9:16) with a dark gradient at the bottom for text. | Matches how this audience browses (Reels and Stories). |
| D-06 | Consumer app and host app share the system. Host mode is marked by a dark ink nav bar instead of a white one. | Hosts can tell which mode they're in at a glance. |
| D-07 | Admin web screens keep the existing desktop layout with the new colours and fonts, a marigold highlighted page title and a marigold pill for the active sidebar item. | Admin is internal; consistency is enough. |
| D-08 | No fake urgency. "Seats left" and "% off" only show real data. Crossed-out prices are the usual price over the last 30 days. | Trust, and consumer-protection rules. |
| D-09 | No other company's logos in the UI (no Apple, Google, Razorpay or bank logos). Use text labels. A plain "G" letter for Google sign-in is fine. | Brand and legal safety. |
| D-10 | Never display or store full card numbers, PAN, Aadhaar or bank account numbers. Cards show "Visa •••• 4417" only. | Security and RBI tokenisation rules. |

---

## 2. Design tokens

Put these in `lib/theme/` (the build prompt's theme folder) and expose them through a `ThemeExtension` called `AppTokens`. These values replace the colours in the build prompt's section 3 (for example ink `#14171F` becomes `#0E1726`, sun `#FFC83D` becomes `#FFC233`).

### 2.1 Colours

| Token | Hex | Use |
|-------|-----|-----|
| `ink` | `#0E1726` | Main text, outlines, hard shadows, primary buttons, host nav |
| `inkSoft` | `#33415A` | Secondary text on light backgrounds |
| `muted` | `#556070` | Captions, meta text, inactive icons |
| `line` | `#D9E0EA` | Decoration only: quiet card and input edges |
| `outlineQuiet` | `#8391A6` | Edge of an unselected chip: 3.2:1 on white, so it is easy to see |
| `divider` | `#EEF1F6` | List row dividers |
| `track` | `#E4E9F1` | Progress bar tracks, switch "off", skeletons |
| `bg` | `#F3F6FB` | Default page background |
| `surface` | `#FFFFFF` | Cards, inputs |
| `sun` (marigold) | `#FFC233` | Highlights, selected chips, stickers, primary CTA on light pages |
| `sunLight` | `#FFF2C9` | Soft marigold panels |
| `sunGlow` | `#FFDF8A` | Glow at the bottom of the sky header |
| `sky` | `#A9D4FF` | Header gradient top, secondary stickers |
| `skyLight` | `#EEF6FF` | Header gradient bottom |
| `royal` | `#2563EB` | Text links, a few accents |
| `coral` | `#FF6B3D` | Deals, "% off" stickers, unread dots, warm CTAs |
| `green` | `#15803D` | Success, "checked in", money you receive |
| `greenLight` | `#DCFCE7` | Success panels and tags |
| `greenText` | `#14532D` | Text on `greenLight` |
| `violet` | `#7C3AED` | "Write it for me" and mystery. Plan my weekend uses `sun` |
| `violetLight` | `#EDE9FE` | Soft violet tags |
| `danger` | `#B42318` | Delete, SOS, refunds deducted |
| `dangerLight` | `#FEE4E2` | Soft danger panels |

Tag pairs (background / text): green `#DCFCE7 / #14532D`, violet `#EDE9FE / #4C1D95`, danger `#FEE4E2 / #B42318`.

Contrast rule: text on `sun`, `sky`, `coral`, `sunLight` or `greenLight` is always `ink`. Text on `ink`, `green`, `violet` or `danger` is white (or `sun` on `ink`).

### 2.2 Sky header background

Used at the top of most screens.

```
linear gradient, top → bottom: sky (#A9D4FF) → skyLight (#EEF6FF)
plus a radial glow on top: centre at 50% / 100%, ellipse 120% × 70%, sunGlow (#FFDF8A) fading to transparent by 60%
```

In Flutter, stack a `LinearGradient` container with a `RadialGradient` container (`center: Alignment(0, 1)`, `radius: 0.9`, colours `[sunGlow, sunGlow.withOpacity(0)]`, stops `[0, 0.6]`).

### 2.3 Typography

Package: `google_fonts`. Bundle the font files for release builds (do not rely on runtime fetching).

| Role | Font | Weight | Size / line height | Letter spacing |
|------|------|--------|--------------------|----------------|
| Display (big numbers, hero) | Bricolage Grotesque | 800 | 44–58 / 0.95–1.0 | −2% |
| H1 (screen title) | Bricolage Grotesque | 800 | 28 / 1.1 | −2% |
| H2 (card title) | Bricolage Grotesque | 800 | 18 / 1.1 | −2% |
| H3 (section title) | Bricolage Grotesque | 800 | 20 / 1.2 | −2% |
| Ticket title | Bricolage Grotesque | 800 | 16 / 1.2 | −2% |
| List title | DM Sans | 700 | 15 / 1.3 | 0 |
| Body | DM Sans | 400–500 | 15 / 1.5 | 0 |
| Caption, facts | DM Sans | 400–600 | 13 / 1.4 (map credit 10) | 0 |
| Status tag | DM Sans | 800 | 12 | 0 |
| Kicker (overline) | DM Sans | 800 | 11, uppercase | +12% |
| Sticker text | DM Sans | 800 | 10, uppercase | +6% |
| Button | DM Sans | 800 | 14, or 16 on the tall main button | 0 |

Prices and amounts use Bricolage Grotesque 800. Rupee amounts use Indian grouping (`₹1,24,500`) via `NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)`.

### 2.4 Shape, spacing and shadow

- Page side padding: 18.
- Vertical rhythm: 8 / 12 / 16 / 24 / 32 / 40. Tight inside a group, 16 between cards, 32 between sections, 40 between rows on Explore.
- Radii: chips and pills 999 (fully round), cards 20–22, small cards and inputs 16–18, icon tiles 12–18, stickers 10.
- Hard shadow ("pop"): `BoxShadow(color: ink, offset: Offset(0, 3), blurRadius: 0)`. Use offset 4 for big cards, 2 for small stickers.
- Soft shadow (quiet cards): `BoxShadow(color: ink.withOpacity(0.06), offset: Offset(0, 6), blurRadius: 20)`.
- Outline: 2px `ink` on "pop" elements, 2px `line` on quiet inputs, 2px dashed `ink` for "add" and empty slots.
- Never combine a soft shadow and a hard shadow on the same element.

### 2.5 Tilt

Rotation adds playfulness. Allowed angles: −6° to +6°. Stickers −4° to +4°, highlighted words −2°, hero tiles up to ±6°. Never tilt body text, inputs or anything the user reads at length. Tilt is purely visual; hit targets stay axis-aligned.

---

## 2a. Logo

The approved logo (17 Dec 2026) is a marigold ticket, tilted like a sticker, with an arrow-e inside: the e's bar runs out through the tear line. Next to it is the wordmark "elsewhrr" in Bricolage Grotesque ExtraBold, with "rr" on a tilted marigold sticker. The brand name is written "Elsewhrr" in sentences and lowercase "elsewhrr" only in the logo.

Files (SVG only, text already outlined, put them in `assets/brand/` and draw them with `flutter_svg`):

| File | Use |
| --- | --- |
| elsewhrr-logo-horizontal.svg | Welcome screen (54 px tall), website header, emails |
| elsewhrr-logo-stacked.svg | Splash screen, posters |
| elsewhrr-logo-on-ink.svg | Dark backgrounds, host mode banners |
| elsewhrr-wordmark.svg | Story cards, places too short for the ticket |
| elsewhrr-wordmark-white.svg | Admin web sidebar (on ink) |
| elsewhrr-wordmark-black.svg | Receipts, invoices, one-colour print |
| elsewhrr-icon.svg | Social profile pictures, in-app avatar for the support team |
| elsewhrr-app-icon.svg | Store icon: export a 1024 px PNG from it for `flutter_launcher_icons` (the stores round the corners) |
| elsewhrr-favicon.svg | Website favicon |

Rules: keep clear space of at least the height of the "rr" sticker around the logo; never recolour the ticket red (keeps it distinct from ticketing brands); never stretch, add effects or retype the wordmark in a live font.

## 3. Shared widgets

Build these in `lib/widgets/` (the build prompt's shared components folder). Names match the build prompt's section 4 where a component already exists there; the rest are new. Every screen is composed from them.

| Widget | Spec |
|--------|------|
| `PhotoTag(text)` | Any label on a photo except an offer: 70% white pill, ink caption. |
| `OfferTag(percentOff)` | A discount: coral price tag with a hole, string, ink outline and hard shadow. |
| `Sticker(text, bg, fg, angle)` | Uppercase 10px DM Sans 800, padding 5×10, radius 10, hard 2px ink shadow, rotated by `angle`. Default bg `sun`, fg `ink`. |
| `Highlight(word)` | Inline marigold block behind one word of a headline: padding 0×8, radius 12, rotate −2°, hard 3px shadow. Build with `Text.rich` + `WidgetSpan`. |
| `SkyHeader(kicker, title, subtitle, leading, trailing)` | Sky header background (2.2), padding 18/20/22, optional icon buttons on the top row, kicker, H1 title (may contain a `Highlight`), subtitle in `inkSoft`. |
| `AppIconButton(icon, label)` | 44×44 circle, white at 90% opacity, ink icon 22px. Always pass a semantic label. |
| `AppButton(text, style)` | Height 40, or 50 with `tall`, fully round. The one main action in a bottom bar is `sun` and `tall`. Styles: `primary` (ink bg, white text), `sun` (marigold bg, ink text, 2px ink border, hard 3px shadow), `secondary` (white bg, 2px ink border), `danger` (2px danger border, danger text), `ghost` (text only). |
| `AppChip(label, selected)` | Height 36 (44 touch area), padding 0×14, fully round. Selected: marigold bg, 2px ink border, hard 3px shadow, DM Sans 800. Unselected: white bg, 2px `outlineQuiet` border, DM Sans 600. Single-select and multi-select variants. |
| `SegmentedTabs(tabs)` | White track with 2px ink border and hard 3px shadow, radius 24, padding 4. Active tab: ink pill with white bold text; inactive: transparent, `muted` text. Height 42. |
| `AppCard(pop: bool)` | White, radius 22, padding 14. `pop: true` adds the 2px ink border and hard 4px shadow; `pop: false` uses the soft shadow. |
| `SettingsGroup(title, rows)` | Section title (H3) and a white card (radius 20, soft shadow) holding `SettingsRow`s separated by `divider`. |
| `SettingsRow(icon, title, subtitle, trailing)` | Optional 36×36 icon tile (radius 12, 2px ink border, tinted bg), title 14/700, subtitle 12 `muted`, trailing value 12/700 `muted`, chevron. |
| `AppSwitch(value)` | 56×32 track with 2px ink border; on = `sun`, off = `track`; 24×24 ink knob. Do not use Material's default switch. |
| `ProgressBar(value)` | Height 10–18, radius = height/2, `track` or white fill, 2px ink border, `sun` fill (green for check-in). |
| `StepBar(done, total)` | Row of equal segments, height 10, 2px ink border; done = `sun`, to-do = white. |
| `Avatar(initials or photo, bg, size)` | Circle with 2px ink ring, drawn over the photo, which is cut to the circle. Initials DM Sans 700 in `ink`. `AvatarStack` overlaps by −8. |
| `TicketPanel(picture, main, stub)` | The Elsewhrr ticket: optional picture, details, dashed tear line with two bites, stub. `loud` (ink outline, hard shadow) is for the one hero on a screen; otherwise it is quiet. Used for the Experience facts, Checkout summary, Bookings and See all. |
| `ExperienceTicket(vm, size)` | An experience as a `TicketPanel`: picture with the next date, title, area and duration, then price on the stub. `lead` opens a page, `quiet` is for every row after it, `fill` is for grids. |
| `CategoryArt(category)` | Our own drawing, shown wherever an experience has no photo yet. |
| `FloatingPillNav(mode: customer, active)` | Consumer nav: floating solid white pill (the page fades out behind it; it slides away while scrolling down), height 62, 18px from the sides, 22px from the bottom, radius 34, soft shadow 0/10/30 at 16%. Every tab shows its icon over its label; the active one is an ink pill (height 48) with a marigold icon. Tabs: Explore → Home, Plan → Plan my weekend, Sidequests → Quests, Trips → My trips. |
| `FloatingPillNav(mode: host, active)` | Same shape, but bg is `ink`; every tab shows its label; the active one is a marigold pill with ink text and a white 2px border; inactive icons and labels `#C9D3E3`. Tabs: Today → Host dashboard, Calendar, Inbox → Host messages, Earnings. This replaces the build prompt's host tabs (Today, Listings, Earnings, Profile): the Listings list opens from a "Listings" quick action on Host dashboard, and Profile (with the host mode switch) opens from the host's avatar on Host dashboard. |
| `BookBar(price, cta)` | Fixed bar for booking screens: white, 2px ink top border, padding 14/20/24. Price on the left (Bricolage 24/800 plus "per person"), `sun` pill CTA on the right. |
| `SlideToPay(amount)` | Ink track, height 60, with a marigold round thumb carrying an arrow. Label "Slide to pay ₹X". On release past 85%, fire the payment; otherwise spring back. Provide a "Pay ₹X" tap button for accessibility (screen readers and switch access). |
| `TicketCard` | Coupon or ticket shape: 2px ink border, dashed vertical divider, two 22px half-circle notches cut at the divider in the page bg colour. Used for promo codes, referral code and the booking ticket. |
| `GoldStamp(area, city, year, quests, size)` | Round gold stamp with a 2px-style ink outline and hard ink shadow, words on a circle, a coral star and "10/10". Same widget on the gold screen, the stamps grid and the share picture. |
| `PrizeBadge(tier, earned, size)` | Bronze: a medal swinging on its ribbon. Silver: a winged shield that flips like a coin. Gold: a trophy hopping in a turning sunburst. Not earned: a still grey outline. On the stamp ladder, area sheet, stamps page, admin rules and the `TierUpSheet` celebration. |
| `SceneCards(scene)` / `SceneCards.forIcon(icon)` | Three fanned cards with a moving picture; used by every `EmptyState`. `SceneCards.small` inside sections. |
| `MovingIcon(icon)` | An icon that makes one small move when it appears and about every five seconds, staggered so a page never moves all at once. Used in `IconTile`, so in every boxed icon. |
| `QrCard(tag, color, centre)` | A pass: wordmark and sticker, code on white, tear line, name. Marigold for tickets, lilac for friend passes. The gleam runs under the white panel, never across the code. |
| `EmptyState(art, title, body, ctas)` | Centred, H1 title with highlight, body in `inkSoft`, one `sun` CTA and one ink CTA. |
| `Skeleton` | Rounded `track` blocks shaped like the real layout, with a light shimmer band sweeping left to right every 1.2 s (`shimmer` package or a custom `ShaderMask`). |
| `InfoNote(icon, text)` | Small info panel: white, 2px `line` border, radius 18, 12px `inkSoft` text. Used for privacy, payment-safety and policy notes. |

Accessibility for all widgets: minimum touch target 44×44; every icon-only button has a semantic label; selected states are exposed through `Semantics(selected: …)`, not colour alone; support system text scaling up to 130% without clipping (let cards grow).

Text size: the app shows text at the size set on the phone, on every width. Nothing shrinks it for small screens. Where text is tight, `AppResponsive.lines` allows more lines, `AppResponsive.stacks` puts a label and its value or button on separate lines, and `AppResponsive.tight` stops a word in a narrow column growing past 1.6×. Amounts, codes and UPI IDs never split: use `WholeText`.

---

## 4. Motion

| # | Decision |
|---|----------|
| M-01 | Keep the build prompt's 0.97 press scale and haptic. On "pop" elements (hard ink shadow), also move the element down 2px and halve the shadow while pressed. |
| M-02 | Keep the build prompt's durations: 150 ms taps, 250 ms state changes, 350 ms page transitions. Chip and tab selection is a 150 ms colour fade, no bounce. |
| M-03 | Stickers do not animate in normal use. On celebration screens they can drop in with a slight overshoot (300 ms). |
| M-04 | Gold stamp: scales 1.8 → 1.0 with a small turn and gentle confetti the first time. No motion with reduce motion on. |
| M-05 | Respect "reduce motion" (`MediaQuery.disableAnimations`): no confetti, no shimmer sweep, no overshoot. |
| M-06 | Welcome uses drawn illustrations (verified seal, splitting bill, quest flag, and the Get started arrow and host shop on their buttons) that play one at a time, then rest. Reduced motion shows them at rest. |
| M-07 | The city button's map pin hops when Home opens, when the city changes, and every few seconds. Nothing runs between hops; reduced motion keeps it still. |
| M-08 | Icons move too: hearts beat when saved or removed, the bell rings while something is unread, the streak flame flares, and the open tab's icon has its own motion (compass spins, sparkles twinkle, seal turns, ticket waves). Each is about a second, then rests. This replaces "no bounce" in M-02 for tab icons only. |
| M-09 | The four tiles at the top of Welcome are drawn, gently looping scenes (trek, chai, pottery, squad campfire), not stock photos. They never overlap, and stickers sit on an outer bottom edge. Reduced motion shows them as still pictures. |
| M-10 | Swipe cards follow the finger and tilt, with a SAVE or SKIP stamp. Right saves, left skips, a short drag springs back, and Undo returns the last card. Date and Price chips sit before the moods, with a thin line between. Reduced motion drops the tilt and the flight. |
| M-11 | Saving from a card also floats one large heart over its photo. Removing a save doesn't. |
| M-12 | The bell sways gently now and then, and rings harder while something is unread. A tap rings it with sound waves before opening. An unsaved heart gives a soft double beat every few seconds; saving has its own burst. |
| M-13 | Two sounds only: the bell on tap and a short chime on saving (`assets/sounds/`, generated for this app). They follow the phone's silent mode and never pause music. |
| M-14 | The category sheet uses simple drawn pictures: one object on a plain tint, always still. Home's top row (city, streak, bell, profile) is one height, 44. |
| M-15 | Selected filters move to the front of Home's filter row, and the row slides back to the start. Taken off, they return to their usual place. |
| M-16 | The wishlist heart has no circle behind it. On photos it is a white outline over a see-through fill, red once saved; the tap area stays 44. A "New" sticker shows for 30 days after an activity goes live. |
| M-17 | Boxed icons, empty pages and badges move (section 3: `MovingIcon`, `SceneCards`, `PrizeBadge`). Gold stamps turn slowly and gleam; the shared picture is still. Reduced motion stops all of it. |
| M-18 | The scanner has breathing marigold corners and a coral light sweeping up and down. My QR is dealt onto the screen like a card, then keeps still. |

---

## 5. Content and copy rules

- Voice: short, warm, second person. "Weekend? Sorted.", "Nothing for tonight yet".
- Use sentence case everywhere except stickers and kickers (uppercase).
- One highlighted word per headline, never a full sentence.
- Numbers: Indian format, ₹ before the amount, no decimals for rupees.
- Dates: "Sat 20 Dec", times "6:00 am".
- Placeholders in square brackets (`[Add your referral terms]`, `[date]`, `[X] days`, `[n] articles`) are content the business must supply. Keep them visible in debug builds and fail the release checklist if any remain.

---

## 6. Screen decisions

Screen names match the canvas boards. "Nav" says which bottom nav and active tab to show.

### 6.1 Core consumer flow

| Screen | Key decisions | Nav |
|--------|---------------|-----|
| Home (Main) | Sky header with greeting and highlighted headline; mood/category chips; horizontal row of tall photo/video cards; sections for deals, friends going, quests. | Consumer · Explore |
| Search | Search field as a "pop" input; filter chips; results as photo cards. | Consumer · Explore |
| Filters | Chip groups (single and multi select), price range, "Show N results" ink pill. | none |
| Experience | Full-bleed tall photo header, stickers for category and "counts toward quest", host card, what to bring, reviews preview linking to Reviews, `BookBar` with "Book". | none |
| Plan my weekend | AI planner: mood chips, budget, who's coming; generated plan as stacked cards. "Plan it", the loading dots and the plan stickers use `sun`. | Consumer · Plan |
| Checkout | Guest stepper, "Split it with the squad" list, price breakdown with MONSOON20 sticker and "Change" link to Promo codes, credits `AppSwitch`, total, payment method row with "Change", `SlideToPay`. | none |
| Booking confirmed | Full marigold background, ticket card, "Add to calendar", "Share with friends". | none |
| Bookings | Segmented Upcoming / Past / Cancelled; trip cards with date sticker. Empty state uses Empty state design. | Consumer · Trips |
| Trip day | Countdown, meeting point, ticket QR, host contact, SOS, trivia warm-up link. | none |
| Manage booking | Change date, cancel (with refund preview), invite to split. | none |

### 6.2 Sidequests, quests and social

| Screen | Key decisions | Nav |
|--------|---------------|-----|
| Sidequests (code: `passport`) | Area map of the city in a 22px-radius card: gold = sun, in progress = sky, not started = white, coming soon = hatched grey. Sheet (radius 20, hard shadow) below, or beside from 700px. Squad card with a moving picture, streak, credits and ink referral card underneath. | Consumer · Sidequests |
| Levels | Huge level number, XP bar, coral streak card with month tiles and "1 freeze left", perk ladder (your level highlighted marigold, future levels faded), limited and secret badges. | Consumer · Sidequests |
| Gold area | Full screen on ink: gold stamp, "Ghatkopar is gold.", reward card, "Share to your story", and the next area. | none |
| Squad | Squad goal card with outing tiles (done = green with tick, to-do = dashed "?"); leaderboard with tabs (This month / Friends / Bandra); "You" row highlighted. Copy: "XP only comes from experiences you actually go to." | Consumer · Sidequests |
| Area quests | Sky hero with the area name, stamp ladder (Bronze, Silver, Gold), filter chips and quest rows. | Consumer · Sidequests |
| Friends | Segmented Friends / Requests; level stickers; Accept (marigold) and Ignore (outline); squad card and invite card. | Consumer (no active tab) |
| Add friends | Search; three tiles (From contacts, Scan QR, My QR); "People you went with"; "Add" toggles to "Requested". Contacts note: we only check which numbers are on Elsewhrr. | none |
| Friend profile | Big avatar ring, level sticker, stats (trips together), "Going next" card with Join. Privacy note when the friend chose to share. | none |
| Invite | `TicketCard` with code and Copy ("Copied!" state), share tiles, invite list with "Nudge". | none |
| Notifications | Filter chips All / Trips / Friends / Deals; TODAY / EARLIER stickers; unread = bold text + coral dot; each item deep-links to its screen. | Consumer (no active tab) |
| Stamps | Grid of gold stamps, opened from the profile. | none |
| Trivia | Big 2×2 answer tiles; correct turns green, wrong pick turns coral; result card with XP. | none |
| Guess the place | Picture unblurs with each clue; fewer XP per extra clue; guess input + marigold "Guess". | Consumer · Explore |
| Mystery | Dark ink screen, tilted "?" card, clue stickers, hint panel, free swap note, `BookBar`. | none |
| Deals | Day chips filter the list (Tonight / Tomorrow / This weekend); each deal is a photo card with coral "% off" sticker, usual price struck through, seats left (real data only); empty state for no deals. | Consumer · Explore |
| Wishlist | 2-column grid of tall photo cards with status stickers (deal, new dates, seats left, season soon); alerts `AppSwitch` (max 1 alert a day). | Consumer (no active tab) |
| Reviews | Big rating, rating bars, tag stickers, filter chips, review cards with host reply and "Helpful? Yes · N" toggle; only checked-in guests can review. | none |
| Write review | Tappable stars (label changes from "Not great" to "Loved it!"), multi-select chips, text field, photo add tile, "show my first name" switch, "Post review · +30 XP". | none |
| My reviews | Pending review card on top, then past reviews with Edit (allowed for 30 days). | none |

### 6.3 Onboarding, profile and money

| Screen | Key decisions | Nav |
|--------|---------------|-----|
| Welcome | Collage of 4 tilted photo tiles, stickers, the elsewhrr logo (`elsewhrr-logo-horizontal.svg`, 58 px tall, see 2a), "Get started" ink pill, "Become a host" link, legal line. | none |
| Login | Phone input (+91 picker), "Send code on WhatsApp" (marigold), "Send by SMS instead", Google and Apple as text buttons (no logos). | none |
| OTP | 6 boxes; filled boxes marigold and slightly tilted; resend timer sticker; Android auto-fill note. | none |
| Profile setup | Step bar 2 of 2, photo add circle, first name, city single-select, interests multi-select, notification and location switches. | none |
| Profile | Big avatar, tiles for Level / Credits / Friends, 4 coloured shortcut tiles, grouped lists (Payments, Settings, Support) with tinted icon tiles, coral "Become a host" card, Log out in `danger` text. | Consumer (no active tab) |
| Edit profile | Fields with 2px `line` borders; phone is read-only with VERIFIED sticker; interests multi-select. | none |
| Account settings | Switch groups for notifications and privacy; preference rows; Delete account row in `danger`. | none |
| Payments and invoices | Ink credits card; filter chips All / Paid / Refunds / Pending; status tags (PAID green, REFUNDED violet); Invoice link per row; payment-safety note. | none |
| Credits | ₹ balance on a tilted marigold block, expiry sticker (coral), "Earn more" tiles, history (incoming amounts in green). | none |
| Saved payments | DEFAULT sticker, "Make default", dashed "Add" buttons; cards show last 4 only; tokenisation note. | none |
| Promo codes | Code input + Apply; available codes as `TicketCard`s; AUTO-APPLIED tag; used codes faded. | none |

### 6.4 Host mode

All host screens use the ink `FloatingPillNav(mode: host)` where a nav is shown.

| Screen | Key decisions | Nav |
|--------|---------------|-----|
| Become a host | Step bar 1 of 3, "FREE TO JOIN" sticker, chips for what they host and years running, fields, note that bank details are collected later by the payment partner. | none |
| Host next steps | Step bar 3 of 6, completed steps struck through with green ticks, highlighted "Book your trial visit" card with date picker tiles, remaining steps, "You keep 82%" ink card, tiles for guide / photo shoot / rules. | none |
| Host dashboard | Ink hero with month earnings, rating pill (links to Star Host), payout sticker; 4 shortcut tiles; next session card with seats bar, guest-need stickers and "Check guests in"; coral "N empty seats" card; latest review with "Say thanks". | Host · Today |
| Host listing (AI writer) | Notes textarea, violet "Write it for me", draft card stacked on a marigold card with photo slot and tag stickers. | none |
| Host calendar | 7-day strip (selected day marigold, coral dot on days with sessions), sessions for the day, dashed "Add a slot", repeat/block switches, link to Fill seats. | Host · Calendar |
| Fill seats | Pick slots (checkbox cards), pick discount (10–40% tiles), live preview: guest price, host earnings per seat after commission, total; CTA "Start deal on N slots". Max 40%, only within 72 hours of the slot. | none |
| Host check-in | Big QR scan card; "N of 7 here" counter and green progress bar; per-guest "Check in" toggles to "✓ Here"; no-show policy note. | none |
| Host earnings | Next payout on a tilted marigold card; On hold and Paid tiles; verified bank note; payout list with PAID / DEDUCTED tags; commission link; "Download statement". | Host · Earnings |
| Host commission | Commission % on ink block next to "You keep %" marigold block; scheduled rate change panel; receipt-style example; ways to pay less; rate history timeline. | none |
| Host messages | Filter chips All / Unread; unread threads get the pop border and coral dot; Elsewhrr team avatar is ink with marigold "E". | Host · Inbox |
| Chat | Host's own messages are ink bubbles on the right; guest messages are white bubbles with ink border on the left; location card; quick replies above the input. | none |
| Star Host | Ink hero with star medal, criteria checklist with a progress bar on the unfinished one, 3 tilted perk tiles, Great Guest badges note. | Host (no active tab) |

### 6.5 Help, legal and system states

| Screen | Key decisions | Nav |
|--------|---------------|-----|
| Help center | Search, latest booking ink card, 2-column colour-coded topic grid, popular questions list, "Chat with us" (marigold) and "Report a safety issue" (danger) tiles. | none |
| FAQ article | Numbered point cards, "Cancel a booking" ink pill, "Was this helpful?" Yes/No with a thank-you state, related list. | none |
| Support chat | Assistant and agent messages as white bordered bubbles with sender label; user messages ink; "agent joined" sticker; quick replies. | none |
| Terms and policies | Tabs Terms / Privacy / Cancellations / Community rules; numbered sections; "Download as PDF". Legal text is placeholder until a lawyer supplies it. | none |
| Data and privacy | Ink "We never sell it" card; what we hold; phone permissions with "Change"; choice switches; connected accounts; download data; delete account. | none |
| Delete account | Danger icon tile; upcoming booking warning; what happens list; optional reasons; "Keep my account" is the primary (ink) button, "Send code and delete" is the danger outline. | none |
| Emergency contacts | Red SOS card explaining 112 + live location; up to 3 contacts with masked numbers; share trip plans switch. | none |
| Language / Currency | Single-select rows; selected row marigold with ink tick. Currency is display-only; payment is always INR. | none |
| Empty state | Stacked-card illustration with "YOUR FIRST ONE?" sticker, two CTAs. | Consumer · Trips |
| Loading | `Skeleton` matching Home's layout. | Consumer · Explore |
| Offline + error | Ink offline banner with Retry; next trip and ticket QR available offline; dashed error card with "OOPS" sticker and Try again; note that booking and payments need internet. | Consumer · Explore |
| Update required | Sky background, tilted marigold app icon, "NEW VERSION" sticker, "Update now". Same layout with "We'll be back by [time]" for maintenance. | none |

### 6.6 Admin (web)

Admin panel, Listing reviews, Bookings and users, Commission and fees, Quest builder: dark ink sidebar, active item is a marigold pill with hard shadow, page title in a marigold highlight block, tables on white cards. Bricolage for headings and numbers, DM Sans for everything else.

---

## 7. Navigation map

- Consumer tabs: Explore (Home) · Plan (Plan my weekend) · Sidequests (Quests) · Bookings.
- Host tabs: Today (Host dashboard) · Calendar · Inbox (Host messages) · Earnings.
- Profile is reached from the avatar on Home; Notifications from the bell on Home.
- Celebrate → Story card (share) and Home. Trip day → Trivia. Checkout → Promo codes ("Change").
- Host dashboard rating pill → Star Host. Host earnings → Host commission → Star Host / Fill seats.
- Back buttons always return to the screen they came from (use `context.pop()`); the links on the canvas show the default parent.

---

## 8. Implementation notes (Flutter)

- Router: `go_router` typed routes as in the build prompt, with a `StatefulShellRoute` for each nav (consumer and host) so tabs keep their state. Deep links from the build prompt are unchanged.
- Theme: one `ThemeData` built from the tokens, with `useMaterial3: true`, `scaffoldBackgroundColor: bg`, Material splash turned off on pop elements (use the press animation M-01 instead).
- Fonts: `GoogleFonts.bricolageGrotesque` and `GoogleFonts.dmSans`; bundle the files under `assets/fonts/` and set `GoogleFonts.config.allowRuntimeFetching = false` for release.
- Text theme mapping: `displayLarge` → Display, `headlineLarge` → H1, `headlineSmall` → H2, `titleLarge` → H3, `titleMedium` → List title, `bodyMedium` → Body, `bodySmall` → Caption, `labelLarge` → Button.
- Golden tests: add golden tests for every shared widget in selected and unselected states, and for Home, Checkout, Quests and Host dashboard at 320 dp and 390 dp wide, at text scale 1.0 and 1.3 (the build prompt's 320 dp / 130% rule still applies to every screen).
- Widget catalogue: add a debug-only "Design system" screen listing every shared widget, reachable from the Demo controls menu.

---

## 9. Logging your decisions

Log every choice you make while building in `DECISIONS.md`, as the build prompt says, not in this file. Two choices are already made for you; copy them into `DECISIONS.md` at the start:

- Dark mode is out of scope for the investor demo. Light only.
- Photos: follow the build prompt's image rule (bundled JPEGs, or gradient and category-icon placeholders with the list of files needed in `DECISIONS.md`). Keep the tall card aspect ratios from this file.

## Sidequests map tokens
| Token | Value | Use |
|---|---|---|
| `AppColors.mint` / `mintLight` | `#9BE0B0` / `#EFFBF3` | Quest done: pin / row |
| `AppColors.lilac` | `#C9B8FF` | Seasonal quest |
| `AppColors.bronzeLight` | `#F3C9A6` | Bronze chip and step |
| `AppColors.mapSoon` / `mapHatch` | `#E9EDF3` / `#CDD5E0` | Coming-soon area and its hatching |
| `AppColors.mapWave` / `mapWaterText` | `#BFD9F1` / `#5B83AB` | Waves / sea names |
| `AppRadii.panel` | 20 | Map sheet |
| `AppDurations.camera` | 450 ms | Map moves to an area |
| `Breakpoints.sidePanel` | 700 | Sheet goes beside the map |
