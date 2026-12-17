# Elsewhrr backend data specification

For the developer building the backend. Database: **PostgreSQL (Supabase, Mumbai region)**. This file describes **97 tables, 862 columns and 50 enum types**, generated from the real schema after loading it into a clean PostgreSQL 16 database without errors. The runnable SQL is in `Elsewhrr_schema.sql` (run it as one file; it holds `0001_init` followed by `0002_payments_commission`).

## Conventions

- **Money is integer paise** (`*_paise`). Never floats. Rates are **basis points** (`*_bps`, 1800 = 18%).
- Primary keys are `uuid` (`gen_random_uuid()`), timestamps are `timestamptz` in UTC.
- Postgres enums are listed in the last section; the app mirrors them as Dart enums.
- **Row level security is written** in `0004_rls.sql` (see the Row level security section). It is switched on for every table, and the app role has no access unless a policy and grant allow it.
- **Order of migrations:** `0001_init`, `0002_payments_commission`, `0003_financials_drop_payouts`, `0004_rls`, `0005_storage`, `0006_discovery`, `0007_flow_fixes`. The old per-booking `payouts` table is gone. Host money lives in `host_ledger` (every entry) and `settlements` (weekly Friday batches).
- **Commission is not on `bookings`.** The commission and gateway-fee snapshot of each booking is in `booking_financials` (one row per booking), readable by the host and finance only, never by guests.
- No card numbers, bank account numbers, PAN or Aadhaar are stored. Payment methods hold a gateway token, brand and last four digits only. `payout_account_ref` holds a Razorpay linked-account id only.
- Notes such as `G7` or `see G21` refer to gap numbers in `PAYMENTS_COMMISSION_ADDENDUM.md`.
- Seed data (cities, categories, levels, badges, quests, sample listings) comes from the Flutter mock seed. Export it as SQL `insert` files when the backend is ready; it is not part of this file.

## How big each table gets (planning tiers, not measurements)

| Tier | Meaning | Tables |
| --- | --- | --- |
| Reference | Tens to thousands of rows, rarely changes | 19 |
| Grows with users and listings | One or a few rows per user, host or listing | 51 |
| Grows with bookings and activity | At least one row per booking or action | 16 |
| Append-only, grows fastest | Insert-only logs; plan monthly partitioning or archiving once past a few million rows | 11 |

Use keyset pagination on the large tables and index every foreign key and common filter.

## Tables by area

| Area | Tables |
| --- | --- |
| Platform, config and legal | `app_config`, `feature_flags`, `cities`, `categories`, `neighbourhoods`, `exchange_rates`, `legal_documents`, `legal_acceptances`, `consents`, `faq_articles`, `faq_votes` |
| Users, identity and privacy | `profiles`, `user_roles`, `devices`, `emergency_contacts`, `notification_preferences`, `notifications`, `blocks`, `reports`, `data_export_requests`, `deletion_requests` |
| Friends and squads | `friend_requests`, `friendships`, `squads`, `squad_members` |
| Hosts and listings | `hosts`, `host_applications`, `experiences`, `experience_versions`, `experience_photos`, `listing_reviews`, `slots`, `slot_discounts`, `phrases`, `price_history`, `star_host_progress`, `waitlist` |
| Bookings and payments | `bookings`, `booking_guests`, `payments`, `payment_shares`, `payment_methods`, `refunds`, `webhook_events`, `booking_financials` |
| Commission, ledger and settlement | `commission_rules`, `commission_notices`, `host_commission_agreements`, `agreement_scopes`, `host_ledger`, `settlements`, `disputes`, `reconciliation_runs` |
| Promos, credits and referrals | `promo_codes`, `promo_scopes`, `promo_host_optins`, `promo_entitlements`, `promo_redemptions`, `credit_ledger`, `referrals` |
| Gamification and rewards | `levels`, `level_perks`, `xp_events`, `streaks`, `quests`, `quest_items`, `user_quest_progress`, `badges`, `user_badges`, `user_neighbourhoods`, `story_cards`, `user_story_cards`, `trivia_questions`, `trivia_attempts`, `guess_games`, `guess_attempts`, `great_guest_awards` |
| Reviews, wishlists and messaging | `reviews`, `review_votes`, `wishlists`, `conversations`, `messages` |
| Support and admin | `support_tickets`, `admin_audit_log`, `payout_batches`, `broadcasts` |
| Safety, chats and changes | `sos_alerts`, `conversation_members`, `booking_changes` |
| Discovery, ranking and rewards | `experience_scores`, `user_events`, `user_category_affinity`, `collections`, `collection_items`, `sponsored_placements`, `reward_rules`, `reward_grants` |

## Platform, config and legal

### `app_config`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: app_config_admin_write (all), app_config_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `key` | text | no |  | primary key |
| `value` | jsonb | no |  |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

### `feature_flags`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: feature_flags_admin_write (all), feature_flags_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `key` | text | no |  | primary key |
| `enabled` | boolean | no |  |  |
| `description` | text | yes |  |  |

### `cities`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: cities_admin_write (all), cities_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `name` | text | no |  |  |
| `slug` | text | no |  |  |
| `state` | text | no |  |  |
| `lat` | numeric | no |  |  |
| `lng` | numeric | no |  |  |
| `is_live` | boolean | no | `true` |  |
| `sort_order` | integer | no | `0` |  |

- Unique: (slug)

### `categories`
Size tier: Reference. ids: walks, treks, food, workshops, camping, water, nightlife, wellness

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: categories_admin_write (all), categories_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | text | no |  | primary key |
| `name` | text | no |  |  |
| `icon` | text | no |  |  |
| `min_price_paise` | integer | no | `0` |  |
| `sort_order` | integer | no | `0` |  |

### `neighbourhoods`
Size tier: Reference. [[x,y],...] normalised 0..1 for the stylised map

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: neighbourhoods_admin_write (all), neighbourhoods_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `city_id` | uuid | no |  | references cities.id |
| `name` | text | no |  |  |
| `polygon` | jsonb | no |  |  |

### `exchange_rates`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: exchange_rates_admin_write (all), exchange_rates_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `currency` | text | no |  | primary key |
| `inr_per_unit` | numeric | no |  |  |
| `updated_at` | timestamp with time zone | no |  |  |

### `legal_documents`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: legal_documents_admin_write (all), legal_documents_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `type` | legal_doc_type | no |  |  |
| `version` | integer | no |  |  |
| `title` | text | no |  |  |
| `body_md` | text | no |  |  |
| `published_at` | timestamp with time zone | no |  |  |

- Unique: (type, version)

### `legal_acceptances`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, document_id).

Policies: legal_acceptances_insert (insert), legal_acceptances_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `document_id` | uuid | no |  | primary key; references legal_documents.id |
| `accepted_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: document_id, user_id

### `consents`
Size tier: Grows with users and listings. keys: personalised_recs, analytics, marketing

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, key, granted), update only (granted, updated_at).

Policies: consents_insert (insert), consents_read (select), consents_update (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `key` | text | no |  | primary key |
| `granted` | boolean | no |  |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: key, user_id

### `faq_articles`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: faq_articles_admin_write (all), faq_articles_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `topic` | text | no |  |  |
| `title` | text | no |  |  |
| `body_md` | text | no |  |  |
| `action_label` | text | yes |  |  |
| `action_deep_link` | text | yes |  |  |
| `related_ids` | uuid[] | no | `'{}'::uuid[]` |  |
| `is_popular` | boolean | no | `false` |  |
| `helpful_yes` | integer | no | `0` |  |
| `helpful_no` | integer | no | `0` |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

### `faq_votes`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: faq_votes_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `article_id` | uuid | no |  | primary key; references faq_articles.id |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `helpful` | boolean | no |  |  |

- Composite primary key: article_id, user_id

## Users, identity and privacy

### `profiles`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), update only (full_name, username, avatar_url, about, home_city_id, interests, language_code, display_currency, findable_by_phone, show_on_leaderboards, friends_can_see_trips).

Policies: profiles_read_own (select), profiles_update_own (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no |  | primary key; = auth.users.id |
| `full_name` | text | no |  |  |
| `username` | text | no |  | for friend search, lowercase |
| `phone_e164` | text | yes |  | verified phone |
| `email` | text | yes |  |  |
| `avatar_url` | text | yes |  |  |
| `about` | text | yes |  |  |
| `home_city_id` | uuid | yes |  | references cities.id |
| `interests` | text[] | no | `'{}'::text[]` |  |
| `language_code` | text | no | `'en'::text` |  |
| `display_currency` | text | no | `'INR'::text` |  |
| `xp` | integer | no | `0` |  |
| `level_id` | integer | no | `1` |  |
| `referral_code` | text | no |  |  |
| `findable_by_phone` | boolean | no | `true` |  |
| `show_on_leaderboards` | boolean | no | `true` |  |
| `friends_can_see_trips` | boolean | no | `true` |  |
| `is_deleted` | boolean | no | `false` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |
| `onboarded_at` | timestamp with time zone | yes |  |  |

- Unique: (username)

- Unique: (referral_code)

- Unique: (phone_e164)

### `user_roles`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: user_roles_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id on delete cascade |
| `role` | user_role | no |  | primary key |
| `granted_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: role, user_id

