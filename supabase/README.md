# Database

Handing this to a developer: start with [HANDOFF.md](HANDOFF.md).

Setting up the Supabase project: follow [SETUP.md](SETUP.md).

`migrations/` is the one set of database files. Apply them in number order; there is no `0012` (see below).
Turn on `pg_cron` first, so `0006` can set up its hourly and nightly jobs.
Run the checks with `tests/run.sh` against a throwaway Postgres 17 (set `PGHOST` and `PGUSER`).

## How the two sets were merged (23 Dec 2026)

There were two: a short one the app's models came from, with no access rules, and a full one in `docs/05 Backend`. The full one won.

- `0001` to `0015` moved here unchanged.
- `0016_app_alignment` adds what only the app had: safety notes and rain plan, host status on trip day, the WhatsApp reminder flag,
  date changes waiting for payment or offered by the host, chat read times, chosen SOS contacts, payment issues and weekend drops.
- `0017_keep_mystery_secret` hides mystery listings until 24 hours before the start. Before it, anyone could read the host and meeting point.
- `0018_admin_list_indexes` keeps the admin's bookings, payouts and review lists fast as they grow.
- `0019_admin_areas_and_promos` lets an admin add Passport areas with a place, and delete promo codes that bookings still point at.
- `0020_host_links` stores what hosts' own links need. The rules still have to be added to the order and payment functions.
- Not carried over: commission columns on `bookings` (kept in `booking_financials`, which guests can't read) and the `payouts` table
  (replaced by `host_ledger`, `settlements` and `payout_batches`). The app's `Booking` and `Payout` models must be mapped when it is connected.
- `docs/05 Backend/app_model_schema.sql` is the old short file. It only feeds `tool/gen_models.py`; never apply it.
- `docs/05 Backend/Elsewhrr_schema.sql` shows the result of all the files here in one place. It's for reading; never apply it.

## Not applied: `0012_booking_retention`

In `docs/05 Backend/not_applied/`. It deletes bookings after 3 months with their payments, refunds, credits, SOS alerts, reviews and
support tickets, and it mentions the dropped `payouts` table. How long to keep records has to be decided first.

## Still to do with the server functions

- A mystery card (city, price, dates and clues) for the Mystery Saturday page, since the listing itself is hidden.
- Hide `host_id` and `experience_id` on a mystery booking until the reveal; the guest can read those ids today.
