# Elsewhrr design review

22 Dec 2026 · branch `elsewhrr-build`, uncommitted working tree · review only, no app code changed for these findings

## Verdict

Elsewhrr has a look people will remember, and its money and safety screens are clearer than most: no booking fee, a full price breakdown, plain refund timelines, held seats when a payment fails, and an SOS screen that puts 112 first. It is not ready to launch. The experience page says "Free cancellation" in green beside a ₹629 price that belongs to a session with no refund. Paid placements carry no visible label. The referral programme promises ₹200 but has nowhere to enter a code. Discovery is the other weak half: search cannot find "pottery", Home shows the same two activities in row after row, and most activities have a cartoon where a photo should be. Fix the trust problems first, then discovery. The visual style can stay as it is.

## Scorecard

| Area | Score | Why |
|---|---|---|
| a. First impression | 3 | Distinctive and friendly, but the promise is generic ("Find memorable things to do wherever you go") and "Get started" is cut off at 360×740. |
| b. Discovery | 2 | Search matches places only, there is no weekend entry on Home, and the rows repeat. |
| c. Trust on the experience page | 3 | Host, inclusions, meeting point, safety and rules are all there. Photos and the review maths let it down. |
| d. Price honesty | 2 | Checkout is honest. The cancellation claim, the deals headline and unlabelled ads are not. |
| e. Booking and payment | 4 | Two clear steps and strong pending and failed states. Signing in costs an extra step. |
| f. After booking | 4 | Good ticket, directions, group chat, refunds and SOS. The ticket is two taps away from confirmation. |
| g. Social and community | 2 | Split pay is good. Referrals don't work, and some quests are visibly placeholders. |
| h. Host side | 4 | Live earnings per guest and a clear Today screen. Setting the meeting spot is hard work. |
| i. Visual craft | 3 | Strong components, but the floating nav covers content and small text is overused. |
| j. Copy | 3 | Warm and short. One place has three names, and Hindi is a thin layer. |
| k. Accessibility | 3 | Labels and reduced motion are good. Some text fails contrast and some targets are 41px. |
| l. Indian reality | 2 | UPI is well handled. Nothing in the code detects a real lost connection. |

## Findings

Screenshot names are files in `review/screens/`. Unless another size is given, add `__360_1.0.png`. The same name also exists with `360_1.3`, `412_1.0` and `412_1.3`, except the `flow_` shots, which are 360×740 only.

### P0: breaks trust

| ID | Screen | Problem | Why it matters | Severity | Effort | Recommendation | Screenshot |
|---|---|---|---|---|---|---|---|
| F01 | Experience | The bottom bar reads "From ₹629 / guest" and "Free cancellation". The ₹629 session is tomorrow, and the next screen says "Too close to the start to cancel: no refund for this date." At checkout that line is 11px at the very bottom. | Error prevention; honest pricing. The guest learns the real rule after deciding. | P0 | S | Tie the bar's claim to the session behind the price: "No refund on this date" or "Free cancellation on later dates". At checkout, put the rule directly under the total, at body size. | `guest_experience_koli-village-sunrise-walk`, `guest_experience_koli-village-sunrise-walk_dates`, `guest_checkout_x` |
| F02 | See all | The paid card has no visible "Sponsored" label. The label is only read out by screen readers (`discover_tile.dart:53`). The last commit still showed it on the photo. | Unlabelled ads are a dark pattern, and the project's own rules require a label. | P0 | S | Put an outlined "Sponsored" tag back on the photo. | `see_all__390_1.0.png` (390px wide; the third card is the paid slot) |
| F03 | Sign-up, Invite | "Friends get ₹200 off their first experience", but no sign-up, profile or checkout field takes a friend's code, and nothing in the data layer redeems one. The shared link `elsewhrr.com/invite/CODE` has no route, so it would open the not-found page. | A promise the product can't keep. | P0 | M | Open invite links with the code already applied, add an optional "Have a friend's code?" line at setup, and show the credit at checkout. Hide the offer until this works. | `account_social_invite`, `flow_1_07_setup` |

### P1: loses users

