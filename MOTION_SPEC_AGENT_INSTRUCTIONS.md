# Elsewhrr Flutter app: planned motion, haptics and signature interactions

**For:** the coding agent working on the Elsewhrr Flutter app.
**Updated:** 20 December 2026.
**Status:** planned; the current app has existing local motion helpers but does not implement this full motion layer, Passport ink-in sequence or stub swap. Do not describe these features as complete until the phases and tests below are finished.
**Builds on:** `docs/03 Design system/DESIGN_SYSTEM.md`, `README.md` and `PASSPORT_MAP_AGENT_INSTRUCTIONS.md`. Where this file changes the Passport map spec, this file wins (section 5.1 says exactly what changes).

This document specifies a future motion layer for the working app. The design stays as it is: thick ink borders, hard shadows, tilted stickers, the marigold ticket logo and Bricolage Grotesque headings. Motion should make those things behave like the **paper objects they look like**.

---

## 0. The idea in one line

> **Everything in Elsewhrr is printed, stuck or stamped.**
> Buttons press into the page. Stickers slap on. Tickets tear. Stamps thud. The map gets printed in ink as you explore.

Every animation must fit one of those five verbs. If it doesn't, it doesn't ship.

## 1. Rules

1. **It must be our own.** Don't copy another app's gestures, screens, characters, sounds or names. In particular:
   - no phone shaking;
   - no live friend locations;
   - no fog-of-war cloud graphics.
   
   Our metaphors are paper tickets, rubber stamps, stickers and risograph print (a halftone-dot printing look). Use nothing else.
