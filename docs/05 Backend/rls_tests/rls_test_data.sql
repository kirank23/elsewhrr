-- Test data (superuser inserts bypass RLS). Fixed ids so tests can refer to them.
insert into profiles(id, full_name, username, referral_code) values
 ('a0000000-0000-0000-0000-00000000000a','Guest A','guest_a','RA'),
 ('b0000000-0000-0000-0000-00000000000b','Guest B','guest_b','RB'),
 ('c0000000-0000-0000-0000-00000000000c','Guest C','guest_c','RC'),
 ('d0000000-0000-0000-0000-0000000000a1','Host A user','host_a','RHA'),
 ('d0000000-0000-0000-0000-0000000000b2','Host B user','host_b','RHB'),
 ('e0000000-0000-0000-0000-000000000001','Admin','admin1','RAD'),
 ('e0000000-0000-0000-0000-000000000002','Finance','fin1','RFI'),
 ('e0000000-0000-0000-0000-000000000003','Support','sup1','RSU');
insert into user_roles(user_id, role) values
 ('a0000000-0000-0000-0000-00000000000a','customer'),('b0000000-0000-0000-0000-00000000000b','customer'),
 ('c0000000-0000-0000-0000-00000000000c','customer'),
 ('d0000000-0000-0000-0000-0000000000a1','host'),('d0000000-0000-0000-0000-0000000000b2','host'),
 ('e0000000-0000-0000-0000-000000000001','admin'),('e0000000-0000-0000-0000-000000000002','admin_finance'),
 ('e0000000-0000-0000-0000-000000000003','support');
insert into cities(id,name,slug,state,lat,lng) values ('11111111-1111-1111-1111-111111111111','Mumbai','mumbai','MH',19.07,72.87);
insert into categories(id,name,icon) values ('trek','Trek','x');
insert into hosts(id,user_id,display_name,city_id,payout_account_ref,gstin) values
 ('f0000000-0000-0000-0000-0000000000a1','d0000000-0000-0000-0000-0000000000a1','Host A','11111111-1111-1111-1111-111111111111','acc_A','27AAAAA0000A1Z5'),
 ('f0000000-0000-0000-0000-0000000000b2','d0000000-0000-0000-0000-0000000000b2','Host B','11111111-1111-1111-1111-111111111111','acc_B',null);
insert into experiences(id,host_id,city_id,category_id,title,slug,summary,description,duration_minutes,max_group_size,price_paise,meeting_point_name,meeting_lat,meeting_lng,status) values
 ('e1000000-0000-0000-0000-000000000001','f0000000-0000-0000-0000-0000000000a1','11111111-1111-1111-1111-111111111111','trek','E1 live A','e1','s','d',120,10,50000,'p',19,72,'live'),
 ('e2000000-0000-0000-0000-000000000002','f0000000-0000-0000-0000-0000000000a1','11111111-1111-1111-1111-111111111111','trek','E2 draft A','e2','s','d',120,10,50000,'p',19,72,'draft'),
 ('e3000000-0000-0000-0000-000000000003','f0000000-0000-0000-0000-0000000000b2','11111111-1111-1111-1111-111111111111','trek','E3 live B','e3','s','d',120,10,50000,'p',19,72,'live');
insert into slots(id,experience_id,starts_at,ends_at,capacity,seats_booked) values
 ('51000000-0000-0000-0000-000000000001','e1000000-0000-0000-0000-000000000001',now()+interval '3 days',now()+interval '3 days 2 hours',10,2),
 ('52000000-0000-0000-0000-000000000002','e3000000-0000-0000-0000-000000000003',now()+interval '3 days',now()+interval '3 days 2 hours',10,1);
