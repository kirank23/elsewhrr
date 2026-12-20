# Progress: Passport area map and motion

| # | Phase | State |
|---|---|---|
| 1 | Assets, parser, projection, domain types, mock repository | Built, with unit tests |
| 2 | Map view | Built, with widget tests |
| 3 | Sheet, pins, clusters, search, list | Built, with widget tests |
| 4 | Area quest list and quest sheet | Built, with widget tests |
| 5 | Check-in, tier-up, gold screen, share picture, stamps | Built, with tests on a stand-in for the phone's location and camera |
| 6 | India view behind `passport_india_view` (off) | Built, with a widget test |
| 7 | Sizes, text scale, accessibility | Automated checks built. The app has no dark theme |

**Still to check on a real Android phone:** smooth pinch and pan in a profile build, a check-in outdoors, the refused-location route, airplane mode, and the story picture in the share sheet.

## Motion spec

The motion specification in `MOTION_SPEC_AGENT_INSTRUCTIONS.md` is being delivered in phases. Phase 1 is complete; TicketTear, StampDrop, the Passport ink-in sequence and stub swap remain future phases.

## Motion phase 1 (20 December 2026)

| Deliverable | State |
|---|---|
| Shared motion tokens | Built |
| Throttled haptics wrapper | Built; settings-aware |
| Haptics / Reduce motion settings | Built in Account settings (local app state) |
| PressableSticker, SlapIn, RiseIn, RollingNumber | Built and unit/widget tested |

## Motion phase 2 (20 December 2026)

| Deliverable | State |
|---|---|
| Reusable TicketTear | Built; booking confirmation and host check-in wired |
| Reusable StampDrop | Built; bronze/silver tier sheet and gold celebration wired |
| Focused widget coverage | Built; completion, skip, and reduce-motion cases |

Passport ink-in and stub swap remain deferred. No real-device performance or haptic-feel validation has been performed.

## Motion phase 3 (20 December 2026)

| Deliverable | State |
|---|---|
| Passport halftone / misprint visuals | Built in the existing map painter |
| Ink-in animation | Built for newly completed areas with reduce-motion support |
| `% printed` header chip | Built; coming-soon areas excluded |
| Share my print | Built from the mounted map boundary via `share_plus` |
| Focused domain tests | Added for dot radii and printed percentage |

Stub swap remains deferred. The existing Passport domain test suite still has one pre-existing seasonal fixture failure; the new phase-three assertions pass.

Targeted motion tests pass locally when Flutter test dependencies are available. TicketTear, StampDrop, Passport ink-in, stub swap, broad widget migration, and profile-device performance measurements remain deferred to later phases.

## Motion phase 4 (20 December 2026)

| Deliverable | State |
|---|---|
| Mock signed-token-like issuance and five-minute refresh | Built |
| Same-session, attended, 48-hour, block and duplicate checks | Built |
| Scan/success/error states and offline queue | Built in mock mode |
| Profile → Stubs grid and reusable reverse TicketTear | Built |
| Focused unit/widget coverage | Pending targeted test run |

No real Supabase backend or two-device staging validation is claimed.
