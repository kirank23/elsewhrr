// Seed text content: FAQs, legal documents, review snippets, trivia, story
// cards and phrases. Policies match BUILD_PROMPT §10.

class FaqSeed {
  const FaqSeed(this.topic, this.title, this.body, {this.action, this.link, this.popular = false});
  final String topic;
  final String title;
  final String body;
  final String? action;
  final String? link;
  final bool popular;
}

const List<FaqSeed> faqSeeds = <FaqSeed>[
  // Booking
  FaqSeed(
    'Booking',
    'How do I book an experience?',
    'Open any experience, pick a date and time from the date strip, choose how many guests and tap **Book**. You’ll see the full price breakdown before you pay. Your booking is confirmed as soon as the payment goes through.',
    action: 'Explore experiences',
    link: '/',
    popular: true,
  ),
  FaqSeed(
    'Booking',
    'Can I change the date of my booking?',
    'Yes, as long as the new session has seats and you’re still outside the cancellation window (usually 24 hours before start). Open **Trips → Manage booking → Change date**. If the new session costs more you pay the difference; if it costs less we refund the difference.',
    action: 'Go to my trips',
    link: '/trips',
    popular: true,
  ),
  FaqSeed(
    'Booking',
    'What happens if a session is full?',
    'Tap **Join waitlist** on the full session. If seats open up, we notify you straight away and hold them for you for 30 minutes.',
  ),
  FaqSeed(
    'Booking',
    'What is a Mystery experience?',
    'You book without knowing exactly where you’re going. You get three clues when you book and the full reveal 24 hours before. Until the reveal you can swap to any other experience for free.',
  ),
  FaqSeed(
    'Booking',
    'How do last-minute deals work?',
    'Hosts can add a discount of 5–40% to sessions starting in the next 72 hours. The crossed-out price is the price the experience has had for at least the last 30 days, and the seats left are always the real number. Deals can’t be combined with most promo codes.',
    action: 'See deals',
    link: '/deals',
  ),
  // Payments and refunds
  FaqSeed(
    'Payments and refunds',
    'What is the cancellation policy?',
    'Cancel at least 24 hours before the start (or the time shown on the experience) for a full refund to your original payment method. Cancellations after that aren’t refunded. If the host cancels, you always get a full refund plus ₹200 Elsewhrr credit.',
    action: 'Read the cancellation policy',
    link: '/legal/cancellation',
    popular: true,
  ),
  FaqSeed(
    'Payments and refunds',
    'How long do refunds take?',
    'We start your refund immediately. UPI refunds usually arrive within 2 working days; cards and netbanking can take 5–7 working days depending on your bank. Credits you used come back to your account straight away with their original expiry.',
    popular: true,
  ),
  FaqSeed(
    'Payments and refunds',
    'Which payment methods can I use?',
    'UPI apps, UPI ID, debit and credit cards, netbanking and popular wallets. We never store your full card number: saved cards are kept as a secure token from our payment partner.',
  ),
  FaqSeed(
    'Payments and refunds',
    'Where can I download my invoice?',
    'Open **Profile → Payments and invoices** and tap any payment to open or share the PDF invoice.',
    action: 'Payments and invoices',
    link: '/account/payments',
  ),
  FaqSeed(
    'Payments and refunds',
    'My payment failed but money was deducted',
    'Don’t worry. If the payment didn’t complete, your bank reverses it automatically, usually within 5–7 working days. Your seats stay held for 15 minutes so you can try again. If it’s been longer, contact us and we’ll chase it for you.',
    action: 'Contact support',
    link: '/help/chat',
  ),
  // Split pay
  FaqSeed(
    'Split pay',
    'How does splitting the payment work?',
    'At checkout, turn on **Split with friends** and pick who’s paying. Everyone pays an equal share rounded down to the rupee, and you pay any small remainder. Each friend gets their own payment link.',
    popular: true,
  ),
  FaqSeed(
    'Split pay',
    'How long do my friends have to pay?',
    'We hold the seats for 2 hours from booking. You can see a live countdown in **Trips**. Before then you can pay a friend’s share or drop their seat. At the deadline, unpaid seats go back on sale and everyone who paid is going, at the same share each.',
  ),
  FaqSeed(
    'Split pay',
    'Can I pay for a friend who hasn’t paid?',
    'Yes. Open the booking in **Trips** and tap **Pay for** to cover any unpaid shares before the hold expires.',
  ),
  FaqSeed(
    'Split pay',
    'Can friends use their own credits?',
    'Credits can only be used on your own share. Friends can use their own credits when they open their payment link while logged in.',
  ),
  FaqSeed('Split pay', 'Can I send the link again?', 'Yes. Open the booking in **Trips** and tap **Nudge** next to a friend, or **Share the pay link again**.'),
  // Credits and promos
  FaqSeed(
    'Credits and promos',
    'How do Elsewhrr credits work?',
    'Credits are money in your Elsewhrr account you can use on your own share of any booking. Each credit has an expiry date; we always use the ones expiring soonest first.',
    action: 'See my credits',
    link: '/account/credits',
    popular: true,
  ),
  FaqSeed(
    'Credits and promos',
    'How do I earn credits?',
    'Invite friends (₹200 when they complete their first trip), win the weekly Guess the place, or receive goodwill credit if a host cancels.',
    action: 'Invite friends',
    link: '/social/invite',
  ),
  FaqSeed(
    'Credits and promos',
    'Why isn’t my promo code working?',
    'Codes have rules: dates, minimum order, minimum guests, city or category, and some can’t be used with deals or after your first booking. The checkout tells you exactly which rule wasn’t met.',
    action: 'My promo codes',
    link: '/account/promos',
  ),
  FaqSeed('Credits and promos', 'Can I use two promo codes?', 'One promo code per booking. You can use credits on top of a promo code.'),
  FaqSeed('Credits and promos', 'Do credits expire?', 'Yes. Each credit shows its expiry date in **Credits**. We remind you a week before any credit expires.'),
  // Safety
  FaqSeed(
    'Safety',
    'How are hosts verified?',
    'Every host sends their ID and is interviewed. For a host’s first listing we visit a trial session in person. We keep checking reviews and cancellations, and act quickly on any report.',
    popular: true,
  ),
  FaqSeed(
    'Safety',
    'What does the SOS button do?',
    'On the Trip day screen, **SOS** opens Emergency help. Call 112 from there, or send your live location by SMS to your emergency contacts and our safety team. Sharing stops after 2 hours or when you tap **I’m safe**.',
    action: 'Emergency contacts',
    link: '/account/emergency',
  ),
  FaqSeed(
    'Safety',
    'Something felt unsafe on my experience',
    'We’re sorry. Please tell us right away. Safety reports go to the top of our queue and a person replies within 15 minutes, any time of day.',
    action: 'Report a safety issue',
    link: '/help/chat?topic=safety',
  ),
  FaqSeed(
    'Safety',
    'Are treks and water activities safe for beginners?',
    'Every experience shows its difficulty and minimum age. Water and rope activities use certified instructors and safety gear. If you have a health condition, message the host before booking.',
  ),
  FaqSeed(
    'Safety',
    'Why can’t I share my phone number in chat?',
    'To keep you protected, we flag phone numbers and requests to pay outside the app. Payments outside Elsewhrr aren’t covered by our refund guarantee.',
  ),
  // Hosting
  FaqSeed(
    'Hosting',
    'How do I become a host?',
    'Tap **Become a host** in your profile and tell us about what you run. We review applications within a week and schedule a trial visit for your first listing.',
    action: 'Become a host',
    link: '/host/apply',
    popular: true,
  ),
  FaqSeed(
    'Hosting',
    'How much commission does Elsewhrr take?',
    'Our standard commission is 18% of the booking value. Star Hosts pay 15%, and some categories have their own rate. You always see your current rate and the rule it comes from in **Commission and fees**. We give 30 days’ notice of any increase.',
    action: 'Commission and fees',
    link: '/host/commission',
  ),
  FaqSeed(
    'Hosting',
    'When do I get paid?',
    'We pay every Friday, for sessions that ended at least 24 hours earlier, straight to the bank account you verified with Razorpay. You can see upcoming and on-hold payouts in **Earnings**.',
  ),
  FaqSeed(
    'Hosting',
    'Who pays for promo codes?',
    'Most promo codes are paid for by Elsewhrr and don’t reduce your earnings: we calculate your commission on the full price. If you create a host-funded code, your earnings are based on the discounted price.',
  ),
  FaqSeed(
    'Hosting',
    'How do listing reviews work?',
    'Your first listing gets a full review with a trial visit (2–5 days). After that, new listings and big changes (meeting point, category, duration, difficulty or safety details) are reviewed within 12 hours while your current version stays live. Small edits go live instantly.',
  ),
  FaqSeed(
    'Hosting',
    '2-minute host guide',
    '**Before the session**\n\n- Message guests the day before with the exact meeting point and what to bring.\n- Check the weather. Cancel early if it isn’t safe.\n\n**On the day**\n\n- Arrive 15 minutes early and check guests in with their QR code.\n- Start with a short safety briefing. Point out first aid and exits.\n- Introduce solo guests to the group.\n\n**After**\n\n- Send a thank-you and reply to reviews. Guests read the replies.\n- We pay every Friday, for sessions that ended at least 24 hours earlier.',
    action: 'Open Today',
    link: '/host',
  ),
];

