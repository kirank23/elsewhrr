# Future backend and Razorpay migration plan

This is a future migration plan, not the current app's implementation guide. Use it only when replacing the mock repositories with Supabase and Razorpay. It depends on:
`Elsewhrr-flutter-mock-build-prompt.md`, `DESIGN_SYSTEM.md`, `PAYMENTS_COMMISSION_ADDENDUM.md` and `DECISIONS.md`.
Those files stay the source of truth for screens, schema, commission and promo rules. This file says how to turn the mock layer into a real backend.

---

## 0. Goal and ground rules

The Flutter app already runs end to end on mock data and a mock payment gateway. Build the real backend (Supabase + Razorpay) and switch the app over to it.

Rules that never change:

1. **Swap repositories only.** Screens, `domain/` logic and `data/models/` do not change. Only new repository classes and the bindings in `data/providers.dart` change. If a screen has to change, stop and record why in `DECISIONS.md`.
2. **Keep mock mode.** A build flag (`--dart-define=BACKEND=mock|supabase`, or flavors) chooses the implementation. Demo mode must keep working for investor demos.
3. **Money is integer paise.** Never use floating point for money, on the server or in the app.
4. **The client is never trusted.** Prices, commission, discounts, credits and refunds are recalculated on the server from database rows. The client sends ids and intent, never amounts.
5. **Every state change that touches money is idempotent** (idempotency key or unique event id) and happens inside one database transaction.
6. **No card numbers, UPI PINs, bank account numbers, PAN or Aadhaar** are ever received, logged or stored by our code. Razorpay Checkout handles them. We store only ids, tokens, brand and last four digits.
7. **No secrets in the repository or in the app.** Only the Razorpay key id (public) and the Supabase anon key ship in the app. Everything else lives in Supabase secrets.
8. Work in small steps. After each phase run the tests, commit, and add the decisions you made to `DECISIONS.md`. Ask me only if you are completely blocked.

---

## 1. Stack (decided)

| Layer | Choice | Why |
| --- | --- | --- |
| Database | Supabase Postgres, **Mumbai region (ap-south-1)** | Relational data, transactions, row level security, low latency in India, data stays in India |
| Auth | Supabase Auth, phone OTP (plus Google and Apple sign-in) | Matches the Welcome / Login / OTP screens |
| Business logic | Supabase **Edge Functions** (TypeScript on Deno) | One function per entry point, named as in section 8 of the build prompt |
| Heavy money logic | **Postgres functions** (plpgsql) for seat holds, ledger posts, settlements | Needs row locks and one transaction |
| Scheduled jobs | `pg_cron` plus `pg_net` calling Edge Functions | `expire-holds`, `run-settlement`, `reconcile-payments` |
| Realtime | Supabase Realtime | Booking status, chat, notifications, admin queues |
| Files | Supabase Storage (private buckets, signed URLs) | Listing photos, KYC documents, invoices |
| Payments | **Razorpay**: Orders, Standard Checkout (`razorpay_flutter`), Webhooks, Refunds, **Route** for host payouts | Indian payment aggregator; see section 5 |
| Push | Firebase Cloud Messaging | Notifications screen |
| SMS | An India DLT-registered provider such as MSG91, connected through Supabase's Send SMS hook | Indian OTP rules need DLT registration |
| Email | Resend or Amazon SES | Receipts, host statements |
| Errors and logs | Sentry (Flutter and Edge Functions), Supabase logs | |
| CI | GitHub Actions: lint, tests, migration check, deploy functions | |
| Environments | `dev` (local Supabase CLI), `staging` (own project, Razorpay test keys), `prod` | Never test against prod |

Do not introduce a separate server (Node, NestJS, Firebase) unless a phase below cannot be done on this stack. If you think one is needed, stop and explain in `DECISIONS.md` first.

---

## 2. Phases

Finish each phase, with its acceptance checks, before starting the next.

