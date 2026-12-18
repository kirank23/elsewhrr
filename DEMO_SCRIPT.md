# Elsewhrr: 7-minute demo

Everything runs offline on demo data. Nothing is charged.

## Before you start

- Open **Demo controls**: long-press the version line in Profile three times, or go to **/demo**.
- Tap **Reset demo data** so every number below matches.
- Set **Latency** to *Normal* so loading placeholders show briefly, as on a real network.
- To sign in, use any 10-digit mobile number. The OTP is **123456**.

## 1. A customer books a split-pay deal (2 min)

1. **Switch user → Rohan.** You land on **Explore** in Mumbai.
2. **This weekend** is a list with quick filters (**Today**, **Tomorrow**, **Under ₹500**, **Near me**); **Swipe** shows it as cards. Tap **Use my location** to see how far each one is (the demo places Rohan in Andheri West). Scroll down and tap **Last-minute deals**. The **Koli village sunrise walk** is 30% off tomorrow at 6:00 am, down from ₹899 to ₹629, with real seats left.
3. Open the walk. **Before you book** has the map, what's included, what to bring and the cancellation rule in one place; **Your host and safety** has the checks and the host's notes. Point out the host card (Ravi, 4.9), what's included, and the honest seats-left count.
4. Tap **Check dates**. Pick the next **full-price ₹899** session (one without a deal tag), so the golden numbers below match. Choose **4 guests** and tap **Continue**.
5. Tap **Split with friends**, pick Aditi, Sahil and Neha, and tap **Split 4 ways**. Then tap **Promo code** and add **MONSOON20**. The total updates live. With golden numbers (4 × ₹899): ₹3,596 − ₹719 = **₹2,877**. Rohan pays ₹720 and each friend pays ₹719.
6. Tap **Pay ₹720**. The secure payment sheet is a generic test-mode sheet, not a real gateway. Pick **Google Pay** and then **Success**. (**Pending** shows the UPI approval screen, **Failure** shows retry with the seats still held.)
7. **Waiting on your squad** shows who has paid, a 2-hour countdown, and buttons to nudge, pay for a friend or drop a seat. **Preview what friends see** opens the pay link.

## 2. The host checks the guest in (1 min)

1. In **Demo controls**, under **Events**, tap **All friends pay** (the booking is now confirmed), then **Host checks Rohan in**.
2. Open **Passport**. The **Mumbai Monsoon Trail** quest moves to **3 of 4**, and the monthly streak carries on. At launch the app has only quests and streaks.
3. Optional: in **Demo controls → Games**, turn on **Badge collection**, **XP and levels** or any other game to show what comes later. Badges earned meanwhile are already there.

## 2b. The day before (1 min)

1. Back as **Rohan**, at checkout show **Remind me on WhatsApp** and **Add to my calendar**, both on. After paying, the calendar opens ready to save.
2. In **Demo controls**, tap **All friends pay** for the Koli walk if it's still waiting. Home now opens with **Your trip**: tomorrow at 6 am, the meeting point with Directions, what to bring and the group chat.
3. Tap **Next experience, 5:45 am** under Time travel, **Switch user → Ravi**, and on **Today** tap **On my way**. Switch back to Rohan: the card says "Ravi is on the way".

## 3. The host sees earnings after commission (1.5 min)

1. **Switch user → Ravi.** The app opens in host mode on **Today**.
2. **You earned in December** is shown *after fees and GST*, for sessions that have run. The sticker beside it is Friday's payout.
3. Open **Payouts**, then **Your commission**, a plain-English explanation. On a ₹1,000 booking at 18%, the fee is ₹180 and the GST on it ₹32, so Ravi earns ₹788. A banner announces the scheduled change.
4. Back in **Earnings**: the next Friday payout, money on hold, each past payout, and **Download statement**.
5. On **Today**, tap **Listings** to show one listing in each state. **Fix it now** opens the four-step listing flow.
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