class LegalSeed {
  const LegalSeed(this.type, this.title, this.body);
  final String type;
  final String title;
  final String body;
}

const String _sampleNote =
    '> **Sample text for the investor demo.** This document is a placeholder written for illustration and is not legal advice. It will be replaced by text reviewed by counsel before launch.\n\n';

const List<LegalSeed> legalSeeds = <LegalSeed>[
  LegalSeed(
    'terms',
    'Terms of use',
    '''$_sampleNote## 1. Who we are
Elsewhrr is a marketplace that connects you with independent hosts who run local experiences. The host, not Elsewhrr, runs the experience.

## 2. Your account
You need a verified mobile number to book. Keep your login to yourself; you’re responsible for activity on your account.

## 3. Booking and payment
Prices include all taxes shown at checkout. Your booking is confirmed when payment succeeds. For split payments, seats are held for 2 hours while friends pay. Seats that aren’t paid for by then are dropped.

## 4. Cancellations
Our [cancellation policy](/legal/cancellation) applies to every booking.

## 5. Conduct
Follow our [community rules](/legal/community). We may suspend accounts that put others at risk.

## 6. Liability
Hosts are responsible for running experiences safely. Elsewhrr’s liability is limited to the amount you paid for the booking, except where the law says otherwise.''',
  ),
  LegalSeed('privacy', 'Privacy policy', '''$_sampleNote## What we collect
Your name, verified phone number, optional email and photo, your bookings and payments (we never store full card numbers), and, if you allow it, your approximate location.

## How we use it
To run your bookings, keep the platform safe, and, only if you opt in, personalise recommendations and send offers.

## Contacts
When you match contacts we only receive one-way SHA-256 hashes of phone numbers, never the numbers themselves.

## Your choices
Download your data or delete your account any time from **Profile → Data and privacy**. Deletion has a 14-day grace period.'''),
  LegalSeed(
    'cancellation',
    'Cancellation policy',
    '''$_sampleNote## If you cancel
- **At least 24 hours before start** (or the window shown on the experience): full refund to your original payment method. Credits you used come back with their original expiry (or 30 days if they’ve already expired).
- **Less than that**: no refund, or half back on listings with the Moderate rule. The rule you saw when you paid is the one that counts.
- **Removing some guests**: we re-price the booking for the new group. If a promo code no longer qualifies, the lost discount is deducted from your refund. You see the exact amount before confirming.

## If the host cancels
You always get a full refund **plus ₹200 Elsewhrr credit**. If the host offers another date first, you have 24 hours to move for free. If you don’t answer, you get the refund.

## Split payments
Friends have 2 hours to pay. If someone doesn’t, their seat goes back on sale and they are not charged. Everyone who paid keeps their seat at the share they paid.''',
  ),
  LegalSeed('community', 'Community rules', '''${_sampleNote}1. **Be kind.** Respect hosts, guests and the communities you visit.
2. **Stay safe.** Follow the host’s safety briefing and age limits.
3. **Pay in the app.** Payments outside Elsewhrr aren’t protected.
4. **Honest reviews only.** Review what you experienced; no reviews in exchange for discounts.
5. **No harassment or discrimination.** We remove anyone who makes others feel unsafe.
6. **Respect privacy.** Ask before photographing people or homes.'''),
];

