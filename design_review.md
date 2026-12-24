ROLE
Act as the Head of Design at a world-class travel and experiences marketplace
(think the bar Airbnb sets for trust, clarity and polish). You are reviewing the
Elsewhrr Flutter app before launch. Judge it to that standard, but do NOT
copy Airbnb's or any other brand's visuals. Elsewhrr's own style (ink borders,
hard shadows, tilted stickers, ticket and stamp motifs, its own fonts and
colours) stays. Improve within it.

DO NOT CHANGE ANY CODE IN THIS TASK. Review only.

1. GATHER EVIDENCE FIRST
- Find and read the project's current design system, theme and colour
  tokens, and any docs describing the product and its rules. Treat what is
  in the code today as the truth if the docs disagree, and note any mismatch.
- Run the app in mock or test mode. Screenshot every screen and state at
  360x740 and 412x915, in light (and dark, if supported), and at text scale
  1.0 and 1.3. Include the empty, loading, error and offline states, not just
  the happy path.
- Walk these flows end to end and count taps, screens and fields for each:
    1. First open → find something for this Saturday → book it → see the ticket
    2. Book for 4 friends with split pay
    3. Cancel a booking and understand the refund
    4. Passport: pick an area → complete a quest → reach gold
    5. Host: create an experience → add dates → check guests in → see the payout
    6. Sign up with a friend's referral code
       If a flow doesn't exist in the app yet, say so and move on.
- Save everything in review/screens/ with clear names.

2. REVIEW AGAINST THESE AREAS
   a. First impression: within 5 seconds, does a new user know what Elsewhrr
   is, why it's different from District or BookMyShow, and what to do next?
   b. Discovery: browsing, filters, search, categories, the map, empty results.
   c. Trust on the experience page: photos, host profile, real reviews,
   what's included, duration, group size, meeting point, cancellation
   policy, safety. Could a nervous first-timer book with confidence?
   d. Price honesty: the price shown is the price paid. No surprises at
   checkout and no hidden fees. Flag any dark pattern or fake urgency.
   e. Booking and payment: steps, friction, UPI flow, failure and retry
   states, confirmation clarity.
   f. After booking: ticket, reminders, directions, check-in, what happens
   if the host cancels.
   g. Social and community: split pay, referrals, group features, Passport.
   Are they discoverable, understandable and worth doing?
   h. The host side: is it as clear as the guest side? Hosts are supply;
   friction there costs more than anywhere else.
   i. Visual craft: hierarchy, spacing rhythm, alignment, type scale,
   colour use, consistency with the design system, icon quality, image
   cropping, density on small screens.
   j. Copy: clarity, tone (friendly Gen Z, not cringe), jargon, error
   messages that say what to do next. Note where Hindi/Marathi would help.
   k. Accessibility: contrast (WCAG AA), 44px tap targets, screen reader
   labels, text scale 1.3 and 2.0, reduce motion.
   l. Indian reality: budget Android phones, slow or patchy networks, UPI
   app switching, data-light images, one-handed use.

3. OUTPUT: review/DESIGN_REVIEW.md
- A one-paragraph verdict, like a design head would give the CEO.
- A scorecard of 1–5 per area (a to l), with one line of reasoning each.
- A findings table with these columns: ID | Screen | Problem | Why it matters
  (cite the UX principle or heuristic) | Severity P0–P3 | Effort S/M/L |
  Recommendation | Screenshot file.
  P0 = blocks booking or breaks trust; P1 = loses users; P2 = friction;
  P3 = polish.
- Top 10 quick wins: high impact, small effort.
- 3 bigger bets that would raise the app to world-class, each with a short
  before/after description.
- Flow metrics: taps and screens per flow now, and the target after your
  fixes.
- Anything you couldn't test, and why.

RULES
- Be specific and blunt. "The price on the card is 12px and grey, so it reads
  as secondary" beats "improve hierarchy".
- Every finding needs evidence: a screenshot, a measurement or a quoted string.
- No changes that add fake urgency, hidden fees, dark patterns or extra
  data collection.
- Stop after writing the review. I will approve findings by ID before
  anything is implemented.