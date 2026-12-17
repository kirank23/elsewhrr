# Elsewhrr product and screens summary

Dec 16, 2026 · @Kiran Khona

Elsewhrr is a Mumbai-first Indian marketplace for offbeat local experiences, aimed at Gen Z and young adults, with a 71-screen mobile design already built and specified for an AI-assisted Flutter build.

## Product at a glance

- **What it is:** a mobile app where hosts and vendors list bookable experiences (trails, workshops, food walks, night outings) and Elsewhrr earns a commission on each booking.
- **Who it is for:** Gen Z and young adults in Mumbai first; other Indian cities later.
- **Where it comes from:** the founder's five-year profitable travel brand, Us In Boots, which supplies the first audience, trips and organiser.
- **What is new:** a three-sided workflow. Vendors list activities, trip organisers combine them into packages with their own markup, and end users book the finished package.
- **Differentiation:** offbeat, host-led experiences, a Gen Z look and feel, light gamification (quests, levels, passport, squads) and per-vendor negotiated commission.
- **Status:** all 71 screens redesigned by hand in the Gen Z style on a design canvas; build prompts, design system, payments addendum and a legal brief for counsel are written. No code is shipped yet.

A list of 34 offbeat Mumbai activities was prepared separately as seed supply.

## Three-sided model: vendors, organisers, guests

*Diagram: Guests pay once; Elsewhrr splits the money three ways (three-sided flow · 3 roles, 1 platform)*

Vendors list activities at a net rate, organisers bundle them into packages with their own markup, and guests book and pay once; Elsewhrr holds the payment and pays each party its share. The organiser side is not yet designed or built.

## Roles and what each can do

The built app has two modes today (guest and host) plus an admin console; the organiser role is the planned third mode.

| Role | Status | What they do | Key screens |
| --- | --- | --- | --- |
| Guest | Designed | Discover, book and pay for experiences, earn XP and badges, review, invite friends | Home, Explore, Detail, Checkout, Tickets, Passport, Quests |
| Host / vendor | Designed | List experiences, manage calendar and seats, check guests in, see earnings and commission, message guests | Become host, Host dashboard, Listing, Calendar, Fill seats, Check-in, Earnings |
| Organiser | Planned | Browse vendors, request deals, build a package with markup, publish to guests | Vendor directory, package builder, margin calculator, publish (not yet mocked) |
| Admin | Designed | Review hosts and listings, handle support, set commission rules, build quests | Admin, Admin review, Admin support, Admin commission, Quest builder |

Hosts reach their tools through a mode switch in the same app; a web dashboard for agencies is a later step. The app is one codebase with shared packages and a rule against cross-imports between guest and host code, so it can be split into two apps later.

## Business model and dynamic commission

Elsewhrr earns a commission per booking, and the rate is set per vendor because every vendor agrees a different deal.

| Commission model | How it is charged | Typical use |
| --- | --- | --- |
| Percent | A share of the ticket price | Standard hosts |
| Fixed per seat | A flat amount per booked seat | Low-price or high-volume activities |
| Percent plus fixed | A share plus a flat amount | Mixed deals |
| Net rate with markup | Vendor sets the price they need; Elsewhrr adds a markup | Agencies, organiser packages |

- Each vendor has dated agreement versions with an acceptance record; versions cannot overlap.
- Star Host rates and deal rates apply as the lower of the two.
- The host sees the rate, the fees and the payout on a Host commission screen; admins edit rules on Admin commission.
- Planned: a second layer for organisers (organiser markup and fee), so each package splits money three ways.
- Pilot plan: 20 to 30 hosts for 6 to 8 weeks before opening wider.

## Design system

The look is a Gen Z refresh: bright, bold and sticker-like, with a hard ink shadow and no blur.

| Token | Value |
| --- | --- |
| Ink (text, borders) | #0E1726 |
| Marigold / sun (primary highlight) | #FFC233, with #FFF2C9 and #FFDF8A tints |
| Sky and royal (secondary) | #A9D4FF, #EEF6FF, #2563EB |
| Coral (accent) | #FF6B3D |
| Green, violet, danger | #15803D, #7C3AED, #B42318 with light tints |
| Background and lines | #F3F6FB, #D9E0EA, #EEF1F6 |
| Fonts | Bricolage Grotesque 800 for headings and numbers, DM Sans for body |
| Shape | 22 to 26 px card radius, pill chips, 2 px ink borders, 3 to 4 px hard shadows, stickers tilted -6 to +6 degrees |

