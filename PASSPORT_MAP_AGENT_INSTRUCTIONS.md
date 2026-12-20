# Elsewhrr Flutter app: build the Passport area map

**For:** the coding agent working on the Elsewhrr Flutter app.
**Date:** 19 December 2026.
**Design reference:** the "Elsewhrr passport: area map" design canvas. Its boards are "1 · Mumbai map (real shape)", "1b · Tapped: Ghatkopar", "2 · Ghatkopar quest list", "3 · Area complete: gold" and "4 · Later: India map". The founder will share screenshots or the link. Where this file and the canvas disagree, this file wins.

You are replacing the old Passport tab (a growing wall of badges) with an **area map**:

- Mumbai is drawn in its real shape and split into 24 areas.
- The user picks an area. The map zooms into it and shows the area's quests as pins.
- Any **10 quests** in an area earn that area's **gold stamp**. There are smaller steps at 3 (Bronze) and 6 (Silver).
- Later, the same system zooms out to an India map, where each city is unlocked separately.

Build it **on mock data first**. The backend for this feature does not exist yet. Section 9 says what to put in `BACKEND_QUESTIONS.md` so it can be built to match your app.

---

## 0. Read first

1. `docs/DESIGN_SYSTEM.md`. Use its colour, type, spacing, radius, border and shadow tokens everywhere.
   - The hex values in this file are only so you can match the canvas.
   - If a token you need is missing, add it to the design system file (and the theme) rather than hard-coding it.
2. `APP_AGENT_INSTRUCTIONS.md`, section 1 (rules) and the architecture: Riverpod providers, repositories, and the mock backend behind `--dart-define=BACKEND=mock`. Everything here follows the same pattern.
3. The two asset files shipped with this file (section 2).
4. This whole file, before you write code.

## 1. Rules for this feature

1. **No new map SDK.** Do not add Google Maps, Mapbox or map tiles to the Passport. The map is drawn in Flutter with `CustomPainter` from the shapes in `mumbai_map.json`. That keeps it free, offline, fast and on-brand.
   - A normal street map may still appear on an experience's own page (meeting point), as it does today.
2. **Credit the map data.** The shapes come from DataMeet under **CC BY-SA 2.5 India**.
   - Show the `attribution` string from the JSON in small text on the map, always visible and not covered by the bottom sheet.
   - Register the licence with `LicenseRegistry.addLicense` so it appears on the app's open-source licences page.
   - Keep `mumbai_map.json` and any edited version under the same licence. Copy the `license` block into `assets/passport/ATTRIBUTION.md`.
3. **The server decides progress and rewards** (this applies once the backend exists). The app never marks a quest complete on its own, and never issues a discount.
   - In mock mode, a local `MockPassportEngine` does it, so the UI can be built and tested.
4. **No paid shortcuts and no fake urgency.** Nothing in the Passport can be bought. Seasonal quests show their real months, with no countdowns.
5. **Location is asked for only at check-in**, with "while using the app" permission and a plain reason. Never collect location in the background. Never store the user's location history (section 6.3).
6. **Accessible by default.**
   - Every area and pin is a semantic button with a label.
   - A list view exists for people who can't use the map.
   - Animations respect `MediaQuery.disableAnimations`.
   - Tap targets are at least 44×44 logical pixels.
7. Log the decisions you make on your own in `DECISIONS.md`, and your progress per phase in `PROGRESS.md`.

## 2. Assets you are given

Copy both files to `assets/passport/` and list the folder in `pubspec.yaml`.

### 2.1 `mumbai_map.json` (the map)

