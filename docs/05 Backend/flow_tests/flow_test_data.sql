-- Extra seed for flow_test.sql. Load after rls_test_data.sql.
-- A and C are friends; C is a guest on A's booking BK1 (slot S1); B has booking BK2 with host B.
insert into friendships (user_a, user_b) values ('a0000000-0000-0000-0000-00000000000a', 'c0000000-0000-0000-0000-00000000000c') on conflict do nothing;

-- trip group for S1, opened now for the tests
insert into conversations (id, kind, slot_id, host_id, title, opens_at, closes_at) values
 ('c0000000-0000-0000-0000-0000000000c3', 'trip_group', '51000000-0000-0000-0000-000000000001', 'f0000000-0000-0000-0000-0000000000a1',
  'Koli walk group', now() - interval '1 hour', now() + interval '4 days');
select private.ensure_trip_group('51000000-0000-0000-0000-000000000001');   -- adds the members
insert into messages (conversation_id, sender_type, sender_id, body) values
 ('c0000000-0000-0000-0000-0000000000c3', 'user', 'a0000000-0000-0000-0000-00000000000a', 'A: see you all'),
 ('c0000000-0000-0000-0000-0000000000c3', 'user', 'c0000000-0000-0000-0000-00000000000c', 'C: coming from Bandra');

-- direct chat between guest B and host B
insert into conversations (id, booking_id, host_id, user_id) values
 ('c0000000-0000-0000-0000-0000000000c4', 'b2000000-0000-0000-0000-000000000002', 'f0000000-0000-0000-0000-0000000000b2', 'b0000000-0000-0000-0000-00000000000b');

-- S3: a full session of E1 (for the waitlist); S4: an open session of E1 with a deal (for change date)
insert into slots (id, experience_id, starts_at, ends_at, capacity, seats_booked) values
 ('53000000-0000-0000-0000-000000000003', 'e1000000-0000-0000-0000-000000000001', now() + interval '4 days', now() + interval '4 days 2 hours', 2, 2),
 ('54000000-0000-0000-0000-000000000004', 'e1000000-0000-0000-0000-000000000001', now() + interval '5 days', now() + interval '5 days 2 hours', 10, 0);
insert into slot_discounts (slot_id, percent_off, reference_price_paise, deal_price_paise, starts_at, ends_at, created_by)
values ('54000000-0000-0000-0000-000000000004', 20, 50000, 40000, now() - interval '1 hour', now() + interval '3 days', 'd0000000-0000-0000-0000-0000000000a1');

-- a payout batch prepared by the finance user
insert into payout_batches (id, period_end, prepared_by) values
 ('99000000-0000-0000-0000-000000000001', current_date + 2, 'e0000000-0000-0000-0000-000000000002');

-- notification settings for the audience test: A wants deals, B doesn't
insert into notification_preferences (user_id, deals) values ('a0000000-0000-0000-0000-00000000000a', true), ('b0000000-0000-0000-0000-00000000000b', false)
on conflict (user_id) do update set deals = excluded.deals;
update profiles set interests = '{trek}', home_city_id = (select city_id from experiences where id = 'e1000000-0000-0000-0000-000000000001')
 where id in ('a0000000-0000-0000-0000-00000000000a', 'b0000000-0000-0000-0000-00000000000b');

-- seeded users stand for people who signed up before 0007: they have finished onboarding
update profiles set onboarded_at = now() where onboarded_at is null;