/// Review snippets by rating band. Combined with tags for variety.
const List<String> reviewBodies5 = <String>[
  'One of the best mornings I’ve had in this city. Our host knew everyone and every story.',
  'Absolutely worth waking up early for. Small group, zero rush, lots of laughs.',
  'Felt like being shown around by a friend rather than a guide. Already planning to come back with my parents.',
  'The host’s energy was infectious. Learnt more in three hours than in years of living here.',
  'Perfectly organised, safe and so much fun. The food at the end was the cherry on top.',
  'Came solo and left with three new friends. Highly recommend.',
  'Everything ran on time and the host checked on everyone constantly. 10/10.',
  'Honest, warm and full of detail. This is how cities should be explored.',
];
const List<String> reviewBodies4 = <String>[
  'Really enjoyed it. The meeting point was a little hard to find but the host called us.',
  'Great experience, slightly bigger group than I expected but still very personal.',
  'Loved the stories. Would have liked a bit more time at the last stop.',
  'Good value and a lovely host. Bring more water than you think you need!',
];
const List<String> reviewBodies3 = <String>['Nice idea but it felt rushed towards the end.', 'Decent, though the weather didn’t help. Host did their best.'];
const List<String> hostReplies = <String>[
  'Thank you so much! It was a pleasure hosting you. See you again soon.',
  'Thanks for the lovely words. Come back in the monsoon, it’s even better!',
  'Thank you for the feedback. We’ve added a pin at the meeting point to make it easier to find.',
  'So glad you enjoyed it! Bring your parents anytime.',
];