```jsonc
{
  "schema": 1,
  "city_id": "mumbai",
  "view_box": [358, 540],          // all shapes, labels and bounds use these map units
  "projection": { ... },           // converts lat/lng to map units, see 2.3
  "attribution": "Ward boundaries: DataMeet, CC BY-SA 2.5 IN",
  "license": { ... },
  "outline": "M..L..Z",            // whole-city outline, drawn under the areas as a white shoreline
  "areas": [
    {
      "id": "ghatkopar",           // stable id used everywhere
      "ward": "N",                 // municipal ward code, for reference only
      "name": "Ghatkopar",         // full name, used in the sheet and headers
      "short_name": "Ghatkopar",   // map label
      "path": "M236.4 221.3L...Z", // SVG path data in map units; only M, L and Z, absolute coordinates
      "label": [236.4, 263.4],     // where to put the label (always inside the shape)
      "bounds": [196.2, 221.3, 282.2, 305.7]  // x0, y0, x1, y1, used to zoom to the area
    }
    // 24 areas in total
  ],
  "water_labels": [ { "text": "ARABIAN SEA", "at": [22, 300], "vertical": true }, ... ]
}
```

An area's `path` can hold several closed shapes (islands): every `M` starts a new sub-path.

### 2.2 `mock_passport.json` (mock data only)

- `rules`: Bronze at 3, Silver at 6, Gold at 10, a target of 12 quests per area, at least 10 non-seasonal quests before an area can go live, and the gold reward (₹200 = `20000` paise, valid 60 days).
- `areas`: per area, `status` (`live` or `coming_soon`) and how many quests the user has completed.
  - Colaba and Dongri are gold.
  - 7 areas are in progress, including Ghatkopar at 4.
  - 7 areas are coming soon.
- `quests`: 12 per live area (204 in total).
  - Each has `id`, `area_id`, `sort`, `title`, `kind`, `meta`, `experience_id` (booked quests only), `location` (`lat`, `lng`, `radius_m`), `season` (`months`, seasonal quests only) and `completed`.
  - **Ghatkopar** has the real draft quest list.
  - Every other area has placeholder titles ("Sample quest 3 in Bandra").
  - All coordinates are illustrative but sit inside the right area.
- `user.recent_area_ids`: the "carry on where you left off" shortcuts.

### 2.3 Lat/lng to map units

```
x = offset_x + (lng - min_lng) * cos_lat * scale
y = pad      + (max_lat - lat) * scale
```

All five numbers are in `projection`. Put this in one pure function, `MapProjection.toMap(LatLng) → Offset`, with a unit test (section 8). Quest pins come from real lat/lng, so pins placed by the backend later will land in the right spot.

## 3. Data model and repository

Create `lib/features/passport/`:

```
passport/
  data/
    passport_repository.dart        // abstract interface
    mock_passport_repository.dart   // reads the two assets, uses MockPassportEngine
    mock_passport_engine.dart       // tier maths, check-in rules, gold reward, mock only
  domain/
    city_map.dart                   // CityMap, MapArea, MapProjection, parsed Paths
    area_quest.dart                 // AreaQuest, QuestKind, QuestSeason
    area_progress.dart              // AreaProgress, Tier, AreaStatus
    check_in.dart                   // CheckInRequest, CheckInResult
    svg_path_parser.dart            // M/L/Z parser → dart:ui Path
  ui/
    passport_screen.dart            // the tab: header + map + sheet
    city_map_view.dart              // painter, camera, gestures, overlays
    city_map_painter.dart
    area_sheet.dart                 // the 3 bottom sheet states
    area_quests_screen.dart         // "See quests" list
    quest_detail_sheet.dart
    check_in_flow.dart
    tier_up.dart                    // Bronze/Silver toast + Gold full screen
    area_list_view.dart             // accessible list alternative
    india_map_screen.dart           // behind a flag, section 7
  passport_providers.dart
```

Interface (keep these names, because the Supabase version will implement the same one):

```dart
abstract class PassportRepository {
  Future<CityMap> cityMap(String cityId);                  // shapes; cached after first load
  Future<CityPassport> cityPassport(String cityId);        // per-area status + progress + summary counts
  Future<AreaDetail> area(String areaId);                  // area + its quests + user progress
  Future<CheckInResult> checkIn(CheckInRequest request);   // self-guided quests only
  Future<List<AreaStamp>> stamps();                        // gold stamps for the profile
}
```

Main types:

