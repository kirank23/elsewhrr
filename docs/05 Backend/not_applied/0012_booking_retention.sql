-- Keep the customer booking list bounded while retaining recent operational
-- history. Run this daily in Supabase with pg_cron.
create extension if not exists pg_cron;

create or replace function public.remove_old_bookings()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  cutoff timestamptz := now() - interval '3 months';
begin
  delete from payment_issues where booking_id in (select id from bookings where created_at < cutoff);
  delete from reviews where booking_id in (select id from bookings where created_at < cutoff);
  delete from promo_redemptions where booking_id in (select id from bookings where created_at < cutoff);
  delete from sos_alerts where booking_id in (select id from bookings where created_at < cutoff);
  delete from conversations where booking_id in (select id from bookings where created_at < cutoff);
  delete from support_tickets where booking_id in (select id from bookings where created_at < cutoff);
  delete from credit_ledger where booking_id in (select id from bookings where created_at < cutoff);
  delete from refunds where booking_id in (select id from bookings where created_at < cutoff);
  delete from payouts where booking_id in (select id from bookings where created_at < cutoff);
  delete from booking_changes where booking_id in (select id from bookings where created_at < cutoff);
  delete from payments where booking_id in (select id from bookings where created_at < cutoff);
  delete from booking_guests where booking_id in (select id from bookings where created_at < cutoff);
  delete from payment_shares where booking_id in (select id from bookings where created_at < cutoff);
  delete from bookings where created_at < cutoff;
end;
$$;

select cron.schedule(
  'remove-bookings-older-than-three-months',
  '15 2 * * *',
  $$select public.remove_old_bookings();$$
);
