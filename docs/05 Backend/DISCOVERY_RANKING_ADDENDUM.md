# Elsewhrr discovery, ranking and quests at scale

Addendum to `BACKEND_RAZORPAY_BUILD_PROMPT.md` and `BACKEND_DATA_SPEC.md`. Migration: `0006_discovery.sql` (runs after `0005_storage.sql`). Tests: `disc_test.sql` with `disc_test_data.sql` (10,000 activities), 90 checks, all passing.

The home page is a set of rows, each ranked for the person looking at it. Every list in the app (rows, "See all", search, category pages) comes from one database function, `discover()`, with cursor pagination. Quests match listings by rules, so new listings join quests automatically. Rewards have per-user limits and monthly budgets.

---

## 1. What 0006 adds

| Part | Tables / functions | Purpose |
| --- | --- | --- |
| Search | `experiences.search_tsv` (generated), GIN and trigram indexes | Full-text search plus typo-tolerant title search |
| Listing scores | `experience_scores`, `refresh_experience_scores()` | One score per live listing, refreshed hourly |
| Behaviour | `user_events`, `user_category_affinity`, `refresh_user_affinity()` | What people view and click, turned into an interest score per category, refreshed nightly |
| Curated rows | `collections`, `collection_items` | Admin-made rows such as "Monsoon treks" |
| Ads | `sponsored_placements` | Paid placement, always labelled, never mixed into normal ranking |
| Quests at scale | new columns on `quests`, `private.quest_matches()`, `quests_for_experience()`, `draft_auto_quests()` | Rule-based quests and auto-drafted quests |
| Rewards | `reward_rules`, `reward_grants`, `private.reward_allowed()` | Limits and budgets for credits, XP, badges and promos |
| Lists | `discover()`, `home_feed()` | Ranked, personalised, paginated lists for the app |
| Settings | `app_config` key `ranking` | All weights, editable by admin without a release |

## 2. Home page rows

`home_feed(city, lat, lng, per_row)` returns the first page of every row, in this order, and drops empty rows.

| Order | Row key | Title in app | What it shows | Personalised | Sponsored card |
| --- | --- | --- | --- | --- | --- |
| 1 | `collection` (pinned) | Admin's title | Pinned curated collections | No | No |
| 2 | `near_weekend` | Near you this weekend | Open seats Fri 6 pm to Sun midnight, within 15 km | Yes | No |
| 3 | `for_you` | Picked for you | Everything, ranked for this person | Yes | Yes |
| 4 | `quest` | Continue your quest | Listings that count toward active quests, minus ones already done | Yes | No |
| 5 | `deals` | Deals ending soon | Listings with a live deal | Yes | No |
| 6 | `friends` | Your friends went | What friends booked in the last 90 days (only friends who allow it) | Yes | No |
| 7 | `trending` | Trending in the city | Most booked and viewed, same for everyone | No | No |
| 8 | `new` | New and rising | Listings from the last 30 days | No | No |
| 9 | `collection` | Admin's title | Other active collections | No | No |

New and signed-out users (no interests, no history) see "Popular in the city" in place of "Picked for you", and no friends row. `search` and `category` are also row keys, used by the search and category screens.

## 3. How priority is decided

Every live listing gets a **base score** each hour. Each request then adds the person's own signals.

**Base score (same for everyone)**

| Part | Weight | How it is measured |
| --- | --- | --- |
| Quality | 0.30 | Rating adjusted for review count: a 5.0 from 2 reviews counts less than 4.7 from 200 (prior 4.3, weight 10) |
| Demand | 0.25 | Bookings in 30 days, saves in 30 days, views in 7 days, compared with the busiest listing |
| Reliability | 0.15 | Host cancellation rate and reply time |
| Freshness | 0.15 | New listings start with a boost that fades over 30 days, so they are not buried |
| Availability | 0.15 | Open seats in the next 14 days |
| Star Host | +0.05 | Small lift for Star Hosts |

**Per request**

| Part | Weight | When |
| --- | --- | --- |
| Interest picked at sign-up | +0.25 | Personalised rows, if the category matches |
| Interest learned from behaviour | +0.30 × score | Personalised rows; score 0 to 1 per category |
| Distance | up to +0.20 | When the app sends a location; fades to 0 at 30 km |
| Search match | 1.5 × text rank | Search only |
| Row bonus | small | Trending: bookings; New: freshness; Deals: size of discount |
| Sold out | −0.5 | No open seats in 14 days: pushed down but still reachable |
| Same host again | −0.15 each | A host's 3rd, 4th … listing in a list, so one host cannot fill a page |
| Same category again | −0.03 each | On personalised rows after 6 of one category, so a food fan still sees other things |