- `QuestKind`: `booked`, `selfGuided`, `seasonal`, `social`.
- `Tier`: `none`, `bronze`, `silver`, `gold`. Thresholds come from `rules` (the server later), never constants in widgets.
- `AreaStatus`: `live`, `comingSoon`.
- `CityPassport` holds `goldCount`, `inProgressCount` and `areaCount` for the header chips. "In progress" means between 1 and 9 completed.

Parse all 24 paths **once** when the map loads and keep the `Path` objects in `CityMap`. Never parse inside `paint()`.

## 4. The Passport tab (boards 1 and 1b)

### 4.1 Layout, top to bottom

1. **Header row.** A "Passport" sticker on the left (tilted −3°, sun fill, 2 px ink border). A `Mumbai | India` segmented control on the right. India only appears when the flag in section 7 is on; otherwise show the Mumbai title alone.
2. **Search field:** "Search an area, like Bandra". Filters areas by `name` and `short_name`, case-insensitive. Picking a result selects that area (same as tapping it).
3. **Summary chips:** "2 gold", "7 in progress", "24 areas", from `CityPassport`.
4. **Map card.**
   - Rounded 22, 2 px ink border, light water fill with a subtle wave pattern.
   - It fills the space between the chips and the bottom sheet.
5. **Bottom sheet**, floating above the nav bar.
   - Rounded 20, 2 px ink border, hard 4 px ink shadow.
   - Three states (4.4).
6. The app's normal bottom navigation.

### 4.2 Drawing the map (`CityMapPainter`)

- **Fit.** Scale the 358×540 view box to fit the map card with 8 px padding. Keep the aspect ratio and centre it.
- **Draw order:**
  1. Water.
  2. The city `outline` in white, with a thick white stroke for a shoreline.
  3. Each area filled by status.
  4. Area borders.
  5. The selected area's border on top.
- **Fills:**

  | State | Fill |
  |---|---|
  | Gold (10+ done) | sun / gold `#FFC233` |
  | In progress (1 to 9) | sky `#A9D4FF` |
  | Live, not started | white |
  | Coming soon | light grey `#E9EDF3` with diagonal hatching `#CDD5E0` (clip to the path, then draw lines) |

- **Borders:** ink `#0E1726` at 1.2 px. The selected area gets blue `#2563EB` at 3.5 px.
  - Widths are **on screen**: divide by the current zoom so borders don't get thick when zoomed.
  - While an area is selected, draw the other areas at 55% opacity.
- **Water labels** ("ARABIAN SEA", "THANE CREEK") are vertical small caps in a muted blue. Show them only at city zoom.
- **Labels and pins are widgets, not paint.** Lay them over the map in a `Stack`. Position each by converting its map point to the screen with the current camera matrix. Then text stays sharp and its size doesn't change with zoom.
- **Credit line** (`attribution`) in the bottom-right corner of the map card, 8 px text on a translucent white pill.

### 4.3 Camera, gestures and selection

- **Zoom and pan.** Use `InteractiveViewer` with a `TransformationController`: pinch zoom 1× to 4×, pan limited to the map.
- **Selecting an area.** When the user selects an area by tap, search or a shortcut chip, animate the controller to fit that area's `bounds`:
  - Leave a 45 px margin left and right and 35 px top and bottom.
  - Count only the part of the map card **not covered by the bottom sheet**.
  - Cap the zoom at 3.2×.
  - Use `Matrix4Tween`, 450 ms, ease. With reduce motion on, jump with no animation.
- **Tap hit testing.**
  1. Turn the tap into map units with `controller.toScene()`, then undo the fit scale.
  2. Check `Path.contains` on each area, last drawn first.
  3. If nothing is hit, pick the nearest area whose label is within 12 screen px. This helps with the tiny southern areas, Kalbadevi and Dongri.
  4. A tap on water or outside the city clears the selection and zooms back out.