insert into commission_rules(id,scope,rate_bps,version,effective_from,created_by) values ('c9000000-0000-0000-0000-000000000001','default',1500,1,now(),'e0000000-0000-0000-0000-000000000001');
insert into commission_rules(id,scope,host_id,rate_bps,version,effective_from,created_by) values ('c9000000-0000-0000-0000-000000000002','host','f0000000-0000-0000-0000-0000000000b2',1000,1,now(),'e0000000-0000-0000-0000-000000000001');
insert into bookings(id,code,user_id,slot_id,experience_id,host_id,guests,seat_price_paise,subtotal_paise,total_paise,status) values
 ('b1000000-0000-0000-0000-000000000001','BK1','a0000000-0000-0000-0000-00000000000a','51000000-0000-0000-0000-000000000001','e1000000-0000-0000-0000-000000000001','f0000000-0000-0000-0000-0000000000a1',2,50000,100000,100000,'confirmed'),
 ('b2000000-0000-0000-0000-000000000002','BK2','b0000000-0000-0000-0000-00000000000b','52000000-0000-0000-0000-000000000002','e3000000-0000-0000-0000-000000000003','f0000000-0000-0000-0000-0000000000b2',1,50000,50000,50000,'confirmed'),
 ('b3000000-0000-0000-0000-000000000003','BK3','a0000000-0000-0000-0000-00000000000a','51000000-0000-0000-0000-000000000001','e1000000-0000-0000-0000-000000000001','f0000000-0000-0000-0000-0000000000a1',1,50000,50000,50000,'completed');
insert into booking_financials(booking_id,host_id,commission_base_paise,commission_rate_bps,commission_rule,commission_version_id,commission_paise,host_share_paise) values
 ('b1000000-0000-0000-0000-000000000001','f0000000-0000-0000-0000-0000000000a1',100000,1500,'default','c9000000-0000-0000-0000-000000000001',15000,85000),
 ('b2000000-0000-0000-0000-000000000002','f0000000-0000-0000-0000-0000000000b2',50000,1500,'default','c9000000-0000-0000-0000-000000000001',7500,42500),
 ('b3000000-0000-0000-0000-000000000003','f0000000-0000-0000-0000-0000000000a1',50000,1500,'default','c9000000-0000-0000-0000-000000000001',7500,42500);
insert into booking_guests(id,booking_id,user_id,name,qr_token) values
 ('91000000-0000-0000-0000-000000000001','b1000000-0000-0000-0000-000000000001','a0000000-0000-0000-0000-00000000000a','Guest A','qr1'),
 ('91000000-0000-0000-0000-000000000002','b1000000-0000-0000-0000-000000000001','c0000000-0000-0000-0000-00000000000c','Guest C','qr2'),
 ('92000000-0000-0000-0000-000000000001','b2000000-0000-0000-0000-000000000002','b0000000-0000-0000-0000-00000000000b','Guest B','qr3');
insert into payments(id,booking_id,gateway_order_id,amount_paise) values
 ('a1000000-0000-0000-0000-000000000001','b1000000-0000-0000-0000-000000000001','order_1',100000),
 ('a2000000-0000-0000-0000-000000000002','b2000000-0000-0000-0000-000000000002','order_2',50000);
insert into refunds(booking_id,amount_paise,reason) values ('b1000000-0000-0000-0000-000000000001',1000,'test');
insert into host_ledger(host_id,type,amount_paise,available_at) values
 ('f0000000-0000-0000-0000-0000000000a1','booking_gross',100000,now()),('f0000000-0000-0000-0000-0000000000b2','booking_gross',50000,now());
insert into settlements(host_id,period_end,amount_paise) values
 ('f0000000-0000-0000-0000-0000000000a1',current_date,85000),('f0000000-0000-0000-0000-0000000000b2',current_date,42500);
insert into host_commission_agreements(host_id,version,status,model,rate_bps,effective_from,created_by) values
 ('f0000000-0000-0000-0000-0000000000a1',1,'accepted','percent',1500,now()-interval '30 days','e0000000-0000-0000-0000-000000000001'),
 ('f0000000-0000-0000-0000-0000000000a1',2,'draft','percent',1200,now()+interval '30 days','e0000000-0000-0000-0000-000000000001'),
 ('f0000000-0000-0000-0000-0000000000b2',1,'accepted','percent',1000,now()-interval '30 days','e0000000-0000-0000-0000-000000000001');
insert into notifications(user_id,type,title,body,deep_link) values
 ('a0000000-0000-0000-0000-00000000000a','system','n1','b','x'),('b0000000-0000-0000-0000-00000000000b','system','n2','b','x');
