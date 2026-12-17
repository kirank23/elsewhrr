# Elsewhrr · Payments, coupons and commission addendum

Give this file to your AI coding agent together with `Elsewhrr-flutter-mock-build-prompt.md`. It **replaces** the parts of the build prompt named below and adds what was missing. Everything else in the build prompt stands. Log any choice you make in `DECISIONS.md`.

What it changes in the build prompt:
- Section 5 (schema): new tables and columns in part 2 below.
- Section 8 (edge functions): new and changed functions in part 5.
- Section 10: pricing steps 3, 6, 7 and 9, the commission resolver, and the golden cases are replaced by parts 3 and 4.
- Section 11: new and changed screens in part 6.

---

## 1. Gaps found in the current flow

| # | Gap | What goes wrong | Fix (part) |
|---|-----|-----------------|------------|
| G1 | Commission can only be a % rate per host, category or default | Vendors agree different deals: agencies want a net-rate (markup) model, some venues a fixed fee per seat, some a minimum per booking. None of these can be stored | Host commission agreements with 4 models (2, 4) |
| G2 | No record of what each vendor agreed to | A host disputes their rate and there is no signed version, date or document | Agreement versions with acceptance record (2) |
| G3 | Host rule always beats Star Host | A host on a negotiated 18% who earns Star Host (15%) never gets the cut we promised | Star Host applies as "the lower of" (4) |
| G4 | Deal rule replaces the host's rate | A host on 12% who runs a last-minute deal could be charged the platform deal rate of 18% | Deal rate can never exceed the agreed rate (4) |
| G5 | Overlapping rules are possible | Two active rules for the same host and dates give an unpredictable rate | Database constraint against overlaps (2) |
| G6 | Host payout ignores GST on commission, TCS, TDS and gateway fees | `host_share = base − commission` overpays every host. We would owe the difference to tax authorities ourselves | Host ledger with every deduction (2, 3) |
| G7 | Any user can type a quest or reward code | MONSOON20 is a normal public code. Once shared on WhatsApp, anyone can use it | User-bound entitlements (2, 3) |
| G8 | Promo limits are checked but never reserved | Two people paying at the same moment can both use the last redemption. A failed payment can burn a redemption | Reserve → consume → release lifecycle (3) |
| G9 | `budget_paise` is never enforced | A platform-funded campaign can run past its budget | Budget check inside the same transaction (3) |
| G10 | Host-funded promos need no host consent | A host can be charged a discount they never agreed to | Host opt-in per campaign; host-funded promos only on opted-in listings (2, 3) |
| G11 | Promos cannot be limited to one host or listing | Host-specific or listing-specific codes are impossible | Promo scope table (2) |
| G12 | Referral discount ("friend gets ₹200 off") has no mechanism | The invite screen promises it, but checkout cannot apply it. There are also no self-referral checks | Referral entitlement plus fraud checks (3) |
| G13 | Promo validity at payment time is undefined | A code that expires while the user is paying could fail after we showed the price | Honour if the order was created before expiry (3) |
| G14 | Payment captured after the seat hold expired | UPI "pending" can resolve minutes later, after the seats were resold. We hold money with no seat | Late-capture rule: re-confirm if seats are free, else auto-refund (3) |
| G15 | Split payment when some friends never pay | Rules don't say what happens to paid friends, the promo or the organiser | Split expiry rule (3) |
| G16 | Partial cancellation doesn't recompute commission | Step 9 re-runs pricing but not commission, so host share and our commission are wrong after a partial refund | Recompute commission and post ledger reversals (3) |
| G17 | Promo redemption is not restored on cancellation | A user whose booking the host cancels loses their one-time code | Release redemption on full cancellation (3) |
| G18 | Payout only releases 24 h after check-in | If a host forgets to check guests in, they are never paid | Release 24 h after the slot ends, unless disputed (3) |
| G19 | No disputes, chargebacks or negative balances | A chargeback after payout cannot be recovered; complaints can't pause a payout | Disputes table plus host ledger with carry-forward (2, 3) |
| G20 | Weekly Friday payouts vs per-booking payout rows | The app promises Friday payouts but the data pays per booking | Weekly settlement batches (2, 3) |
| G21 | Who pays the ₹200 goodwill credit when a host cancels is undefined | It silently becomes a platform cost | Charged to the host's ledger by default (3, 7) |
| G22 | Webhooks are only checked for duplicates | A fake or mismatched webhook (wrong amount or order) could confirm a booking | Signature, amount, currency and order checks plus a payment state machine (3) |
| G23 | Promo codes can be guessed | `validate-promo` has no rate limit | Rate limit and code normalisation (3) |
| G24 | Shared promos (platform and host split the cost) aren't supported | Co-funded campaigns can't be modelled | `funded_by = 'shared'` with a host share (2, 3) |
| G25 | No reconciliation | Gateway settlements are never matched against our records | Daily reconciliation job and admin report (5, 6) |

