# Wanderture: 7-minute demo

Everything runs offline on demo data. Nothing is charged.

## Before you start

- Open **Demo controls**: long-press the version line in Profile three times, or go to **/demo**.
- Tap **Reset demo data** so every number below matches.
- Set **Latency** to *Normal* so loading placeholders show briefly, as on a real network.
- To sign in, use any 10-digit mobile number. The OTP is **123456**.

## 1. A customer books a split-pay deal (2 min)

1. **Switch user → Rohan.** You land on **Explore** in Mumbai.
2. Open **Last-minute deals**. The **Koli village sunrise walk** is 30% off tomorrow at 6:00 am, down from ₹899 to ₹629, with real seats left.
3. Open the walk. Point out the host card (Ravi, 4.9), what's included, and the honest seats-left count.
4. Tap **Book** and pick the next **full-price ₹899** session (one without a deal tag), so the golden numbers below match. Then choose **4 guests**.
5. Turn on **Split with friends**, pick Aditi, Sahil and Neha, and tap **Split 4 ways**. Then add the code **MONSOON20**. The total updates live. With golden numbers (4 × ₹899): ₹3,596 − ₹719 = **₹2,877**. Rohan pays ₹720 and each friend pays ₹719.
6. Tap **Pay**. The secure payment sheet is a generic test-mode sheet, not a real gateway. Pick **UPI** and then **Success**.
7. **Booking confirmed** plays its tick, shows the QR ticket and the share links for friends.

## 2. The host checks the guest in (1 min)

1. In **Demo controls**, under **Events**, tap **All friends pay**, then **Host checks Rohan in**.
2. The **badge celebration** pops up: XP counts up and the medal shines. Share it as a story card.
3. Open **Passport**. The **Mumbai Monsoon Trail** quest moves to **3 of 4**, and the neighbourhood map fills in Worli.

## 3. The host sees earnings after commission (1.5 min)

1. **Switch user → Ravi.** The app opens in host mode on **Today**.
2. **Earned this month** is shown *after* commission. The note below it gives the exact commission.
3. Tap **Your rate** to open **Commission and fees**, a plain-English explanation. On a ₹1,000 booking at 18%, Ravi earns ₹820. A banner announces the scheduled change.
4. Open **Earnings**: the next payout, money on hold until 24 hours after a session, and **Download statement (PDF)**.
5. Optionally, show **Fill empty seats**: pick a session in the next 72 hours and choose 20%. The customer price and Ravi's earning per seat appear before publishing.

## 4. The admin approves a listing and changes commission (2 min)

1. **Switch user → Asha** (admin with finance rights). Overview shows 30-day GMV, bookings and take rate.
2. Open **Listing reviews**. The oldest is first, and the AI pre-check flags are visible. Open the **big edit** and show the field-by-field diff against the live version.
3. Tap **Approve**. The listing goes live straight away, and the host is notified.
4. Open **Commission and fees**. Use **Check a booking** with Rohan's code to show the rate locked at booking time.
5. Tap **+** (Schedule a rate change) and choose **Standard**, **19**, **30 days**, with the reason "Payment costs". Hosts get notice, and past bookings keep their rate.
6. Open **Audit log**. The approval and the commission change are both recorded with before and after values.

## 5. Close (30 s)

- Everything works on phones from 320 dp up to tablets, at 130% text, in English and Hindi.
- The backend is mocked behind interfaces. Switching to Supabase and a real payment gateway means writing new repository classes, with no changes to the screens.

## Handy controls

- **Time travel → Next experience, 5:45 am** jumps to the morning of Rohan's next booking for the Trip day screen.
- **Simulate offline** shows cached data with an offline banner. **Fail next request** shows the error state once.
- **Maintenance** and **Force update** show the takeover screens. Turn them off again here.