### Phase 0: project setup
- Initialise the Supabase CLI in `supabase/`. Local stack with `supabase start`. Three environments with their own config and secrets.
- Folder layout: `supabase/migrations`, `supabase/functions/_shared` (shared code), `supabase/functions/<function-name>/index.ts`, `supabase/tests`.
- Shared libraries in `_shared`: `db.ts` (client with service role), `auth.ts` (read the caller from the JWT, role checks), `validate.ts` (zod schemas), `errors.ts` (one error format: `{code, message, details}`), `money.ts` (integer paise helpers), `log.ts` (structured logs without personal data).
- `.env.example` listing every secret name with no values.
- Acceptance: `supabase start` works from a clean checkout; CI runs and is green.

### Phase 1: schema, security and seed
- The migrations and tests are now in `supabase/`; read `supabase/README.md` first, it covers `0016`, `0017` and why `0012` is left out. Apply them in order: `0001_init`, `0002_payments_commission`, `0003_financials_drop_payouts`, `0004_rls`, `0005_storage`, `0006_discovery`, `0007_flow_fixes`. Fix only real errors, and record any change in `DECISIONS.md`.
  - `0003` moves the commission and gateway-fee snapshot out of `bookings` into `booking_financials` (guests must never see commission) and drops the old `payouts` table. Edge Functions write one `booking_financials` row in the same transaction as each booking.
  - `0004_rls` and `0005_storage` are already written and tested. Do not rewrite them. Copy `rls_tests/` into `supabase/tests/`, run it in CI, and keep it green. It must pass 226 of 226 checks (plus 90 discovery and 81 flow checks). Extend it whenever a table, column grant or bucket is added.
  - `0006_discovery` adds search, listing scores, home-page rows, personalisation, cursor pagination, rule-based quests and reward limits. Read `DISCOVERY_RANKING_ADDENDUM.md` first. Its tests (`disc_tests/`) must pass 90 of 90 checks. The app gets every list from `home_feed()` and `discover()`; never build lists with direct table queries or OFFSET pagination.
  - `0007_flow_fixes` adds sign-up, blocking, trip group chats, change date, SOS, host review replies, payout batches with two approvals and broadcasts. Read `APP_FLOW_AUDIT.md`. Its tests (`flow_tests/`) must pass 81 of 81 checks.
  - `0013_remove_waitlist` removes the waitlist that earlier migrations create.
  - `0014_referral_codes` lets a new guest use a friend's code. Its tests (`referral_tests/`) must pass 20 of 20 checks. Award the friend's 100 XP where the other XP is awarded.
  - `0015_remove_sponsored` removes the paid placements that `0006` creates. The sponsored checks in `disc_tests/` cover `0006` on its own.
  - Enable `pg_cron` before applying `0006` so the hourly score refresh and nightly interest refresh are scheduled.
  - The migrations assume Supabase's built-in `auth` and `storage` schemas.
- Indexes on all foreign keys and on common filters (listing city and date, booking status, slot start).
- A database trigger creates a `profiles` row when a user signs up.
- Seed script producing a realistic dataset (the same content as the mock seed) for dev and staging only.
- Acceptance: a SQL test file proves that a guest cannot read another guest's bookings, a host cannot read another host's earnings, and nobody except the service role can insert into `payments`.

### Phase 2: auth and roles
- Phone OTP sign-in with rate limits. Configure the SMS provider through the Send SMS hook; keep the OTP text DLT-compliant.
- Google and Apple sign-in.
- Roles: `guest` (default), `host`, `admin`. `organiser` is planned but not built now; leave room for it in the role enum. Roles are stored in a table and copied into JWT custom claims by an auth hook.
- Becoming a host goes through the `submit-listing` and host application flow; an admin approves. Admin accounts are created only by a SQL seed or a protected function.
- Account deletion and data export functions (DPDP), see Phase 8.
- Acceptance: sign-up, sign-in, sign-out and token refresh work in the app on a real phone; a guest token cannot call an admin function.