class TriviaSeed {
  const TriviaSeed(this.question, this.options, this.correct, this.explanation);
  final String question;
  final List<String> options;
  final int correct;
  final String explanation;
}

const Map<String, List<TriviaSeed>> triviaSeeds = <String, List<TriviaSeed>>{
  'koli-village-sunrise-walk': <TriviaSeed>[
    TriviaSeed(
      'The Kolis are best known as Mumbai’s original…',
      <String>['Fishing community', 'Textile weavers', 'Spice traders', 'Boat builders'],
      0,
      'The Koli fishing community lived on Mumbai’s islands long before the city existed.',
    ),
    TriviaSeed(
      'Which fish is Bombay duck, really?',
      <String>['Bombil', 'Pomfret', 'Surmai', 'Rawas'],
      0,
      'Bombay duck is bombil, a fish often dried in the sun on bamboo frames.',
    ),
    TriviaSeed(
      'Worli Fort was built by the…',
      <String>['British', 'Portuguese', 'Marathas', 'Mughals'],
      0,
      'The British built Worli Fort around 1675 to watch for pirates.',
    ),
  ],
  'kalavantin-sunrise-trek': <TriviaSeed>[
    TriviaSeed(
      'Kalavantin Durg sits next to which fort?',
      <String>['Prabalgad', 'Sinhagad', 'Raigad', 'Lohagad'],
      0,
      'Kalavantin and Prabalgad share the Prabalmachi plateau.',
    ),
    TriviaSeed(
      'The Sahyadris are also called the…',
      <String>['Western Ghats', 'Eastern Ghats', 'Aravallis', 'Vindhyas'],
      0,
      'The Sahyadri range is the northern Western Ghats.',
    ),
    TriviaSeed('Kalavantin is named after a…', <String>['Queen', 'River', 'Goddess', 'General'], 0, 'Local legend says it was named after Queen Kalavantin.'),
  ],
  'monsoon-food-crawl-mohammed-ali-road': <TriviaSeed>[
    TriviaSeed(
      'Malpua is traditionally fried in…',
      <String>['Ghee', 'Mustard oil', 'Coconut oil', 'Butter'],
      0,
      'Malpua is deep-fried in ghee and soaked in sugar syrup.',
    ),
    TriviaSeed(
      'Nalli nihari gets its name from…',
      <String>['Bone marrow', 'A spice', 'A city', 'A cook'],
      0,
      'Nalli means the marrow bone that flavours the stew.',
    ),
    TriviaSeed(
      'Minara Masjid is on which road?',
      <String>['Mohammed Ali Road', 'Linking Road', 'Marine Drive', 'SV Road'],
      0,
      'The food stalls cluster around Minara Masjid on Mohammed Ali Road.',
    ),
  ],
  'kayaking-powai-lake': <TriviaSeed>[
    TriviaSeed('Powai lake was built in which century?', <String>['19th', '17th', '20th', '18th'], 0, 'It was created in 1891 to supply water to Bombay.'),
    TriviaSeed(
      'Which reptile lives in Powai lake?',
      <String>['Mugger crocodile', 'Gharial', 'Monitor lizard', 'Python'],
      0,
      'Mugger crocodiles live in the lake.',
    ),
    TriviaSeed(
      'A sit-on-top kayak is good for beginners because…',
      <String>['It’s stable and easy to get back on', 'It’s faster', 'It’s lighter', 'It has no paddle'],
      0,
      'They’re wide and self-draining, so you can climb back on if you flip.',
    ),
  ],
  'art-deco-kala-ghoda-walk': <TriviaSeed>[
    TriviaSeed(
      'Mumbai’s Art Deco ensemble became UNESCO-listed in…',
      <String>['2018', '2004', '2012', '2021'],
      0,
      'The Victorian Gothic and Art Deco Ensembles were inscribed in 2018.',
    ),
    TriviaSeed(
      'Kala Ghoda means…',
      <String>['Black horse', 'Old market', 'Art street', 'Clock tower'],
      0,
      'It’s named after a black stone statue of King Edward VII on a horse.',
    ),
    TriviaSeed(
      'Art Deco cinemas often look like…',
      <String>['Ocean liners', 'Temples', 'Castles', 'Trains'],
      0,
      'Streamlined “ocean liner” styling was popular in the 1930s.',
    ),
  ],
  'girgaon-wadis-heritage-walk': <TriviaSeed>[
    TriviaSeed(
      'Khotachi Wadi is known for its…',
      <String>['East Indian cottages', 'Mughal tombs', 'Malls', 'Beaches'],
      0,
      'It has 19th-century East Indian Catholic cottages.',
    ),
    TriviaSeed(
      'A chawl is a…',
      <String>['Shared tenement building', 'Temple', 'Market', 'Garden'],
      0,
      'Chawls are tenements with shared corridors and facilities.',
    ),
    TriviaSeed(
      'Girgaon is famous for its Ganeshotsov and…',
      <String>['Marathi theatre', 'Cricket', 'Film studios', 'Ports'],
      0,
      'Girgaon is a cradle of Marathi theatre.',
    ),
  ],
  'old-delhi-food-walk': <TriviaSeed>[
    TriviaSeed('Daulat ki chaat is only made in…', <String>['Winter', 'Summer', 'Monsoon', 'Spring'], 0, 'The milk foam needs cold winter nights to set.'),
    TriviaSeed(
      'Chandni Chowk was designed by…',
      <String>['Jahanara Begum', 'Akbar', 'Babur', 'Lutyens'],
      0,
      'Shah Jahan’s daughter Jahanara planned it in the 1650s.',
    ),
    TriviaSeed(
      'Parathe wali gali is famous for…',
      <String>['Deep-fried parathas', 'Kebabs', 'Kulfi', 'Biryani'],
      0,
      'Its parathas are fried in ghee in iron kadhais.',
    ),
  ],
  'amber-fort-sunrise-walk': <TriviaSeed>[
    TriviaSeed('Sheesh Mahal means…', <String>['Mirror palace', 'Glass tower', 'Sun gate', 'Royal hall'], 0, 'Its walls are covered in mirror mosaics.'),
    TriviaSeed('Amber fort is built from…', <String>['Red sandstone and marble', 'Granite', 'Brick', 'Laterite'], 0, 'Red sandstone and white marble.'),
    TriviaSeed('Panna Meena ka Kund is a…', <String>['Stepwell', 'Temple', 'Garden', 'Gate'], 0, 'A 16th-century stepwell with criss-cross steps.'),
  ],
  'fontainhas-latin-quarter-walk': <TriviaSeed>[
    TriviaSeed('Azulejos are…', <String>['Painted tiles', 'Sweets', 'Boats', 'Songs'], 0, 'Hand-painted tin-glazed tiles from Portugal.'),
    TriviaSeed(
      'Bebinca has how many layers traditionally?',
      <String>['Seven to sixteen', 'Two', 'Three', 'Thirty'],
      0,
      'Traditional bebinca has 7 to 16 layers.',
    ),
    TriviaSeed('Fontainhas is in which city?', <String>['Panjim', 'Margao', 'Vasco', 'Mapusa'], 0, 'It’s Panjim’s Latin quarter.'),
  ],
  'malleshwaram-breakfast-trail': <TriviaSeed>[
    TriviaSeed('Benne in benne dosa means…', <String>['Butter', 'Rice', 'Crisp', 'Small'], 0, 'Benne is Kannada for butter.'),
    TriviaSeed('Kesari bath is…', <String>['A sweet semolina dish', 'A rice dish', 'A drink', 'A chutney'], 0, 'A saffron-coloured semolina sweet.'),
    TriviaSeed(
      'Filter coffee is traditionally served in a…',
      <String>['Davara and tumbler', 'Mug', 'Kulhad', 'Cup and saucer'],
      0,
      'A steel tumbler and davara.',
    ),
  ],
};

