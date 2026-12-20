-- 0009: areas open by themselves; squads are for friends.
-- NOT RUN YET: there was no Postgres on the machine it was written on. Run it
-- after 0008 on a throwaway database, with the checks in passport_tests,
-- before using it. passport_test.sql still expects the old "10 quests" rule.

-- ------------------------------------------------------------------- areas
-- An area is open when nobody holds it back and it has enough live quests
-- that can be done all year. The status column stays, so every function in
-- 0008 keeps working; from now on only these triggers write it.
alter table areas add column is_held_back boolean not null default false;

drop trigger area_can_open on areas;
drop function private.check_area_can_open();

update app_config set value = jsonb_set(value, '{min_non_seasonal_to_go_live}', '1') where key = 'passport_rules';

create or replace function private.sync_area_status(p_area uuid)
returns void language sql security definer set search_path = '' as $$
  update public.areas a set status = s.next
  from (
    select x.id, case when not x.is_held_back
        and (select count(*) from public.area_quests q where q.area_id = x.id and q.is_live and q.kind <> 'seasonal')
            >= (select (value ->> 'min_non_seasonal_to_go_live')::int from public.app_config where key = 'passport_rules')
      then 'live'::public.area_status else 'coming_soon'::public.area_status end as next
    from public.areas x where p_area is null or x.id = p_area
  ) s
  where a.id = s.id and a.status is distinct from s.next
$$;

create or replace function private.on_area_quest_change()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if tg_op <> 'INSERT' then perform private.sync_area_status(old.area_id); end if;
  if tg_op <> 'DELETE' then perform private.sync_area_status(new.area_id); end if;
  return null;
end $$;
create trigger area_quests_sync after insert or update or delete on area_quests
  for each row execute function private.on_area_quest_change();

create or replace function private.on_area_hold_change()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform private.sync_area_status(new.id);
  return null;
end $$;
create trigger areas_sync after insert or update of is_held_back on areas
  for each row execute function private.on_area_hold_change();

create or replace function private.on_passport_rules_change()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform private.sync_area_status(null);
  return null;
end $$;
create trigger passport_rules_sync after update on app_config
  for each row when (new.key = 'passport_rules') execute function private.on_passport_rules_change();

select private.sync_area_status(null);

-- Still to write: when an admin lowers the numbers, give the new stamp, and
-- the gold reward, to people who already have enough (the app's mock does).

-- ------------------------------------------------------------------ squads
-- One squad at a time, at most 10 people, and owners can only add friends.
create unique index squad_members_one_squad on squad_members (user_id);

create or replace function private.can_join_squad(s uuid, u uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select (u = auth.uid() or exists (
      select 1 from public.friendships f where (f.user_a = auth.uid() and f.user_b = u) or (f.user_a = u and f.user_b = auth.uid())))
    and (select count(*) from public.squad_members m where m.squad_id = s) < 10
$$;
revoke all on function private.can_join_squad(uuid, uuid) from public;
grant execute on function private.can_join_squad(uuid, uuid) to authenticated;

drop policy squad_members_insert on squad_members;
create policy squad_members_insert on squad_members for insert to authenticated
  with check (private.is_squad_owner(squad_id) and private.can_join_squad(squad_id, user_id));
