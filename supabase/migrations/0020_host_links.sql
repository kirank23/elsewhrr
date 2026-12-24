-- ============================================================================
-- 0020_host_links.sql
-- What a host's own link needs stored: who joined from it, which bookings it
-- covered, and Razorpay's tax, so the host is charged the payment fee exactly.
-- The rules themselves aren't here: the functions that create orders and handle
-- Razorpay's webhook must apply them (see lib/domain/commission/host_link.dart).
-- ============================================================================

-- Set at sign-up by the server. Clients can only update the columns named in
-- 0004, so nobody can give themselves a host.
alter table public.profiles
  add column joined_via_host_id uuid references public.hosts(id) on delete set null,
  add column host_link_opened_at timestamptz;

-- With the rest of the commission, where guests can't read it.
alter table public.booking_financials
  add column via_host_link boolean not null default false;

-- payments.gateway_fee_paise is Razorpay's `fee`, which includes this `tax`.
alter table public.payments
  add column gateway_tax_paise integer check (gateway_tax_paise >= 0);