---

## 2. Schema changes

Add these to `supabase/migrations/0002_payments_commission.sql`. Update the freezed models to match (same rules as the build prompt's section 5). Seed data must use them.

```sql
-- ===== Vendor types =====
create type vendor_type as enum ('individual','small_business','agency','venue','ngo');
alter table hosts add column vendor_type vendor_type not null default 'individual';
alter table hosts add column gst_registered boolean not null default false;
alter table hosts add column gstin text;
alter table hosts add column pan_verified boolean not null default false;

-- ===== Commission agreements (one per negotiated deal with a vendor) =====
create type commission_model as enum ('percent','fixed_per_seat','percent_plus_fixed','net_rate_markup');
create type agreement_status as enum ('draft','sent','accepted','superseded','terminated');

create table host_commission_agreements (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  version integer not null,
  status agreement_status not null default 'draft',
  model commission_model not null,
  rate_bps integer check (rate_bps between 0 and 5000),          -- percent and percent_plus_fixed
  fixed_paise_per_seat integer check (fixed_paise_per_seat >= 0), -- fixed_per_seat and percent_plus_fixed
  markup_bps integer check (markup_bps between 0 and 10000),      -- net_rate_markup: customer price = net × (1 + markup)
  min_commission_paise integer check (min_commission_paise >= 0), -- per booking floor (optional)
  max_commission_paise integer check (max_commission_paise >= 0), -- per booking cap (optional)
  deal_rate_bps integer check (deal_rate_bps between 0 and 5000), -- optional; null = same as rate_bps
  star_host_eligible boolean not null default true,               -- may the Star Host rate lower this agreement?
  gateway_fees_paid_by text not null default 'platform' check (gateway_fees_paid_by in ('platform','host')),
  goodwill_credit_charged_to_host boolean not null default true,  -- see G21
  host_cancel_penalty_paise integer not null default 0,
  effective_from timestamptz not null,
  effective_to timestamptz,
  document_url text,                                              -- signed PDF
  sent_at timestamptz, accepted_at timestamptz, accepted_by uuid references profiles(id),
  created_by uuid not null references profiles(id), created_at timestamptz not null default now(),
  note text,
  unique (host_id, version),
  check (model <> 'percent' or rate_bps is not null),
  check (model <> 'fixed_per_seat' or fixed_paise_per_seat is not null),
  check (model <> 'percent_plus_fixed' or (rate_bps is not null and fixed_paise_per_seat is not null)),
  check (model <> 'net_rate_markup' or markup_bps is not null),
  check (max_commission_paise is null or min_commission_paise is null or max_commission_paise >= min_commission_paise)
);

-- Which listings an agreement covers. No rows = covers all of the host's listings.
create table agreement_scopes (
  agreement_id uuid not null references host_commission_agreements(id) on delete cascade,
  category_id text references categories(id),
  experience_id uuid references experiences(id),
  check ((category_id is null) <> (experience_id is null))
);

-- No two ACCEPTED agreements for the same host may overlap in time (G5).
create extension if not exists btree_gist;
alter table host_commission_agreements add constraint no_overlap_accepted
  exclude using gist (host_id with =, tstzrange(effective_from, coalesce(effective_to, 'infinity')) with &&)
  where (status = 'accepted');
-- In the mock DB, enforce the same rule in the repository and unit-test it.

-- Net-rate listings (agencies): host sets the net price, customer price is derived.
alter table experiences add column net_price_paise integer;     -- set only for net_rate_markup hosts

-- Platform rules keep working for hosts without an agreement.
alter type commission_scope add value 'vendor_type';
alter type commission_scope add value 'agreement';
alter table commission_rules add column vendor_type vendor_type;

-- Booking snapshot: store exactly what was charged.
alter table bookings alter column commission_version_id drop not null;
alter table bookings add column commission_agreement_id uuid references host_commission_agreements(id);
alter table bookings add column commission_model commission_model not null default 'percent';
alter table bookings add column commission_fixed_paise_per_seat integer;
alter table bookings add column commission_gst_paise integer not null default 0;
alter table bookings add column gateway_fee_paise integer not null default 0;
alter table bookings add column gateway_fee_paid_by text not null default 'platform';
alter table bookings add constraint commission_source check (commission_agreement_id is not null or commission_version_id is not null);

-- ===== Promos =====
alter type funded_by add value 'shared';
alter table promo_codes add column host_share_bps integer check (host_share_bps between 0 and 10000); -- for 'shared'
alter table promo_codes add column requires_entitlement boolean not null default false;              -- G7
alter table promo_codes add column reserved_paise integer not null default 0;                        -- running total for budget checks
alter table promo_codes add column spent_paise integer not null default 0;

create table promo_scopes (                                   -- G11; no rows = city/category columns only
  promo_code_id uuid not null references promo_codes(id) on delete cascade,
  host_id uuid references hosts(id),
  experience_id uuid references experiences(id),
  check ((host_id is null) <> (experience_id is null))
);

create table promo_host_optins (                              -- G10
  promo_code_id uuid not null references promo_codes(id) on delete cascade,
  host_id uuid not null references hosts(id),
  accepted_at timestamptz not null default now(),
  withdrawn_at timestamptz,
  primary key (promo_code_id, host_id)
);

create type entitlement_source as enum ('quest','referral','admin','support','campaign');
create table promo_entitlements (                             -- G7, G12
  id uuid primary key default gen_random_uuid(),
  promo_code_id uuid not null references promo_codes(id),
  user_id uuid not null references profiles(id),
  source entitlement_source not null, source_ref uuid,
  uses_left integer not null default 1,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create type redemption_status as enum ('reserved','consumed','released');
alter table promo_redemptions add column status redemption_status not null default 'reserved';
alter table promo_redemptions add column entitlement_id uuid references promo_entitlements(id);
alter table promo_redemptions add column reserved_until timestamptz;
alter table promo_redemptions add column host_funded_paise integer not null default 0;
alter table promo_redemptions add column platform_funded_paise integer not null default 0;
alter table promo_redemptions add column released_reason text;

-- ===== Referral fraud signals =====
alter table referrals add column invitee_device_hash text;
alter table referrals add column blocked_reason text;

-- ===== Payments =====
alter type payment_status add value 'authorized';
alter type payment_status add value 'late_captured';           -- captured after the hold expired (G14)
alter table payments add column currency text not null default 'INR';
alter table payments add column signature_verified boolean not null default false;
alter table payments add column gateway_fee_paise integer;

create type dispute_status as enum ('open','won','lost','closed');
create table disputes (                                       -- G19
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references bookings(id),
  payment_id uuid references payments(id),
  kind text not null check (kind in ('chargeback','customer_complaint','host_no_show')),
  amount_paise integer not null,
  status dispute_status not null default 'open',
  opened_at timestamptz not null default now(), closed_at timestamptz, note text
);

-- ===== Host ledger and weekly settlement (G6, G19, G20) =====
create type ledger_entry_type as enum (
  'booking_gross','commission','commission_gst','tcs','tds','gateway_fee',
  'host_funded_discount','refund_reversal','commission_reversal','goodwill_charge',
  'host_cancel_penalty','chargeback','adjustment','payout');
create table host_ledger (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  booking_id uuid references bookings(id),
  type ledger_entry_type not null,
  amount_paise integer not null,                -- + owed to host, − owed by host
  available_at timestamptz not null,            -- when it becomes payable (slot end + payout_release_hours)
  settlement_id uuid,
  created_at timestamptz not null default now(),
  note text
);
create type settlement_status as enum ('draft','processing','paid','failed','carried_forward');
create table settlements (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references hosts(id),
  period_end date not null,                     -- the Friday
  amount_paise integer not null,                -- sum of entries; if negative, nothing is paid and it carries forward
  status settlement_status not null default 'draft',
  gateway_transfer_id text, paid_at timestamptz,
  statement_url text,
  created_at timestamptz not null default now(),
  unique (host_id, period_end)
);
alter table host_ledger add constraint ledger_settlement_fk foreign key (settlement_id) references settlements(id);
-- The old `payouts` table becomes a view over settlements for the host app. Keep the model for screens that use it.

-- ===== Reconciliation (G25) =====
create table reconciliation_runs (id uuid primary key default gen_random_uuid(), run_date date not null unique, matched integer not null, mismatched integer not null, report jsonb not null, created_at timestamptz not null default now());

-- New app_config keys:
-- commission_gst_bps=1800, tcs_bps=50, tds_bps=10, tds_threshold_paise=50000000,
-- promo_reservation_minutes=match seat hold, promo_validate_rate_limit_per_min=10,
-- dispute_window_hours=24, payout_day='FRI', referral_reward_after='check_in',
-- split_unpaid_policy='release_and_platform_absorbs', late_capture_policy='reconfirm_or_refund'
```

---

## 3. Business rules (replace and extend section 10)

### 3.1 Commission resolver (replaces the build prompt's resolver)

Inputs: host, experience, slot (deal or not), booking `created_at`. Output: a commission **source** (agreement or platform rule) plus the numbers to snapshot on the booking.

1. Find the host's **accepted** agreement where `effective_from ≤ created_at < effective_to (or null)`. Among its scopes, pick the most specific match: experience → category → "all listings". If there is no accepted agreement, skip to step 4.
2. If the slot is a deal: use `deal_rate_bps` if set, else `rate_bps`. **Never** use a platform deal rule that is higher than the agreed rate (G4).
3. If the host is a Star Host and `star_host_eligible`: rate = **min(agreed rate, Star Host rule rate)** (G3). This applies to percent-based models only; for fixed and net-rate models, note in `DECISIONS.md` that Star Host does not change them.
4. No agreement: use platform rules in order **vendor_type → category → default**, with Star Host applied as "the lower of" and the deal rule applied as "the lower of" too.
5. Snapshot on the booking: agreement id or rule id, model, rate, fixed per seat, and the computed amounts. Bookings keep this forever, even if the agreement changes later.
6. A new agreement version supersedes the old one at its `effective_from`. Rate increases cannot start sooner than `commission_notice_days` after `sent_at`. An agreement only counts once `accepted_at` is set.

### 3.2 Commission calculation by model

Let `base` be as defined in step 3.3, `guests` the seat count, all values in paise.

| Model | Commission before limits |
|---|---|
| `percent` | `base × rate_bps / 10000` |
| `fixed_per_seat` | `fixed_paise_per_seat × guests` |
| `percent_plus_fixed` | `base × rate_bps / 10000 + fixed_paise_per_seat × guests` |
| `net_rate_markup` | `base − net_price_paise × guests` (the customer price per seat is `roundToRupee(net_price × (1 + markup_bps / 10000))`, computed when the listing is saved, never at checkout) |

Then: apply `min_commission_paise` and `max_commission_paise` if set, clamp to `0 ≤ commission ≤ base`, and round once with `roundToRupee`. Then compute:

- `commission_gst = round_half_up_to_paise(commission × commission_gst_bps / 10000)` — GST we charge the host on our commission.
- `gateway_fee` from the payment record; charged to the host only if the agreement says so.
- `host_share = base − commission`. The **payout** is `host_share − commission_gst − tcs − tds − host-paid gateway fee`, posted as separate ledger entries (3.6).

TCS applies only when `hosts.gst_registered` is true. TDS applies when the host's gross for the financial year passes `tds_threshold_paise` or the host has no PAN, at the rates in `app_config`. Make the TCS and TDS **base** a single function `taxBaseFor(booking)` with a `// CONFIRM WITH CA` comment; use `base` for now.

### 3.3 Pricing engine changes (steps 3, 6, 7)

- **Step 3, promo checks** add, in this order, with these failure reasons: `not_found` · `inactive` · `expired` · `not_started` · `requires_entitlement` (user has no unexpired entitlement with uses left) · `first_booking_only` · `min_order` · `min_guests` · `wrong_city` · `wrong_category` · `wrong_listing` (promo_scopes) · `host_not_opted_in` (host-funded or shared promo, host has no active opt-in) · `not_with_deals` · `per_user_limit` · `limit_reached` (counts reserved + consumed) · `budget_exhausted` (`reserved_paise + spent_paise + this discount > budget_paise`).
- **Funding split**: platform → all of the discount is platform-funded; host → all host-funded; shared → `host_funded = floorToRupee(discount × host_share_bps / 10000)`, rest platform-funded. Store both on the redemption.
- **Step 7, commission base**: `base = subtotal − host_funded_discount`. Credits never change the base. (This matches the old rule for pure platform and pure host promos and extends it to shared promos.)
- **Loss guard** (step 10): flag when `platform_funded_discount + credits_used > commission`. Show the platform's net on the admin booking screen.

### 3.4 Promo lifecycle (G8, G9, G13, G17, G23)

1. `validate-promo`: normalise the code (trim, uppercase). Rate limit `promo_validate_rate_limit_per_min` per user; return `not_found` for unknown codes without saying whether a similar code exists.
2. `create-order`: inside the same transaction that holds seats, re-validate and insert a `promo_redemptions` row with `status = reserved`, `reserved_until = hold_expires_at`; add the discount to `promo_codes.reserved_paise`; if an entitlement is used, decrement `uses_left`.
3. Payment captured → `consumed`; move the amount from `reserved_paise` to `spent_paise`; increment `used_count`.
4. Hold expires, payment fails for good, or the order is abandoned → `released`; undo step 2 (including `uses_left`).
5. A promo that expires or runs out **after** the order was created is still honoured for that order.
6. **Full cancellation**: if the host cancels, or the user cancels inside the free window, release the redemption and restore the entitlement. Late user cancellations (no refund) keep it consumed.
7. **Partial cancellation**: re-run steps 2–5 of pricing for the new guest count. If the promo no longer qualifies, show the lost discount before confirming (as in the build prompt), and update the redemption amount.

### 3.5 Referrals (G12)

- Inviting creates the invitee's entitlement to a `WELCOME_REFERRAL` promo (₹200 off, `first_booking_only`, `requires_entitlement`) when they sign up with the code.
- The referrer's ₹200 credit is posted only after the invitee's first **check-in** (`referral_reward_after`).
- Block the reward and record `blocked_reason` if the invitee and referrer share a device hash, a phone hash, or the same UPI handle or card fingerprint on any payment. Self-referral returns a friendly error at sign-up.

### 3.6 Payments, holds and webhooks (G14, G15, G22)

- **Webhook checks**, before any state change: signature valid (mock: always true, but the field is set), `gateway_order_id` matches an order we created, `amount_paise` and `currency` match the order exactly, event not already processed. Any mismatch → log, alert admin, change nothing.
- **Payment state machine**: `created → authorized → captured → (partially_refunded | refunded)`, or `created → failed`. Ignore events that would move backwards; process out-of-order events in the correct order using event timestamps.
- **Late capture** (captured after `hold_expires_at`): if the seats are still free, re-hold them and confirm the booking (status `late_captured` → `confirmed`). Otherwise refund in full automatically and notify the user: "Your payment came through after the seats were released, so we've refunded it."
- **Split payments**, when the split hold expires with some shares unpaid:
  1. 30 minutes before expiry, ask the organiser to pay for the remaining friends or drop them.
  2. On expiry, unpaid seats are released. Paid shares stay. Re-price the booking for the paid guest count.
  3. If the promo no longer qualifies, the **platform absorbs** the lost discount (`split_unpaid_policy`), so friends who already paid are never charged more. Log the cost as an adjustment.
  4. If nobody but the organiser paid and the organiser's share no longer covers their own seat, refund the organiser and expire the booking.
- **Refunds in split bookings**: each refund goes to the payer of the seat being removed. When a whole booking is refunded, each payer gets their own cash back, and credits return to the person who used them.

### 3.7 Host ledger, payouts and disputes (G6, G16, G18, G19, G20, G21)

- On capture, post per booking: `booking_gross (+host_share)`, `commission_gst (−)`, `tcs (−)`, `tds (−)`, `gateway_fee (−, if host pays)`. `available_at = slot end + payout_release_hours` (24 h). Check-in is **not** required for payout (G18); check-in still drives XP and quests.
- On refund or partial cancellation: post `refund_reversal` and `commission_reversal` entries for the difference, so the host's ledger always equals what they should earn for the guests who remain.
- Late user cancellation with no refund: the host keeps `host_share`, we keep the commission.
- Host cancellation: full refund to users; post `goodwill_charge (−₹200 per affected booking)` if `goodwill_credit_charged_to_host`, plus `host_cancel_penalty` if set.
- **Disputes**: a `customer_complaint` or `host_no_show` opened within `dispute_window_hours` of the slot end moves that booking's entries to `available_at = null` (on hold) until closed. A `chargeback` posts a negative `chargeback` entry; if it is won, post a matching reversal.
- **Weekly settlement** every Friday (`payout_day`): sum each host's unsettled entries with `available_at ≤ now`. If the sum is positive, create a settlement and pay it. If it is zero or negative, mark `carried_forward` and pay nothing. Generate a PDF statement listing every entry.

### 3.8 Invoices

Each booking gets the user a tax invoice for the experience (issuer to be confirmed with our CA; keep the "GSTIN to be added" placeholders). Each host gets a **monthly** commission invoice from Elsewhrr showing commission plus GST, matching the ledger.

---

## 4. Golden test cases (add to the existing ones; all must pass exactly)

Use Ravi's Koli walk, ₹899 per seat, 4 guests, subtotal ₹3,596, MONSOON20 = 20% capped at ₹750 → discount ₹719, total ₹2,877.

| # | Setup | Expected |
|---|-------|----------|
| C1 | Ravi agreement v2: `percent` 15%, platform-funded MONSOON20 | base ₹3,596 · commission ₹539 · GST on commission ₹97.02 · host_share ₹3,057 · loss-guard flag (platform net ₹539 − ₹719 = −₹180) |
| C2 | Same, host-funded promo with Ravi opted in | base ₹2,877 · commission ₹432 · host_share ₹2,445 |
| C3 | Same, host-funded promo, Ravi **not** opted in | promo rejected with `host_not_opted_in` |
| C4 | Shared promo, `host_share_bps` 5000 | host-funded ₹359, platform-funded ₹360 · base ₹3,237 · commission ₹486 · host_share ₹2,751 |
| C5 | `fixed_per_seat` ₹120 | commission ₹480 · host_share ₹3,116 (platform-funded promo) |
| C6 | `percent_plus_fixed` 10% + ₹50 per seat | 359.60 + 200 = ₹559.60 → commission ₹560 |
| C7 | C1 with `max_commission_paise` ₹500 | commission ₹500 |
| C8 | C1 with `min_commission_paise` ₹600 | commission ₹600 |
| C9 | Agency `net_rate_markup`: net ₹700, markup 25% | seat price ₹875 · subtotal ₹3,500 · no promo · commission ₹700 · host_share ₹2,800 |
| C10 | Ravi agreement 18% and Star Host rule 15%, `star_host_eligible` | rate 15% |
| C11 | Agreement 12%, Star Host 15% | rate 12% |
| C12 | Agreement 15%, deal slot, no `deal_rate_bps`, platform deal rule 18% | rate 15% |
| C13 | Two accepted agreements for Ravi overlapping by one day | second one rejected on save |
| C14 | Agreement v3 accepted with `effective_from` = T | booking at T − 1 s uses v2; at T uses v3 |
| C15 | Promo with `total_limit` 1, two orders created in the same transaction tick | one reserved, the other `limit_reached` |
| C16 | Reserved redemption, hold expires unpaid | status `released`, `reserved_paise` back to 0, entitlement `uses_left` restored |
| C17 | Budget ₹1,000 with ₹500 already spent | a ₹719 discount is rejected with `budget_exhausted` |
| C18 | Payment captured 5 min after hold expiry, seats resold | automatic full refund; booking `expired`; redemption `released` |
| C19 | Split 4 payers, 2 unpaid at expiry, promo min_guests 4 | 2 seats released; paid shares unchanged; platform adjustment = lost discount |
| C20 | C1 then host cancels | users refunded in full; ledger: reversals bring Ravi to ₹0 for the booking, then −₹200 goodwill charge |
| C21 | Ravi's week (not GST-registered, under the TDS threshold, platform pays gateway fees): +₹3,057 booking, −₹97.02 GST, −₹4,000 chargeback | settlement `carried_forward`, balance −₹1,040.02 |
| C22 | Webhook with amount ₹1 less than the order | ignored, admin alert, booking unchanged |

Rounding check for C4: discount ₹719 × 50% = ₹359.50 → host-funded `floorToRupee` = ₹359, platform-funded = ₹360. Base = 3,596 − 359 = ₹3,237; 15% = ₹485.55 → `roundToRupee` = ₹486.

---

## 5. Edge functions (add or change, section 8)

- New: `propose-agreement` (admin drafts and sends), `accept-agreement` (host accepts in app; stores `accepted_at`, `accepted_by`, PDF), `optin-promo` / `optout-promo` (host), `grant-entitlement` (quest completion, referral, support), `open-dispute`, `close-dispute`, `run-settlement` (Fridays; Demo control "Run Friday payouts now"), `reconcile-payments` (daily; mock compares payments with a fake gateway settlement file and reports mismatches).
- Changed: `quote-price` and `create-order` use 3.1–3.4; `payment-webhook` uses 3.6; `cancel-booking` and `host-cancel-session` post ledger entries (3.7); `release-payouts` is replaced by `run-settlement`; `update-commission-rule` stays for platform rules only.

## 6. Screens (add or change, section 11)

- **Admin → Hosts → Commission agreement** (new): current agreement card (model, rates, limits, deal rate, Star Host eligibility, who pays gateway fees, goodwill rule), version history, "New version" form with a live preview of C1-style numbers for a sample booking, "Send to host", status chips (draft, sent, accepted, superseded). Overlap errors shown inline.
- **Admin → Promos**: funding type (platform, host, shared with %), scopes (hosts, listings), requires entitlement, budget with a reserved / spent bar, opted-in hosts list.
- **Admin → Finance**: host ledgers, Friday settlement run with preview, disputes queue, reconciliation report, loss-guard bookings.
- **Host → Commission and fees** (existing, extend): show the accepted agreement in plain words (for example "15% of the price · deals 12% · Star Host can lower this"), any pending agreement with Accept / Ask a question, and a C1-style worked example using the host's real numbers.
- **Host → Earnings** (existing, extend): weekly statement lines from the ledger, including GST on commission, TCS, TDS and any carried-forward balance.
- **Host → Promotions** (new, small): campaigns the host can join, with the host's cost per booking shown before opting in.
- **Customer → Checkout**: show the "Code applied" chip only for valid entitlements; promo errors in plain words for each failure reason.

## 7. Defaults chosen for you (change them in `app_config` or the agreement if you disagree)

1. Star Host can lower a negotiated rate but never raise it.
2. Deal rate can never exceed the host's agreed rate.
3. The host pays the ₹200 goodwill credit when they cancel (set per agreement).
4. When split friends don't pay, the platform absorbs any lost promo discount.
5. Payout is released 24 h after the slot ends, without needing check-in, unless a dispute is opened.
6. Payment gateway fees are paid by the platform unless an agreement says otherwise.
7. Commission is always calculated on the price before platform-funded discounts and credits.

Record in `DECISIONS.md` that tax handling (GST on commission, TCS, TDS, invoice issuer) uses placeholder rules pending the CA's confirmation.