2. **Hard, not soft.**
   - No blur, glow, glassmorphism, gradients in motion or `BackdropFilter`.
   - Shadows stay hard offset blocks (the design system's 2 to 4 px ink offsets) and move by changing that offset.
3. **Quick.**
   - Most motion takes 90 to 240 ms.
   - Only celebrations run longer, and they are rare: tier-ups, gold and the first booking.
   - Never make the user wait for an animation: taps during one are accepted, and the animation jumps to its end.
4. **Reduce motion is respected everywhere** (section 7).
5. **It runs smoothly on a budget phone.**
   - The reference device is a mid-range Android phone with 4 GB RAM (around ₹12,000 to ₹15,000).
   - Every motion must hold 60 fps there in a profile build.
6. **Location is still used only at check-in.** Nothing in this file adds location tracking. The stub swap (section 6) uses a QR code, not location or Bluetooth.
7. Log the decisions you make on your own in `DECISIONS.md`, and your progress in `PROGRESS.md`.

## 2. Motion tokens

Put these in `lib/core/motion/motion_tokens.dart`. No widget may hard-code a duration, curve or spring.

### 2.1 Durations

| Token | ms | Used for |
|---|---|---|
| `press` | 90 | Button and card press down |
| `quick` | 160 | Fades, sheet content swaps, list items |
| `base` | 240 | Sticker slap, tab pill slide, chip select |
| `slow` | 400 | Ticket tear, sheet open |
| `map` | 520 | Map zoom to an area |
| `hero` | 700 | Stamp landing, gold flood |

### 2.2 Curves

| Token | Value | Feel |
|---|---|---|
| `snap` | `Cubic(0.2, 1.4, 0.4, 1)` | Lands with a small overshoot, like a sticker slapped down |
| `settle` | `Curves.easeOutCubic` | Slides that stop cleanly |
| `drop` | `Cubic(0.55, 0, 0.9, 0.4)` then `snap` | Falls, then lands (stamps, pins) |
| `linear` | `Curves.linear` | Press down only |

Map zoom uses `snap`, with the overshoot capped at 3% of the zoom change.

### 2.3 Springs

| Token | Mass / stiffness / damping | Used for |
|---|---|---|
| `sticker` | 1 / 520 / 26 | Press release, chips, pins |
| `sheet` | 1 / 380 / 32 | Bottom sheet drag and release |
| `paper` | 1 / 260 / 22 | Torn ticket halves, falling stubs |

### 2.4 Haptics

Put a wrapper in `lib/core/motion/haptics.dart`. It must:

- respect a **Haptics** on/off switch in Settings (on by default);
- do nothing on devices without haptics;
- never fire more than once per 80 ms.

| Event | Haptic |
|---|---|
| Any button, chip or tab press release | `selectionClick` |
| A map area is selected, a pin is dropped, a sticker lands | `lightImpact` |
| Ticket tears (booking confirmed, stub swap, check-in) | `mediumImpact` |
| Bronze or Silver stamp lands | `mediumImpact` |
| Gold stamp lands | `heavyImpact`, then `lightImpact` 120 ms later |
| Error (too far away, payment failed) | `vibrate` pattern off; use `lightImpact` twice, 90 ms apart |

No haptics on scroll, page change or loading.

## 3. The building blocks

Make each of these one reusable widget in `lib/core/motion/`, and use them everywhere. Don't make one-off animations.

### 3.1 `PressableSticker`: the press

For every button, tappable card, chip and pin.

- **On press down,** over `press` with a `linear` curve:
  - move the child right and down by its shadow offset (4 px for buttons, 2 px for chips);
  - shrink the hard shadow offset to 0.
  
  It looks pressed into the page.
- **On release,** spring back with `sticker` and play the `selectionClick` haptic.
- **When the press is cancelled** (the finger drags away), spring back with no haptic.
- **Disabled:** no press motion, the shadow stays at 0, 50% opacity.

### 3.2 `SlapIn`: a sticker appears

For chips, tier badges, labels like "BRONZE" and "AREA COMPLETE", and the "Passport" sticker.

- **Start:** scale 1.15, rotation = the resting tilt + 8° (flip the sign at random but seeded by the item id, so the same item always does the same), opacity 0.
- **End:** scale 1, the resting tilt (for example −3°), opacity 1.
- **Timing:** `base` with `snap`. The `lightImpact` haptic only for badges that mean progress.
- **Stagger:** 40 ms between items, at most 6 items. The rest appear without animation.

### 3.3 `RiseIn`: list items

For cards entering a list or feed.

- Move up 12 px and fade in, over `quick` with `settle`, with a 30 ms stagger.
- Only the first screen of items animates. Items scrolled into view later appear at once.

### 3.4 `TicketTear`: the signature moment

Elsewhrr's logo is a ticket, so tearing one is our "done" moment. One widget, three uses (section 4.4, section 6 and the host check-in).

- The ticket card has a dashed perforation line (2 px ink dashes) about 72% across.
- **The tear,** over `slow`:
  1. The perforation dashes flicker away one by one from the top (stagger 12 ms).
  2. The stub part separates by 6 px, rotates 6° clockwise, and falls 10 px with the `paper` spring.
  3. The main part rotates −2° and settles.
- The `mediumImpact` haptic fires at the moment of separation.
- The torn edge is drawn as a zigzag with an 8 px period on both halves. No texture images.

### 3.5 `StampDrop`: tiers and gold

- The stamp starts above its spot: scale 1.6, rotation −20°, opacity 0.
- It falls with the `drop` curve and lands at scale 1 and its resting tilt (−8°) at 220 ms.
- **On contact:**
  - squash to 0.96 for 60 ms and back;
  - **two ink rings** expand from the edge (2 px ink stroke, from 1.0 to 1.35 of the radius, fading out over 300 ms);
  - the haptic for the tier (2.4).
- It can be skipped: a tap jumps to the end state.

### 3.6 `RollingNumber`

For counters such as "4 of 10", "23% printed" and seats left.

- Digits roll vertically like a ticket counter over `base` with `snap`.
- Only the digits that change move. Use tabular figures so the width doesn't jump.

### 3.7 Other everyday motion

| Element | Motion |
|---|---|
| Tab bar, filter chips | The ink pill slides to the newly selected tab or chip: `base`, `settle` |
| Bottom sheet open and close | `sheet` spring. Content swapping between sheet states: crossfade over `quick` |
| Progress bar (10 segments) | Segments fill one after another, 60 ms apart. The newest one pops to scale 1.15 and back with `snap` |
| Loading skeletons | Blocks with a 2 px ink border, opacity pulsing 0.55 → 1 over 900 ms. No shimmer gradient |
| Pull to refresh | A small ticket stub peels down from the top edge, then snaps back |
| Toasts | `SlapIn` from the bottom, held 2.5 s, then slide down out over `quick` |
| Page transitions | Platform default. Don't add custom page transitions |

## 4. Where motion goes, screen by screen

| Screen | Motion |
|---|---|
| Home | `RiseIn` on the first cards. Category chips use `PressableSticker`. Thursday Drop cards: the "DROP" sticker gets `SlapIn` at 7 pm when the drop goes live (only while the screen is open) |
| Experience page | The price card and the main button use `PressableSticker`. Seats left use `RollingNumber` when they change, showing the real number only |
| Checkout | No decorative motion. Just presses and a progress state. Payment is not a place for fun |
| Booking confirmed | **`TicketTear`** of the new ticket, then the stub lands in "My trips" with `SlapIn`. First booking ever: plus a `SlapIn` "First ticket" sticker |
| My trips | Upcoming tickets show the perforation. Past ones show their torn stub |
| Passport map | Section 5 |
| Area quests | Stamp ladder: the earned stamp sits still, never re-animates. Quest done: its circle flips over to the tick over `base` (a Y-axis rotate, 0 → 90° shows the number, 90 → 180° shows the tick) |
| Tier up (Bronze or Silver) | Toast with a `StampDrop` mini stamp |
| Gold | The full screen from the Passport spec, using `StampDrop`. Confetti is paper only: small rectangles and ticket stubs, no circles or stars, 24 pieces at most, for 1.2 s |
| Host check-in (scan) | The guest's ticket on the host's screen does a `TicketTear`, meaning "punched" |

## 5. Ink-in map: the Passport, printed as you go

This replaces the flat area fills in `PASSPORT_MAP_AGENT_INSTRUCTIONS.md` section 4.2. The map now looks like a **risograph print that gets more inked in as you explore**. Unexplored Mumbai is paper; explored Mumbai is ink.

### 5.1 What changes in the map look

| Area state | New look (replaces the flat fill) |
|---|---|
| Live, 0 done | Paper white with a faint 1 px dot grid (`#E4E9F1`, 6 px spacing), so it reads as "not printed yet" |
| In progress, 1 to 9 done | Sky halftone dots (`#A9D4FF` on white). **The dot radius grows with progress:** 0.8 px at 1 done, up to 2.6 px at 9 done (linear). From 7 done, the dots start to touch |
| Gold (10+) | Solid sun `#FFC233`, plus a **misprint**: a second ink outline offset 2 px right and down at 35% opacity, like a slightly shifted print run |
| Coming soon | Unchanged from the Passport spec (grey hatch) |

Borders, the selected-area outline, labels and pins stay exactly as in the Passport spec.

The header chips gain one more: **"23% printed"**. That's completed quests across all live areas ÷ (live areas × 10), shown with `RollingNumber`.

### 5.2 The ink-in moment

When the user comes back to the map after completing a quest, through check-in or a host check-in:

1. The map zooms to that area (`map`, `snap`).
2. An **ink blot** spreads from that quest's pin position: a circle clipped to the area's path, growing from 0 to the area's size over `hero` with `settle`. Inside the circle, the halftone dots are drawn at the **new** size; outside it, at the old size.
3. The pin flips to its done tick (section 4, Area quests).
4. The progress bar and "4 of 10" update with `RollingNumber`. `lightImpact`.
5. If this quest made the area gold: when the blot finishes, the area floods solid sun from the blot outward over `slow`. The misprint outline slides in from 0 to 2 px. Then the gold screen opens.

It plays **once per completed quest**. Store the last ink-in shown per area on the device, and keep this ordering for the backend later. If several quests were completed while away, play one blot per quest, 150 ms apart, at most 3, then jump to the final state.

### 5.3 How to draw it fast

- Work out each area's halftone dot centres **once**, in map units, on a fixed 6 px grid clipped to the area's path. Cache them with the `CityMap`.
- Draw the dots with one `canvas.drawRawPoints` (round stroke caps) per area and state, not one call per dot.
- Cache each area's finished drawing as a `Picture` per progress level. While idle, the map repaints only the area that is animating.
- At city zoom, dots smaller than 0.6 screen px are skipped. Use a flat 50% tint of the same colour instead, so dense areas don't cost thousands of dots.
- Target: map city view with all 24 areas under 4 ms raster time on the reference phone. Measure it in profile mode and write the number in `PROGRESS.md`.

### 5.4 "My Mumbai print" share

A small icon button on the map's bottom-left corner: **Share my print**. It isn't part of the shared picture.

- It renders the map alone as a poster image, 1080 × 1350:
  - paper background, the inked areas, the misprint on gold areas;
  - the title "MY MUMBAI · 23% PRINTED" in Bricolage Grotesque;
  - the small Elsewhrr wordmark;
  - the DataMeet credit line, which the licence requires.
- No user name or photo unless they choose to add their first name.
- Shares through `share_plus`.

## 6. Stub swap: connect with people you met

**What it's for:** after an experience, especially a Stranger Sunday, two guests who got on can add each other in Elsewhrr without swapping phone numbers. It's our own interaction: **you swap ticket stubs.**

### 6.1 Rules

- Both people must have **attended the same experience session**, and it must have ended no more than 48 hours ago. The server checks this. In mock mode, use the same `session_id`.
- Mutual and opt-in: a connection exists only after one person scans the other's stub. Either can remove it at any time without the other being told.
- **What gets shared:**
  - first name, avatar, the experience and date you met;
  - the other person's Instagram handle, only if they added one to their profile and switched "Show to people I swap stubs with" on.
- **Never shared:** phone number, email, location.
- Block and report work from the connection's card. A block also stops you being matched in the same Stranger Sunday group again.

### 6.2 Flow

1. From the finished trip in My trips (or a push notification 30 minutes after the session ends: "Met someone you'd like to stay in touch with? Swap stubs"), tap **Swap stubs**.
2. The screen shows **your stub**: a small torn ticket stub with your first name, avatar, the experience name, and a QR code.
   - The QR holds a server-signed token tied to you and that session, valid for 5 minutes. It refreshes automatically, with a `RollingNumber` countdown of the real time left.
   - A **Scan a stub** button sits under it.
3. One person scans the other's stub with the camera (`mobile_scanner`, already in the app).
4. **On a successful scan, on both phones:**
   - the stub on screen does a reverse `TicketTear`: the two torn halves slide together and lock along the zigzag;
   - a 2 px ink ring pulses once;
   - `mediumImpact`.
   
   The other phone learns of the scan by realtime or the next poll. If it never hears, it shows the result the next time the screen opens.
5. Both see "You and Priya swapped stubs at Khau Galli evening crawl", with **Done** and **Add another**.
6. Connections appear in Profile → **Stubs**: a grid of collected stubs (first name, avatar, experience, date), newest first.

**When scanning fails:**

- Token expired: "This stub expired. Ask them to refresh it."
- Not the same session: "You can only swap stubs with people from your experience."
- Already connected: "You've already swapped stubs."
- Offline: queue the scan and confirm when back online. The torn-halves animation plays only once confirmed.

### 6.3 Backend to request (add to `BACKEND_QUESTIONS.md`)

- An edge function `stub-token` that returns a signed token for (user, session), valid 5 minutes.
- An edge function `stub-swap` that takes a scanned token. It checks that both attended, that the session ended no more than 48 hours ago, and that neither has blocked the other. It then creates the connection, rate-limited to 30 swaps per user per day.
- A table `stub_connections`: user_a, user_b, session_id, created_at, removed_by_a, removed_by_b.
- Realtime on that table for the "other phone" update.
- Included in the account export and deleted with the account.

Until then, build it on the mock backend.

## 7. Reduce motion and accessibility

When `MediaQuery.disableAnimations` is true, or the in-app **Reduce motion** setting is on (add it next to Haptics, defaulting to the system value):

- All moves, scales and rotations become an opacity crossfade of 120 ms at most, or an instant change.
- `TicketTear`: show the end state with a 120 ms fade.
- `StampDrop`: the stamp appears in place with a 120 ms fade.
- Ink-in: the area jumps to its new dot size, and gold fills instantly.
- No confetti.
- The map zooms instantly.
- Haptics still follow the Haptics setting, separately.

Also:

- Nothing important is shown only by motion. Every state change has text: "Bronze earned in Ghatkopar", "Stub swapped with Priya".
- Screen readers announce tier-ups and stub swaps with `SemanticsService.announce`.
- No flashing more than 3 times a second, anywhere.

## 8. Packages

- **Allowed:** `flutter_animate` (for `SlapIn`, `RiseIn` and staggers), Flutter's own `AnimationController`, `SpringSimulation` and `CustomPainter`.
- **Don't add Rive or Lottie for these.** Everything in this file is drawn in code, so it stays small, matches the design tokens and changes with the theme. Write the reason in `DECISIONS.md`.

## 9. Tests

### Unit tests
- [ ] The motion tokens exist and nothing else in `lib/` hard-codes a `Duration` for an animation. Add a lint or a test that searches for `Duration(milliseconds:` outside `motion_tokens.dart` and the allowed list.
- [ ] Halftone dot radius: 0 done → none, 1 → 0.8 px, 9 → 2.6 px, 10 → gold (no dots).
- [ ] "% printed" is computed correctly with coming-soon areas left out.
- [ ] Ink-in queue: 5 pending blots play 3, then jump to the final state.
- [ ] Haptics wrapper: nothing fires when the setting is off, and never twice within 80 ms.
- [ ] Stub swap error mapping: expired, wrong session, already connected, offline.

### Widget tests
- [ ] `PressableSticker` moves by the shadow offset on press down and back on release, and fires the release callback once.
- [ ] `TicketTear` reaches its end state and its completion callback fires. With reduce motion on, it's instant.
- [ ] `StampDrop` can be skipped by a tap.
- [ ] Map: completing a Ghatkopar quest in mock mode plays one ink-in and updates "4 of 10" to "5 of 10" and the % printed.
- [ ] Stub swap screen: a token refreshes after 5 minutes, and a mock scan shows the joined stubs and adds the connection to Profile → Stubs.

### Manual checks on the reference Android phone (profile build)
- [ ] Map at city zoom and while zooming: no dropped frames. Write the raster times in `PROGRESS.md`.
- [ ] Booking-confirmed tear, gold flood and confetti: smooth, and the haptics feel right (not buzzy).
- [ ] Reduce motion on: walk through booking, check-in and gold, with no movement left.
- [ ] Two real phones swap stubs on staging.

## 10. Phases

| # | Phase | Done when |
|---|---|---|
| 1 | Tokens, haptics wrapper, settings switches, `PressableSticker`, `SlapIn`, `RiseIn`, `RollingNumber` | Used on every button, chip and list. Unit tests pass |
| 2 | `TicketTear` and `StampDrop`, wired into booking confirmed, host check-in, tier toasts and the gold screen | Widget tests pass. Manual feel check done |
| 3 | Ink-in map: halftone looks, ink-in moment, % printed, Share my print | Map tests pass. Raster time recorded |
| 4 | Stub swap on mock data, plus the backend request | Stub tests pass. Two-phone mock demo recorded |
| 5 | Reduce motion pass and performance pass on the reference phone | Every section 9 item ticked |

## 11. Implementation handoff

When this work begins, update `PROGRESS.md` with the phase status and performance measurements, record decisions in `DECISIONS.md`, and add backend contract changes to `BACKEND_QUESTIONS.md`. Do not claim real-device validation until it has been performed.