### `devices`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, platform, push_token, app_version, last_seen_at), update only (push_token, app_version, last_seen_at), delete (the policies below decide who, e.g. admin only).

Policies: devices_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id on delete cascade |
| `platform` | text | no |  |  |
| `push_token` | text | no |  |  |
| `app_version` | text | yes |  |  |
| `last_seen_at` | timestamp with time zone | no | `now()` |  |

### `emergency_contacts`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, name, phone_e164, relation, share_trip_plans), update only (name, phone_e164, relation, share_trip_plans), delete (the policies below decide who, e.g. admin only).

Policies: emergency_contacts_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id on delete cascade |
| `name` | text | no |  |  |
| `phone_e164` | text | no |  |  |
| `relation` | text | yes |  |  |
| `share_trip_plans` | boolean | no | `false` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `notification_preferences`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update (the policies below decide who, e.g. admin only).

Policies: notification_preferences_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id on delete cascade |
| `trip_reminders` | boolean | no | `true` |  |
| `deals` | boolean | no | `true` |  |
| `friend_activity` | boolean | no | `true` |  |
| `quest_updates` | boolean | no | `true` |  |
| `whatsapp_offers` | boolean | no | `false` |  |
| `host_updates` | boolean | no | `true` |  |

### `notifications`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), update only (read_at), delete (the policies below decide who, e.g. admin only).

Policies: notifications_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id on delete cascade |
| `type` | notification_type | no |  |  |
| `title` | text | no |  |  |
| `body` | text | no |  |  |
| `deep_link` | text | no |  |  |
| `image_url` | text | yes |  |  |
| `read_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `blocks`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (blocker_id, blocked_id), delete (the policies below decide who, e.g. admin only).

Policies: blocks_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `blocker_id` | uuid | no |  | primary key; references profiles.id |
| `blocked_id` | uuid | no |  | primary key; references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Check: `((blocker_id <> blocked_id))`

- Composite primary key: blocked_id, blocker_id

### `reports`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (reporter_id, target_type, target_id, reason, details), update only (status).

Policies: reports_insert (insert), reports_read (select), reports_staff_update (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `reporter_id` | uuid | no |  | references profiles.id |
| `target_type` | report_target | no |  |  |
| `target_id` | uuid | no |  |  |
| `reason` | text | no |  |  |
| `details` | text | yes |  |  |
| `status` | text | no | `'open'::text` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `data_export_requests`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: data_export_requests_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `status` | export_status | no | `'requested'::export_status` |  |
| `file_url` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `completed_at` | timestamp with time zone | yes |  |  |

### `deletion_requests`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: deletion_requests_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `status` | deletion_status | no | `'scheduled'::deletion_status` |  |
| `reason` | text | yes |  |  |
| `scheduled_for` | timestamp with time zone | no |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

## Friends and squads

### `friend_requests`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: friend_requests_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `from_user_id` | uuid | no |  | references profiles.id |
| `to_user_id` | uuid | no |  | references profiles.id |
| `status` | friend_request_status | no | `'pending'::friend_request_status` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (from_user_id, to_user_id)

### `friendships`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: friendships_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_a` | uuid | no |  | primary key; references profiles.id |
| `user_b` | uuid | no |  | primary key; references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Check: `((user_a < user_b))`

- Composite primary key: user_a, user_b

### `squads`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (name, owner_id, emoji), update only (name, emoji), delete (the policies below decide who, e.g. admin only).

