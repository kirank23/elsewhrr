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
2. Open **Sidequests** and tap the area on the map: the walk now counts toward it, and the monthly streak carries on. Tap **Ghatkopar** to show pins, then **See quests** for the Bronze, Silver and Gold steps. **Colaba** is gold: tap **See stamp**.
3. Optional: in **Demo controls → Sidequests**, turn on **I'm at the quest**, then check in at a self-guided Ghatkopar quest. Two of them turn the area Silver.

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

## 4. The admin web (3 min)

1. **Switch user → Asha** (admin with finance rights). Overview shows 30-day GMV and bookings, then **Needs attention**: payment issues, host applications, listings to review and Friday payouts. Each tile opens its page.
2. Open **Payment issues**. There is nothing to match by hand: Razorpay webhooks confirm bookings, and only exceptions land here. On the failed refund, tap **Give ₹… credits**. It moves to Recently closed and the guest is notified.
3. Open **Listing reviews**. Open the **big edit**, show the diff against the live version and tap **Approve**.
4. Open **Payouts**. This Friday's batch is one row per host; the disputed booking's money is held. Tap **Approve 13 payouts**: nothing moves yet. **Switch user → Farah** (second finance admin), open Payouts and tap **Approve and send**. The batch goes out Friday at 10 am.
5. Open **Home and ranking**. Move one weight, then **Save weights**. Home and See all use the new weights the next time they load.
6. Open **Weekend drop broadcast**. The reach counts only people who turned deal alerts on. Pick **Fri 12 Dec · 6:00 pm** and tap **Schedule**; times between 9 pm and 9 am are never offered.
7. Open **Audit log**. Every step above is recorded with before and after values.

## 5. Close (30 s)

- Everything works on phones from 320 dp up to tablets, at 130% text, in English and Hindi.
- The backend is mocked behind interfaces. Switching to Supabase and a real payment gateway means writing new repository classes, with no changes to the screens.

## Handy controls

- **Time travel → Next experience, 5:45 am** jumps to the morning of Rohan's next booking for the Trip day screen.
- **Simulate offline** shows cached data with an offline banner. **Fail next request** shows the error state once.
- **Maintenance** and **Force update** show the takeover screens. Turn them off again here.
