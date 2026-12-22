-- =====================================================================
-- 0003_financials_drop_payouts.sql
-- Run after 0001 and 0002, before the RLS migration.
-- 1. Moves the commission and fee snapshot off `bookings` into `booking_financials`,
--    so guests (who can read their own booking row) never see what the host is charged.
-- 2. Drops the legacy per-booking `payouts` table. Host money is tracked by
--    `host_ledger` (every entry) and `settlements` (weekly Friday batches).
-- =====================================================================

create table booking_financials (
  booking_id uuid primary key references bookings(id) on delete cascade,
  host_id uuid not null references hosts(id),          -- copied from the booking so hosts can be filtered without a join
  commission_base_paise integer not null,
  commission_rate_bps integer not null,
  commission_rule commission_scope not null,
  commission_version_id uuid references commission_rules(id),
  commission_agreement_id uuid references host_commission_agreements(id),
  commission_model commission_model not null default 'percent',
  commission_fixed_paise_per_seat integer,
  commission_paise integer not null,
  commission_gst_paise integer not null default 0,
  host_share_paise integer not null,
  gateway_fee_paise integer not null default 0,
  gateway_fee_paid_by text not null default 'platform',
  created_at timestamptz not null default now(),
  constraint commission_source check (commission_agreement_id is not null or commission_version_id is not null)
);
create index booking_financials_host_idx on booking_financials(host_id);

-- Copy any existing rows, then remove the columns from bookings.
insert into booking_financials (booking_id, host_id, commission_base_paise, commission_rate_bps, commission_rule, commission_version_id,
  commission_agreement_id, commission_model, commission_fixed_paise_per_seat, commission_paise, commission_gst_paise, host_share_paise,
  gateway_fee_paise, gateway_fee_paid_by)
select id, host_id, commission_base_paise, commission_rate_bps, commission_rule, commission_version_id,
  commission_agreement_id, commission_model, commission_fixed_paise_per_seat, commission_paise, commission_gst_paise, host_share_paise,
  gateway_fee_paise, gateway_fee_paid_by
from bookings;

alter table bookings
  drop column commission_base_paise, drop column commission_rate_bps, drop column commission_rule,
  drop column commission_version_id, drop column commission_agreement_id, drop column commission_model,
  drop column commission_fixed_paise_per_seat, drop column commission_paise, drop column commission_gst_paise,
  drop column host_share_paise, drop column gateway_fee_paise, drop column gateway_fee_paid_by;

-- Legacy table: nothing references it.
drop table payouts;
drop type payout_status;