Measured on 10,000 listings: a food fan's first page had 12 food cards of 20 (food is 1 in 8 listings); a user who only browsed treks had 11 of 20 treks; a host with 40 very popular listings took 1 of 20 trending cards.

Each card carries a short **reason** the app can show: "Matches your search", "Matches your interests", "Because you liked similar trips", "Near you", "New on Elsewhrr", "Popular this month".

Admin tunes weights in `app_config` → `ranking`. Change one value at a time and compare bookings per 100 home-page visits before and after.

**New**: cards show "New" for 30 days after a listing first goes live. Freshness and this tag both read `experiences.created_at`, so the server must set it to the approval time on first approval, and leave it alone on later edits. `discover()` should return `is_new`. Neither is in `0006_discovery.sql` yet.

## 4. Pagination and the API

Call from Flutter with `supabase.rpc('discover', params: {...})` or `rpc('home_feed', ...)`.

**`discover(p_rail, p_city, p_lat, p_lng, p_query, p_filters, p_cursor, p_limit)`**

- `p_limit`: default 20, maximum 50.
- `p_cursor`: `null` for page 1, then the `next_cursor` from the previous page. `next_cursor` is `null` on the last page.
- Cursor (keyset) pagination: fast on page 500 as on page 1, and no card repeats or goes missing between pages while scores are unchanged. Scores refresh hourly, so a very long scroll can see small shifts.
- Tested: walking all 196 pages of 50 reached every one of the 9,800 live listings exactly once.

**Filters (`p_filters`, all optional)**

```json
{ "category_ids": ["food","walks"], "neighbourhood_ids": ["<uuid>"],
  "min_price_paise": 0, "max_price_paise": 150000,
  "date_from": "2026-12-19", "date_to": "2026-12-21",
  "difficulty": ["easy"], "good_for_solo": true, "beginner_friendly": true,
  "max_km": 10, "collection_id": "<uuid>", "quest_id": "<uuid>",
  "quick": ["couples","groups","indoor","outdoor","beginner","family","trending"] }
```

`quick` is Home's chips; all must fit. The rules are in `lib/domain/discovery/quick_filter.dart`. Distances (`p_lat`, `p_lng`, `max_km`) are off in the app for now.

**Response**

```json
{ "rail": "for_you",
  "items": [ { "id": "…", "slug": "…", "title": "Kalavantin night trek", "category_id": "treks",
               "neighbourhood_id": "…", "price_paise": 149900, "from_price_paise": 112400, "has_deal": true,
               "deal_ends_at": "…", "rating_avg": 4.8, "rating_count": 212, "duration_minutes": 600,
               "good_for_solo": true, "next_slot_at": "…", "seats_left_14d": 9, "distance_km": 4.2,
               "host_name": "…", "is_star_host": true, "cover_url": "…",
               "quest": { "id": "…", "name": "Worli food trail", "done": 1, "required": 3 },
               "reason": "Matches your interests" } ],
  "next_cursor": "0.734512|5f…",
  "sponsored": { "id": "…", "title": "…", "label": "Sponsored", "placement_id": "…", "cover_url": "…" } }
```

The app shows the `sponsored` card at position 3 of the page, with its label. It is never one of the normal cards.

**Search**: full-text over title, tags, summary, meeting point and description, plus typo-tolerant title matching ("kalavntin" finds "Kalavantin night trek"). Uses the `simple` dictionary so Hindi, Marathi and place names match as typed.

## 5. What the app must log

The app logs behaviour so "Picked for you" can learn. Bookings and saves are read from their own tables; do not log them again.

| Event | When |
| --- | --- |
| `impression` | A card was on screen for about 1 second (batch these, see below) |
| `view` | The listing page was opened |
| `click` | A card was tapped |
| `search_click` | A search result was tapped (send the search words in `query`) |
| `share` | The listing was shared |
| `skip` | The user swiped past or tapped "Not interested" |

