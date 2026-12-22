# Elsewhrr legal brief for counsel (India)

Dec 15, 2026 @Kiran Khona

## Purpose of this brief

This brief asks counsel to confirm which Indian laws apply to Elsewhrr before launch, and to draft the documents listed under "Documents to draft". It was prepared by the founder with AI research assistance. It is not legal advice, and every statement of law below needs counsel's check.

- Each topic section gives the facts, the law we think applies, what we plan to do, and the open points.
- "Documents to draft" lists what we need drafted, by when.
- "Questions for counsel" collects the 12 answers we need first.
- Law and dates are as of 15 Dec 2026. Linked sources were read on that date.

## Business snapshot

Elsewhrr is a mobile marketplace where local hosts list offbeat experiences in Mumbai (walks, treks, workshops, food trails, camping, venue games) and users aged roughly 18 to 30 book and pay in the app. Elsewhrr takes a commission (currently planned at 15 to 20% by category) and pays hosts weekly.

| Area | How it works today (planned) |
| --- | --- |
| Company | To be confirmed by counsel: entity type, shareholding, relationship with the founder's existing travel brand Us In Boots |
| Users | Sign up with mobile number (OTP over WhatsApp or SMS), Google or Apple. Profile with name, photo, city, interests. Age is not collected today. |
| Hosts | Individuals and small businesses. Apply in the app, verify ID, submit listings. Elsewhrr team does a trial visit before go-live. Hosts set prices, slots, capacity, cancellation rule. |
| Agencies | Some listings may come from tour agencies or operators, not individuals. |
| Money flow | User pays through a licensed payment aggregator (Razorpay planned). Funds held until 24 hours after the session, then paid to the host minus commission, every Friday. |
| Split payments | One user books for a group and friends pay their share in the app. |
| Refunds | Free cancellation per listing rule; full refund plus credit if the host cancels. |
| Credits | Elsewhrr credits from referrals (₹200 each), host-cancellation goodwill, game prizes (₹100). Not withdrawable as cash. Have expiry dates. |
| Promo codes | Platform-funded codes (for example 20% off, max ₹750). Hosts can opt into campaigns. |
| Last-minute deals | Hosts discount empty seats up to 40% within 72 hours of a slot. |
| Gamification | XP, levels, badges, city quests, streaks, squad leaderboards, trivia, weekly "guess the place" game with credit prize. |
| Social | Friends, contact matching, squads, sharing to Instagram, reviews with host replies. |
| Safety | SOS button on trips calls 112 and shares live location and trip details with up to 3 emergency contacts. Host check-in by QR. |
| AI | AI weekend planner for users; AI listing writer for hosts. |
| Data hosting | Supabase (Postgres) planned; region to be confirmed (Mumbai region preferred). |
| Marketing | WhatsApp and SMS for OTP and reminders; promotional messages with consent; Instagram and influencer campaigns. |

## Company setup, contracts and intellectual property

We need counsel's recommendation on the entity before we sign host, vendor or investor documents.

- **Entity**: private limited company is our default, for investment and DPIIT startup recognition. Should Elsewhrr sit inside the existing Us In Boots entity, beside it as a sister company, or as its parent? How do we handle shared staff, customers and data between the two?
- **Founders**: founders' agreement covering equity, vesting, roles, IP assignment, non-compete limits that are enforceable in India.
- **Employees and contractors**: IP assignment and confidentiality in every contract, including freelance developers and designers; ESOP pool before the first round.
- **Trademark**: file "Elsewhrr" (word and logo) in classes 9 (app), 35 (marketplace services), 39 (travel arrangement) and 41 (entertainment, experiences). Counsel to run a clearance search first.
- **Domains**: we hold or plan to hold Elsewhrr domains. Confirm no conflict with existing marks.
- **Content**: hosts upload photos and descriptions. Host terms must license that content to us for the app and marketing, and warrant they own it. Same for user reviews and photos.
- **Music and media**: if hosts play music at events or we use music in reels, confirm who needs licences (PPL, IPRS, Novex) and who holds them.
- **Open-source and AI**: our app uses open-source libraries and AI APIs. Confirm licence obligations and AI vendor terms on data use.

## Map data and geospatial rules

The Passport tab shows a map of Mumbai split into areas, and users can share a picture of it. We simplified the ward shapes and renamed the areas. The app has no other map of its own.

