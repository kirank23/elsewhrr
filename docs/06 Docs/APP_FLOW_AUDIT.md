# Elsewhrr app flow review (17 Dec 2026)

Every screen on the design canvas was mapped link by link (72 screens before, 96 after), and each flow was checked against the backend. This file lists what was wrong and how it is fixed. Screens are on the canvas "Elsewhrr app · Gen Z refresh" (row "Flow fixes" at the bottom); backend fixes are in `0007_flow_fixes.sql`.

**Result:** 24 new screens, 25 screens changed, about 40 dead buttons fixed, 1 new migration tested by 88 checks. After the fixes no button goes nowhere and no screen is unreachable, apart from system states the app shows by itself (loading, offline, empty, force update), the badge spec board, and the friend-pay page, which opens from a WhatsApp link.

## 1. Booking and payment

| # | Flaw | Fix |
| --- | --- | --- |
| 1 | No way to pick a date, time or number of guests: "Slide to book" jumped straight to Checkout with a fixed Sat 20 | New **Pick date and time** screen (dates, times, seats left, deals, guests, waitlist for full sessions). Experience, Reviews and Friend profile now go there first |
| 2 | Checkout went straight to "You're in!" with no failed or pending payment states; UPI collect requests often wait minutes | New **Payment status** screen with three states: confirming, waiting for UPI approval, failed. Seats stay held with a visible timer; the webhook confirms the booking even if the app closes |
| 3 | Split pay showed "You're in!" while two friends hadn't paid | New **Waiting for friends** screen (who paid, nudge, pay for them, what happens at the deadline). Booking confirmed only after everyone pays |
| 4 | Friends who receive a split-pay link had no screen | New **Friend pays their share** screen (also served as a web page from the WhatsApp link) |
| 5 | "Change date" was a dead button | New **Change date** screen with price difference; backend `reschedule_options()` and server `apply_reschedule()` (free until the listing's cancellation window, max 2 changes) |
| 6 | Cancelling had no result screen; refund status unknown | New **Booking cancelled** screen with per-person refunds and a timeline; quest reward returned |
| 7 | Full sessions offered nothing | Waitlist in Pick date; backend offers freed seats in order and holds them for 30 minutes |
| 8 | Invoice buttons went nowhere | Now real buttons; invoices come from the private `invoices` bucket |

## 2. Accounts, safety and privacy

| # | Flaw | Fix |
| --- | --- | --- |
| 9 | Returning users would be sent through Profile setup after every OTP | `my_session_state()` returns the first screen: Welcome, Profile setup (new) or Home (returning) |
| 10 | Welcome forced sign-up before seeing anything | "Look around first" goes to Home; sign-in is asked at booking. Search and ranking already work signed out |
| 11 | No sign-up trigger created the profile | Trigger on `auth.users` creates profile, role and settings |
| 12 | Deal alerts were ON by default for new users (marketing without consent) | Marketing is OFF until the user turns it on in Profile setup or Settings; the choice is saved in `consents` |
| 13 | **SOS button went nowhere** | New **Emergency help** screen: call 112 first, alert chosen contacts and the safety team with live location for 2 hours, call the host. Backend `raise_sos()` with a safety-priority ticket |
| 14 | "Report" on reviews went nowhere; no way to report a chat | New **Report** screen (reasons, details, block option); report flag in chats |
| 15 | "Blocked people" went nowhere and blocks weren't enforced | New **Blocked people** screen. Blocking now ends friendships and requests, hides profiles and messages both ways, and stops direct chats |
| 16 | Data and privacy rows, connected accounts and "Download my data" were dead links | Now buttons wired to the data export and account linking |

## 3. Messages and discovery

| # | Flaw | Fix |
| --- | --- | --- |
| 17 | Guests had no message inbox; "Message Ravi" opened the host's own view of the chat | New **Messages** inbox and **Chat with host** (guest view); reachable from Profile, Trip day and Manage booking |
| 18 | "We'll add you to the group chat the night before" had no backend | Trip group chats: members, opens 6 pm the evening before, closes a day after |
| 19 | Home had no search bar, no notifications bell and none of the ranked rows | Search bar and bell on Home; "Picked for you" row, "Continue your quest" and "Mystery Saturday" cards |
| 20 | No "See all" list for a row | New **See all** screen: sort chips, filters, reasons on cards, one labelled sponsored card, infinite scroll |
| 21 | Mystery Saturday and the story cards could not be reached | Linked from Home |

## 4. Host side

| # | Flaw | Fix |
| --- | --- | --- |
| 22 | Listing creation had only step 2 of 4 | New steps 1 (basics, meeting point, duration, group size, tags), 3 (photos, what to bring, safety, rain plan) and 4 (price with live earnings after fee and GST, cancellation rule, submit for review) |
| 23 | No place to see or manage listings (live, in review, changes requested, draft, paused) | New **My listings** screen; edits to a live listing go to review while the old version stays live |
| 24 | "Add payout details" step had no screen | New **Payout setup** screen handing off to Razorpay's own KYC page; Elsewhrr never sees bank or PAN numbers |
| 25 | "Say thanks" on a review opened a guest chat | New **Reviews** screen with replies (editable 48 hours) and reporting |
| 26 | No way for a host to cancel a session (weather) | New **Cancel a session** screen: reason, offer another date first, full refunds, effect on Star Host status |
| 27 | Host guide, photo shoot and rules buttons were dead | Linked to FAQ, support chat and terms |
| 28 | Dashboard said "after 18% commission" though GST on the fee is deducted too | Now "after fees and GST"; listing price screen and admin payouts show the GST line |

## 5. Admin

| # | Flaw | Fix |
| --- | --- | --- |
| 29 | Overview asked staff to match UPI reference numbers by hand, which contradicts the Razorpay webhook design | Replaced by "Needs attention" and a new **Payment issues** page (failed refunds, disputes, late payments, reconciliation, webhook log) |
| 30 | Host applications, Payouts, Weekend broadcast and Analytics menu items went nowhere | New **Host applications**, **Payouts**, **Weekend drop** pages; Analytics folded into Overview. Every admin page now shares one menu |
| 31 | Nothing to manage the new home rows, sponsored listings, ranking weights, auto-drafted quests or reward budgets | New **Home and ranking** page |
| 32 | Payout sending had no second check | `payout_batches` needs a second finance person to approve; recorded in the audit log |
| 33 | Broadcasts could go out at night or to people who opted out | Database refuses schedules between 9 pm and 9 am IST; audience includes only people with deal alerts on |

## 6. Still open (decisions, not flaws)

- **Organiser packages** (the three-sided model) are not designed yet.
- **Sponsored label wording** and **SOS text to contacts** should be checked by counsel.
- **Trip group chats** need a moderation rule (who can remove a member) before launch.
- **Payment status** wording should be checked against Razorpay's current UPI flow (collect requests vs intent).
