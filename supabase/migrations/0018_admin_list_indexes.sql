-- ============================================================================
-- 0018_admin_list_indexes.sql
-- Lets the admin's long lists be filtered by date and status, and read a page
-- at a time, without scanning whole tables. Adds indexes only: no data changes.
-- ============================================================================

-- Bookings: newest first, by status, by session (through its slot), by person
-- and by experience or host.
create index bookings_created_idx on public.bookings (created_at desc, id);
create index bookings_status_idx on public.bookings (status, created_at desc);
create index bookings_slot_idx on public.bookings (slot_id);
create index bookings_user_idx on public.bookings (user_id, created_at desc);
create index bookings_host_idx on public.bookings (host_id, created_at desc);
create index bookings_experience_idx on public.bookings (experience_id, created_at desc);
create index slots_starts_idx on public.slots (starts_at);

-- What a booking's row and page look up.
create index payments_booking_idx on public.payments (booking_id);
create index refunds_booking_idx on public.refunds (booking_id);

-- Payouts, by status and by the day paid or due.
create index settlements_status_idx on public.settlements (status, period_end desc);
create index settlements_paid_idx on public.settlements (paid_at desc) where paid_at is not null;
create index host_ledger_host_idx on public.host_ledger (host_id, available_at);
create index host_ledger_settlement_idx on public.host_ledger (settlement_id);

-- Listing reviews: the queue (oldest first) and past decisions.
create index listing_reviews_waiting_idx on public.listing_reviews (submitted_at) where status = 'pending';
create index listing_reviews_decided_idx on public.listing_reviews (decided_at desc) where decided_at is not null;
create index listing_reviews_experience_idx on public.listing_reviews (experience_id);

create index reports_created_idx on public.reports (status, created_at desc);
create index deletion_requests_created_idx on public.deletion_requests (created_at desc);