### Phase 3: port the business logic to Edge Functions
Implement every function listed in section 8 of the build prompt and section 5 of the payments addendum, with the **same names, inputs and outputs** as the mock versions. Each function:
- validates input with zod and returns the standard error format,
- reads the caller from the JWT and checks the role,
- re-reads prices and rules from the database,
- runs its writes in one transaction (use a Postgres function for anything with row locks),
- is idempotent where money or state is involved,
- writes an `audit_log` row for admin and money actions.

Port the shared logic into `_shared` as pure functions and **reuse the Dart unit tests as test cases**: the 22 golden tests C1 to C22 from the addendum must pass in Deno with identical numbers. Pure functions to port: price quote, commission resolver (percent, fixed per seat, percent plus fixed, net rate markup), promo validation, credit application, refund calculator, GST/TCS/TDS placeholder rules.

Seat holds and overselling (critical):
- Hold seats with a single SQL function that locks the slot row (`select ... for update`), checks remaining seats, inserts the hold with an expiry, and returns the order. Two people booking the last seat at the same time must never both succeed.
- Hold time: 15 minutes, or 120 minutes for split payment (as in the build prompt).
- `expire-holds` runs every minute through `pg_cron` and releases expired holds and unpaid promo reservations.

Acceptance: all golden tests pass; a concurrency test with 50 parallel requests for the last 3 seats leaves exactly 3 confirmed bookings.

### Phase 4: Razorpay integration
Use Razorpay **test mode** keys until Phase 9. Read the current Razorpay docs for the exact API shapes before coding; do not rely on memory for field names.

**4.1 Create order (`create-order`)**
1. Validate the request and re-quote the price on the server.
2. In one transaction: hold the seats, reserve the promo or credits, create a `bookings` row (`pending_payment`) and a `payments` row (`created`).
3. Call the Razorpay Orders API with the amount in paise and our `booking_id` as the receipt. Use a unique idempotency approach so a retry reuses the same order.
4. Return `order_id`, `amount`, `currency` and the public key id to the app. Never return the key secret.

**4.2 Checkout in the app**
- Implement `RazorpayPaymentGateway` against the existing `PaymentGateway` interface using the `razorpay_flutter` package. Open Checkout with the order id.
- On success, send the three values (`razorpay_order_id`, `razorpay_payment_id`, `razorpay_signature`) to `verify-payment`. On failure or cancel, show the existing friendly screens and keep the hold until it expires.
- UPI apps, cards, netbanking and wallets all go through Razorpay Checkout. Do not build a card form.

**4.3 Verify payment (`verify-payment`)**
- Recompute the signature as the Razorpay docs describe (HMAC SHA256 of `order_id|payment_id` with the key secret) and compare in constant time. A mismatch returns an error and changes nothing.
- A verified signature moves the screen forward only. **The webhook is the source of truth for confirming a booking.**

**4.4 Webhook (`payment-webhook`)**
- Read the **raw request body** and verify `X-Razorpay-Signature` with the webhook secret before parsing JSON. Reject anything unsigned with 400.
- Deduplicate by the event id in `webhook_events` (unique). A repeated event returns 200 and does nothing.
- Handle at least: `payment.authorized` (if enabled), `payment.captured`, `payment.failed`, `order.paid`, `refund.processed`, `refund.failed`, and any dispute events. Follow the late-capture, split-payment and expiry rules in addendum section 3.6.
- On capture: in one transaction mark the payment captured, confirm the booking, consume the promo reservation, post the commission and host ledger entries, create the ticket, award XP and trigger notifications.
- Return 200 quickly. Do slow work (emails, push) by queueing it, not inside the webhook request.
- Log every event with its id, never the full payload with personal data.