insert into reviews(id,booking_id,experience_id,user_id,rating,show_name) values
 ('c1000000-0000-0000-0000-000000000001','b1000000-0000-0000-0000-000000000001','e1000000-0000-0000-0000-000000000001','a0000000-0000-0000-0000-00000000000a',5,false);
insert into webhook_events(id,type,payload) values ('evt_1','payment.captured','{}');
insert into referrals(referrer_id,invitee_phone_hash,invitee_device_hash) values ('a0000000-0000-0000-0000-00000000000a','hash1','dev1');
insert into support_tickets(id,user_id,topic) values ('71000000-0000-0000-0000-000000000001','a0000000-0000-0000-0000-00000000000a','payment');
insert into conversations(id,booking_id,host_id,user_id) values
 ('c0000000-0000-0000-0000-0000000000c1','b1000000-0000-0000-0000-000000000001','f0000000-0000-0000-0000-0000000000a1','a0000000-0000-0000-0000-00000000000a');
insert into conversations(id,user_id,ticket_id) values
 ('c0000000-0000-0000-0000-0000000000c2','a0000000-0000-0000-0000-00000000000a','71000000-0000-0000-0000-000000000001');
insert into messages(conversation_id,sender_type,sender_id,body) values
 ('c0000000-0000-0000-0000-0000000000c1','user','a0000000-0000-0000-0000-00000000000a','hello');
insert into trivia_questions(experience_id,question,options,correct_index,explanation) values
 ('e1000000-0000-0000-0000-000000000001','Q?',array['a','b'],1,'because');
insert into guess_games(city_id,image_url,answer,accepted_answers,clues,week_start) values
 ('11111111-1111-1111-1111-111111111111','u','Secret',array['Secret'],array['c1'],current_date);
insert into promo_codes(id,code,title,type,starts_at,ends_at,requires_entitlement) values
 ('99000000-0000-0000-0000-000000000001','PUB','public','percent',now()-interval '1 day',now()+interval '30 days',false),
 ('99000000-0000-0000-0000-000000000002','ENT','entitled','percent',now()-interval '1 day',now()+interval '30 days',true);
insert into promo_entitlements(promo_code_id,user_id,source) values ('99000000-0000-0000-0000-000000000002','a0000000-0000-0000-0000-00000000000a','quest');
insert into payment_methods(user_id,type,label,gateway_token) values ('a0000000-0000-0000-0000-00000000000a','card','Visa 4242','tok_1');
insert into badges(id,slug,name,category,tier,description,is_hidden) values
 ('ba000000-0000-0000-0000-000000000001','open','Open','trek','bronze','d',false),
 ('ba000000-0000-0000-0000-000000000002','secret','Secret','trek','gold','d',true);

-- storage objects (the setup file creates the buckets)
insert into storage.objects(bucket_id,name) values
 ('avatars','a0000000-0000-0000-0000-00000000000a/me.png'),
 ('avatars','b0000000-0000-0000-0000-00000000000b/me.png'),
 ('experience-photos','f0000000-0000-0000-0000-0000000000a1/p1.jpg'),
 ('experience-photos','f0000000-0000-0000-0000-0000000000b2/p1.jpg'),
 ('host-kyc','a0000000-0000-0000-0000-00000000000a/id.png'),
 ('host-kyc','b0000000-0000-0000-0000-00000000000b/id.png'),
 ('chat-attachments','c0000000-0000-0000-0000-0000000000c1/x.png'),
 ('chat-attachments','c0000000-0000-0000-0000-0000000000c2/y.png'),
 ('agreements','f0000000-0000-0000-0000-0000000000a1/v1.pdf'),
 ('agreements','f0000000-0000-0000-0000-0000000000b2/v1.pdf'),
 ('statements','f0000000-0000-0000-0000-0000000000a1/s1.pdf'),
 ('statements','f0000000-0000-0000-0000-0000000000b2/s1.pdf'),
 ('invoices','a0000000-0000-0000-0000-00000000000a/inv1.pdf'),
 ('invoices','b0000000-0000-0000-0000-00000000000b/inv2.pdf'),
 ('exports','a0000000-0000-0000-0000-00000000000a/e.zip'),
 ('content-assets','badges/b1.svg');