| ID | Screen | Problem | Why it matters | Severity | Effort | Recommendation | Screenshot |
|---|---|---|---|---|---|---|---|
| F04 | Search | Typing "pottery" gives "No places match". Search only knows cities and neighbourhoods, though the button asks "What's the plan?" | Match with the real world: people search for the thing they want to do. | P1 | M | Search activities, types and hosts as well as places, grouped in one list. | `search_by_activity_name` |
| F05 | Home | There is no weekend entry. Reaching Saturday's options takes four taps: search, When, This weekend, Search. | Recognition over recall. The weekend is the main reason to open the app. | P1 | S | Add Today, Tomorrow and This weekend chips under the search box, opening results directly. | `long_home`, `flow_1_01_when` |
| F06 | Home | "Pottery wheel in Bandra" leads three of the four rows. "Art Deco and Kala Ghoda walk" is second in three. | 27 activities look like three. | P1 | S | Don't repeat an activity already shown in the first two places of an earlier row. | `long_home` |
| F07 | Everywhere | Only treks and pottery have photos, and each group shares one picture. "Waterfall rappel" shows people on a hill path. The rest show an emoji on a gradient, repeated for every step of "What you'll do". | Photos are the main evidence a first-timer has. A wrong photo is worse than none. | P1 | L | Require five real photos per listing before launch (the host flow already asks for them). Drop step pictures when there is no matching photo. | `guest_search_results`, `experience_waterfall_rappel`, `long_experience` |
| F08 | Reviews | "4.9 · 212 reviews" sits beside bars that add up to 5 reviews, three of them 4-star. The host screen explains "The bars show your latest 5 reviews"; the guest screen doesn't. | Numbers that disagree look invented. | P1 | S | Base the bars on all ratings, or hide them until they match. | `guest_experience_koli-village-sunrise-walk_reviews`, `host_host_reviews` |
| F09 | Home offers | "Up to 30% off · Tonight and this weekend". Tonight's only deal is 20%; the 30% one is Friday at 6 am. | An offer has to be true as written. | P1 | S | Say "Up to 30% off in the next 3 days", worked out from the same sessions. | `guest_explore`, `guest_deals` |
| F10 | Invite | "Earned ₹0" above two friends marked "+₹200". The total counts status `completed`, but the rows use `rewarded` (`mock_social_repositories.dart:682`). The confirmation share text also offers ₹150, not ₹200. | Money must add up. | P1 | S | Count the same status, and use one reward value everywhere. | `account_social_invite` |
| F11 | Sign-in while booking | The screen says "We'll bring you straight back", but returns to Pick a date, where Continue must be tapped again. | Broken flow at the highest-intent moment. | P1 | S | Continue to checkout after sign-in, keeping the date and guests. | `flow_1_06_login`, `flow_1_09_back_at_dates` |
| F12 | Profile setup | A new guest who is mid-booking must choose at least one interest before paying, and the button says "Start exploring". | Forced extra work before payment. | P1 | S | When they come from a booking, ask only for a name and label the button "Continue to payment". Ask for interests later. | `flow_1_07_setup` |
| F13 | Change date | The first date is already selected. Here that is tomorrow at 6 am, inside the no-refund window, one tap from "Move my booking". | Error prevention. | P1 | S | Select nothing, disable the button until a date is chosen, and show the refund rule for that date. | `booking_change_date` |
| F14 | All screens, offline | The offline banner only follows the demo switch. Nothing in the code detects a real connection. Saved data is in memory, so it is gone after a restart. | Patchy trains and basements are normal use here, especially for a ticket. | P1 | L | Detect real connectivity, and keep upcoming tickets, meeting points and host contact on the phone. | `offline_home_cached`, `offline_trips` |
| F15 | Passport | Quests called "Sample quest 6 in Girgaon" with "Mock data" as the description. | Placeholder text ends belief in the game. | P1 | M | Show only areas with real quests; mark the others "Coming soon". | `flow_4_02_quests` |
| F16 | Welcome | At 360×740 "Get started" is cut by the bottom edge and "Become a host" outranks it. The copy never says local hosts, Mumbai or small groups together. | Five-second test. | P1 | S | Lead with "Small-group plans hosted by Mumbai locals, checked by us in person." Make the art shorter, keep Explore first, and move hosting to a text link. | `visitor_welcome` |

### P2: friction

