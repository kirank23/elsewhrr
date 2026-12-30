-- ============================================================================
-- 0021_sidequests_name.sql
-- Guests now see "Sidequests" where the app said "Passport". Only words change:
-- tables, keys and links keep their names.
-- ============================================================================

-- The gold reward's description. The same function as in 0008 otherwise.
create or replace function private.complete_area_quest(
  p_user uuid, p_quest uuid, p_source public.quest_completion_source,
  p_photo text default null, p_public boolean default false, p_consent boolean default false)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare q public.area_quests; a public.areas; rules jsonb; n int; before public.stamp_tier; after public.stamp_tier; promo uuid;
begin
  select * into q from public.area_quests where id = p_quest and is_live;
  if not found then return jsonb_build_object('result', 'not_found'); end if;
  select * into a from public.areas where id = q.area_id;
  if a.status <> 'live' then return jsonb_build_object('result', 'not_open'); end if;
  if q.season_months is not null and not (extract(month from now() at time zone 'Asia/Kolkata')::int = any (q.season_months)) then
    return jsonb_build_object('result', 'out_of_season');
  end if;
  -- one at a time per person and area, so two check-ins can't both issue the gold reward
  perform pg_advisory_xact_lock(hashtextextended(p_user::text || q.area_id::text, 0));
  insert into public.user_area_quest_completions (user_id, quest_id, source, photo_path, photo_public, people_consent)
  values (p_user, p_quest, p_source, p_photo, coalesce(p_public and p_consent and p_photo is not null, false), coalesce(p_consent, false))
  on conflict do nothing;
  if not found then return jsonb_build_object('result', 'already_done'); end if;

  select value into rules from public.app_config where key = 'passport_rules';
  -- retired quests still count for the people who did them
  select count(*) into n from public.user_area_quest_completions c join public.area_quests aq on aq.id = c.quest_id
  where c.user_id = p_user and aq.area_id = q.area_id;
  select tier into before from public.user_area_stamps where user_id = p_user and area_id = q.area_id;
  after := case when before = 'gold' or n >= (rules ->> 'gold_at')::int then 'gold'
                when n >= (rules ->> 'silver_at')::int then 'silver'
                when n >= (rules ->> 'bronze_at')::int then 'bronze' end;
  if after is not null and after is distinct from before then
    if after = 'gold' then
      insert into public.promo_codes (code, title, description, type, amount_off_paise, per_user_limit, total_limit, requires_entitlement, starts_at, ends_at)
      values ('GOLD' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10)), a.name || ' gold reward',
              'For completing ' || a.name || ' in your Sidequests. Works on any experience.', 'fixed',
              (rules #>> '{gold_reward,amount_paise}')::int, 1, 1, true, now(), now() + make_interval(days => (rules #>> '{gold_reward,valid_days}')::int))
      returning id into promo;
      insert into public.promo_entitlements (promo_code_id, user_id, source, source_ref, expires_at)
      select promo, p_user, 'quest', q.area_id, pc.ends_at from public.promo_codes pc where pc.id = promo;
    end if;
    insert into public.user_area_stamps (user_id, area_id, tier, gold_at, reward_promo_id)
    values (p_user, q.area_id, after, case when after = 'gold' then now() end, promo)
    on conflict (user_id, area_id) do update set tier = excluded.tier, gold_at = excluded.gold_at, reward_promo_id = excluded.reward_promo_id;
  end if;
  return jsonb_build_object('result', 'ok', 'completed', n, 'tier', after, 'tier_up', after is distinct from before);
end $$;

-- Rewards people already have.
update public.promo_codes
set description = replace(description, ' in your Passport. Works on any experience.', ' in your Sidequests. Works on any experience.')
where code like 'GOLD%' and description like 'For completing % in your Passport. Works on any experience.';

update public.feature_flags set description = 'Sidequests: India map of cities'
where key = 'passport_india_view' and description = 'Passport: India map of cities';
