-- 0013_remove_waitlist.sql
-- The app has no waitlist. Gives back seats held by open offers, then removes the
-- table, its type and its server job. Safe to run on a database that never had them.
do $$ begin
  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'waitlist' and column_name = 'status') then
    update public.slots s set seats_held = greatest(s.seats_held - x.seats, 0)
    from (select slot_id, sum(seats)::int as seats from public.waitlist where status = 'offered' group by slot_id) x
    where s.id = x.slot_id;
  end if;
end $$;

drop function if exists private.offer_waitlist_seats(uuid);
drop table if exists public.waitlist;
drop type if exists public.waitlist_status;