- **"All Mumbai" button**, top-left of the map card, only while an area is selected. It clears the selection and animates back to the full city.
- **Hint pill**, top-right, only at city zoom and before any selection: "Tap an area · pinch to zoom".
- **Labels at city zoom:** use `short_name` in 9 px bold ink with a white halo.
  - To avoid crowding, hide the labels of Matunga, Santacruz, Andheri East, Parel and Kurla at city zoom.
  - Better still, hide any label whose box overlaps one already placed, in a fixed priority order.
- **Labels when zoomed:**
  - The selected area's own label is hidden (the sheet names it).
  - Neighbour labels show at 75% opacity, 11 px, and only if they are inside the visible map and not under the "All Mumbai" button or the credit line.

### 4.4 Bottom sheet states

| State | Shows | Actions |
|---|---|---|
| **Nothing selected** | "Pick an area to explore" and "Or carry on where you left off:" | Up to 3 chip buttons from `recent_area_ids` (name + "4/10"). Tapping one selects that area. If there are none, show the 3 areas with the most progress. |
| **Area selected** | Area `name`, tier chip, 10-segment progress bar, one line of text | The main button changes with state, see below. |
| **Quest selected** (pin tapped) | "‹ Ghatkopar · Quest 5 of 12", the quest title, kind tag, `meta` | Button by kind, see 5.2. The "‹ Ghatkopar" link goes back to the area state. |

What the area state shows:

- **Coming soon.** Line: "Hosts are being added here. We will tell you when it opens." Button: **Notify me**, which saves a preference (mock: local).
- **Gold.** Line: "Area complete. Your gold stamp is in your profile." Button: **See stamp**.
- **Live, otherwise.** Line: "4 of 10 done · 2 more to Silver". If the area has pins, it reads "Tap a pin on the map, or see the full list." instead. Button: **See quests**.

Tier chip colours: Bronze `#F3C9A6`, Silver light grey, Gold sun, New white, Coming soon grey.

The sheet must never cover the map's credit line or the "All Mumbai" button. On screens under 700 px tall, shrink the map card rather than overlapping more.

### 4.5 Quest pins

- Show pins only for the selected area, and only for its `live` quests that have a `location`.
- **Look:** a 30 px circle with a 2 px ink border and a hard 2 px shadow.
  - Fill: mint `#9BE0B0` with a tick if done; otherwise by kind (booked sun, self-guided sky, seasonal lilac `#C9B8FF`, social mint).
  - It shows the quest's `sort` number.
  - The selected pin is ink-filled with white text, scaled 1.2×, and drawn on top.
- **Tap target** is 44×44 even though the circle is 30. Semantics label: "Quest 5: Farsan trail…, not done".
- **Clustering.** If two pins are closer than 36 screen px at the current zoom, merge them into one count bubble ("3"). Tapping a bubble zooms in by 1.5× around it.
- Pins animate their position with the camera. Don't rebuild the whole map widget on every camera tick: listen to the controller and rebuild only the overlay.

### 4.6 List view (accessibility and small screens)

A "List" icon button next to the search field switches the map card to a scrollable list.

- Each row shows the area name, status and progress, for example "Ghatkopar · Bronze · 4 of 10".
- Live areas come first, sorted by progress.
- Tapping a row opens the area quest list (section 5).
- Screen readers announce the map card as "Map of Mumbai areas, 24 areas. Use the list button for a list." The list view is always reachable.

## 5. Area quest list (board 2)

Opened from **See quests**, a pin's "See all", or a list row. It scrolls.

1. **Hero** (sky gradient):
   - A "Map" back button and a share icon.
   - A region sticker, for example "CENTRAL SUBURBS · EAST". Add an optional `region_label` to areas in mock data; hide the sticker if it's missing.
   - The area `name` in large display type, and a one-line description (optional `description` field).
2. **Stamp ladder card:**
   - "4 of 10 quests" with "Any 10 of 12 earns gold".
   - Three stamp circles: Bronze (earned: filled and tilted, with a tick), Silver and Gold (dashed outline with the number). Under each: "Earned", "2 to go" or "₹200 off + stamp".
   - Then the 10-segment progress bar.