| ID | Screen | Problem | Why it matters | Severity | Effort | Recommendation | Screenshot |
|---|---|---|---|---|---|---|---|
| F17 | Confirmation → ticket | The ticket needs "View booking" and then "Open trip day". | Flexibility and efficiency. | P2 | S | Make "Show my ticket" the main button on the confirmation. | `flow_1_13_confirmed`, `flow_1_14_ticket` |
| F18 | Cancel dialog | Titled "Cancel this booking?", with buttons "Keep it" and "Cancel". In dialogs, "Cancel" usually means "never mind". | Consistency and standards. | P2 | S | Keep "Cancel" elsewhere as you asked. In this one dialog, use "Yes, cancel". | `flow_3_03_dialog` |
| F19 | Lists and rows | The see-through floating nav covers prices and titles, and text shows through it. | Legibility on small screens. | P2 | M | Make the bar solid, fade content out behind it, and hide it while scrolling down. | `guest_search_results`, `guest_wishlist`, `host_host_earnings` |
| F20 | Cards with photos | The unsaved heart is dark grey and see-through. It almost disappears on the pottery photo. | Visibility of controls. | P2 | S | White outline with a soft dark edge, as the design system describes. | `flow_1_03_results` |
| F21 | Deals at large text | The card overflows by 8.5px at 412px and 130% text, and by 39px at 360px and 200%. | WCAG 1.4.4. | P2 | S | Let the card grow with its text. | `guest_deals__412_1.3.png` |
| F22 | Coral stickers | White on coral is 2.83:1; AA needs 4.5:1. Seen on "Quests" and "Do this next". The mystery card's "11 seats left" measured 3.14:1. | WCAG 1.4.3. | P2 | S | Use ink on coral (6.35:1) and a darker grey for seats left. | `visitor_welcome`, `guest_mystery` |
| F23 | Small buttons | Nudge, Change, Check in, Copy and similar measure 41px high; tabs measure 40px and the map switch 36px. | The project's own 44px rule. | P2 | S | Extend the touch area to 44px without changing the look. | `host_host_check-in_x`, `booking_split_waiting` |
| F24 | Confirmation | The 118px tick reacts to a tap but has no screen reader label. | WCAG 4.1.2. | P2 | S | Remove the tap or label it. | `flow_1_13_confirmed` |
| F25 | Trips | One idea has four names: the "Bookings" tab, "My trips" in the confirmation, "Manage your plan" and "Trip day". | Consistency. | P2 | S | Use "Bookings" for the list, "Your booking" for the detail and "Ticket" for the QR page. | `flow_1_13_confirmed`, `booking_manage`, `guest_trips` |
| F26 | Results | A filter chip just says "Elsewhrr". Everything here is Elsewhrr. | Recognition. | P2 | S | Rename it "Star Hosts", which is what it filters. | `guest_search_results` |
| F27 | Loading | Loading rows are small circles with two lines, but the content is large photo cards, so the page jumps. | Perceived speed; the design system asks for matching shapes. | P2 | M | Give cards their own loading shape. | `state_loading_results`, `state_loading_deals` |
| F28 | Language | Hindi covers about 65 strings used in seven screens, so bookings and safety stay in English. The Hindi app name reads "वांडरचर", not Elsewhrr. | Half a translation is worse than none, above all for SOS and refunds. | P2 | L | Fix the name now. Hide Hindi until SOS, ticket, payment, cancellation and all host screens are done. Then Marathi, for hosts first. | `account_account_language`, `safety_sos` |
| F29 | Host: meeting spot | If the host isn't standing there, they must open Google Maps, press and hold, copy two numbers and paste them. | Hosts are supply; this is the hardest step in listing. | P2 | M | Add a map with a pin to drag, or accept a pasted Maps link. | `flow_5_01_meeting` |
| F30 | Host mode | The design system marks host mode with a dark nav. The app shows the same white bar as guest mode. | Visibility of status. | P2 | S | Restore the ink bar with a marigold active tab. | `host_host`, `guest_explore` |
| F31 | Plan my day | "Just me" and "Adventurous" are already chosen, so plans reflect answers nobody gave. | User control. | P2 | S | Preselect only "This weekend". | `guest_plan` |
| F32 | Ticket | Opening the trip-day address directly shows a full QR ticket for a booking still "Waiting for friends". The booking page itself doesn't link to it. | A guest could turn up unconfirmed. | P2 | S | Show "Not confirmed yet" instead of the QR code. | `guest_booking_x_trip-day`, `guest_booking_x` |
| F33 | Invoice | The PDF code prints "GSTIN to be added" and "GST included: To be added". | Looks unfinished on a money document. | P2 | S | Add the real details or remove the rows before launch. | None: read in `invoice_pdf.dart:75` and `:122` |

### P3: polish

| ID | Screen | Problem | Why it matters | Severity | Effort | Recommendation | Screenshot |
|---|---|---|---|---|---|---|---|
| F34 | Cards, captions | 11px text carries ratings and rules. Stickers are 10px and the map credit is 8px. | Readability outdoors on budget phones. | P3 | M | Raise captions to 12px; keep 10px for decoration only. | `guest_explore`, `passport_passport` |
| F35 | Home, offline | The offline strip sits under the search box on Home but at the top elsewhere. | Consistency. | P3 | S | Move it to the top. | `offline_home_cached` |
| F36 | Host next steps | "While you wait" still shows after "You're live". | Stale guidance. | P3 | S | Hide it, or call it "Host tools". | `host_host_next-steps` |
| F37 | Profile | Wishlist appears twice: as a tile and as a row. | Minimalist design. | P3 | S | Keep the tile. | `account_profile` |
| F38 | Home headline | "Good spots go fast." sits above everything, whatever the availability. | Leans towards the urgency your rules ban. | P3 | S | Drop it from the rotation. | `guest_explore` |
| F39 | Help | Every popular question has the same chart icon. | The icons carry no meaning. | P3 | S | Use a topic icon, or none. | `account_help` |

