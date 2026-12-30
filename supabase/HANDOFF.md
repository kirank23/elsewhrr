# Elsewhrr backend: start here

Updated 24 Dec 2026. For the developer connecting the app to Supabase and Razorpay.

## Where things stand

| Part | State |
| --- | --- |
| Database: tables, access rules, storage folders, search and ranking | Written. 19 migration files, 524 checks on a local Postgres 17. Not yet loaded into a real Supabase project |
| Server functions (Edge Functions) | **Not written.** The list is below |
| Razorpay, SMS, push, email | **Not connected** |
| Flutter app | Complete on sample data. Its repositories have to be swapped for Supabase ones |

The rules the server functions must follow already work in the app's demo backend, in Dart, with tests. Port them; don't reinvent them.

## Files

| Read | File | For |
| --- | --- | --- |
| 1 | `supabase/HANDOFF.md` | This page |
| 2 | `supabase/SETUP.md` | Creating the test project, loading the database, adding functions and secrets |
| 3 | `docs/05 Backend/BACKEND_RAZORPAY_BUILD_PROMPT.md` | The build plan, phase by phase, with acceptance checks |
| 4 | `docs/05 Backend/BACKEND_DATA_SPEC.md` | Every table, column, access rule, enum and setting |
| 5 | `docs/04 Build prompts/PAYMENTS_COMMISSION_ADDENDUM.md` | Commission, promos, ledger, refunds, and the golden cases C1 to C22 |
| 6 | `docs/05 Backend/DISCOVERY_RANKING_ADDENDUM.md` | Home, search and ranking |
| | `docs/05 Backend/Elsewhrr_schema.sql` | The finished database in one file. Reading only |
| | `supabase/migrations`, `supabase/tests` | What to apply, and its checks |
| | `lib/data/mock/functions`, `lib/domain` | The rules to port |
| | `lib/data/repositories` | The interfaces the Supabase version must implement |
| | `test/domain`, `test/data` | Test cases to reuse |

`docs/05 Backend/app_model_schema.sql` only feeds the app's model generator. Never apply it.
Where files disagree: the migrations win for the database, and the Dart code and its tests win for behaviour.

## Migrations

Apply in number order, with `pg_cron` on first. Never edit one that has been applied; add the next number (`0022`).

| File | What it does |
| --- | --- |
| `0001_0002_schema` | Base tables, payments, commission, promos, ledger |
| `0003_financials_drop_payouts` | Commission moves to `booking_financials`, hidden from guests; drops `payouts` |
| `0004_rls` | Access rules for every table |
| `0005_storage` | File folders and their rules |
| `0006_discovery` | Search, ranking, home rows, reward limits, hourly and nightly jobs |
| `0007_flow_fixes` | Sign-up, blocking, group chats, date changes, SOS, payout approval, broadcasts |
| `0008_passport_areas` | Passport areas, quests and stamps; removes the old quests and badges |
| `0009_auto_open_areas_and_squads` | Areas open by themselves; who can join a squad |
| `0010_guest_changes` | Each listing's own cancellation and date-change rules |
| `0011_swipe_skips` | Remembers skipped cards |
| `0013_remove_waitlist` | Removes the waitlist |
| `0014_referral_codes` | Friends' codes and credit |
| `0015_remove_sponsored` | Removes paid placement; holds the current `discover()` |
| `0016_app_alignment` | Safety notes, host status, chat read times, payment issues, weekend drops |
| `0017_keep_mystery_secret` | Hides mystery listings until 24 hours before |
| `0018_admin_list_indexes` | Indexes for the admin's long lists |
| `0019_admin_areas_and_promos` | Areas added by an admin; deleting promo codes |
| `0020_host_links` | Columns for hosts' own links |
| `0021_sidequests_name` | Reward text says Sidequests, the app's new name for the Passport |
| `0022_quests_name` | Reward text says Quests, the new name for Sidequests |

`0012` (deleting old bookings) is left out on purpose. **Don't delete bookings or payments**; how long to keep them hasn't been decided.

## Calling the database from a server function

- Functions in `public` that an app user calls (`raise_sos`, `reschedule_options` and so on) go through the normal API with that user's sign-in.
- **`private.*` functions can't be called with the service key.** The `private` schema isn't in the API, and `apply_reschedule`, `ensure_trip_group`,
  `complete_area_quest`, `broadcast_audience` and `reward_allowed` give the service role no permission. Call them over a direct database connection (`SUPABASE_DB_URL`).
- Use that same direct connection for anything touching seats or money, so it all happens in one transaction: lock the slot row, check seats, write, commit.
- Direct and service-role connections skip the access rules, so the function must check who is calling.

## Server functions to write

Port from the Dart file named. "User" means a signed-in person. The app sends ids and choices, never amounts.

**1. Booking and payment** (`booking_functions.dart`, `split_functions.dart`, `refund_writer.dart`)

| Function | Called by | Must do |
| --- | --- | --- |
| `quote-price`, `validate-promo` | User | Work out every price again from the database |
| `create-order` | User | Hold seats (15 min, or 120 for a split), write the booking and `booking_financials`, create the Razorpay order |
| `create-split-links` | Part of `create-order` | One share and pay link per friend |
| `verify-payment` | User | Check Razorpay's signature. Does **not** confirm the booking |
| `payment-webhook` | Razorpay | Check the signature on the raw body, ignore repeated events, confirm the booking, post the ledger. Return money that arrives late or twice |
| `expire-holds` | Every minute | Free unpaid seats and promo reservations |
| `drop-split-seats` | User, `expire-holds` | Release unpaid friends' seats and confirm the rest |
| `cancel-booking` | User | Refund by the listing's rules, with reversing ledger lines |
| `host-cancel-session` | Host | Full refunds and ₹200 credit, or offer another date first |