- One marigold-highlighted word per headline.
- Consumer navigation is a floating white pill (active tab an ink pill); host mode uses a dark ink pill with a marigold active tab.
- Rules followed everywhere: no card, PAN, Aadhaar or bank numbers stored; no fake urgency; no other brands' logos; Apple and Google shown as text only.
- Dark mode is out of scope for now.
- Written up as DESIGN\_SYSTEM.md, with named widgets such as AppButton, AppChip, AppCard, FloatingPillNav, Badge, SlideToPay and TicketCard.
- Resemblance check: it borrows common patterns (neo-brutalism, Duolingo-style game features, Swarm and Strava stamps) without copying a brand. Suggested changes: rename "streak freeze" and add Mumbai-specific touches such as taxi yellow and local-train progress bars.

## Screen inventory by area (71 screens)

All screens live on one design canvas, "Elsewhrr app · Gen Z refresh", with working tabs, chips, switches, filters and live maths such as the fill-seats calculator.

| Area | Screens | What the area does |
| --- | --- | --- |
| Discovery and booking (first batch) | About 9 core screens, including Checkout | Browse, open an experience, pay with slide-to-pay, get a ticket |
| Quests and rewards | Quests, Levels, Celebrate, Badge system | XP, levels, badges, reward moments |
| Social | Squad, Friends, Friend profile, Invite, Add friends, Notifications | Friends, squads, invites, alerts |
| Deals and play | Deals, Mystery, Wishlist, Trivia, Guess the place, Story cards | Offers, a mystery booking, mini games, shareable story cards |
| Reviews | Reviews, Write review, My reviews | Read and post reviews |
| Account and onboarding | Welcome, Login, OTP, Profile setup, Profile, Edit profile, Settings | Sign-up with OTP and profile management |
| Money | Payments, Credits, Saved payments, Promo codes | Payment methods, credits, coupons |
| Host mode | Become host, Next steps, Dashboard, Listing, Calendar, Fill seats, Check-in, Earnings, Commission, Messages, Chat, Star Host | Everything a host needs to run experiences |
| Maps and support | City map, Help, FAQ article, Support chat | Neighbourhood map and help |
| Trust and privacy | Legal, Data and privacy, Delete account, Emergency contacts | DPDP-aligned controls and safety |
| Preferences | Language, Currency | Localisation |
| System states | Empty state, Loading, Offline, Force update | Edge cases |
| Admin | Admin, Admin review, Admin support, Admin commission, Quest builder | Moderation, support, commission rules, quest creation |

- Admin screens and Badge system got a lighter restyle than the rest.
- Checkout shows a quest reward line with a link to Promo codes.
- The named screens of the first batch are listed on the canvas itself.

## Key user flows

**Guest booking**

1. Welcome, then log in with an OTP and finish the profile.
2. Browse or search, open an experience, pick a date and seats.
3. Checkout: apply a quest reward, promo code or credits, then slide to pay.
4. Receive a ticket; show it at check-in; earn XP and a badge.
5. Write a review and share a story card.

**Host onboarding and operation**

1. Become host, then follow the next-steps checklist (KYC, listing, calendar).
2. Add a listing and open dates; use Fill seats to see the effect of a discount.
3. Check guests in on the day; message guests in the inbox.
4. See earnings, the commission applied and the weekly Friday settlement.

**Organiser package (planned)**

1. Browse vendors and request a rate or seat block.
2. Vendor accepts; the hold is released automatically if not confirmed.
3. Organiser builds a package, sets markup, publishes it.
4. Guest books the package once; money is split between vendors, organiser and Elsewhrr.

## Gamification and growth

Gamification drives repeat bookings and sharing, and every reward is kept free of fake urgency.

- **Quests and levels:** XP for bookings, reviews and exploring; admins create quests in the Quest builder.
- **Passport and badges:** neighbourhood stamps and a badge system that show what a guest has explored.
- **Squads and friends:** group bookings, invites and friend profiles.
- **Mini games:** trivia and guess-the-place for engagement.
- **Mystery booking and deals:** surprise experiences and offers.
- **Story cards:** shareable cards for Instagram in the style of year-in-review cards.
- **Star Host:** a host tier with a better commission rate.
- **Referrals:** invite codes with defined rules in the payments addendum.