## Top 10 quick wins

1. F01: make the cancellation claim true for the price shown.
2. F02: put "Sponsored" back.
3. F11: go straight to checkout after sign-in.
4. F05: weekend chips on Home.
5. F06: stop repeating activities.
6. F09: correct the deals headline.
7. F10: fix the referral total and use one amount.
8. F13: no preselected date when moving a booking.
9. F17: "Show my ticket" on the confirmation.
10. F08: make the review bars match the rating.

## Three bigger bets

**1. "This Saturday" as the front door** (F04, F05, F06)
- *Before:* a search form, then rows led by the same activities.
- *After:* Home opens on the coming weekend with real sessions by morning, afternoon and evening. One search box understands "pottery", "Bandra" and "Saturday".

**2. Proof, not decoration** (F07, F08, F16)
- *Before:* cartoons, one shared trek photo, and a 4.9 the bars contradict.
- *After:* real session photos on every listing, the trial visit shown with its date and what was checked, and reviews with guest photos. The stickers frame the evidence instead of replacing it.

**3. A ticket that works with no signal, and in your language** (F14, F28, F32)
- *Before:* the QR code sits behind two taps and depends on data in memory.
- *After:* the next ticket is one tap from Home and is kept on the phone with the meeting point, host contact and SOS, in English, Hindi or Marathi.

## Flow metrics

Flows 1 to 3 were walked with real taps in the test app. Typing is counted as fields, not taps. The payment demo's own "Success" button is left out.

| Flow | Now | Target | What changes |
|---|---|---|---|
| 1. First open → Saturday → book → ticket | 16 taps, 3 fields, 13 screens | 9 taps, 3 fields, 9 screens | F05, F11, F12, F17 |
| 2. Four friends, split pay (from the experience page) | 10 taps, 0 fields, 4 screens | 8 taps | Offer the saved squad as one choice |
| 3. Cancel and understand the refund | 4 taps and a scroll, 4 screens | 4 taps | Already good; F18 wording only |
| 4. Passport area → quest → gold | 3 taps to open a quest, 2 screens. A self-guided check-in is about 5 more, from the code | 2 taps to a quest | Gold needs 10 quests, so it was not walked to the end |
| 5. Host: create → dates → check-in → payout | Create: about 16 taps, 5 photos and 3 fields. Add a date: 3 taps. Check-in: 2 taps, then one scan per booking. Payout: 1 tap. Mostly counted from the code | Create in about 12 taps | F29 |
| 6. Sign up with a friend's code | **Does not exist** | 0 extra taps from a link, 1 field by hand | F03 |

## Where the docs and the app disagree

- Checkout uses a "Pay ₹X" button; the design system describes slide to pay. Keep the button: it is clearer and more accessible.
- The host nav is white; the docs say ink (F30).
- The docs list a waitlist and "Message host" before booking. Both were removed on request, so the docs need updating.
- `night`, `mint`, `lilac` and `accentRed` are in the code's colour tokens but not in the design system.
- `DESIGN_SYSTEM.md` points to `DECISIONS.md`, which has been deleted from the working tree.

## What I couldn't test

- **A real phone.** Screens came from the app's test renderer in mock mode. I have not judged scrolling smoothness, start-up time, battery, sunlight or one-handed reach.
- **Real payments and UPI app switching.** The payment sheet is a stand-in.
- **Real networks.** Offline was simulated. In mock mode, many screens (experience, bookings, payments, friends) read local data directly, so they never show loading or error states. Those states were captured for results, deals, help and see all; reviews has loading only.
- **Camera, location, notifications, WhatsApp and calendar.** They need a device.
- **Dark mode.** Not supported, by decision.
- **Text at 200%.** Measured for overflow and cut-off text at 360×740, but no screenshots were saved.
- **Real content.** Names, ratings, prices and quests are seed data. F07, F08 and F15 are partly content problems, but the app has nothing that stops them reaching guests.
- **Motion.** Captures used reduced motion.

**Next:** reply with the IDs you approve. Nothing here has been implemented.
