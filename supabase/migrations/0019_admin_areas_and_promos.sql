-- ============================================================================
-- 0019_admin_areas_and_promos.sql
-- 1. An area added in the admin panel has no shape in the city's map file, so
--    it needs a place of its own; the app draws it as a circle there.
-- 2. A deleted promo code is hidden and stops working, but its row stays: past
--    bookings and redemptions point at it.
-- ============================================================================

alter table public.areas
  add column lat numeric check (lat between -90 and 90),
  add column lng numeric check (lng between -180 and 180),
  add constraint area_place check ((lat is null) = (lng is null));

alter table public.promo_codes
  add column deleted_at timestamptz,
  add constraint promo_deleted_is_off check (deleted_at is null or not is_active);
