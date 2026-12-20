# Backend for the Passport area map

Section 9 of `PASSPORT_MAP_AGENT_INSTRUCTIONS.md` is drafted as `docs/05 Backend/migrations/0008_passport_areas.sql`, with tests in `docs/05 Backend/passport_tests`. It has not been run on a real Supabase project.

## Requested, and drafted in 0008
1. Tables `areas`, `area_quests`, `user_area_quest_completions`, `user_area_stamps`; thresholds and the reward in `app_config.passport_rules`.
2. `passport_city(city_slug)` and `passport_area(area_id)`.
3. `passport_check_in(...)`: distance, accuracy and faked-location checks, a limit of 10 tries in 10 minutes, and no stored position.
4. A trigger that completes booked and social quests when a guest is checked in.
5. One ₹200, 60-day, single-use code when an area turns gold.
6. Also added: `passport_reminders` and `city_votes`.

## Still needed
1. The `passport-check-in` edge function that receives the upload and calls `passport_check_in`.
2. Stripping EXIF again on the server. The app already removes it.
3. Public copies of photos only when `photo_public` and `people_consent` are both true.
4. Sending the reminders: area opened, season started, quest bookable.

## Motion and stub-swap additions

These are specified in `MOTION_SPEC_AGENT_INSTRUCTIONS.md` but are not implemented in the backend yet:

1. `stub-token`: return a server-signed token for `(user_id, session_id)`, valid for five minutes.
2. `stub-swap`: verify that both users attended the same session, it ended within 48 hours, neither user blocked the other, and the daily limit is not exceeded.
3. `stub_connections`: store the two users, session, creation time and per-user removal state. Include connections in account export and account deletion.
4. Realtime updates for the other phone, with offline scans queued client-side and accepted only after server confirmation.
5. Public Instagram handles are opt-in and must never expose phone number, email or location.

## Questions
1. 0008 deletes the old badge and quest tables. Is any of that data live and worth keeping?
2. Should past trips count toward areas when this launches? The draft says no.
3. Who checks photos made public, and how fast?
4. Is the cost of the ₹200 gold reward carried by Elsewhrr, as drafted, or shared with hosts?

## Phase 4 mock contract

The app now exercises this contract locally without Supabase: a five-minute,
signed-token-like stub payload is issued per attended `session_id`; swaps
validate attendance, the 48-hour window, blocks and duplicate connections.
Offline scans are queued in the device mock store and replayed when the fault
switch is cleared. Production edge functions must preserve these checks,
make reciprocal rows atomically, and return stable error codes (`expired`,
`wrong_session`, `already_connected`, `offline`).