3. **Filter chips:** All 12, Book, Self-guided, Seasonal.
4. **Quest rows:**
   - A number circle (a tick on mint when done), the title, a kind tag and `meta`.
   - Done rows have a faint green background. Don't strike through the title.
   - Tapping a row opens the quest detail sheet.
5. **Footnote:** "Booked quests count when the host checks you in. Self-guided quests need a photo taken at the spot. Seasonal quests are extras: you never need them for gold."

### 5.1 What counts (mock engine now, server later)

- A quest counts **once** per user.
- **Booked:** counts when the host checks the guest in (the booking becomes `attended`). Booking, cancelling or not showing up doesn't count.
- **Self-guided:** counts after a successful check-in (section 6).
- **Seasonal:** counts like booked or self-guided, but only during its months. It's an extra and never required.
- **Social:** counts when the user attends any experience in this area on one booking with 3 or more friends who also attend. It counts for each of them.
- Tiers come from completed counts. **Gold is permanent:** if quests are later retired or edited, a gold area stays gold, and a completed quest stays counted.
- An area is `live` only when it has at least 10 non-seasonal live quests. Otherwise it's `coming_soon` and can't be started.

### 5.2 Quest detail sheet and its button

| Kind | Not done | Done |
|---|---|---|
| Booked | **See times**: opens the experience page for `experience_id` (existing screen) | **Done · see photo** (or "Done" if there's no photo) |
| Self-guided | **Check in here**: starts section 6 | **Done · see photo** |
| Seasonal | In season: as booked or self-guided. Out of season: **Remind me**, which saves a reminder preference for the season's first month | Done |
| Social | **Invite friends**: shares the referral link (existing share sheet) and explains the rule in one line | Done |

## 6. Self-guided check-in

### 6.1 Flow

1. **Explain first** (sheet): "We'll check you're at the spot and ask for one photo. We don't keep your location." Button: **Continue**.
2. **Ask for location** (`geolocator`, while in use).
   - If denied: explain how to turn it on, with a button to app settings, and stop.
   - Never ask again on the same screen in a loop.
3. **Get one reading**, high accuracy, 15 s timeout.
   - Within `radius_m` (150 by default) and accuracy ≤ 100 m: continue.
   - Accuracy worse than 100 m: "Your location isn't precise yet. Step outside or wait a moment." with **Try again**.
   - Too far away: "You're about 1.2 km away. Check in when you get there." Offer **Directions**, which opens the maps app through `url_launcher` with the quest's lat/lng.
   - On Android, if `Position.isMocked` is true: "We couldn't confirm your location." Don't accuse the user, and don't allow the check-in.
4. **Photo:** camera only (`image_picker`, `ImageSource.camera`). No gallery, so the photo is fresh.
   - Compress to at most 1600 px on the long side, JPEG quality 80, and strip EXIF data.
   - Show a preview with **Use photo** and **Retake**.
   - Add a toggle **"Show this photo on my public profile"**, off by default.
   - If it's on, add a required checkbox: "Everyone who can be recognised in this photo agreed to it being shown." Without it, the photo stays private.
5. **Submit** with `checkIn()`.
   - Success: mark the quest done, update the progress bar with a short fill animation, then run section 6.2.
   - Offline: queue it (reuse the offline queue from the main app if it exists), show "Saved. We'll check you in when you're back online.", and retry later.
   - In mock mode the engine accepts it if the distance and accuracy checks passed.

### 6.2 Tier-up moments

- **Bronze or Silver:** a celebratory toast or small sheet, "Silver in Ghatkopar · 4 more to gold", about 3 s. Haptic `lightImpact`.
- **Gold:** the full-screen celebration (board 3).
  - Dark ink background with a few confetti shapes. Skip motion with reduce motion on.
  - A large gold stamp: a circle with text on a circular path, "GHATKOPAR · MUMBAI · GOLD · 2026 ·", a star and "10/10". It pops in with a rotation.
  - "Ghatkopar is gold." with "gold." on a sun highlight.
  - The line "10 quests … 3 of 24 Mumbai areas done."
  - A reward card: "₹200 off your next experience · Anywhere on Elsewhrr · valid 60 days · added to your wallet". In production, show the reward details the server returns.
  - **Share to your story:** render the stamp card to an image (`RepaintBoundary.toImage`, 1080×1920, brand background, the Elsewhrr wordmark, no other brands' logos) and open `share_plus`.
  - **Next door:** the nearest live area that isn't gold yet (smallest distance between `label` points), for example "Next door: Powai · 0/10". It opens the map with that area selected.
  - Show the gold screen **once per area**. Keep a `seen_celebration` flag (mock: local; the backend already has this idea for badges).
- **Profile:** add a "Stamps" row that opens a grid of gold stamps, one per gold area, using the same stamp widget at a small size.

### 6.3 Privacy for check-ins

- Send the reading to the server only at the moment of check-in. Send lat, lng and accuracy once.
- Don't store it on the device, and don't log it in analytics or crash reports. Analytics may record `quest_id` and `result` (ok, too_far, low_accuracy, mocked) only.
- Remove EXIF data from photos before upload (it includes GPS).
- Update `store/data_safety.md`: "precise location, used only to confirm a quest check-in, not stored". Photos: user-provided, private unless the user makes them public.

## 7. India map, built now but hidden (board 4)

- Behind a remote or config flag `passport_india_view`, **off by default**.
- Make everything city-scoped: `cityMap(cityId)`, `cityPassport(cityId)`, assets at `assets/passport/<city_id>_map.json`. Adding Pune later should only need a new asset and data, not new code.
- The India screen has a hex-tile layout of cities in rough geographic positions (rows and columns in a small const list):
  - Mumbai is a gold, enlarged tile with "3 gold".
  - Every other city is a grey "soon" tile, not tappable, with a Semantics label "Pune: coming later".
  - The bottom card shows "Mumbai · 3 of 24 areas gold" with a progress bar.
  - "Which city should be next?" has a **Vote** button that opens a simple list of cities. The vote is saved locally in mock mode, and later sent to the backend.
- The `Mumbai | India` control switches between the two screens. Tapping the Mumbai tile goes back to the Mumbai map.

## 8. Tests

### Unit tests
- [ ] `svg_path_parser`: parses `M0 0L10 0L10 10Z`. A path with two `M` sub-paths gives two contours. Rejects or ignores unknown commands without crashing.
- [ ] Hit testing: Ghatkopar's `label` point hits `ghatkopar`, Colaba's hits `colaba`, a water point hits nothing. Each of the 24 label points hits its own area.
- [ ] `MapProjection.toMap`: every quest location in `mock_passport.json` lands inside its own area's `Path`.
- [ ] Tiers: 0→none, 3→bronze, 6→silver, 10→gold, 12→gold. Thresholds read from `rules`.
- [ ] Gold stays gold after a completed quest is removed from the area.
- [ ] Areas with fewer than 10 non-seasonal live quests are `comingSoon`.
- [ ] Camera fit: zooming to Ghatkopar keeps its whole `bounds` inside the visible map rect (excluding the sheet) at a 360×740 screen size. Zoom ≤ 3.2.
- [ ] Check-in rules: too far, low accuracy and mocked location are each rejected with the right result. Within radius is accepted.
- [ ] Pin clustering merges pins closer than 36 px and splits them when zoomed in.

### Widget tests (mock backend)
- [ ] Tapping Ghatkopar on the map selects it: the sheet shows "Ghatkopar", "Bronze" and 12 pins appear.
- [ ] Tapping pin 5 shows the farsan trail quest. "‹ Ghatkopar" returns to the area state.
- [ ] "All Mumbai" clears the selection, the hint pill comes back, and the pins disappear.
- [ ] Search "band" → choose Bandra → Bandra is selected.
- [ ] A coming-soon area shows **Notify me** and no pins.
- [ ] A gold area shows **See stamp**.
- [ ] The list view shows 24 rows, and every row has a Semantics label.
- [ ] With reduce motion on, selection jumps with no animation.
- [ ] The gold screen shows once, then not again for the same area.

### Screen sizes and text scale (no overflow errors in any)
- [ ] 320×568, 360×740, 390×844, 412×915, tablet 800×1280, and landscape 844×390.
  - On tablets and landscape, put the sheet in a side panel (≥ 700 px wide) instead of at the bottom.
- [ ] Text scale 1.0, 1.3 and 2.0. The sheet grows and scrolls; nothing is cut off. At 2.0, map labels may hide, but the sheet and list must work.
- [ ] Light and dark theme, if the app has dark mode. Map colours come from tokens.

### Manual checks on a real Android phone
- [ ] Pinch, pan and select stay smooth (no dropped frames in the profile build) on a mid-range phone.
- [ ] A check-in works outdoors. Denying location shows the settings route. Airplane mode queues the check-in.
- [ ] The shared story image looks right in the share sheet.

## 9. Backend to request (write this into `BACKEND_QUESTIONS.md`)

The current backend has `quests`, `quest_items` (each linked to an experience), `user_quest_progress` and `user_badges`. That covers booked quests, but not areas, self-guided check-ins, seasons or area tiers. Ask for:

1. Tables:
   - `areas`: id, city_id, slug, name, short_name, region_label, description, status, sort, map_version.
   - `area_quests`: id, area_id, kind, title, meta, experience_id, lat, lng, radius_m, season_months, sort, is_live.
   - `user_area_quest_completions`: user_id, quest_id, completed_at, source (booking, check_in, social), photo_path, photo_public, people_consent.
   - `user_area_stamps`: user_id, area_id, tier, gold_at, reward_promo_id, seen_celebration.
   - Thresholds and the reward in `app_config`.
2. RPC `passport_city(city_slug)`: areas with status, the user's completed count and tier, summary counts and `recent_area_ids`.
3. RPC `passport_area(area_id)`: the area, its live quests and the user's completions.
4. Edge function `passport-check-in`:
   - Takes quest_id, lat, lng, accuracy, is_mocked and the photo upload path.
   - Checks distance and accuracy on the server, and rate limits.
   - Stores the completion, **not** the raw location.
   - Returns the new count and tier, and the reward when gold is reached.
5. Trigger: when a booking becomes `attended`, complete the matching booked and social quests for each attendee.
6. Gold issues a single-use promo (₹200, 60 days) through the existing promo system. Server decides; the app only shows it.
7. Storage: a private `passport-photos` bucket. Public copies only when `photo_public` and `people_consent` are both true.

Until then, `MockPassportRepository` is the only implementation. Keep it working behind `BACKEND=mock` after the real one arrives.

## 10. Phases

| # | Phase | Done when |
|---|---|---|
| 1 | Assets, parser, projection, domain types, mock repository | Unit tests pass (parser, hit test, projection, tiers). |
| 2 | Map view: painter, fit, pinch, tap select, zoom-to-area, labels, credit line | The map widget tests pass on 360×740 and 390×844. |
| 3 | Bottom sheet states, pins, clustering, search, list view | The sheet, pin, search and list widget tests pass. |
| 4 | Area quest list and quest detail sheet | All 4 kinds show the right button. |
| 5 | Check-in flow, tier-up toast, gold screen, share image, profile stamps | Check-in unit tests pass; the manual outdoor check works. |
| 6 | India view behind the flag, city-scoped assets | The flag off hides India completely; the flag on shows board 4. |
| 7 | Screen sizes, text scale, dark mode, accessibility pass | The whole section 8 checklist is ticked. |

## 11. When you finish

Reply with:

- what you built, phase by phase;
- screenshots of the map at city zoom, zoomed into Ghatkopar with a pin selected, the quest list and the gold screen, on 360×740;
- the test results;
- anything you decided on your own (from `DECISIONS.md`);
- what you wrote in `BACKEND_QUESTIONS.md`.