**4.5 Refunds**
- `cancel-booking` and `host-cancel-session` compute the refund with the shared refund calculator, call the Razorpay Refunds API with an idempotency key, record a `refunds` row (`pending`), and finish on the `refund.processed` webhook. Handle `refund.failed` by flagging it for admin.
- Refunds post reversing ledger entries, including commission and tax lines.

**4.6 Host payouts with Razorpay Route**
- Razorpay Route lets a marketplace split a payment to host "linked accounts" without Elsewhrr holding the money itself. It needs to be enabled on our Razorpay account, so first confirm availability and current terms with Razorpay; if it is not available, stop and record the alternative (settle to ourselves and pay hosts with RazorpayX payouts) in `DECISIONS.md` for me to decide.
- Host onboarding creates a linked account through a function; bank and KYC details are entered in Razorpay's own flow or sent straight to Razorpay and never stored by us. We store only the linked account id in `payout_account_ref`.
- `run-settlement` (Fridays) reads the host ledger, creates transfers for payable balances (24 hours after the slot ends, unless a dispute is open), records settlement lines, and handles failed transfers with retries and an admin alert.
- Commission, GST on commission, TCS and TDS use the placeholder rules until my CA confirms them. Keep every rate in `app_config`, never hard coded.

**4.7 Reconciliation (`reconcile-payments`)**
- Daily job: fetch Razorpay payments and settlements for the day, compare with our `payments`, `refunds` and ledger, and write mismatches to an admin report. Never auto-fix money.

**4.8 Split payments**
- `create-split-links` creates one Razorpay order per share, or a payment link per friend, whichever the current Razorpay docs support better; record the choice. Friends who pay without an account use the link at `https://<our domain>/pay/<token>`. Unpaid shares expire with the booking hold per the addendum.

Acceptance (all in test mode): successful payment, failed payment, user closes the sheet, app killed mid-payment, duplicate webhook, webhook arriving before the app returns, late capture after expiry, partial and full refund, a split booking where one friend never pays, and a Friday settlement run.

### Phase 5: connect the Flutter app
- Add `supabase_flutter`. Create `SupabaseXRepository` classes that implement each existing repository interface, with the same models and `Stream`s (use Realtime for booking status, messages, notifications and admin queues).
- Change only `data/providers.dart` to pick mock or Supabase by the build flag.
- Deep links for pay links, ticket links and referral codes.
- Offline and error states must keep working with real network failures (use the existing Offline and Empty states).
- Upload photos directly to Storage with signed upload URLs; compress on the device first.
- Acceptance: the whole demo flow in `integration_test/demo_flow_test.dart` runs against the staging backend.

### Phase 6: notifications and messaging
- Push through FCM for booking confirmed, reminders, host new booking, payout sent, chat messages and quest rewards. Respect the notification settings screen.
- Transactional email for receipts and host statements.
- Chat: store messages in Postgres, deliver through Realtime; keep the existing "flag phone numbers and pay me directly" check on the server too.
- Marketing messages only to people who opted in (TRAI and DPDP rules).

### Phase 6b: discovery, quests and rewards (from DISCOVERY_RANKING_ADDENDUM.md)
- Wire the Home, Search, Filters, category and "See all" screens to `home_feed()` and `discover()` with infinite scroll on `next_cursor`. Show the card `reason` line.
- Build the `log-events` Edge Function (batched impressions, about 500 events per user per hour cap) and log views, clicks, search clicks, shares and skips from the app.
- On booking completion, update quest progress with `private.quest_matches()` and pay rewards only after `private.reward_allowed()` returns true, in one transaction.
- Run `refresh_experience_scores()` immediately when a listing goes live.
- Acceptance: `disc_test.sql` passes; the home page loads in under 1 second on the production database with seed data of 10,000 listings.