class StorySeed {
  const StorySeed(this.title, this.body, this.phrase, this.language, this.meaning);
  final String title;
  final String body;
  final String phrase;
  final String language;
  final String meaning;
}

const Map<String, StorySeed> storySeeds = <String, StorySeed>{
  'koli-village-sunrise-walk': StorySeed(
    'The island before the city',
    'Long before seven islands became Bombay, Koli fishermen named them. Mumbai itself comes from Mumbadevi, the Kolis’ patron goddess.',
    'Kasa kai?',
    'Koli Marathi',
    'How are you? (a friendly greeting on the docks)',
  ),
  'kalavantin-sunrise-trek': StorySeed(
    'A queen’s watchtower',
    'Kalavantin was a lookout over the trade routes from the Konkan coast to the Deccan, its steps cut straight into the rock.',
    'Har Har Mahadev',
    'Marathi',
    'The Maratha battle cry, still shouted from summits',
  ),
  'monsoon-food-crawl-mohammed-ali-road': StorySeed(
    'Midnight kitchens',
    'During Ramzan, Mohammed Ali Road’s stalls run until dawn, feeding thousands after the fast is broken.',
    'Ek plate aur',
    'Bambaiya Hindi',
    'One more plate',
  ),
  'kayaking-powai-lake': StorySeed(
    'A lake built for water',
    'Powai lake was made in 1891 to supply drinking water; it turned out too polluted, so it became a lake for leisure instead.',
    'Paani mein dhyaan',
    'Hindi',
    'Watch the water: a paddler’s reminder',
  ),
  'art-deco-kala-ghoda-walk': StorySeed(
    'Miami of the East',
    'Mumbai has more Art Deco buildings than anywhere except Miami, most built between 1930 and 1950 on reclaimed land.',
    'Aamchi Mumbai',
    'Marathi',
    'Our Mumbai',
  ),
  'girgaon-wadis-heritage-walk': StorySeed(
    'Villages inside the city',
    'Each Girgaon wadi had its own well, temple and families who have lived there for over a century.',
    'Kaay mhanta?',
    'Marathi',
    'What do you say? (how’s it going?)',
  ),
  'dharavi-makers-tour': StorySeed(
    'Kumbharwada',
    'The potters of Kumbharwada came from Saurashtra in the 1890s, and some families still fire kilns their great-grandparents built.',
    'Maati',
    'Gujarati',
    'Clay, earth',
  ),
  'juhu-sunrise-yoga': StorySeed(
    'Juhu’s quiet hour',
    'Before 7 am, Juhu belongs to joggers, fishermen and yoga mats. By noon it’s Mumbai’s busiest beach.',
    'Shanti',
    'Sanskrit',
    'Peace',
  ),
};

/// Clues for mystery experiences (shown before the reveal), by slug.
const Map<String, List<String>> mysteryClues = <String, List<String>>{
  'mystery-saturday-south-bombay': <String>[
    'It’s a 10-minute walk from a railway station built in 1870.',
    'Something here has been made the same way for more than 100 years.',
    'Wear shoes you can climb a few flights of stairs in.',
  ],
};

/// Popular searches shown on the search screen, by city slug.
const Map<String, List<String>> popularSearchSeeds = <String, List<String>>{
  'mumbai': <String>['sunrise', 'monsoon trek', 'street food', 'pottery', 'kayaking', 'heritage walk'],
  'pune': <String>['fort trek', 'night trek', 'misal', 'heritage'],
  'bengaluru': <String>['craft beer', 'cycling', 'pottery', 'nandi hills'],
  'delhi': <String>['old delhi food', 'heritage', 'sufi', 'photo walk'],
  'jaipur': <String>['block printing', 'forts', 'food walk', 'stargazing'],
  'goa': <String>['kayaking', 'home cooking', 'birding', 'heritage'],
};