- **Source**: [DataMeet's Mumbai ward boundaries](https://github.com/datameet/Municipal_Spatial_Data/tree/master/Mumbai), whose folder states [CC BY-SA 2.5 India](https://creativecommons.org/licenses/by-sa/2.5/in/). DataMeet's project page gives CC BY 4.0 as its general licence; we follow the one stated for Mumbai.
- **What we do now**: credit DataMeet on the map and in shared pictures, link to the licence, list it under Open-source licences in Account settings, and keep our edited map file under the same licence.
- **No national map**: the India view, off by default, shows cities as hexagons without any national or state border.

Questions for counsel:

1. **Share-alike**: our edited map file stays under CC BY-SA. Does that also cover the pictures users share, and does it stop short of our separate app code and design?
2. **App stores**: the licence bars technological measures that restrict use of the map. Is app store copy protection a problem, and does publishing the edited map file openly resolve it?
3. **Original source**: DataMeet gives no warranty and does not say where its Mumbai ward boundaries came from. Is that acceptable, or should we get them from the BMC or another official source?
4. **Geospatial rules**: which parts of the [2021 geospatial data guidelines](https://dst.gov.in/sites/default/files/Final%20Approved%20Guidelines%20on%20Geospatial%20Data.pdf) apply to us, including self-certification, restricted attributes and any limits if the company has foreign ownership? Have they changed since?

## Marketplace status: intermediary and e-commerce rules

We intend to operate as a marketplace, not as the seller of experiences, so that hosts remain the service providers and we keep safe harbour as an intermediary. Two regimes follow from that choice, and we need counsel to confirm we qualify for both.

### Consumer Protection (E-Commerce) Rules 2020

The Rules were notified on 23 July 2020 under the Consumer Protection Act 2019 and cover marketplace e-commerce entities selling services. As [summarised here](https://www.legal500.com/intelligence/india/consumer-protection/e-commerce-rules-2020), the main duties are:

- Display our legal name, address of headquarters and branches, website details, and customer care and grievance officer contacts.
- Run a grievance mechanism with a named grievance officer. The officer must acknowledge complaints within 48 hours and resolve them within one month ([rule text](https://www.scribd.com/document/723966222/E-commerce-rules)).
- Appoint a nodal contact or senior functionary resident in India.
- No cancellation charges on users unless we bear similar charges when we cancel.
- No pre-ticked boxes: explicit consent for each purchase.
- No price manipulation or discrimination between users of the same class.
- As a marketplace: show seller (host) details, have hosts undertake that listings are accurate, and publish the terms that govern our relationship with hosts, including any differentiated treatment.

### IT Act section 79 and IT Rules 2021

As a marketplace we would host third-party content (listings, photos, reviews, chats). Safe harbour under section 79 needs intermediary due diligence under the IT Rules 2021. The [Feb 2026 amendment](https://www.jsalaw.com/?p=56641) cut the time to resolve user grievances from 15 days to 7 days and added rules on AI-generated content (see Cybersecurity and AI).

### Points that could cost us intermediary status

- We run a trial visit before listing and may curate or rank listings. Does active curation affect safe harbour?
- We set commission, run platform-funded promo codes, and hold funds until after the session. Does that make us a seller or agent rather than a marketplace?
- Some listings may be run with our travel brand Us In Boots. Those should probably be treated as our own inventory, with different duties.
- We must decide whether booking contracts are between user and host (with us as agent of the host for payment collection) or between user and us.

## Data protection: DPDP Act 2023 and DPDP Rules 2025

Our reading: the DPDP Act's main duties bind us from 13 May 2027, but the older IT Act privacy rules (section 43A and the SPDI Rules 2011) apply today, so we want one privacy design that meets both from launch. MeitY notified the DPDP Rules on 13 Nov 2025 and [staggered commencement](https://www.legal500.com/intelligence/india/privacy/a-closer-look-at-the-dpdp-rules-2025) into three phases.

### Timeline

| Date | What starts | Effect on us |
| --- | --- | --- |
| 13 Nov 2025 | Definitions, Data Protection Board provisions, Rules 1, 2, 17 to 21 | None directly |
| 13 Nov 2026 | Consent Manager registration (Rule 4) | None unless we use a Consent Manager |
| 13 May 2027 | Notice, consent, security, breach reporting, retention, children, rights, SDF duties | Full compliance needed |

- In Jan 2026 MeitY floated cutting the runway to 12 months. A [Nov 2026 summary](https://taxguru.in/?p=1103102) found no notification making that change, and reported that Board members were still to be appointed. Counsel to confirm the current date.
- The SPDI Rules 2011 stay in force until section 44(2) of the DPDP Act commences in May 2027, per [this note](https://chambers.com/articles/s-r-data-india-s-digital-personal-data-protection-regime-takes-effect). They cover passwords, financial information (bank and card details) and health data among other categories.
- A Removal of Difficulties Order dated 5 Oct 2026 made two [wording changes](https://www.india-briefing.com/news/dpdp-removal-of-difficulties-order-2026-consent-data-audit-47274.html/) (section 9(1) and section 10). We understand neither changes parental consent.

### Duties that matter most to us

| Duty | What the law requires (our reading) | Our plan |
| --- | --- | --- |
| Notice (Rule 3) | Standalone notice in plain language, itemised list of data, specific purposes, links to withdraw consent, exercise rights and complain to the Board | Layered in-app notice at sign-up and at each new permission; available in English and Hindi first |
| Consent | Free, specific, informed, unambiguous; as easy to withdraw as to give | Separate toggles for recommendations, analytics and marketing; no pre-ticked boxes |
| Security (Rule 6) | Encryption, masking or tokens; access controls; access logs kept at least 1 year; continuity plans; same duties flowed to processors by contract | Supabase row-level security, encryption at rest, log retention 1 year, DPAs with every vendor |
| Breach | Tell affected users without delay; tell the Board without delay, with a detailed report within 72 hours. No harm threshold | Incident runbook (also covers CERT-In, see Cybersecurity) |
| Children (Rule 10) | Verifiable parental consent for anyone under 18; no tracking, behavioural monitoring or targeted ads aimed at children | See "Minors" below |
| Retention (Rule 8) | Keep data at least 1 year for specified purposes. E-commerce entities above a user threshold must erase after 3 years of inactivity, with 48 hours' notice | Delete inactive accounts after 3 years anyway; keep invoices as tax law requires |
| Rights | Access, correction, erasure, grievance redressal, nominee | In-app "Download my data", edit, delete account flows (already designed) |
| Cross-border (Rule 15) | Allowed, subject to conditions the government may set | Host data in an India region where possible; list all foreign sub-processors |

The Act's penalty caps reach Rs 250 crore for security failures and Rs 200 crore each for missed breach notices and children's data breaches ([summary](https://taxguru.in/?p=1103102)).

### App features that raise specific data questions

- **Contact matching** ("Your contacts on Elsewhrr"): we plan to hash numbers on the phone and match against hashes, never storing the address book. Is this processing of the contacts' personal data, and on what basis?
- **Emergency contacts and SOS**: users enter up to 3 people's names and numbers. On SOS we share live location and trip details with them and call 112. What notice do those contacts need, and is SOS sharing a "legitimate use" (medical emergency or threat to life) rather than consent?
- **Location**: used only while the app is open, and during an active trip for SOS. Confirm the notice wording.
- **Sharing guest data with hosts**: hosts receive first name, group size, dietary note (for example "vegetarian") and check-in status. Are hosts our data processors or separate data fiduciaries? Which contract terms do we need with them?
- **Health-like notes**: users may tell hosts about allergies or fitness limits for treks. Should we avoid free-text health notes, given SPDI Rules treat health data as sensitive today?
- **Social features**: friend lists, squad leaderboards, badges visible to friends, reviews with first name. Default visibility settings and consent wording.
- **Profiling**: XP, recommendations, AI weekend planner and "people you went with" all use trip history. Confirm this fits within the notice and consent, and stays off for any under-18 user.
- **Host KYC**: identity documents for hosts. We do not want to store Aadhaar numbers; we plan DigiLocker or masked Aadhaar and PAN for payouts. Counsel to confirm the lawful route.

### Minors

Our audience is 18 to 30, but students under 18 will try to sign up and some experiences suit families. Proposed approach for launch: accounts for 18+ only, with an age declaration at sign-up and terms that ban under-18 accounts. Under-18 guests may join a booking only when an adult account holder books for them and accepts responsibility. Counsel to confirm whether this needs verifiable parental consent anyway, since the adult enters the minor's name and age.

## Payments, refunds, credits and promo codes

We will not touch card or bank data ourselves: a licensed payment aggregator (PA) collects from users and settles to hosts. The open question is whether our money flow (hold until 24 hours after the session, weekly payouts, split payments, refunds, credits) keeps us outside RBI's payment rules.

### RBI Payment Aggregator Directions 2025

RBI issued the [Master Direction on Payment Aggregators](https://rbi.org.in/scriptS/BS_ViewMasDirections.aspx?id=12896) on 15 Sep 2025, last updated 11 Nov 2026. Points relevant to us, as we read them:

- A PA may aggregate funds only for merchants it has a contract with (para 10a), and a marketplace cannot accept payments for sellers that are not onboarded (para 13f). So every host must be onboarded by the PA, not only by us.
- A PA business may not also run a marketplace (para 10b). We stay a merchant or marketplace using a PA's split-settlement product; we do not become a PA.
- Settlement timelines to merchants follow the PA-merchant agreement, which must state them. No fixed number of days applies.
- Merchant funds sit in the PA's escrow account with a scheduled commercial bank.
- Refunds go back to the original payment method unless the payer chooses otherwise (para 10f).
- Card credentials must never be stored on servers the merchant can access; PCI-DSS applies across the chain.

### Questions on our flow

- **Holding funds until after the session**: can we instruct the PA to delay host settlement by up to a week, and who legally owns the money in that period (user, host or us)?
- **Commission**: is it deducted at settlement by the PA (split), or invoiced to hosts? Which is cleaner for GST?
- **Split payments**: one user books, friends pay their share by link. If a friend never pays, who bears the shortfall? Can we auto-cancel the unpaid seat?
- **Cancellations and no-shows**: refund rules set by hosts within our minimum standard; full refund plus goodwill credit when a host cancels.
- **Agencies as hosts**: KYC is heavier for companies; confirm the PA's process.

### Credits and promo codes

Elsewhrr credits are promotional: users earn them (referrals, game prizes, goodwill), never buy them, cannot withdraw them, and they expire. RBI exempts [closed system PPIs](https://www.rbi.org.in/scripts/BS_ViewMasCirculardetails.aspx?id=12156) used to buy goods and services from the issuer only. Our credits pay for services supplied by hosts, so we need counsel to confirm that free promotional credits are not a PPI at all, and that we must never let users top them up.

- Credits must never replace a cash refund the user is owed, unless the user picks credits.
- Expiry and terms need clear display (see Consumer law).
- Platform-funded promo codes reduce the price the user pays. Confirm how we pay the host the full price and how GST works on the discount.

## Tax: GST and income tax

We will need GST registration from day one, and we must collect GST TCS and income-tax TDS on host payouts. Counsel or our CA should confirm the details below and how they change if any listing falls under section 9(5).

| Item | Our reading | Source |
| --- | --- | --- |
| GST registration | Every e-commerce operator that must collect TCS registers regardless of turnover (section 24(x) CGST Act), in each state where it operates | [TaxGuru](https://taxguru.in/?p=1080802) |
| GST TCS (section 52) | 0.5% of the net value of taxable supplies made through us, since 10 July 2024 (earlier 1%) | [TaxGuru](https://taxguru.in/?p=1080802) |
| Small unregistered hosts | Where a host supplying services is not liable to register, we understand no TCS is collected on that host's supplies | [TMI](https://taxmanagementindia.com/visitor/detail_manual.asp?ID=2588) |
| Section 9(5) services | For notified services (for example accommodation, restaurant and cab services) the operator itself pays the GST as if it were the supplier | [ClearTax](https://cleartax.in/s/gst-on-notified-services-ecommerce-operators-95) |
| GST on our commission | Commission from hosts is a taxable support service; we understand 18% | [TMI](https://www.taxtmi.com/article/detailed?id=10254) |
| Income-tax TDS on payouts | 0.1% of gross sales since 1 Oct 2024. From 1 Apr 2026 the Income-tax Act 2025 moved old section 194-O to section 393(1); small individual hosts under ₹5 lakh a year with PAN are exempt | [TaxGuru](https://taxguru.in/?p=1044146) |

### Questions for counsel and CA

- Camping trips and overnight treks include stays. Does any part fall under section 9(5) (accommodation), making us liable for the GST on it?
- Food walks and cooking classes include meals. Could that be treated as a restaurant service under section 9(5)?
- What GST rate applies to each experience type (tours, workshops, events, adventure activities), and who issues the tax invoice to the user: host or us?
- How are platform-funded promo codes and credits treated: discount on the host's supply, or our marketing expense?
- How do we treat hosts who are agencies registered in other states?
- Do the GST and TDS positions change if we are treated as a seller rather than a marketplace (see Marketplace status)?

## Hosts: onboarding, licences and the host agreement

Hosts hold the sector licences, but we choose who goes live, so we need a licence check per category and a host agreement that puts compliance and liability on the host while we keep the right to suspend.

### Licences by experience type (to confirm)

| Experience type | Likely requirement | Source or note |
| --- | --- | --- |
| Treks, camping, rappelling, kayaking, other adventure activities in Maharashtra | Organisers must register under the state's Adventure Tourism Activities Policy and follow its safety norms. The policy carves out activities done individually on one's own responsibility | [Maharashtra policy](https://maharashtratourism.gov.in/wp-content/uploads/2024/06/Adventure-Tourism-Policy.pdf); in mid-2025 the state [urged operators](https://www.freepressjournal.in/india/maharashtra-tourism-department-tightens-adventure-tourism-rules-after-rise-in-tourist-accidents) to register after accidents |
| Food walks, cooking classes, tastings, home-cooked breakfasts | FSSAI registration or licence by turnover. Basic registration has applied below ₹12 lakh a year; some 2026 reports say the ceiling was raised. Selling without registration can attract fines up to ₹5 lakh | [Deccan Herald](https://www.deccanherald.com/india/karnataka/bengaluru/did-you-know-home-chefs-need-registration-licence-909366.html); [2026 update report](https://www.onlinelegalindia.com/blogs/fssai-basic-registration/) |
| Workshops in studios, venue games (escape rooms) | Shop and establishment registration; fire safety for venues | Counsel to confirm Maharashtra rules |
| Events with music, gatherings in public places, night camps | Music licences (PPL, IPRS), police or local permissions, forest or ASI permits for protected sites | Counsel to confirm |
| Anything involving alcohol | Excise permits. We propose to ban alcohol in listings at launch | Policy decision |
| Tour operators and agencies | Ministry of Tourism approval is voluntary; GST registration likely | Counsel to confirm |
| Boat rides (flamingo, harbour) | Maritime Board or port licences for the vessel and operator | Counsel to confirm |

### Host onboarding and KYC

- Identity: PAN for every host (needed for TDS), plus DigiLocker or masked Aadhaar. We do not want to store Aadhaar numbers.
- Bank account verified by the PA, never stored by us.
- Licence uploads per category, with expiry dates and reminders.
- Trial visit by our team before go-live. Does this create a duty of care if something later goes wrong?
- Background checks for hosts who take small groups to remote places or host overnight. Is a police verification certificate lawful and proportionate to require?

### Host agreement: terms we need

- Host is an independent service provider, not our employee or agent (see Labour codes).
- Host warrants licences, permits, insurance, safety equipment and trained guides.
- Host sets price and cancellation rule within our minimum standards; agrees to our refund rules when the host cancels.
- Commission, payout timing, set-off for refunds and chargebacks, TDS and TCS deductions.
- Content licence for photos, descriptions and the AI-written drafts.
- Data protection terms for guest data the host receives.
- Indemnity from host for injury, loss and regulatory breaches; our right to suspend or delist.
- Code of conduct, anti-harassment and zero tolerance for discrimination.
- Star Host programme terms, including the lower commission and how status can be lost.
- Rate change notice: we have promised existing bookings keep the old commission rate.

## Safety, liability and insurance

An injury or death on a trek or camp is our biggest legal and reputational risk, and waivers alone will not protect us or our hosts. Indian consumer commissions have refused to enforce [unfair one-sided terms](https://www.tribuneindia.com/2013/20130407/spectrum/rights.htm) against consumers, and families have brought consumer complaints over [deaths at resorts](https://www.livelaw.in/pdf_upload/resort-1-510577.pdf).

### What we plan

- **Risk disclosure** on each listing: difficulty, fitness level, terrain, weather risks, what is not included (for example no medical staff).
- **Assumption of risk** accepted by every guest at booking, as a plain-language acknowledgement. Not a blanket waiver of negligence.
- **Host safety duties** in the host agreement: trained and certified guides for adventure activities, guide-to-guest ratios, first-aid kits, weather call-off rules, headcounts, emergency plans.
- **Insurance**: hosts carry public liability cover; we hold platform liability cover and consider group accident cover for adventure bookings. If we ever sell optional insurance to users, we understand IRDAI registration as a corporate agent or similar would apply, so we will not sell it at launch.
- **Incident process**: 24x7 escalation line, incident log, notification to family through emergency contacts, cooperation with police, no public statement before counsel review.
- **Trial visit and check-in**: our staff attend a host's first session. Does that increase our liability if something goes wrong later?

### SOS feature

Pressing SOS on a trip calls 112 and shares live location and trip details with the user's emergency contacts. Questions: do we need any approval to place or trigger a 112 call from the app? What disclaimers are needed so users do not assume we provide rescue? How long can we keep location data from an SOS event?

### Minors and vulnerable participants

- Under-18s only as guests on an adult's booking, with that adult present and accepting responsibility. Is a parent's or guardian's acceptance on behalf of a minor enforceable?
- Hosts flag activities that are 18+ only (for example night treks, camps, rappelling).
- Women-only and solo-traveller experiences: safety standards and host vetting.

### Questions for counsel

- How far can host terms and our terms limit our liability to users for a host's negligence, given we are a marketplace?
- Which disclaimer and assumption-of-risk wording is most likely to be upheld by a consumer commission?
- What insurance limits are typical and sufficient for our scale?

## Consumer law: pricing, deals, dark patterns and reviews

Our design rules already ban fake urgency, but deals, seat counts, streaks and slide-to-pay need a legal check against the dark-pattern guidelines. The CCPA issued the [Guidelines for Prevention and Regulation of Dark Patterns](https://en.vikaspedia.in/viewcontent/social-welfare/social-awareness/consumer-education/the-guidelines-for-prevention-and-regulation-of-dark-patterns-2023) on 30 Nov 2023, listing 13 patterns. They apply to platforms, advertisers and sellers.

| App feature | Dark pattern risk | Our safeguard |
| --- | --- | --- |
| "5 seats left", "3 left" on deals | False urgency (overstating scarcity) | Show only live inventory from the host's calendar |
| Last-minute deals with a struck-through price | Misleading reference price | Struck price = that listing's usual price over the last 30 days; never inflated |
| Total price at checkout | Drip pricing (fees revealed late) | No platform fee on users at launch; any fee or tax shown on the listing card |
| Streaks and "book by 31 Dec" reminders | Nagging, false urgency | Opt-out of streak reminders; cap of 1 alert a day |
| Credits auto-applied, MONSOON20 auto-applied | Basket sneaking if anything is added without consent | Only discounts are auto-applied; user can switch credits off |
| Slide to pay | Confirm-shaming or forced action | Plain wording, clear total, tap alternative for accessibility |
| Delete account flow | Interface interference | "Keep my account" is styled as primary. Counsel to confirm that is acceptable, since deletion must not be obstructed |
| Sponsored or featured listings (future) | Disguised advertisement | Label clearly as "Sponsored" |

### Other consumer law points

- **Cancellation and refunds**: we set a minimum standard (for example free cancellation up to 24 hours before). Hosts can be stricter only if shown before payment. Under the E-Commerce Rules we cannot charge users to cancel unless we bear similar charges when we cancel.
- **Reviews**: only checked-in guests can review; hosts cannot post reviews as guests; we do not suppress negative reviews. We plan to follow the voluntary BIS standard on online reviews (IS 19000:2022). Counsel to confirm whether it has become mandatory.
- **Advertising and influencers**: claims like "Mumbai's best" need substantiation; influencer posts need disclosure (see Marketing).
- **Price parity**: hosts may sell elsewhere; we will not demand lowest-price parity unless counsel sees no competition law issue.
- **Accessibility**: listing pages should state accessibility facts (stairs, terrain, fitness level).

## Gamification, quests, referrals and prizes

Our games are free to play, so we believe they fall outside the ban on online money games, but the weekly prize and quest rewards need counsel's view. The [Promotion and Regulation of Online Gaming Act 2025](https://www.indiacode.nic.in/bitstream/123456789/22148/1/a2025-32.pdf) received assent on 22 Aug 2025. It bans online money games, defined as games played [by paying fees, depositing money or other stakes](https://www.barandbench.com/amp/story/law-firms/view-point/game-over-rules-reset-by-indias-online-gaming-act) in expectation of winnings, whether skill or chance.

| Feature | How it works | Question |
| --- | --- | --- |
| Guess the place (weekly) | Free to play; clues reveal over the week; winners within 2 clues get ₹100 credit and XP | Is a credit prize with no entry fee safely outside "online money game"? Does it need contest terms and a promotion licence? |
| Trip trivia | Free quiz before a booked trip; XP only | Low risk; confirm |
| City quests | Complete 4 experiences to earn a badge and 20% off the next booking | Is this a loyalty programme rather than a game, given users pay for the experiences? |
| Levels and perks | XP from attended experiences; perks like free cancellation and early access | Confirm perks are promotional terms, not a contract we can't change |
| Streaks | One booking a month keeps a streak; "freezes" available | Dark-pattern risk (see Consumer law) |
| Squad quests and leaderboards | Groups complete outings together for 15% off; public XP leaderboards | Privacy of leaderboard data; opt-out |
| Referrals | ₹200 credit to both after the friend's first trip | Referral terms, fraud controls, tax on credits (if any) |

We propose free entry for every game, credits (never cash) as prizes, published contest terms, and no game access for under-18 users.

## Marketing messages and influencers

We will send OTPs, booking reminders and deals by SMS and WhatsApp, and promote through Instagram creators. Each channel has its own consent and disclosure rules.

- **SMS and calls (TRAI TCCCPR)**: the Feb 2025 amendment requires promotional calls on the 140 series and service or transactional calls on the 1600 series ([TRAI press release](https://cms.trai.gov.in/sites/default/files/2025-02/PR_No.11of2025.pdf)). Promotional messages mixed into service messages are treated as promotional ([Khaitan](https://khaitanco.com/thought-leadership/Efforts-to-Curb-Spam-Continue-TRAI-Releases-Second-Amendment-to-the-TCCCPR-2018)). Messages must carry an opt-out, and senders must wait 90 days before asking a user who opted out for consent again ([report](https://www.thekashmirmonitor.net/major-relief-from-spam-calls-trai-bans-10-digit-numbers-for-telemarketing)). We will register headers and templates on DLT through our SMS vendor.
- **WhatsApp**: reports say TRAI's rules do not cover OTT apps like WhatsApp ([India TV](https://www.indiatvnews.com/technology/news/trai-new-rules-promotional-calls-sms-to-have-standardised-identifiers-fines-increased-for-violations-2025-02-17-976560)), but Meta's business policies and DPDP consent still apply. We plan separate opt-ins for WhatsApp offers.
- **Influencers**: the CCPA's guidelines on misleading advertisements and endorsements were notified on [9 Jun 2022](https://en.vikaspedia.in/viewcontent/news/guidelines-for-prevention-and-regulation-of-dark-patterns-2023-issued?lgn=en). Paid or gifted creator posts need clear disclosure, and ASCI codes apply. Our creator contracts will require disclosure and claim accuracy.
- **Referral sharing**: users share invite codes on WhatsApp and Instagram. Confirm we are not the sender of those messages for TRAI or spam purposes.
- **Contact-based invites**: we will not auto-message a user's contacts.

## Cybersecurity, incident reporting and AI

A breach could trigger three clocks at once: CERT-In (6 hours), the DPDP Board (without delay, then 72 hours) and affected users. We want one incident runbook that meets all three.

- **CERT-In Directions 2022**: service providers and intermediaries must report specified cyber incidents [within six hours](https://www.internetsociety.org/resources/doc/2022/internet-impact-brief-india-cert-in-cybersecurity-directions-2022/) of noticing them, keep ICT system logs for a rolling 180 days, and name a point of contact for CERT-In. CERT-In's FAQs suggest logs may sit outside India if available on request ([Linklaters](https://linklaters.com/insights/blogs/digilinks/2022/may/india-new-and-onerous-cyber-security-framework-and-breach-reporting-obligations)).
- **DPDP**: see Data protection (breach notice and 1-year log retention).
- **Vendors**: Supabase, the PA, messaging providers, AI APIs and analytics all process personal data. Each needs a data processing agreement with security, breach notice and sub-processor terms.

### AI features

- **AI weekend planner (users)** and **AI listing writer (hosts)** generate text, not images or video. The IT Rules [Feb 2026 amendment](https://www.jsalaw.com/?p=56641) added duties on synthetically generated information, which our sources describe as audio-visual content. We think our text features fall outside the labelling duty, but plan to label AI drafts anyway. Counsel to confirm.
- AI listing drafts must be reviewed and accepted by the host, who stays responsible for accuracy.
- Confirm our AI vendor terms do not let the vendor train on user or host data.
- If we later add AI photo enhancement or generated imagery, labelling and metadata duties may apply.

## Labour codes: are hosts platform workers?

If hosts count as platform workers and we count as an aggregator, we may owe a social security contribution on turnover. The four labour codes came into force on [21 Nov 2025](https://pib.gov.in/PressReleasePage.aspx?PRID=2206144), and the Code on Social Security 2020 defines aggregators, gig workers and platform workers for the first time.

- Section 114(4) sets an aggregator contribution of 1% to 2% of annual turnover, capped at 5% of amounts paid or payable to gig and platform workers, for aggregators in specified categories. Its [commencement is to be notified](https://chambers.com/articles/epf-compliance-in-the-gig-economy-is-indias-new-social-security-framework-enough-2) by the Centre. The Social Security (Central) Rules 2026 were notified on 8 May 2026 with procedures for self-assessment and returns.
- Questions for counsel: Do our hosts (independent guides, home cooks, workshop artists) fall within "platform worker"? Are we an aggregator in a specified category (for example travel and hospitality, or e-marketplace)? Is the contribution in force for that category yet? Do we need to register hosts on e-Shram?
- Maharashtra-specific gig worker laws: Karnataka and Telangana have their own. Counsel to confirm whether Maharashtra has enacted or proposed one.
- Our own staff: confirm wage, working-hours and social security registrations under the new codes as we hire, including trip leads we employ directly.

## Documents to draft

We need 9 documents before launch and the rest as we scale. Status starts at "Not started" for all.

| Document | Covers | When needed | Status |
| --- | --- | --- | --- |
| User terms of service | Marketplace role, booking contract, cancellations, credits, games, conduct, liability limits, disputes | Before launch | Not started |
| Privacy notice (DPDP and SPDI) | Itemised data, purposes, rights, contact matching, SOS, location, retention | Before launch | Not started |
| Host agreement | Independent contractor status, licences, safety duties, commission, payouts, TDS/TCS, content licence, data terms, indemnity | Before launch | Not started |
| Cancellation and refund policy | Minimum standard, host-cancel refunds plus credit, split-payment shortfalls | Before launch | Not started |
| Assumption of risk and participant declaration | Per-category risk wording, fitness declaration, minors on adult bookings | Before launch | Not started |
| Grievance and contact page | Grievance officer, nodal contact, timelines under the E-Commerce Rules and IT Rules | Before launch | Not started |
| Credits, referral and contest terms | Earning, expiry, no cash value, fraud, Guess the place rules | Before launch | Not started |
| Vendor data processing agreements | Supabase, PA, SMS and WhatsApp vendors, AI APIs, analytics | Before launch | Not started |
| Founders' agreement and IP assignments | Equity, vesting, IP from founders, staff and freelancers | Before launch | Not started |
| Incident and breach runbook | CERT-In 6 hours, DPDP Board and users, safety incidents | Before first 100 hosts | Not started |
| Community guidelines and review policy | Host and guest conduct, review rules, takedown process | Before first 100 hosts | Not started |
| Creator and influencer contract | Disclosure, claims, usage rights | Before first 100 hosts | Not started |
| Star Host programme terms | Criteria, lower commission, loss of status | Before first 100 hosts | Not started |
| DPDP compliance pack | Consent logs, retention schedule, rights handling, children's data process | Before 13 May 2027 | Not started |

## Questions for counsel

These are the 12 answers we need first, in order of how much they change the product or the launch date.

1. Do we qualify as a marketplace e-commerce entity and an intermediary, given trial visits, curation, commission and holding funds until after the session?
2. Which entity should run Elsewhrr, and how should it relate to Us In Boots (customers, data, staff, liability)?
3. Is our money flow (PA split settlement, delayed host payout, split payments, refunds to source) compliant with the RBI Payment Aggregator Directions without us needing any RBI authorisation?
4. Are free promotional credits outside the PPI rules, and what must the credit terms say?
5. GST: does any experience type (camps with stays, food walks with meals) fall under section 9(5), making us liable for the GST? Who issues the user's tax invoice?
6. Which licences must each host category hold (adventure registration, FSSAI, police or forest permits, boat licences), and how far must we verify them?
7. How should our terms and the host agreement split liability for injury, and what assumption-of-risk wording will a consumer commission uphold?
8. Is an 18+ only rule with adult-booked minors enough under DPDP, or do we need verifiable parental consent for minors named on a booking?
9. Are contact matching, emergency contacts and SOS location sharing lawful as designed? What notices do non-users need?
10. Is Guess the place (free, ₹100 credit prize) safely outside the Online Gaming Act, and do any state promotion or prize laws apply?
11. Are our hosts platform workers, and are we an aggregator owing the 1% to 2% social security contribution?
12. What is the confirmed DPDP compliance date for a startup of our size, and which DPDP and SPDI duties apply on our launch day?

Also confirm the facts in Business snapshot, which are plans and may change.