### Phase 6c: flow fixes (from APP_FLOW_AUDIT.md and 0007)
- Edge Functions: `change-date` (calls `private.apply_reschedule`, then charges or refunds the difference through Razorpay and posts ledger lines), `sos-alert` (sends the SMS with a live-location link to the chosen emergency contacts and pages the safety team; never stores contacts' replies), `trip-groups` (runs `private.ensure_trip_group` for sessions starting tomorrow), `send-payouts` (only for an approved `payout_batches` row), `send-broadcast` (uses `private.broadcast_audience`, one deal alert a day per person, registered templates for WhatsApp).
- Friend requests and squad invites must check `private.is_blocked_between` first.
- Acceptance: `flow_test.sql` passes; changing a date with two people racing for the last seats leaves no session over capacity.

### Phase 7: storage, invoices and media
- Private buckets for KYC and invoices, public-read bucket for approved listing photos.
- Generate invoice PDFs on the server after capture. Keep GST fields as placeholders labelled "GSTIN to be added" until the CA confirms the invoice issuer.
- Delete uploaded files when an account is deleted.

### Phase 8: privacy, security and compliance (DPDP and CERT-In aware)
- **Consent log:** record each consent (terms, privacy, marketing, contacts matching) with version and time.
- **Data export** and **account deletion** functions that finish within the legal time you document in `DECISIONS.md`; deletion removes or anonymises personal data but keeps the financial records that law requires.
- **Contacts matching** receives SHA-256 hashes only and never stores raw numbers.
- Encrypt sensitive fields at rest (KYC references, emergency contacts) and keep them out of logs.
- Rate limit sign-in, OTP, promo validation and messaging. Add bot protection on public endpoints.
- Keep logs for the period required by CERT-In and set up an incident process: who is told, within 6 hours of a reportable incident.
- Admin actions always write to `audit_log`. Admin accounts require strong authentication.
- Dependency and secret scanning in CI.
- Acceptance: a written checklist in `docs/SECURITY.md` with each item marked done or open.

### Phase 9: operations and go-live
- Automated daily backups with point-in-time recovery enabled on the production project.
- Alerts (Sentry plus a simple uptime check) for webhook failures, failed settlements, reconciliation mismatches and function error spikes.
- Staging soak test with Razorpay test mode and 100 simulated bookings.
- Go-live switch: replace test keys with live keys in production secrets only after: my Razorpay account is activated, Route is confirmed, the CA has confirmed the tax rules, and counsel has approved terms and refund policy.
- Rollback plan: the app can fall back to a read-only "booking temporarily unavailable" state through a remote config flag.

---

## 3. Testing requirements

- Unit tests (Deno) for every pure function, using the golden cases from the addendum.
- SQL tests for row level security and for the seat-hold function.
- Integration tests that call real Edge Functions against local Supabase with a stubbed Razorpay client.
- A webhook replay test: send the same event ten times, in random order, and verify the final state is identical.
- A test that proves a tampered amount from the client is ignored.
- End-to-end test of the Flutter demo flow against staging in Razorpay test mode.
- CI must fail on any failing test.

## 4. Things only I can provide (stop and tell me exactly which one you need)

1. A Supabase account and the three projects (or permission to create them), Mumbai region.
2. Razorpay account in test mode (key id, key secret, webhook secret), and later live mode with Route enabled.
3. An SMS provider account with DLT registration for OTP.
4. A Firebase project for push notifications, and Apple and Google sign-in credentials.
5. The production domain for pay links and deep links.
6. The CA's confirmation of GST, TCS and TDS handling and the invoice issuer.
7. Counsel's final terms, refund policy and host agreement text.

Never ask me to paste a secret into chat; tell me which secret name to set with `supabase secrets set` and move on.

## 5. Definition of done

- All screens work against the real backend with no mock code in the Supabase build.
- Every test above passes in CI.
- `DECISIONS.md` lists every decision, assumption and open question.
- `docs/SECURITY.md`, `docs/RUNBOOK.md` (how to rotate secrets, replay a webhook, run a settlement, restore a backup) and `docs/API.md` (each function's input and output) are written.
- Nothing outside test mode has been run until I say so.