**2. Trips** (`date_change_functions.dart`, `gamification_functions.dart`, `trip_group_functions.dart`, `reminder_functions.dart`, `safety_functions.dart`)

| Function | Called by | Must do |
| --- | --- | --- |
| `change-date` | User | Hold the new seats, charge or refund the difference, then `private.apply_reschedule` |
| `check-in-guest` | Host | QR code to checked in, then XP and streak. Passport quests and the friend's credit already happen by trigger |
| `trip-groups` | Schedule | `private.ensure_trip_group` for sessions starting tomorrow |
| `send-trip-reminders` | Schedule | One reminder per guest, and WhatsApp if they asked |
| `sos-alert` | After `raise_sos` | Text the chosen contacts and alert the team |
| `passport-check-in` | User | Strip location data from the photo, then pass the signed-in user's id to `public.passport_check_in` (service role only) |

**3. Hosts and admin** (`platform_functions.dart`, `admin_functions.dart`)

| Function | Called by | Must do |
| --- | --- | --- |
| `submit-listing`, `create-deal` | Host | Decide the review level; keep deals within the limits |
| `admin-review-listing`, `update-commission-rule` | Admin | Save the decision and write `admin_audit_log`. Only an admin can change a rate |
| `propose-agreement`, `accept-agreement` | Admin, host | Negotiated commission, with a record of acceptance |
| `resolve-payment-issue`, `open-dispute`, `close-dispute` | Finance | Failed refunds, chargebacks, late payments |
| `send-weekend-drop`, broadcasts | Admin, schedule | Only people who said yes to deal alerts, never 9 pm to 9 am |

**4. Money out**

| Function | Called by | Must do |
| --- | --- | --- |
| `run-settlement` | Fridays | Build settlements from `host_ledger`. Replaces `release-payouts` in the Dart code |
| `send-payouts` | Finance | Only batches two different finance admins have approved |
| `reconcile-payments` | Daily | Compare with Razorpay and report. Never fix money automatically |

**5. The rest:** `log-events`, `award-xp`, `submit-trivia`, `send-friend-request`, `match-contacts` (hashed numbers only), `request-data-export`,
`request-account-deletion`, `support-assistant-reply`, `optin-promo`, `optout-promo`, `grant-entitlement`.

## Hosts' own links

A host shares `https://elsewhrr.com/experience/<slug>?from=host`. When someone new joins from it, their first booking with that host carries no Elsewhrr commission:
the host pays Razorpay's fee to the paisa, and Elsewhrr earns nothing.
Rules: `lib/domain/commission/host_link.dart`. Tests: `test/data/host_link_test.dart`. The database only has the columns (`0020`).

**It applies only when all of these are true:**

1. The admin's switch is on (`app_config.host_links`, on if the row is missing).
2. The account was created after opening the link. Someone who already had an account never counts, even if they open it later.
3. `profiles.joined_via_host_id` is the host being booked, whichever of their listings it is.
4. The person has a verified phone number.
5. It's within 7 days of `host_link_opened_at`.
6. They have never paid for a booking. A paid booking that was later cancelled still counts as paid.

**Sign-up.** The sign-up trigger doesn't know about the link, so a small server function has to set the two profile columns once, straight after a new account is made.
It must refuse accounts that already existed and columns already filled. The app should send only the listing's slug; find the host from it on the server.
Don't trust an opening time sent by the app beyond "not in the future".

**Order.** Set `booking_financials.via_host_link`. No credits and no Elsewhrr-funded promo code on these bookings; a code the host pays for is fine.
Until Razorpay's real fee arrives, estimate it as 2% plus 18% GST on that 2%.

**Webhook.** Save Razorpay's `fee` to `payments.gateway_fee_paise` and its `tax` to `gateway_tax_paise`. **`fee` already includes `tax`; don't add them.** Then:

- check again that this is the person's first paid booking. With two checkouts open, only the first one paid counts; the other goes back to the normal rate
- add up `fee` and `tax` over every captured payment on the booking, including friends' shares
- `commission_paise` = fee − tax, `commission_gst_paise` = tax, `host_share_paise` = base − fee, never below zero
- don't also post a `gateway_fee` line to `host_ledger`, or the host pays twice
- don't count this commission as Elsewhrr's earnings

Don't reuse `private.is_new_guest()` for rule 6: it ignores paid bookings that were cancelled.

## Where the app and the database differ

| App | Database |
| --- | --- |
| Commission fields on `Booking` | `booking_financials` |
| `Payout` | `host_ledger`, `settlements`, `payout_batches` |
| `ranking_weights` setting | `ranking` in `app_config` |

Settings the server needs that have no row yet, with their defaults, are under "Runtime configuration keys" in `BACKEND_DATA_SPEC.md`.

## Still open

- **Mystery Saturday:** the listing is hidden, so the page needs a function returning only city, price, dates and clues. A guest can also read `host_id` and `experience_id`
  on their own mystery booking today; hide both until the reveal.
- **Test data:** cities, categories and listings start empty. Export them from `lib/data/mock/seed`.
- **Host link rules** have no database checks yet, only the Dart tests.
- **Waiting on others:** GST, TCS and TDS rules (CA), terms and refund policy (lawyer), Razorpay Route, a DLT-registered SMS sender.

## Rules that don't bend

- Test keys only until the owner says otherwise. No secrets in code, chat or GitHub.
- Money is whole paise, never decimals. Every money action must be safe to run twice.
- The webhook confirms bookings, not the app.
- Never run `supabase/tests` against a real project; it adds made-up people.

## Check the database yourself

With a throwaway Postgres 17 running: `PGHOST=localhost PGUSER=postgres supabase/tests/run.sh`. It should end with "All passed."