Policies: squads_delete (delete), squads_insert (insert), squads_read (select), squads_update (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `name` | text | no |  |  |
| `owner_id` | uuid | no |  | references profiles.id |
| `emoji` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `squad_members`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (squad_id, user_id), delete (the policies below decide who, e.g. admin only).

Policies: squad_members_delete (delete), squad_members_insert (insert), squad_members_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `squad_id` | uuid | no |  | primary key; references squads.id on delete cascade |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `joined_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: squad_id, user_id

## Hosts and listings

### `hosts`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), update only (display_name, bio, city_id, onboarding_steps).

Policies: hosts_read (select), hosts_update_own (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `display_name` | text | no |  |  |
| `bio` | text | yes |  |  |
| `city_id` | uuid | no |  | references cities.id |
| `is_star_host` | boolean | no | `false` |  |
| `star_host_since` | timestamp with time zone | yes |  |  |
| `rating_avg` | numeric | no | `0` |  |
| `rating_count` | integer | no | `0` |  |
| `response_minutes_avg` | integer | yes |  |  |
| `cancellation_rate_bps` | integer | no | `0` |  |
| `guests_hosted` | integer | no | `0` |  |
| `payout_account_ref` | text | yes |  | Razorpay linked account id ONLY (no bank numbers) |
| `onboarding_steps` | jsonb | no | `'{}'::jsonb` | {"account":true,"id":true,"first_listing":false,...} |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `vendor_type` | vendor_type | no | `'individual'::vendor_type` |  |
| `gst_registered` | boolean | no | `false` |  |
| `gstin` | text | yes |  |  |
| `pan_verified` | boolean | no | `false` |  |
| `payout_status` | host_payout_status | no | `'not_started'::host_payout_status` |  |

- Unique: (user_id)

### `host_applications`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, business_name, city_id, categories, years_running, instagram_url, website_url, about).

Policies: host_applications_insert (insert), host_applications_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `business_name` | text | no |  |  |
| `city_id` | uuid | no |  | references cities.id |
| `categories` | text[] | no |  |  |
| `years_running` | integer | no | `0` |  |
| `instagram_url` | text | yes |  |  |
| `website_url` | text | yes |  |  |
| `about` | text | no |  |  |
| `status` | host_application_status | no | `'submitted'::host_application_status` |  |
| `trial_visit_at` | timestamp with time zone | yes |  |  |
| `admin_note` | text | yes |  |  |
| `decided_by` | uuid | yes |  | references profiles.id |
| `decided_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `experiences`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert only (host_id, city_id, neighbourhood_id, category_id, title, slug, summary, description, inclusions, what_to_bring, tags, duration_minutes, difficulty, min_age, max_group_size, price_paise, meeting_point_name, meeting_lat, meeting_lng, cancellation_hours, beginner_friendly, good_for_solo, is_mystery, net_price_paise), update only (city_id, neighbourhood_id, category_id, title, summary, description, inclusions, what_to_bring, tags, duration_minutes, difficulty, min_age, max_group_size, price_paise, meeting_point_name, meeting_lat, meeting_lng, cancellation_hours, beginner_friendly, good_for_solo, is_mystery, net_price_paise, draft_step), delete (the policies below decide who, e.g. admin only).

Policies: experiences_admin_update (update), experiences_delete_own (delete), experiences_insert_own (insert), experiences_read (select), experiences_update_own (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `host_id` | uuid | no |  | references hosts.id |
| `city_id` | uuid | no |  | references cities.id |
| `neighbourhood_id` | uuid | yes |  | references neighbourhoods.id |
| `category_id` | text | no |  | references categories.id |
| `title` | text | no |  |  |
| `slug` | text | no |  |  |
| `summary` | text | no |  |  |
| `description` | text | no |  |  |
| `inclusions` | text[] | no | `'{}'::text[]` |  |
| `what_to_bring` | text[] | no | `'{}'::text[]` |  |
| `tags` | text[] | no | `'{}'::text[]` |  |
| `duration_minutes` | integer | no |  |  |
| `difficulty` | difficulty_level | no | `'easy'::difficulty_level` |  |
| `min_age` | integer | yes |  |  |
| `max_group_size` | integer | no |  |  |
| `price_paise` | integer | no |  |  |
| `meeting_point_name` | text | no |  |  |
| `meeting_lat` | numeric | no |  |  |
| `meeting_lng` | numeric | no |  |  |
| `cancellation_hours` | integer | no | `24` |  |
| `beginner_friendly` | boolean | no | `true` |  |
| `good_for_solo` | boolean | no | `false` |  |
| `is_mystery` | boolean | no | `false` |  |
| `status` | experience_status | no | `'draft'::experience_status` |  |
| `live_version_id` | uuid | yes |  | version customers see |
| `rating_avg` | numeric | no | `0` |  |
| `rating_count` | integer | no | `0` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |
| `net_price_paise` | integer | yes |  |  |
| `search_tsv` | tsvector | yes |  |  |
| `draft_step` | smallint | no | `1` |  |

- Unique: (slug)

- Check: `(((draft_step >= 1) AND (draft_step <= 4)))`

### `experience_versions`
Size tier: Grows with users and listings. change_kind: new | big_edit | small_edit

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: experience_versions_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id on delete cascade |
| `version` | integer | no |  |  |
| `snapshot` | jsonb | no |  |  |
| `change_kind` | text | no |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (experience_id, version)

### `experience_photos`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: experience_photos_read (select), experience_photos_write_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id on delete cascade |
| `url` | text | no |  |  |
| `sort_order` | integer | no | `0` |  |
| `alt` | text | yes |  |  |

### `listing_reviews`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: listing_reviews_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id |
| `version_id` | uuid | no |  | references experience_versions.id |
| `level` | review_level | no |  |  |
| `status` | listing_review_status | no | `'pending'::listing_review_status` |  |
| `ai_flags` | jsonb | no | `'[]'::jsonb` | [{"code":"missing_what_to_bring","label":"...","severity":"warn"}] |
| `requested_changes` | jsonb | no | `'[]'::jsonb` |  |
| `reviewer_id` | uuid | yes |  | references profiles.id |
| `decided_at` | timestamp with time zone | yes |  |  |
| `reject_reason` | text | yes |  |  |
| `submitted_at` | timestamp with time zone | no | `now()` |  |

### `slots`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert only (experience_id, starts_at, ends_at, capacity, repeat_rule), update only (capacity), delete (the policies below decide who, e.g. admin only).

Policies: slots_delete_own (delete), slots_insert_own (insert), slots_read (select), slots_update_own (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id on delete cascade |
| `starts_at` | timestamp with time zone | no |  |  |
| `ends_at` | timestamp with time zone | no |  |  |
| `capacity` | integer | no |  |  |
| `seats_booked` | integer | no | `0` |  |
| `seats_held` | integer | no | `0` |  |
| `status` | slot_status | no | `'open'::slot_status` | e.g. 'weekly:SAT' |
| `repeat_rule` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `cancelled_at` | timestamp with time zone | yes |  |  |
| `cancel_reason` | text | yes |  |  |
| `cancellation_excused` | boolean | no | `false` |  |

### `slot_discounts`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: slot_discounts_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `slot_id` | uuid | no |  | references slots.id on delete cascade |
| `percent_off` | integer | no |  |  |
| `reference_price_paise` | integer | no |  |  |
| `deal_price_paise` | integer | no |  |  |
| `starts_at` | timestamp with time zone | no | `now()` |  |
| `ends_at` | timestamp with time zone | no |  |  |
| `created_by` | uuid | no |  | references profiles.id |
| `is_active` | boolean | no | `true` |  |

- Check: `(((percent_off >= 5) AND (percent_off <= 40)))`

### `phrases`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: phrases_read (select), phrases_write_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id |
| `phrase` | text | no |  |  |
| `language` | text | no |  |  |
| `meaning` | text | no |  |  |
| `audio_url` | text | yes |  |  |

### `price_history`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: price_history_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id on delete cascade |
| `price_paise` | integer | no |  |  |
| `effective_from` | timestamp with time zone | no |  |  |

### `star_host_progress`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: star_host_progress_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `host_id` | uuid | no |  | primary key; references hosts.id |
| `rating_avg` | numeric | no |  |  |
| `cancellation_rate_bps` | integer | no |  |  |
| `reply_minutes_avg` | integer | no |  |  |
| `guests_hosted` | integer | no |  |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

### `waitlist`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (slot_id, user_id, seats), delete (the policies below decide who, e.g. admin only).

Policies: waitlist_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `slot_id` | uuid | no |  | references slots.id |
| `user_id` | uuid | no |  | references profiles.id |
| `seats` | integer | no | `1` |  |
| `notified_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `status` | waitlist_status | no | `'waiting'::waitlist_status` |  |
| `offer_expires_at` | timestamp with time zone | yes |  |  |

- Unique: (slot_id, user_id)

- Check: `(((seats >= 1) AND (seats <= 12)))`

## Bookings and payments

### `bookings`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: bookings_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `code` | text | no |  | human id e.g. WT-7K2P9 |
| `user_id` | uuid | no |  | references profiles.id |
| `slot_id` | uuid | no |  | references slots.id |
| `experience_id` | uuid | no |  | references experiences.id |
| `host_id` | uuid | no |  | references hosts.id |
| `guests` | integer | no |  |  |
| `seat_price_paise` | integer | no |  |  |
| `is_deal` | boolean | no | `false` |  |
| `subtotal_paise` | integer | no |  |  |
| `promo_code_id` | uuid | yes |  | references promo_codes.id |
| `promo_discount_paise` | integer | no | `0` |  |
| `promo_funded_by` | funded_by | yes |  |  |
| `total_paise` | integer | no |  |  |
| `credits_used_paise` | integer | no | `0` |  |
| `is_split` | boolean | no | `false` |  |
| `hold_expires_at` | timestamp with time zone | yes |  |  |
| `status` | booking_status | no | `'pending_payment'::booking_status` |  |
| `cancelled_at` | timestamp with time zone | yes |  |  |
| `cancel_reason` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

- Unique: (code)

- Check: `(((guests >= 1) AND (guests <= 20)))`

### `booking_guests`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: booking_guests_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id on delete cascade |
| `user_id` | uuid | yes |  | references profiles.id |
| `name` | text | no |  |  |
| `is_organiser` | boolean | no | `false` |  |
| `note` | text | yes |  |  |
| `status` | guest_status | no | `'booked'::guest_status` |  |
| `checked_in_at` | timestamp with time zone | yes |  |  |
| `qr_token` | text | no |  |  |

- Unique: (qr_token)

### `payments`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: payments_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id |
| `share_id` | uuid | yes |  | references payment_shares.id |
| `gateway` | text | no | `'razorpay'::text` |  |
| `gateway_order_id` | text | no |  |  |
| `gateway_payment_id` | text | yes |  |  |
| `method` | payment_method_type | yes |  |  |
| `amount_paise` | integer | no |  |  |
| `status` | payment_status | no | `'created'::payment_status` |  |
| `failure_reason` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `captured_at` | timestamp with time zone | yes |  |  |
| `currency` | text | no | `'INR'::text` |  |
| `signature_verified` | boolean | no | `false` |  |
| `gateway_fee_paise` | integer | yes |  |  |

### `payment_shares`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: payment_shares_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id on delete cascade |
| `payer_user_id` | uuid | yes |  | references profiles.id |
| `payer_name` | text | no |  |  |
| `amount_paise` | integer | no |  |  |
| `credits_used_paise` | integer | no | `0` |  |
| `status` | share_status | no | `'pending'::share_status` |  |
| `payment_link_url` | text | yes |  |  |
| `paid_at` | timestamp with time zone | yes |  |  |
| `reminder_sent_at` | timestamp with time zone | yes |  |  |

### `payment_methods`
Size tier: Grows with users and listings. token reference only, never full card numbers

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), update only (label, is_default), delete (the policies below decide who, e.g. admin only).

Policies: payment_methods_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id on delete cascade |
| `type` | payment_method_type | no |  |  |
| `label` | text | no |  |  |
| `gateway_token` | text | no |  |  |
| `card_brand` | text | yes |  |  |
| `card_last4` | text | yes |  |  |
| `card_expiry` | text | yes |  |  |
| `upi_handle` | text | yes |  |  |
| `is_default` | boolean | no | `false` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `refunds`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: refunds_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id |
| `payment_id` | uuid | yes |  | references payments.id |
| `amount_paise` | integer | no |  |  |
| `credits_returned_paise` | integer | no | `0` |  |
| `reason` | text | no |  |  |
| `status` | refund_status | no | `'pending'::refund_status` |  |
| `gateway_refund_id` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `processed_at` | timestamp with time zone | yes |  |  |

### `webhook_events`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: webhook_events_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | text | no |  | primary key |
| `type` | text | no |  |  |
| `payload` | jsonb | no |  |  |
| `processed_at` | timestamp with time zone | no | `now()` |  |

### `booking_financials`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: booking_financials_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `booking_id` | uuid | no |  | primary key; references bookings.id on delete cascade |
| `host_id` | uuid | no |  | references hosts.id |
| `commission_base_paise` | integer | no |  |  |
| `commission_rate_bps` | integer | no |  |  |
| `commission_rule` | commission_scope | no |  |  |
| `commission_version_id` | uuid | yes |  | references commission_rules.id |
| `commission_agreement_id` | uuid | yes |  | references host_commission_agreements.id |
| `commission_model` | commission_model | no | `'percent'::commission_model` |  |
| `commission_fixed_paise_per_seat` | integer | yes |  |  |
| `commission_paise` | integer | no |  |  |
| `commission_gst_paise` | integer | no | `0` |  |
| `host_share_paise` | integer | no |  |  |
| `gateway_fee_paise` | integer | no | `0` |  |
| `gateway_fee_paid_by` | text | no | `'platform'::text` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Check: `(((commission_agreement_id IS NOT NULL) OR (commission_version_id IS NOT NULL)))`

## Commission, ledger and settlement

### `commission_rules`
Size tier: Reference.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: commission_rules_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `scope` | commission_scope | no |  |  |
| `category_id` | text | yes |  | references categories.id |
| `host_id` | uuid | yes |  | references hosts.id |
| `rate_bps` | integer | no |  |  |
| `reason` | text | yes |  |  |
| `version` | integer | no |  |  |
| `effective_from` | timestamp with time zone | no |  |  |
| `effective_to` | timestamp with time zone | yes |  |  |
| `created_by` | uuid | no |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `vendor_type` | vendor_type | yes |  |  |

- Check: `(((rate_bps >= 0) AND (rate_bps <= 5000)))`

### `commission_notices`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: commission_notices_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `rule_id` | uuid | no |  | references commission_rules.id |
| `host_id` | uuid | no |  | references hosts.id |
| `old_rate_bps` | integer | no |  |  |
| `new_rate_bps` | integer | no |  |  |
| `effective_from` | timestamp with time zone | no |  |  |
| `notified_at` | timestamp with time zone | yes |  |  |
| `cancelled_at` | timestamp with time zone | yes |  |  |

### `host_commission_agreements`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: host_commission_agreements_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `host_id` | uuid | no |  | references hosts.id |
| `version` | integer | no |  |  |
| `status` | agreement_status | no | `'draft'::agreement_status` |  |
| `model` | commission_model | no |  |  |
| `rate_bps` | integer | yes |  | percent and percent_plus_fixed |
| `fixed_paise_per_seat` | integer | yes |  | fixed_per_seat and percent_plus_fixed |
| `markup_bps` | integer | yes |  | net_rate_markup: customer price = net × (1 + markup) |
| `min_commission_paise` | integer | yes |  | per booking floor (optional) |
| `max_commission_paise` | integer | yes |  | per booking cap (optional) |
| `deal_rate_bps` | integer | yes |  | optional; null = same as rate_bps |
| `star_host_eligible` | boolean | no | `true` | may the Star Host rate lower this agreement? |
| `gateway_fees_paid_by` | text | no | `'platform'::text` |  |
| `goodwill_credit_charged_to_host` | boolean | no | `true` | see G21 |
| `host_cancel_penalty_paise` | integer | no | `0` |  |
| `effective_from` | timestamp with time zone | no |  |  |
| `effective_to` | timestamp with time zone | yes |  |  |
| `document_url` | text | yes |  | signed PDF |
| `sent_at` | timestamp with time zone | yes |  |  |
| `accepted_at` | timestamp with time zone | yes |  |  |
| `accepted_by` | uuid | yes |  | references profiles.id |
| `created_by` | uuid | no |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `note` | text | yes |  |  |

- Unique: (host_id, version)

- Check: `(((max_commission_paise IS NULL) OR (min_commission_paise IS NULL) OR (max_commission_paise >= min_commission_paise)))`

- Check: `((min_commission_paise >= 0))`

- Check: `((max_commission_paise >= 0))`

- Check: `(((markup_bps >= 0) AND (markup_bps <= 10000)))`

- Check: `((fixed_paise_per_seat >= 0))`

- Check: `(((rate_bps >= 0) AND (rate_bps <= 5000)))`

- Check: `(((model <> 'net_rate_markup'::commission_model) OR (markup_bps IS NOT NULL)))`

- Check: `(((model <> 'percent_plus_fixed'::commission_model) OR ((rate_bps IS NOT NULL) AND (fixed_paise_per_seat IS NOT NULL))))`

- Check: `(((model <> 'fixed_per_seat'::commission_model) OR (fixed_paise_per_seat IS NOT NULL)))`

- Check: `(((model <> 'percent'::commission_model) OR (rate_bps IS NOT NULL)))`

- Check: `((gateway_fees_paid_by = ANY (ARRAY['platform'::text, 'host'::text])))`

- Check: `(((deal_rate_bps >= 0) AND (deal_rate_bps <= 5000)))`

- Exclusion constraint (no overlapping rows): EXCLUDE USING gist (host_id WITH =, tstzrange(effective_from, COALESCE(effective_to, 'infinity'::timestamp with time zone)) WITH &&) WHERE ((status = 'accepted'::agreement_status))

### `agreement_scopes`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: agreement_scopes_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `agreement_id` | uuid | no |  | references host_commission_agreements.id on delete cascade |
| `category_id` | text | yes |  | references categories.id |
| `experience_id` | uuid | yes |  | references experiences.id |

- Check: `(((category_id IS NULL) <> (experience_id IS NULL)))`

### `host_ledger`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: host_ledger_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `host_id` | uuid | no |  | references hosts.id |
| `booking_id` | uuid | yes |  | references bookings.id |
| `type` | ledger_entry_type | no |  |  |
| `amount_paise` | integer | no |  | + owed to host, − owed by host |
| `available_at` | timestamp with time zone | no |  | when it becomes payable (slot end + payout_release_hours) |
| `settlement_id` | uuid | yes |  | references settlements.id |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `note` | text | yes |  |  |

### `settlements`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: settlements_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `host_id` | uuid | no |  | references hosts.id |
| `period_end` | date | no |  | the Friday |
| `amount_paise` | integer | no |  | sum of entries; if negative, nothing is paid and it carries forward |
| `status` | settlement_status | no | `'draft'::settlement_status` |  |
| `gateway_transfer_id` | text | yes |  |  |
| `paid_at` | timestamp with time zone | yes |  |  |
| `statement_url` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `batch_id` | uuid | yes |  | references payout_batches.id |

- Unique: (host_id, period_end)

### `disputes`
Size tier: Grows with bookings and activity. G19

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: disputes_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id |
| `payment_id` | uuid | yes |  | references payments.id |
| `kind` | text | no |  |  |
| `amount_paise` | integer | no |  |  |
| `status` | dispute_status | no | `'open'::dispute_status` |  |
| `opened_at` | timestamp with time zone | no | `now()` |  |
| `closed_at` | timestamp with time zone | yes |  |  |
| `note` | text | yes |  |  |

- Check: `((kind = ANY (ARRAY['chargeback'::text, 'customer_complaint'::text, 'host_no_show'::text])))`

### `reconciliation_runs`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: reconciliation_runs_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `run_date` | date | no |  |  |
| `matched` | integer | no |  |  |
| `mismatched` | integer | no |  |  |
| `report` | jsonb | no |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (run_date)

## Promos, credits and referrals

### `promo_codes`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: promo_codes_admin_write (all), promo_codes_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `code` | text | no |  |  |
| `title` | text | no |  |  |
| `description` | text | yes |  |  |
| `type` | promo_type | no |  |  |
| `percent_off` | integer | yes |  |  |
| `max_discount_paise` | integer | yes |  |  |
| `amount_off_paise` | integer | yes |  |  |
| `min_order_paise` | integer | no | `0` |  |
| `min_guests` | integer | no | `1` |  |
| `first_booking_only` | boolean | no | `false` |  |
| `stacks_with_deals` | boolean | no | `false` |  |
| `city_id` | uuid | yes |  | references cities.id |
| `category_id` | text | yes |  | references categories.id |
| `quest_id` | uuid | yes |  | references quests.id |
| `per_user_limit` | integer | no | `1` |  |
| `total_limit` | integer | yes |  |  |
| `used_count` | integer | no | `0` |  |
| `funded_by` | funded_by | no | `'platform'::funded_by` |  |
| `budget_paise` | integer | yes |  |  |
| `starts_at` | timestamp with time zone | no |  |  |
| `ends_at` | timestamp with time zone | no |  |  |
| `is_active` | boolean | no | `true` |  |
| `host_share_bps` | integer | yes |  |  |
| `requires_entitlement` | boolean | no | `false` |  |
| `reserved_paise` | integer | no | `0` |  |
| `spent_paise` | integer | no | `0` |  |

- Unique: (code)

- Check: `(((host_share_bps >= 0) AND (host_share_bps <= 10000)))`

### `promo_scopes`
Size tier: Grows with users and listings. G11; no rows = city/category columns only

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: promo_scopes_admin_write (all), promo_scopes_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `promo_code_id` | uuid | no |  | references promo_codes.id on delete cascade |
| `host_id` | uuid | yes |  | references hosts.id |
| `experience_id` | uuid | yes |  | references experiences.id |

- Check: `(((host_id IS NULL) <> (experience_id IS NULL)))`

### `promo_host_optins`
Size tier: Grows with users and listings. G10

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: promo_host_optins_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `promo_code_id` | uuid | no |  | primary key; references promo_codes.id on delete cascade |
| `host_id` | uuid | no |  | primary key; references hosts.id |
| `accepted_at` | timestamp with time zone | no | `now()` |  |
| `withdrawn_at` | timestamp with time zone | yes |  |  |

- Composite primary key: host_id, promo_code_id

### `promo_entitlements`
Size tier: Grows with users and listings. G7, G12

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: promo_entitlements_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `promo_code_id` | uuid | no |  | references promo_codes.id |
| `user_id` | uuid | no |  | references profiles.id |
| `source` | entitlement_source | no |  |  |
| `source_ref` | uuid | yes |  |  |
| `uses_left` | integer | no | `1` |  |
| `expires_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `promo_redemptions`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: promo_redemptions_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `promo_code_id` | uuid | no |  | references promo_codes.id |
| `user_id` | uuid | no |  | references profiles.id |
| `booking_id` | uuid | no |  | references bookings.id |
| `discount_paise` | integer | no |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `status` | redemption_status | no | `'reserved'::redemption_status` |  |
| `entitlement_id` | uuid | yes |  | references promo_entitlements.id |
| `reserved_until` | timestamp with time zone | yes |  |  |
| `host_funded_paise` | integer | no | `0` |  |
| `platform_funded_paise` | integer | no | `0` |  |
| `released_reason` | text | yes |  |  |

### `credit_ledger`
Size tier: Append-only, grows fastest. + earn, - spend; balance = sum of unexpired

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: credit_ledger_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `amount_paise` | integer | no |  |  |
| `reason` | credit_reason | no |  |  |
| `booking_id` | uuid | yes |  | references bookings.id |
| `note` | text | yes |  |  |
| `expires_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `referrals`
Size tier: Grows with users and listings. status: invited | joined | completed_first_trip | rewarded

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: referrals_read_staff (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `referrer_id` | uuid | no |  | references profiles.id |
| `invitee_phone_hash` | text | yes |  |  |
| `invitee_id` | uuid | yes |  | references profiles.id |
| `status` | text | no | `'invited'::text` |  |
| `reward_paise` | integer | no | `20000` |  |
| `reminded_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `invitee_device_hash` | text | yes |  |  |
| `blocked_reason` | text | yes |  |  |

## Gamification and rewards

### `levels`
Size tier: Reference. 1 Newbie 0, 2 Wanderer 300, 3 Explorer 900, 4 Local Legend 2000, 5 City Insider 4000

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: levels_admin_write (all), levels_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | integer | no |  | primary key |
| `name` | text | no |  |  |
| `min_xp` | integer | no |  |  |

### `level_perks`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: level_perks_admin_write (all), level_perks_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `level_id` | integer | no |  | references levels.id |
| `title` | text | no |  |  |
| `description` | text | no |  |  |

### `xp_events`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: xp_events_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `source` | xp_source | no |  |  |
| `amount` | integer | no |  |  |
| `ref_id` | uuid | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `streaks`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: streaks_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `current_months` | integer | no | `0` |  |
| `best_months` | integer | no | `0` |  |
| `last_month` | date | yes |  |  |
| `freezes_left` | integer | no | `1` |  |

### `quests`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: quests_admin_write (all), quests_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `name` | text | no |  |  |
| `city_id` | uuid | no |  | references cities.id |
| `description` | text | no |  |  |
| `rule` | quest_rule | no | `'all'::quest_rule` |  |
| `required_count` | integer | no |  |  |
| `badge_id` | uuid | no |  | references badges.id |
| `reward_promo_id` | uuid | yes |  | references promo_codes.id |
| `xp_reward` | integer | no | `200` |  |
| `starts_at` | timestamp with time zone | no |  |  |
| `ends_at` | timestamp with time zone | no |  |  |
| `is_active` | boolean | no | `true` |  |
| `kind` | quest_kind | no | `'curated'::quest_kind` |  |
| `match_category_ids` | text[] | yes |  |  |
| `match_neighbourhood_ids` | uuid[] | yes |  |  |
| `match_tags` | text[] | yes |  |  |
| `match_min_rating` | numeric | yes |  |  |
| `match_max_price_paise` | integer | yes |  |  |
| `is_auto` | boolean | no | `false` |  |
| `approved_by` | uuid | yes |  | references profiles.id |
| `approved_at` | timestamp with time zone | yes |  |  |

- Check: `(((kind = 'curated'::quest_kind) OR (match_category_ids IS NOT NULL) OR (match_neighbourhood_ids IS NOT NULL) OR (match_tags IS NOT NULL)))`

- Check: `(((kind = 'curated'::quest_kind) OR ((rule = 'any_n'::quest_rule) AND (required_count >= 1))))`

### `quest_items`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: quest_items_admin_write (all), quest_items_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `quest_id` | uuid | no |  | primary key; references quests.id on delete cascade |
| `experience_id` | uuid | no |  | primary key; references experiences.id |
| `sort_order` | integer | no | `0` |  |

- Composite primary key: experience_id, quest_id

### `user_quest_progress`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: user_quest_progress_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `quest_id` | uuid | no |  | primary key; references quests.id |
| `completed_experience_ids` | uuid[] | no | `'{}'::uuid[]` |  |
| `completed_at` | timestamp with time zone | yes |  |  |

- Composite primary key: quest_id, user_id

### `badges`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: badges_admin_write (all), badges_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `slug` | text | no |  |  |
| `name` | text | no |  |  |
| `category` | badge_category | no |  |  |
| `tier` | badge_tier | no |  |  |
| `city_id` | uuid | yes |  | references cities.id |
| `description` | text | no |  |  |
| `is_hidden` | boolean | no | `false` |  |
| `available_from` | timestamp with time zone | yes |  |  |
| `available_to` | timestamp with time zone | yes |  |  |

- Unique: (slug)

### `user_badges`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), update only (seen_celebration).

Policies: user_badges_read (select), user_badges_update (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `badge_id` | uuid | no |  | primary key; references badges.id |
| `earned_at` | timestamp with time zone | no | `now()` |  |
| `seen_celebration` | boolean | no | `false` |  |

- Composite primary key: badge_id, user_id

### `user_neighbourhoods`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: user_neighbourhoods_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `neighbourhood_id` | uuid | no |  | primary key; references neighbourhoods.id |
| `first_visited_at` | timestamp with time zone | no |  |  |

- Composite primary key: neighbourhood_id, user_id

### `story_cards`
Size tier: Grows with users and listings.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: story_cards_admin_write (all), story_cards_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id |
| `title` | text | no |  |  |
| `body` | text | no |  |  |
| `image_url` | text | yes |  |  |

### `user_story_cards`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: user_story_cards_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id |
| `story_card_id` | uuid | no |  | primary key; references story_cards.id |
| `unlocked_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: story_card_id, user_id

### `trivia_questions`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: trivia_questions_admin (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id |
| `question` | text | no |  |  |
| `options` | text[] | no |  |  |
| `correct_index` | integer | no |  |  |
| `explanation` | text | no |  |  |
| `xp` | integer | no | `10` |  |

### `trivia_attempts`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: trivia_attempts_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `question_id` | uuid | no |  | references trivia_questions.id |
| `user_id` | uuid | no |  | references profiles.id |
| `chosen_index` | integer | no |  |  |
| `is_correct` | boolean | no |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (question_id, user_id)

### `guess_games`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: guess_games_admin (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `city_id` | uuid | no |  | references cities.id |
| `image_url` | text | no |  |  |
| `answer` | text | no |  |  |
| `accepted_answers` | text[] | no |  |  |
| `clues` | text[] | no |  |  |
| `prize_credit_paise` | integer | no | `5000` |  |
| `week_start` | date | no |  |  |

### `guess_attempts`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: guess_attempts_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `game_id` | uuid | no |  | references guess_games.id |
| `user_id` | uuid | no |  | references profiles.id |
| `guess` | text | no |  |  |
| `clues_used` | integer | no |  |  |
| `is_correct` | boolean | no |  |  |
| `xp_awarded` | integer | no | `0` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `great_guest_awards`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (booking_guest_id, host_id).

Policies: great_guest_awards_insert (insert), great_guest_awards_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_guest_id` | uuid | no |  | references booking_guests.id |
| `host_id` | uuid | no |  | references hosts.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (booking_guest_id)

## Reviews, wishlists and messaging

### `reviews`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (booking_id, experience_id, user_id, rating, tags, body, photo_urls, show_name), update only (rating, tags, body, photo_urls, show_name), delete (the policies below decide who, e.g. admin only).

Policies: reviews_delete_own (delete), reviews_insert (insert), reviews_read (select), reviews_update_own (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id |
| `experience_id` | uuid | no |  | references experiences.id |
| `user_id` | uuid | no |  | references profiles.id |
| `rating` | integer | no |  |  |
| `tags` | text[] | no | `'{}'::text[]` |  |
| `body` | text | yes |  |  |
| `photo_urls` | text[] | no | `'{}'::text[]` |  |
| `show_name` | boolean | no | `true` |  |
| `host_reply` | text | yes |  |  |
| `host_replied_at` | timestamp with time zone | yes |  |  |
| `helpful_count` | integer | no | `0` |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

- Unique: (booking_id)

- Check: `(((rating >= 1) AND (rating <= 5)))`

### `review_votes`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (review_id, user_id), delete (the policies below decide who, e.g. admin only).

Policies: review_votes_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `review_id` | uuid | no |  | primary key; references reviews.id on delete cascade |
| `user_id` | uuid | no |  | primary key; references profiles.id |

- Composite primary key: review_id, user_id

### `wishlists`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, experience_id), delete (the policies below decide who, e.g. admin only).

Policies: wishlists_own (all)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id on delete cascade |
| `experience_id` | uuid | no |  | primary key; references experiences.id on delete cascade |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: experience_id, user_id

### `conversations`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (booking_id, host_id, user_id, ticket_id).

Policies: conversations_insert (insert), conversations_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | yes |  | references bookings.id |
| `host_id` | uuid | yes |  | references hosts.id |
| `user_id` | uuid | yes |  | references profiles.id |
| `ticket_id` | uuid | yes |  | references support_tickets.id |
| `last_message_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `kind` | conversation_kind | no | `'direct'::conversation_kind` |  |
| `slot_id` | uuid | yes |  | references slots.id |
| `title` | text | yes |  |  |
| `opens_at` | timestamp with time zone | yes |  |  |
| `closes_at` | timestamp with time zone | yes |  |  |

### `messages`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (conversation_id, sender_type, sender_id, body, attachment_url), update only (read_at).

Policies: messages_insert (insert), messages_mark_read (update), messages_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `conversation_id` | uuid | no |  | references conversations.id on delete cascade |
| `sender_type` | message_sender_type | no |  |  |
| `sender_id` | uuid | yes |  |  |
| `body` | text | no |  |  |
| `attachment_url` | text | yes |  |  |
| `is_flagged` | boolean | no | `false` |  |
| `flag_reason` | text | yes |  |  |
| `read_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

## Support and admin

### `support_tickets`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (user_id, booking_id, topic), update only (priority, status, assigned_to, resolved_at).

Policies: support_tickets_insert (insert), support_tickets_read (select), support_tickets_staff_update (update)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id |
| `booking_id` | uuid | yes |  | references bookings.id |
| `topic` | text | no |  |  |
| `priority` | ticket_priority | no | `'normal'::ticket_priority` |  |
| `status` | ticket_status | no | `'open'::ticket_status` |  |
| `assigned_to` | uuid | yes |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `resolved_at` | timestamp with time zone | yes |  |  |

### `admin_audit_log`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: admin_audit_log_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `admin_id` | uuid | no |  | references profiles.id |
| `action` | text | no |  |  |
| `target_type` | text | no |  |  |
| `target_id` | text | no |  |  |
| `before` | jsonb | yes |  |  |
| `after` | jsonb | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `payout_batches`
Size tier: Reference.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: payout_batches_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `period_end` | date | no |  |  |
| `status` | payout_batch_status | no | `'draft'::payout_batch_status` |  |
| `prepared_by` | uuid | no |  | references profiles.id |
| `approved_by` | uuid | yes |  | references profiles.id |
| `approved_at` | timestamp with time zone | yes |  |  |
| `sent_at` | timestamp with time zone | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (period_end)

- Check: `(((approved_by IS NULL) OR (approved_by <> prepared_by)))`

### `broadcasts`
Size tier: Reference.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: broadcasts_admin_del (delete), broadcasts_admin_ins (insert), broadcasts_admin_upd (update), broadcasts_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `city_id` | uuid | yes |  | references cities.id |
| `title` | text | no |  |  |
| `body` | text | no |  |  |
| `channel` | broadcast_channel | no | `'push'::broadcast_channel` |  |
| `segment` | jsonb | no | `'{}'::jsonb` |  |
| `open_target` | text | yes |  |  |
| `scheduled_at` | timestamp with time zone | no |  |  |
| `status` | broadcast_status | no | `'draft'::broadcast_status` |  |
| `reach` | integer | yes |  |  |
| `opened` | integer | yes |  |  |
| `bookings` | integer | yes |  |  |
| `created_by` | uuid | yes |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Check: `((length(title) <= 60))`

- Check: `((length(body) <= 200))`

- Check: `(((EXTRACT(hour FROM (scheduled_at AT TIME ZONE 'Asia/Kolkata'::text)) >= (9)::numeric) AND (EXTRACT(hour FROM (scheduled_at AT TIME ZONE 'Asia/Kolkata'::text)) <= (20)::numeric)))`

## Safety, chats and changes

### `sos_alerts`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: sos_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no |  | references profiles.id on delete cascade |
| `booking_id` | uuid | yes |  | references bookings.id |
| `lat` | numeric | yes |  |  |
| `lng` | numeric | yes |  |  |
| `accuracy_m` | integer | yes |  |  |
| `notify_contacts` | boolean | no | `true` |  |
| `notify_team` | boolean | no | `true` |  |
| `share_until` | timestamp with time zone | no | `(now() + '02:00:00'::interval)` |  |
| `status` | sos_status | no | `'open'::sos_status` |  |
| `ticket_id` | uuid | yes |  | references support_tickets.id |
| `created_at` | timestamp with time zone | no | `now()` |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |
| `resolved_at` | timestamp with time zone | yes |  |  |
| `resolved_by` | uuid | yes |  | references profiles.id |

### `conversation_members`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), update only (muted).

Policies: members_mute (update), members_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `conversation_id` | uuid | no |  | primary key; references conversations.id on delete cascade |
| `user_id` | uuid | no |  | primary key; references profiles.id on delete cascade |
| `muted` | boolean | no | `false` |  |
| `joined_at` | timestamp with time zone | no | `now()` |  |
| `left_at` | timestamp with time zone | yes |  |  |

- Composite primary key: conversation_id, user_id

### `booking_changes`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: booking_changes_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `booking_id` | uuid | no |  | references bookings.id on delete cascade |
| `from_slot_id` | uuid | no |  | references slots.id |
| `to_slot_id` | uuid | no |  | references slots.id |
| `price_diff_paise` | integer | no |  |  |
| `changed_by` | uuid | yes |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

## Discovery, ranking and rewards

### `experience_scores`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: experience_scores_staff (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `experience_id` | uuid | no |  | primary key; references experiences.id on delete cascade |
| `quality` | real | no | `0` |  |
| `demand` | real | no | `0` |  |
| `reliability` | real | no | `0` |  |
| `freshness` | real | no | `0` |  |
| `availability` | real | no | `0` |  |
| `base_score` | real | no | `0` |  |
| `bookings_30d` | integer | no | `0` |  |
| `views_7d` | integer | no | `0` |  |
| `saves_30d` | integer | no | `0` |  |
| `next_slot_at` | timestamp with time zone | yes |  |  |
| `seats_left_14d` | integer | no | `0` |  |
| `from_price_paise` | integer | yes |  |  |
| `has_deal` | boolean | no | `false` |  |
| `deal_ends_at` | timestamp with time zone | yes |  |  |
| `computed_at` | timestamp with time zone | no | `now()` |  |

### `user_events`
Size tier: Append-only, grows fastest.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert only (experience_id, event_type, rail, query).

Policies: user_events_insert (insert), user_events_staff_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | bigint | no |  | primary key |
| `user_id` | uuid | no | `auth.uid()` | references profiles.id on delete cascade |
| `experience_id` | uuid | no |  | references experiences.id on delete cascade |
| `event_type` | discovery_event | no |  |  |
| `rail` | text | yes |  |  |
| `query` | text | yes |  |  |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Check: `(((query IS NULL) OR (length(query) <= 120)))`

### `user_category_affinity`
Size tier: Grows with users and listings.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: affinity_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `user_id` | uuid | no |  | primary key; references profiles.id on delete cascade |
| `category_id` | text | no |  | primary key; references categories.id |
| `score` | real | no |  |  |
| `updated_at` | timestamp with time zone | no | `now()` |  |

- Composite primary key: category_id, user_id

### `collections`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: collections_admin (all), collections_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `city_id` | uuid | no |  | references cities.id |
| `title` | text | no |  |  |
| `subtitle` | text | yes |  |  |
| `slug` | text | no |  |  |
| `starts_at` | timestamp with time zone | no | `now()` |  |
| `ends_at` | timestamp with time zone | yes |  |  |
| `sort_order` | integer | no | `0` |  |
| `pinned` | boolean | no | `false` |  |
| `is_active` | boolean | no | `true` |  |
| `created_by` | uuid | yes |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Unique: (slug)

### `collection_items`
Size tier: Reference.

Access: anonymous visitors: read; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: collection_items_admin (all), collection_items_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `collection_id` | uuid | no |  | primary key; references collections.id on delete cascade |
| `experience_id` | uuid | no |  | primary key; references experiences.id on delete cascade |
| `sort_order` | integer | no | `0` |  |

- Composite primary key: collection_id, experience_id

### `sponsored_placements`
Size tier: Reference.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: sponsored_admin_del (delete), sponsored_admin_ins (insert), sponsored_admin_upd (update), sponsored_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `experience_id` | uuid | no |  | references experiences.id on delete cascade |
| `city_id` | uuid | no |  | references cities.id |
| `rails` | text[] | no | `ARRAY['for_you'::text, 'search'::text]` |  |
| `label` | text | no | `'Sponsored'::text` |  |
| `starts_at` | timestamp with time zone | no |  |  |
| `ends_at` | timestamp with time zone | no |  |  |
| `daily_cap` | integer | yes |  |  |
| `price_paise` | integer | yes |  |  |
| `is_active` | boolean | no | `true` |  |
| `created_by` | uuid | yes |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

- Check: `((ends_at > starts_at))`

### `reward_rules`
Size tier: Reference.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy), insert, update, delete (the policies below decide who, e.g. admin only).

Policies: reward_rules_admin_del (delete), reward_rules_admin_ins (insert), reward_rules_admin_upd (update), reward_rules_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `name` | text | no |  |  |
| `trigger` | reward_trigger | no |  |  |
| `quest_id` | uuid | yes |  | references quests.id |
| `kind` | reward_kind | no |  |  |
| `amount` | integer | yes |  |  |
| `badge_id` | uuid | yes |  | references badges.id |
| `promo_code_id` | uuid | yes |  | references promo_codes.id |
| `per_user_limit` | integer | no | `1` |  |
| `period` | reward_period | no | `'once'::reward_period` |  |
| `monthly_budget_paise` | bigint | yes |  |  |
| `credit_expiry_days` | integer | yes | `90` |  |
| `is_active` | boolean | no | `true` |  |
| `created_by` | uuid | yes |  | references profiles.id |
| `created_at` | timestamp with time zone | no | `now()` |  |

### `reward_grants`
Size tier: Grows with bookings and activity.

Access: anonymous visitors: no access; signed-in app users: read (rows limited by policy); all writes: server functions only.

Policies: reward_grants_read (select)

| Column | Type | Null | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `rule_id` | uuid | no |  | references reward_rules.id |
| `user_id` | uuid | no |  | references profiles.id |
| `source_id` | uuid | yes |  |  |
| `amount` | integer | yes |  |  |
| `granted_at` | timestamp with time zone | no | `now()` |  |

- Unique: (rule_id, user_id, source_id)

## App flow fixes (0007_flow_fixes.sql)

Backend pieces the app-flow review found missing. Tested by `flow_test.sql` (88 checks).

| Flow | What the database does | Called by |
| --- | --- | --- |
| Sign-up | A trigger on `auth.users` creates the profile (temporary username), the customer role and notification settings with marketing OFF | Supabase Auth |
| First screen after OTP | `my_session_state()` returns `start_screen`: `welcome`, `profile_setup` (new) or `home` (returning) | App |
| Profile setup | `complete_onboarding(name, interests, city, deal_alerts)` saves the profile, the deal-alert choice and a `consents` record | App |
| Blocking | Insert into `blocks`: ends friendships and pending requests, hides each other's profiles and messages, closes direct chats both ways | App |
| Trip group chat | `conversations.kind = trip_group` with `conversation_members`; opens 6 pm the evening before, closes a day after; `private.ensure_trip_group(slot)` | Server job |
| Change date | `reschedule_options(booking)` lists sessions with room (free until the listing's cancellation window, max 2 changes); `private.apply_reschedule()` moves seats atomically and returns the price difference | App / Edge Function `change-date` |
| SOS | `raise_sos()`, `update_sos_location()`, `mark_sos_safe()`; a safety-priority support ticket; max 3 alerts in 10 minutes | App; Edge Function sends the SMS |
| Waitlist | `waitlist.status`; `private.offer_waitlist_seats(slot)` offers freed seats in order and holds them 30 minutes | Server job |
| Host session cancel | `slots.cancelled_at`, `cancel_reason`, `cancellation_excused` (weather warning) | Edge Function `host-cancel-session` |
| Listing drafts | `experiences.draft_step` (1 to 4) | App |
| Payout setup | `hosts.payout_status` | Razorpay webhook |
| Review replies | `host_reply_review()`: one reply, editable for 48 hours | App |
| Payout approval | `payout_batches` with a four-eyes rule; `approve_payout_batch()` writes the audit log | Admin app |
| Broadcasts | `broadcasts` cannot be scheduled 9 pm to 9 am IST; `private.broadcast_audience()` only includes people with deal alerts on | Admin app / server |

## Discovery and ranking (0006_discovery.sql)

Home page rows, search, filters, ranking, personalisation, cursor pagination, rule-based quests and reward limits. The app calls `home_feed()` and `discover()`; it never reads scores or the event log directly. Full rules, weights, API shape and the events the app must log are in `DISCOVERY_RANKING_ADDENDUM.md`. Tested on 10,000 listings: `disc_test.sql`, 90 checks.

| Function | Who calls it | What it does |
| --- | --- | --- |
| `home_feed(city, lat, lng, per_row)` | App | First page of every home row, empty rows dropped |
| `discover(rail, city, lat, lng, query, filters, cursor, limit)` | App | One ranked, personalised page (default 20, max 50) with `next_cursor` |
| `quests_for_experience(listing)` | App | Quests a listing counts toward, with the caller's progress |
| `draft_auto_quests(city, badge, min, days)` | Admin | Drafts rule quests per neighbourhood and category, switched off until approved |
| `refresh_experience_scores()` | pg_cron, hourly | Recomputes listing scores |
| `refresh_user_affinity()` | pg_cron, nightly | Recomputes interest per category |
| `private.quest_matches(city)` | Edge Functions | Every (quest, listing) pair for progress updates |
| `private.reward_allowed(rule, user)` | Edge Functions | Per-user limit and monthly budget check before paying a reward |

## Row level security (0004_rls.sql and 0005_storage.sql)

Run `0004_rls.sql` after the schema. It follows one rule: **deny by default**. Row level security is enabled on all tables; every privilege of the `anon` and `authenticated` roles is removed and then granted back table by table, and column by column where it matters. Policies decide which rows, grants decide which columns. The Edge Functions use the `service_role` key, which bypasses RLS, so every write that needs business rules happens there.

### App roles

| Role | Can do |
| --- | --- |
| `anon` (not signed in) | Read public content: live listings and their open slots, photos, public host profile, public reviews, cities, categories, FAQ, published legal documents, active quests, badges that are not hidden |
| Guest (`customer`) | Own profile, bookings, payments, notifications, wishlist, reviews of completed bookings, messages in own chats, support tickets, saved payment tokens, squads |
| Host (`host`) | Everything a guest can do, plus own host profile, draft listings, slots, own bookings and guest list, refunds on own bookings, own ledger, settlements and accepted agreements |
| `support` | Read profiles, bookings, payments, tickets and ticket chats; update tickets; no ledgers or webhooks |
| `admin_finance` | Read all money tables (ledger, settlements, payments, agreements, webhooks, referrals, reconciliation); no writes from the client |
| `admin` | Everything support and finance can read, plus edit reference data, promo codes, quests, badges, legal documents and listing text |
| Edge Functions (`service_role`) | Bypass RLS. The only writer for money, bookings, ledgers, webhooks, roles, XP, badges, friend graph and listing status changes |

### What the client can never do (by design)

- Create or change bookings, payments, refunds, ledger rows, settlements, disputes, webhook events, roles, XP, badges, credits, promo entitlements or redemptions.
- Read another user's profile fields beyond the public view, bookings, payments, conversations or notifications.
- Change a listing's status, rating or live version, or edit a live listing directly (live edits go through `submit-listing` and review).
- Change `seats_booked` or `seats_held`, or lower slot capacity below seats already sold or held.
- Read trivia or guess-game answers, referral hashes, a host's payout reference or GSTIN, or another host's negotiated commission.

### Safe views

Views run with the owner's rights and filter themselves, so the app can read the safe part of a table without reading the whole table.

| View | Who can read | What it hides |
| --- | --- | --- |
| `public_profiles` | Signed-in users | Phone, email, referral code, settings; XP only if the user shows it on leaderboards; deleted users |
| `public_hosts` | Everyone | Payout reference, GSTIN, KYC flags, onboarding state, cancellation rate |
| `public_reviews` | Everyone | The reviewer's name and avatar unless the reviewer chose to show them; only live listings |
| `my_referrals` | The referrer | Invitee phone and device hashes |
| `trivia_questions_public` | Signed-in users | The correct answer and explanation |
| `guess_games_public` | Signed-in users | The answer and accepted answers |

### Helper functions

Policies call small `security definer` functions in the private schema `private` (not exposed through the API): `is_admin`, `is_finance`, `is_support`, `is_staff`, `has_role`, `my_host_id`, `owns_experience`, `experience_is_live`, `experience_is_editable`, `is_booking_owner`, `is_booking_host`, `is_booking_guest`, `can_see_booking`, `is_squad_owner`, `is_squad_member`, `can_see_conversation`, `message_sender_ok`, `can_see_agreement`, `has_badge`. They bypass RLS on purpose so policies do not recurse.

### Writes that must go through Edge Functions

Create booking and order, verify and capture payment, cancel and refund, apply promo and credits, award XP and badges, friend requests and acceptance, submit trivia and guesses, submit a listing for review, create a deal, host reply to a review, request data export and account deletion, host opt-in to promos, accept an agreement, and every admin decision on listings, hosts and commission.

## Storage (0005_storage.sql)

The first folder of a file name decides who owns it. Edge Functions use the service role and can write anywhere.

| Bucket | Public | Path | Who reads | Who writes |
| --- | --- | --- | --- | --- |
| `avatars` | yes | `<user_id>/...` | anyone | the user (own folder) |
| `experience-photos` | yes | `<host_id>/...` | anyone | the host (own folder), admin |
| `review-photos` | yes | `<user_id>/...` | anyone | the user (own folder, add and delete) |
| `content-assets` | yes | `...` | anyone | admin |
| `chat-attachments` | no | `<conversation_id>/...` | people in that conversation | people in that conversation (add only) |
| `host-kyc` | no | `<user_id>/...` | the applicant, support, admin | the applicant (add only; no edits or deletes) |
| `agreements` | no | `<host_id>/...` | the host, finance, admin | server only |
| `statements` | no | `<host_id>/...` | the host, finance, admin | server only |
| `invoices` | no | `<user_id>/...` | the guest, support, admin | server only |
| `exports` | no | `<user_id>/...` | the user | server only |

Each bucket has a size limit and an allowed file-type list (images up to 2 to 8 MB, PDFs up to 10 MB, exports up to 50 MB). Use signed URLs for private buckets. Never put KYC or invoice files in a public bucket. Files in public buckets can be opened by anyone who has the link, so do not upload anything private there.

### Known limits and decisions for the team

1. **Commission is hidden from guests** by keeping it in `booking_financials`. Guests still see the amount they paid (`total_paise`, discounts, credits). Support cannot read `booking_financials` either.
2. **Admin edits to `app_config` are not audited by RLS.** Change money-affecting keys (payout hours, gateway fee payer) through an Edge Function that writes `admin_audit_log`. `app_config` is readable by anyone (the app needs `min_app_version` and `maintenance_mode` before sign-in), so keep nothing secret in it.
3. **Storage is covered in `0005_storage.sql`** (see the Storage section). KYC and invoice buckets are readable by support and admin, not finance.
4. **Sign-up is handled in `0007_flow_fixes.sql`:** a trigger on `auth.users` creates the profile, the customer role and notification settings, with marketing off until the user opts in.
5. **`FORCE ROW LEVEL SECURITY` is not used**, so migrations and trigger functions owned by the table owner keep working.
6. **Tests:** `rls_test.sql` (226 checks: roles, storage, structure), `disc_test.sql` (90 checks on 10,000 listings) and `flow_test.sql` (88 checks for 0007). Each was also run against deliberately broken rules to confirm it fails when it should. They do not test Edge Functions or the real Supabase Storage service (a small stand-in is used).

## Enum types

| Enum | Values |
| --- | --- |
| `agreement_status` | `draft`, `sent`, `accepted`, `superseded`, `terminated` |
| `badge_category` | `monsoon`, `food`, `heritage`, `trek`, `social` |
| `badge_tier` | `bronze`, `silver`, `gold` |
| `booking_status` | `pending_payment`, `awaiting_friends`, `confirmed`, `completed`, `cancelled_by_user`, `cancelled_by_host`, `expired` |
| `broadcast_channel` | `push`, `whatsapp`, `email` |
| `broadcast_status` | `draft`, `scheduled`, `sent`, `cancelled` |
| `commission_model` | `percent`, `fixed_per_seat`, `percent_plus_fixed`, `net_rate_markup` |
| `commission_scope` | `default`, `star_host`, `deal`, `category`, `host`, `vendor_type`, `agreement` |
| `conversation_kind` | `direct`, `support`, `trip_group` |
| `credit_reason` | `referral`, `host_cancellation`, `prize`, `refund_return`, `booking_use`, `expiry`, `admin_adjustment`, `welcome` |
| `deletion_status` | `scheduled`, `cancelled`, `completed` |
| `difficulty_level` | `easy`, `moderate`, `hard` |
| `discovery_event` | `impression`, `view`, `click`, `share`, `skip`, `search_click` |
| `dispute_status` | `open`, `won`, `lost`, `closed` |
| `entitlement_source` | `quest`, `referral`, `admin`, `support`, `campaign` |
| `experience_status` | `draft`, `in_review`, `changes_requested`, `live`, `paused`, `rejected`, `archived` |
| `export_status` | `requested`, `processing`, `ready`, `failed` |
| `friend_request_status` | `pending`, `accepted`, `ignored`, `cancelled` |
| `funded_by` | `platform`, `host`, `shared` |
| `guest_status` | `booked`, `checked_in`, `no_show`, `cancelled` |
| `host_application_status` | `submitted`, `trial_scheduled`, `approved`, `rejected` |
| `host_payout_status` | `not_started`, `pending`, `active`, `action_needed` |
| `ledger_entry_type` | `booking_gross`, `commission`, `commission_gst`, `tcs`, `tds`, `gateway_fee`, `host_funded_discount`, `refund_reversal`, `commission_reversal`, `goodwill_charge`, `host_cancel_penalty`, `chargeback`, `adjustment`, `payout` |
| `legal_doc_type` | `terms`, `privacy`, `cancellation`, `community` |
| `listing_review_status` | `pending`, `approved`, `changes_requested`, `rejected` |
| `message_sender_type` | `user`, `host`, `agent`, `assistant`, `system` |
| `notification_type` | `trip`, `friend`, `deal`, `quest`, `payment`, `host`, `system` |
| `payment_method_type` | `upi_app`, `upi_id`, `card`, `netbanking`, `wallet` |
| `payment_status` | `created`, `captured`, `failed`, `refunded`, `partially_refunded`, `authorized`, `late_captured` |
| `payout_batch_status` | `draft`, `approved`, `sent` |
| `promo_type` | `percent`, `fixed` |
| `quest_kind` | `curated`, `rule` |
| `quest_rule` | `all`, `any_n` |
| `redemption_status` | `reserved`, `consumed`, `released` |
| `refund_status` | `pending`, `processed`, `failed` |
| `report_target` | `user`, `review`, `experience`, `message` |
| `review_level` | `full`, `quick`, `auto`, `spot_check` |
| `reward_kind` | `credits`, `xp`, `badge`, `promo` |
| `reward_period` | `once`, `per_day`, `per_week`, `per_month`, `unlimited` |
| `reward_trigger` | `quest_complete`, `level_up`, `first_booking`, `review_posted`, `referral`, `streak`, `manual` |
| `settlement_status` | `draft`, `processing`, `paid`, `failed`, `carried_forward` |
| `share_status` | `pending`, `paid`, `expired`, `refunded` |
| `slot_status` | `open`, `full`, `cancelled`, `completed` |
| `sos_status` | `open`, `safe`, `closed` |
| `ticket_priority` | `normal`, `high`, `safety` |
| `ticket_status` | `open`, `waiting_on_user`, `waiting_on_agent`, `resolved` |
| `user_role` | `customer`, `host`, `admin`, `admin_finance`, `support` |
| `vendor_type` | `individual`, `small_business`, `agency`, `venue`, `ngo` |
| `waitlist_status` | `waiting`, `offered`, `booked`, `expired`, `left` |
| `xp_source` | `check_in`, `review`, `trivia`, `guess_place`, `quest`, `referral`, `great_guest`, `streak` |

## Runtime configuration keys (`app_config`)

`deal_window_hours`=72, `deal_max_percent`=40, `deal_reference_days`=30, `split_hold_minutes`=120, `seat_hold_minutes`=15, `payout_release_hours`=24, `min_app_version`, `maintenance_mode`, `gateway_fees_paid_by` ('platform' or 'host'), `commission_notice_days`=30, `deal_alerts_per_day`=1, `ranking` (all discovery weights and page sizes; see DISCOVERY_RANKING_ADDENDUM.md).

## Business rules the data model depends on

- Commission models: `percent`, `fixed_per_seat`, `percent_plus_fixed`, `net_rate_markup`. A host has dated agreement versions with an acceptance record; versions for one host must not overlap.
- Commission is calculated on the price before platform-funded discounts and credits. Star Host and deal rates apply as the lower of two rates and never exceed the host's agreed rate.
- Seats are held for 15 minutes (120 minutes for split payment). A held seat must never be sold twice: lock the slot row inside one transaction.
- Promo codes follow a reserve, consume, release lifecycle recorded in `promo_redemptions`.
- Webhook events are deduplicated by event id in `webhook_events`; the webhook, not the app, confirms a booking.
- Host balances come from `host_ledger`; Friday runs create `settlements`. Payout is released 24 hours after the slot ends unless a dispute is open.
- Tax handling (GST on commission, TCS, TDS, invoice issuer) is placeholder logic until the CA confirms it.
- Contacts matching uses SHA-256 hashes only; raw phone numbers are never stored for matching.