To stay clear of Duolingo-like terms, rename "streak freeze" (for example "Rain check" or "Monsoon pass"), avoid a mascot, and add Mumbai-specific visuals.

## Payments, promos and settlements

A payments and commission addendum found 25 gaps in the original flow and specifies fixes, with 22 golden tests (C1 to C22).

- **Promo lifecycle:** a code is reserved at checkout, consumed on payment and released on failure or cancel; entitlements, host opt-in and shared funding are supported.
- **Commission resolver:** picks the agreement version in force at booking time and applies the model (percent, fixed, percent plus fixed, net rate plus markup).
- **Webhooks:** late-capture handling and a split-payment expiry policy.
- **Host ledger:** every booking creates ledger lines; settlements run weekly on Friday.
- **Disputes and reconciliation:** refunds, chargebacks and gateway reports are matched to the ledger.
- **Rule:** the app never stores card numbers, PAN, Aadhaar or bank numbers.
- **Migration:** 0002\_payments\_commission.sql plus new edge functions and screens.
- **Planned:** extend the ledger for organiser splits and package-level refunds.

## Legal and compliance

A legal brief for counsel (India) is written and ready to send; the main areas are below.

| Area | Why it matters |
| --- | --- |
| DPDP Act and Rules | Consent, notices, deletion and breach duties; Rules notified 13 Nov 2025 with phased commencement |
| Payments (RBI) | Payment aggregator rules decide who may hold and split money |
| Tax | GST on commission, GST TCS 0.5%, TDS 0.1% on payouts |
| Marketplace and consumer law | E-Commerce Rules 2020, dark patterns, grievance officer |
| Safety and liability | Adventure activities, insurance, host licences, who is the seller |
| Gamification | Online Gaming Act 2025 (keep rewards free of paid-stake play) |
| Marketing | TRAI commercial messaging rules |
| Cybersecurity | CERT-In 6-hour incident reporting and 180-day logs |
| Labour | Social security and labour codes for gig-style hosts |
| Contracts | Master Host Terms plus a per-vendor Commercial Schedule |

Open question for counsel: for a package, is the organiser or Elsewhrr the seller to the guest? It drives GST, TCS and consumer-law duties. Law summaries should be checked by a lawyer before use.

## Build approach and deliverables

The build is planned as a Flutter app on mock data first, driven by Claude Code from written prompts, with one app and a host mode.

- **Structure:** monorepo with shared packages and a rule against guest and host code importing each other, so a split into two apps stays possible; a web host dashboard for agencies comes later.
- **Setup guides:** Android Studio, VS Code and Claude Code steps, plus how to resume a halted run.
- **Design source:** the canvas is the visual truth; DESIGN\_SYSTEM.md replaces the older design section of the build prompt.
- **Log:** DECISIONS.md is Claude Code's own running log; the lowercase decisions.md should be deleted.

| Deliverable | Purpose |
| --- | --- |
| Design canvas, 71 screens | Visual source for the build |
| Elsewhrr-flutter-mock-build-prompt.md | Main build prompt |
| DESIGN\_SYSTEM.md | Tokens, widgets, nav and interaction rules |
| PAYMENTS\_COMMISSION\_ADDENDUM.md | Gaps, schema, resolver, promo and settlement rules, tests |
| Legal brief for counsel (India) | To review with a lawyer |
| DB and architecture whiteboard | Data model overview |
| Doc of 34 offbeat Mumbai activities | Seed supply |
| Domain and naming research | Explorzo recommended, explorzy as backup |

## Open decisions and next steps

The biggest open decision is who sells the package to the guest, because it shapes tax, liability and the contracts.

- [ ] Decide seller of record for organiser packages (organiser or Elsewhrr) with counsel.
- [ ] Mock up Organiser screens: vendor directory, package builder with margin calculator, publish and share.
- [ ] Extend the build prompt, payments addendum and database for the three-way split.
- [ ] Draft the Commercial Schedule template (one page) and Vendor, Organiser and Guest terms.
- [ ] Rename "streak freeze" and add Mumbai-specific visual touches.
- [ ] Add a short note for Claude Code on the monorepo and no-cross-imports rule.
- [ ] Send the legal brief to counsel and pick the pilot vendors (20 to 30).
- [ ] Commission custom illustration and badge art; have a trademark lawyer check names.