- Insert into `user_events` with `experience_id`, `event_type`, `rail` and, for search clicks only, `query`. The database fills in the user and time and refuses anything else.
- Send impressions in batches of 20 to 50 through an Edge Function `log-events`, with a cap of about 500 events per user per hour.
- Nobody reads the raw log from the app, including the user. Events older than 180 days are deleted nightly.
- Privacy (DPDP): include the user's events and interest scores in their data export, and delete them with the account (foreign keys cascade). Describe behaviour-based recommendations in the privacy notice.

## 6. Quests and rewards for 10,000 activities

**Two kinds of quest**

| Kind | How listings join | Use for |
| --- | --- | --- |
| `curated` | Admin adds each listing (`quest_items`) | Special trails, launches, partnerships |
| `rule` | Any live listing that matches: categories, neighbourhoods, tags, minimum rating, maximum price | Everything else; new listings join automatically |

- **Auto-drafting**: `draft_auto_quests(city, badge, min_listings, days)` drafts one rule quest per neighbourhood and category with at least `min_listings` live listings (for example "Food in Worli: try 3"). Drafts are switched off until an admin approves them in the Quest builder. Running it again adds no duplicates.
- **On cards**: `quests_for_experience(listing)` returns up to 3 quests the listing counts toward, with the user's progress. `discover()` includes the first one on every card.
- **Progress** (Edge Function, when a booking is marked completed): call `private.quest_matches(city)` for the listing, add it to `user_quest_progress.completed_experience_ids`, and when the count reaches `required_count`, set `completed_at` and grant the quest rewards.

**Rewards**

- `reward_rules` say what a trigger pays: credits, XP, a badge or a promo code. Triggers: `quest_complete`, `level_up`, `first_booking`, `review_posted`, `referral`, `streak`, `manual`.
- Each rule has a per-user limit per period (once, per day, per week, per month or unlimited), and credit rules can have a monthly budget in paise.
- Before paying, the Edge Function calls `private.reward_allowed(rule, user)`; if true, it inserts `reward_grants` (unique per rule, user and source, so a retry never pays twice) and the matching `credit_ledger`, `xp_events`, `user_badges` or promo entitlement row, all in one transaction.
- Admin writes rules; finance and support read them; users see only their own grants; only the server writes grants.

## 7. Background jobs (pg_cron)

| Job | Schedule | Time on 10,000 listings |
| --- | --- | --- |
| `refresh_experience_scores()` | Every hour at :07 | 0.13 s |
| `refresh_user_affinity()` | Daily 02:23 | Under 0.1 s on test data |
| Delete events older than 180 days | Daily 03:41 | — |

The migration schedules these when `pg_cron` is enabled (enable it in Supabase first). Also run `refresh_experience_scores()` right after a listing goes live, so it appears without waiting for the hour.

## 8. Speed and growth

Measured on a 2-core test database with 10,000 listings, 1,000 hosts and 24,000 bookings:

| Call | Time |
| --- | --- |
| Whole home page (9 rows) | 0.3 to 0.4 s |
| One personalised page of 20 | about 0.1 s |
| Typo search | about 0.04 s |
| Pages 1 and 2 | about 0.2 s |

- Cache the signed-out home page per city for 5 minutes at the edge (it is the same for everyone).
- Up to roughly 100,000 listings this design holds with a bigger database plan.
- Beyond that, add a denormalised card table filled by the hourly job, or move search and ranking to a search engine such as Typesense or Algolia. Keep `discover()` as the single API so the app does not change.

## 9. Security

Deny by default, as in `0004_rls.sql`:

- `experience_scores`: staff only (the app gets scores only through `discover()`).
- `user_events`: insert own only, read by staff only, never edited.
- `user_category_affinity`: own rows and staff.
- `collections`: everyone reads active ones; admin writes.
- `sponsored_placements`: admin writes; finance and the listing's host read.
- `reward_rules`: admin writes; staff read. `reward_grants`: own read; server writes.
- Score and interest refresh functions cannot be called from the app. `draft_auto_quests` checks for admin.

## 10. Decisions to confirm

1. **Sponsored listings**: they must be clearly labelled under consumer-protection rules on advertising and dark patterns; confirm wording with counsel. Price and daily caps live on `sponsored_placements`; billing is not built.
2. **Weights**: the defaults are a sensible start, not tuned. Review after the first month of real data.
3. **A/B testing**: not built. When needed, add a `ranking_variant` to `app_config` and log it with events.
4. **Migration numbering**: the sign-up trigger planned earlier moves to `0007`.
