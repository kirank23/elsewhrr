-- 0011: cards skipped in Home's swipe view stay away for two weeks.
-- NOT RUN YET: there was no Postgres on the machine it was written on. Run it
-- after 0010 on a throwaway database before using it.

create table public.swipe_skips (
  user_id uuid not null references public.profiles (id) on delete cascade,
  experience_id uuid not null references public.experiences (id) on delete cascade,
  skipped_at timestamptz not null default now(),
  primary key (user_id, experience_id)
);
alter table public.swipe_skips enable row level security;

-- Only the person's own. The app reads the last 14 days (skipLasts). Skipping
-- again upserts with a new skipped_at.
create policy "own skips" on public.swipe_skips for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
grant select, insert, update, delete on public.swipe_skips to authenticated;

-- Visitors have no account, so the app keeps theirs on the phone.
