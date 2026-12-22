import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../domain/commission/commission_resolver.dart';
import '../../../domain/credits/credit_allocator.dart';
import '../../../domain/gamification/launch_games.dart';
import '../../../domain/gamification/streak_rules.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../../../domain/payouts/payout_schedule.dart';
import '../../../domain/pricing/pricing_engine.dart';
import '../../../domain/promos/promo_validator.dart';
import '../../../domain/reviews/review_level_decider.dart';
import '../../../domain/reviews/review_tags.dart';
import '../../../features/passport/domain/area_progress.dart'
    show PassportRules, Tier;
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'catalog.dart';
import 'passport_seed.dart';
import 'seed_text.dart';

/// The two stock photos, only on listings that match what they show: a green
/// Sahyadri hill path, and hands at a potter's wheel. No photo is better than
/// a wrong one, so the rest use drawn artwork until a host adds their own.
String? _locationCoverFor(ExperienceSeed seed) {
  if (const <String>{'kalavantin-sunrise-trek', 'sinhagad-night-trek', 'karnala-fort-trek'}.contains(seed.slug)) {
    return 'assets/location/pexels-deepakshendkar-5732839.jpg';
  }
  if (const <String>{'pottery-wheel-bandra', 'kumbara-gundi-pottery'}.contains(seed.slug)) {
    return 'assets/location/pexels-igovar-igovar-3000547-18486386.jpg';
  }
  return null;
}

/// Well-known seed ids used by the demo (switch user, deep links, tests).
abstract final class SeedIds {
  static String user(String key) => Ids.seed('user:$key');
  static String host(String key) => Ids.seed('host:$key');
  static String experience(String slug) => Ids.seed('experience:$slug');
  static String city(String slug) => Ids.seed('city:$slug');
  static String areaQuest(String area, int sort) =>
      Ids.seed('area-quest:$area:$sort');
  static String promo(String code) => Ids.seed('promo:$code');

  static final String rohan = user('rohan');
  static final String ravi = user('ravi');
  static final String asha = user('asha');
  static final String kabir = user('kabir');
  static final String priya = user('priya');
  static final String farah = user('farah');
  static final String mumbai = city('mumbai');

  static const String rohanPhone = '+919820012345';
  static const String raviPhone = '+919820054321';
  static const String ashaPhone = '+919820099999';
  static const String kabirPhone = '+919820077777';
  static const String farahPhone = '+919820088888';
}

class _UserSeed {
  const _UserSeed(
    this.key,
    this.name,
    this.username,
    this.city,
    this.interests, {
    this.daysAgo = 300,
  });
  final String key;
  final String name;
  final String username;
  final String city;
  final List<String> interests;
  final int daysAgo;
}

const List<_UserSeed> _users = <_UserSeed>[
  _UserSeed(
      'rohan',
      'Rohan Mehta',
      'rohan.m',
      'mumbai',
      <String>[
        'walks',
        'treks',
        'food',
        'water',
      ],
      daysAgo: 420),
  _UserSeed(
      'aditi',
      'Aditi Rao',
      'aditi.rao',
      'mumbai',
      <String>[
        'food',
        'workshops',
      ],
      daysAgo: 300),
  _UserSeed(
      'sahil',
      'Sahil Khan',
      'sahilk',
      'mumbai',
      <String>[
        'treks',
        'camping',
      ],
      daysAgo: 280),
  _UserSeed(
      'neha',
      'Neha Iyer',
      'neha.iyer',
      'mumbai',
      <String>[
        'walks',
        'wellness',
      ],
      daysAgo: 260),
  _UserSeed(
    'kabir',
    'Kabir Singh',
    'kabir.s',
    'mumbai',
    <String>[],
    daysAgo: 0,
  ),
  _UserSeed('ishaan', 'Ishaan Verma', 'ishaanv', 'mumbai', <String>[
    'nightlife',
    'food',
  ]),
  _UserSeed('meera', 'Meera Joshi', 'meera.j', 'mumbai', <String>[
    'walks',
    'workshops',
  ]),
  _UserSeed('arjun', 'Arjun Nair', 'arjun.n', 'mumbai', <String>['treks']),
  _UserSeed('pooja', 'Pooja Desai', 'pooja.d', 'mumbai', <String>['food']),
  _UserSeed('vikrams', 'Vikram Shetty', 'vshetty', 'mumbai', <String>['water']),
  _UserSeed('zoya', 'Zoya Shaikh', 'zoya.s', 'mumbai', <String>['walks']),
  _UserSeed('tanvi', 'Tanvi Kulkarni', 'tanvi.k', 'pune', <String>[
    'treks',
    'food',
  ]),
  _UserSeed('dev', 'Dev Malhotra', 'dev.m', 'delhi', <String>['food', 'walks']),
  _UserSeed('riya', 'Riya Bhatt', 'riya.b', 'mumbai', <String>['workshops']),
  _UserSeed('aman', 'Aman Gupta', 'aman.g', 'delhi', <String>['food']),
  _UserSeed('nikita', 'Nikita Menon', 'nikita.m', 'bengaluru', <String>[
    'wellness',
    'food',
  ]),
  _UserSeed('rahul', 'Rahul Saxena', 'rahul.sx', 'jaipur', <String>['walks']),
  _UserSeed('ananya', 'Ananya Das', 'ananya.d', 'bengaluru', <String>['treks']),
  _UserSeed('karan', 'Karan Ahuja', 'karan.a', 'delhi', <String>['nightlife']),
  _UserSeed('fatima', 'Fatima Sheikh', 'fatima.s', 'mumbai', <String>[
    'food',
    'walks',
  ]),
  _UserSeed('siddharth', 'Siddharth Jain', 'sid.jain', 'pune', <String>[
    'water',
  ]),
  _UserSeed('divya', 'Divya Pillai', 'divya.p', 'goa', <String>[
    'water',
    'walks',
  ]),
  _UserSeed('harsh', 'Harsh Vora', 'harsh.v', 'mumbai', <String>['camping']),
  _UserSeed('isha', 'Isha Trivedi', 'isha.t', 'jaipur', <String>['workshops']),
  _UserSeed('nikhil', 'Nikhil Bhat', 'nikhil.b', 'bengaluru', <String>[
    'treks',
    'camping',
  ]),
];

/// Builds the whole demo world relative to [now]. Deterministic for a given
/// day (fixed random seed), so ids and stories stay stable.
class SeedBuilder {
  SeedBuilder(this.db, DateTime now)
      : now = now.toUtc(),
        _r = Random(20261214);

  final MockDatabase db;
  final DateTime now;
  final Random _r;

  late final DateTime _today = now.istDate; // IST date as UTC-midnight fields

  /// UTC instant for IST wall time [h]:[m] on today + [day].
  DateTime at(int day, int h, [int m = 0]) =>
      fromIst(_today.year, _today.month, _today.day + day, h, m);

  final Map<String, String> _neighbourhoodIds = <String, String>{};
  final Map<String, Experience> _exp = <String, Experience>{};
  final Map<String, ExperienceSeed> _expSeed = <String, ExperienceSeed>{};
  final Map<String, List<Slot>> _slotsByExp = <String, List<Slot>>{};
  final Map<String, Host> _hosts = <String, Host>{};
  final Map<String, Profile> _profiles = <String, Profile>{};
  final List<String> _fillerPool = <String>[];
  int _bookingSeq = 0;

  void build() {
    _config();
    _places();
    _people();
    _hostsAndCategories();
    _experiences();
    _commission();
    _promos();
    _slots();
    _deals();
    _gamificationDefs();
    _rohanWorld();
    _fillerBookings();
    _reviews();
    _social();
    _content();
    _listingReviews();
    _moreMumbai();
    _ravisListings();
    _finalizeSlots();
    _adminQueues();
    _passport();
  }

  // ======================================================================
  // Helpers

  T _pick<T>(List<T> list) => list[_r.nextInt(list.length)];

  String _phone(int n) => '+9198200${(10000 + n).toString().padLeft(5, '0')}';

  String _code() {
    _bookingSeq++;
    const alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    var n = _bookingSeq * 7919 + 104729;
    final b = StringBuffer('EL-');
    for (int i = 0; i < 5; i++) {
      b.write(alphabet[n % alphabet.length]);
      n = n ~/ alphabet.length + i * 31;
    }
    return b.toString();
  }

  DateTime _nextNewYearsEve() {
    var year = _today.year;
    var start = fromIst(year, 12, 31, 17);
    if (!start.isAfter(now)) {
      year += 1;
      start = fromIst(year, 12, 31, 17);
    }
    return start;
  }

  // ======================================================================
  // Config, places, people

  void _config() {
    final cfg = <String, Object>{
      'deal_window_hours': 72,
      'deal_max_percent': 40,
      'deal_reference_days': 30,
      'split_hold_minutes': 120,
      'seat_hold_minutes': 15,
      'max_date_changes_per_booking': 2,
      'payout_release_hours': 24,
      'min_app_version': '1.0.0',
      'maintenance_mode': false,
      'gateway_fees_paid_by': 'platform',
      'commission_notice_days': 30,
      'deal_alerts_per_day': 1,
      'referral_reward_paise': 20000,
      'referral_credit_days': 90,
      'passport_rules': passportRulesSeed,
    };
    for (final e in cfg.entries) {
      db.appConfig.put(
        AppConfig(
          key: e.key,
          value: e.value,
          updatedAt: now.subtract(const Duration(days: 30)),
        ),
      );
    }
    const flags = <String, String>{
      'split_pay': 'Split payments with friends',
      'mystery_experiences': 'Mystery experiences',
      'plan_my_weekend': 'AI weekend planner',
      'whatsapp_login': 'Continue with WhatsApp',
    };
    for (final e in flags.entries) {
      db.featureFlags.put(
        FeatureFlag(key: e.key, enabled: true, description: e.value),
      );
    }
    // Most are off until people book regularly (product owner, 18 Dec).
    for (final g in LaterGame.values) {
      db.featureFlags.put(
        FeatureFlag(key: g.key, enabled: g.onAtLaunch, description: g.title),
      );
    }
    db.featureFlags.put(
      const FeatureFlag(
        key: 'passport_india_view',
        enabled: false,
        description: 'Passport: India map of cities',
      ),
    );
    const rates = <String, double>{
      'USD': 83.2,
      'EUR': 90.5,
      'GBP': 105.8,
      'AED': 22.65,
      'SGD': 61.9,
    };
    for (final e in rates.entries) {
      db.exchangeRates.put(
        ExchangeRate(
          currency: e.key,
          inrPerUnit: e.value,
          updatedAt: now.subtract(const Duration(hours: 6)),
        ),
      );
    }
  }

  void _places() {
    var order = 0;
    for (final c in citySeeds) {
      final cityId = SeedIds.city(c.slug);
      db.cities.put(
        City(
          id: cityId,
          name: c.name,
          slug: c.slug,
          state: c.state,
          lat: c.lat,
          lng: c.lng,
          isLive: liveCitySlugs.contains(c.slug),
          sortOrder: order++,
        ),
      );
      if (c.slug == 'mumbai') {
        _areas(cityId, areaSeeds);
      } else if (c.slug == 'pune') {
        _areas(cityId, puneAreaSeeds);
      }
      for (int i = 0; i < c.neighbourhoods.length; i++) {
        final id = Ids.seed('nb:${c.slug}:${c.neighbourhoods[i]}');
        _neighbourhoodIds['${c.slug}|${c.neighbourhoods[i]}'] = id;
        db.neighbourhoods.put(
          Neighbourhood(
            id: id,
            cityId: cityId,
            name: c.neighbourhoods[i],
            areaId: c.slug == 'mumbai'
                ? _areaIds[_areaOfHood[c.neighbourhoods[i]]]
                : c.slug == 'pune'
                    ? _areaIds[_puneAreaOfHood[c.neighbourhoods[i]]]
                    : null,
          ),
        );
      }
    }
  }

  final Map<String, String> _areaIds = <String, String>{};

  /// Which Passport area each Mumbai neighbourhood is in.
  static const Map<String, String> _areaOfHood = <String, String>{
    'Colaba': 'colaba',
    'Fort': 'colaba',
    'Worli': 'worli',
    'Bandra': 'bandra',
    'Dharavi': 'dadar',
    'Powai': 'powai',
    'Girgaon': 'girgaon',
    'Byculla': 'byculla',
    'Juhu': 'andheri',
    'Andheri': 'andheri',
  };

  static const Map<String, String> _puneAreaOfHood = <String, String>{
    'Shaniwar Peth': 'shivajinagar',
    'Koregaon Park': 'koregaon',
    'Kothrud': 'kothrud',
    'Aundh': 'aundh',
    'Camp': 'camp',
    'Baner': 'baner',
    'Sinhagad Road': 'sinhagad',
  };

  void _areas(String cityId, List<AreaSeed> seeds) {
    for (final (i, a) in seeds.indexed) {
      final id = Ids.seed('area:${a.slug}');
      _areaIds[a.slug] = id;
      db.areas.put(
        Area(
          id: id,
          cityId: cityId,
          slug: a.slug,
          name: a.name,
          shortName: a.shortName,
          regionLabel: a.region,
          description: a.description,
          // Nobody holds an area back; those without a quest are coming soon.
          status: AreaState.live,
          sortOrder: i,
        ),
      );
    }
  }

  /// Quests per area. Booked ones take a real listing of that area where there
  /// is one. A placeholder without a listing is never offered: if Rohan did it,
  /// it's kept as retired, so stamps already earned stay; otherwise it's left
  /// out, and an area with nothing real says "Coming soon".
  void _passport() {
    final rohan = SeedIds.rohan;
    final been = <String>{for (final (b, _) in _rohanCompleted) b.experienceId};
    final listings = <String, List<Experience>>{};
    for (final e in db.experiences.where(
      (e) =>
          e.cityId == SeedIds.mumbai &&
          e.status == ExperienceStatus.live &&
          !e.isMystery,
    )) {
      final area = e.neighbourhoodId == null
          ? null
          : db.neighbourhoods.require(e.neighbourhoodId!).areaId;
      if (area != null) listings.putIfAbsent(area, () => <Experience>[]).add(e);
    }
    // Ghatkopar was last, then Bandra and Girgaon.
    int daysAgo(String area, int sort) =>
        switch (area) {
          'colaba' => 75,
          'dongri' => 110,
          _ => 8 +
              (passportRecentSeed.contains(area)
                  ? passportRecentSeed.indexOf(area) * 3
                  : 20),
        } +
        (12 - sort) * 2;

    for (final q in areaQuestSeeds) {
      final areaId = _areaIds[q.area]!;
      final fitting = q.kind == AreaQuestKind.booked
          ? (listings[areaId] ?? const <Experience>[])
              .where((e) => been.contains(e.id) == q.done)
              .firstOrNull
          : null;
      listings[areaId]?.remove(fitting);
      final sample = q.title.startsWith('Sample quest');
      if (sample && fitting == null && !q.done) continue;
      final row = db.areaQuests.put(
        AreaQuestRow(
          id: SeedIds.areaQuest(q.area, q.sort),
          areaId: areaId,
          kind: q.kind,
          title: fitting?.title ?? q.title,
          meta: sample && fitting != null ? 'Host-led · ${formatDurationMinutes(fitting.durationMinutes)}' : q.meta,
          experienceId: fitting?.id,
          isLive: !sample || fitting != null,
          lat: q.lat,
          lng: q.lng,
          radiusM: q.radiusM,
          seasonMonths: q.months,
          sortOrder: q.sort,
        ),
      );
      if (!q.done) continue;
      db.userAreaQuestCompletions.put(
        QuestCompletion(
          userId: rohan,
          questId: row.id,
          completedAt: now.subtract(Duration(days: daysAgo(q.area, q.sort))),
          source: q.kind == AreaQuestKind.booked
              ? QuestCompletionSource.booking
              : QuestCompletionSource.checkIn,
        ),
      );
    }
    final rules = PassportRules.fromJson(passportRulesSeed);
    for (final a in db.areas.all) {
      final done = db.userAreaQuestCompletions.where(
        (c) => db.areaQuests.require(c.questId).areaId == a.id,
      );
      // What the app works out from the quests on offer, or more if earned before.
      bool live(String questId) => db.areaQuests.require(questId).isLive;
      final now = rules
          .forQuestCount(db.areaQuests.where((q) => q.areaId == a.id && q.isLive).length)
          .tierFor(done.where((c) => live(c.questId)).length);
      final before = rules.tierFor(done.length);
      final tier = now.index > before.index ? now : before;
      if (tier == Tier.none) continue;
      final last =
          done.map((c) => c.completedAt).reduce((x, y) => x.isAfter(y) ? x : y);
      db.userAreaStamps.put(
        UserAreaStamp(
          userId: rohan,
          areaId: a.id,
          tier: StampTier.values.byName(tier.name),
          goldAt: tier == Tier.gold ? last : null,
          seenCelebration: true,
        ),
      );
    }
  }

  Profile _profile(
    String key,
    String name,
    String username,
    String citySlug, {
    String? phone,
    List<String> interests = const <String>[],
    int daysAgo = 300,
    String? about,
  }) {
    final p = Profile(
      id: SeedIds.user(key),
      fullName: name,
      username: username,
      phoneE164: phone,
      email: '${username.replaceAll('.', '')}@example.com',
      about: about,
      homeCityId: SeedIds.city(citySlug),
      interests: interests,
      referralCode:
          '${name.split(' ').first.toUpperCase()}${100 + (key.hashCode % 900).abs()}',
      createdAt: now.subtract(Duration(days: daysAgo)),
      updatedAt: now.subtract(Duration(days: daysAgo ~/ 2)),
    );
    _profiles[key] = p;
    db.profiles.put(p);
    db.userRoles.put(
      UserRole(userId: p.id, role: AppRole.customer, grantedAt: p.createdAt),
    );
    db.notificationPreferences.put(NotificationPreference(userId: p.id));
    for (final k in <String>['personalised_recs', 'analytics', 'marketing']) {
      db.consents.put(
        Consent(
          userId: p.id,
          key: k,
          granted: k != 'marketing',
          updatedAt: p.createdAt,
        ),
      );
    }
    return p;
  }

  void _people() {
    var n = 0;
    for (final u in _users) {
      n++;
      final phone = switch (u.key) {
        'rohan' => SeedIds.rohanPhone,
        'kabir' => SeedIds.kabirPhone,
        _ => _phone(n),
      };
      _profile(
        u.key,
        u.name,
        u.username,
        u.city,
        phone: phone,
        interests: u.interests,
        daysAgo: u.daysAgo,
      );
      if (u.key != 'rohan' && u.key != 'kabir') _fillerPool.add(u.key);
    }
    // Rohan's details.
    final rohan = _profiles['rohan']!.copyWith(
      referralCode: 'ROHAN200',
      about: 'Product designer. Weekend trekker, weekday chai snob.',
      email: 'rohan.mehta@example.com',
    );
    _profiles['rohan'] = rohan;
    db.profiles.put(rohan);
    // Kabir: brand new, not set up yet beyond the basics.
    db.profiles.put(
      _profiles['kabir']!.copyWith(
        referralCode: 'KABIR150',
        email: null,
        homeCityId: SeedIds.mumbai,
      ),
    );

    // Staff.
    final asha = _profile(
      'asha',
      'Asha Menon',
      'asha.ops',
      'mumbai',
      phone: SeedIds.ashaPhone,
      daysAgo: 700,
    );
    for (final role in <AppRole>[AppRole.admin, AppRole.adminFinance]) {
      db.userRoles.put(
        UserRole(userId: asha.id, role: role, grantedAt: asha.createdAt),
      );
    }
    final priya = _profile(
      'priya',
      'Priya Nair',
      'priya.support',
      'mumbai',
      phone: _phone(90),
      daysAgo: 500,
    );
    db.userRoles.put(
      UserRole(
        userId: priya.id,
        role: AppRole.support,
        grantedAt: priya.createdAt,
      ),
    );

    // Rohan's extras.
    final rohanId = SeedIds.rohan;
    db.paymentMethods.putAll(<PaymentMethod>[
      PaymentMethod(
        id: Ids.seed('pm:rohan:upi'),
        userId: rohanId,
        type: PaymentMethodType.upiId,
        label: 'rohan.m@okhdfcbank',
        gatewayToken: 'tok_mock_upi_rohan',
        upiHandle: 'rohan.m@okhdfcbank',
        isDefault: true,
        createdAt: now.subtract(const Duration(days: 200)),
      ),
      PaymentMethod(
        id: Ids.seed('pm:rohan:card'),
        userId: rohanId,
        type: PaymentMethodType.card,
        label: 'HDFC Visa',
        gatewayToken: 'tok_mock_card_rohan4242',
        cardBrand: 'Visa',
        cardLast4: '4242',
        cardExpiry: '08/29',
        createdAt: now.subtract(const Duration(days: 150)),
      ),
    ]);
    db.emergencyContacts.put(
      EmergencyContact(
        id: Ids.seed('ec:rohan:1'),
        userId: rohanId,
        name: 'Sunita Mehta',
        phoneE164: '+919820011111',
        relation: 'Mother',
        shareTripPlans: true,
        createdAt: now.subtract(const Duration(days: 300)),
      ),
    );
    db.devices.put(
      Device(
        id: Ids.seed('device:rohan'),
        userId: rohanId,
        platform: 'android',
        pushToken: 'mock_push_rohan',
        appVersion: '1.0.0',
        lastSeenAt: now,
      ),
    );
  }

  // ======================================================================
  // Hosts, categories, experiences

  void _hostsAndCategories() {
    var order = 0;
    for (final c in categorySeeds) {
      db.categories.put(
        ExperienceCategory(
          id: c.id,
          name: c.name,
          icon: c.id,
          minPricePaise: Money.rupees(c.minPriceRupees),
          sortOrder: order++,
        ),
      );
    }
    var n = 40;
    for (final h in hostSeeds) {
      n++;
      final p = _profile(
        h.key,
        h.name,
        h.name.toLowerCase().replaceAll(' ', '.'),
        h.city,
        phone: h.key == 'ravi' ? SeedIds.raviPhone : _phone(n),
        daysAgo: h.daysSinceJoined,
        about: h.bio,
      );
      db.userRoles.put(
        UserRole(userId: p.id, role: AppRole.host, grantedAt: p.createdAt),
      );
      final host = Host(
        id: SeedIds.host(h.key),
        userId: p.id,
        displayName: h.displayName,
        bio: h.bio,
        cityId: SeedIds.city(h.city),
        isStarHost: h.star,
        starHostSince: h.star ? now.subtract(const Duration(days: 200)) : null,
        ratingAvg: h.rating,
        ratingCount: h.ratingCount,
        responseMinutesAvg: h.responseMinutes,
        cancellationRateBps: h.cancellationBps,
        guestsHosted: h.guests,
        payoutAccountRef: h.onboarding ? null : 'acc_mock_${h.key}',
        payoutStatus: h.onboarding
            ? HostPayoutStatus.notStarted
            : HostPayoutStatus.active,
        onboardingSteps: h.onboarding
            ? <String, bool>{
                'account': true,
                'id': true,
                'payout': false,
                'first_listing': false,
                'trial_visit': false,
              }
            : <String, bool>{
                'account': true,
                'id': true,
                'payout': true,
                'first_listing': true,
                'trial_visit': true,
                'go_live': true,
              },
        createdAt: p.createdAt,
      );
      _hosts[h.key] = host;
      db.hosts.put(host);
      db.starHostProgress.put(
        StarHostProgress(
          hostId: host.id,
          ratingAvg: h.rating,
          cancellationRateBps: h.cancellationBps,
          replyMinutesAvg: h.responseMinutes,
          guestsHosted: h.guests,
          updatedAt: now.subtract(const Duration(hours: 3)),
        ),
      );
      db.hostApplications.put(
        HostApplication(
          id: Ids.seed('app:${h.key}'),
          userId: p.id,
          businessName: h.displayName,
          cityId: SeedIds.city(h.city),
          categories: const <String>['walks'],
          about: h.bio,
          yearsRunning: h.onboarding ? 1 : 5,
          status: HostApplicationStatus.approved,
          decidedBy: SeedIds.asha,
          decidedAt: p.createdAt,
          createdAt: p.createdAt.subtract(const Duration(days: 7)),
        ),
      );
    }
    // Two pending applications.
    db.hostApplications.putAll(<HostApplication>[
      HostApplication(
        id: Ids.seed('app:meera'),
        userId: SeedIds.user('meera'),
        businessName: 'Bombay Bicycle Club rides',
        cityId: SeedIds.mumbai,
        categories: const <String>['walks', 'wellness'],
        yearsRunning: 3,
        instagramUrl: 'https://instagram.com/bombaybicycleclubrides',
        about:
            'Sunday-morning heritage rides through South Bombay on vintage cycles, with breakfast at an Irani cafe. 3 years of community rides, 1,200+ riders.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      HostApplication(
        id: Ids.seed('app:dev'),
        userId: SeedIds.user('dev'),
        businessName: 'Dilli by Night',
        cityId: SeedIds.city('delhi'),
        categories: const <String>['food', 'walks'],
        yearsRunning: 2,
        websiteUrl: 'https://dillibynight.example.com',
        about:
            'Late-night food walks through Jama Masjid and Nizamuddin after the crowds leave.',
        status: HostApplicationStatus.trialScheduled,
        trialVisitAt: at(4, 20),
        adminNote:
            'Strong references. Trial visit booked with Ayesha as shadow.',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }

  ExperienceStatus _status(String s) => switch (s) {
        'live' => ExperienceStatus.live,
        'in_review_new' || 'in_review_big_edit' => ExperienceStatus.inReview,
        'changes_requested' => ExperienceStatus.changesRequested,
        'draft' => ExperienceStatus.draft,
        'paused' => ExperienceStatus.paused,
        'rejected' => ExperienceStatus.rejected,
        _ => ExperienceStatus.live,
      };

  void _experiences() {
    for (final s in experienceSeeds) {
      _experience(s, _r);
    }
  }

  /// Enough Mumbai listings to scroll past one page of 20. Added last, with
  /// their own random numbers, so the rest of the demo stays as it was.
  void _moreMumbai() {
    final r = Random(4);
    for (final s in moreMumbaiSeeds) {
      _experience(s, r, daysAgo: s.ratingCount == 0 ? 6 : 400);
      _sessions(s);
    }
  }

  /// One listing per status for the My listings screen.
  void _ravisListings() {
    final r = Random(5);
    for (final s in hostDemoSeeds) {
      _experience(s, r);
      _sessions(s);
    }
    final paused = _exp['diwali-lantern-walk']!;
    db.experiences.put(
      paused.copyWith(updatedAt: fromIst(_today.year, 11, 5, 10)),
    );
    final evening = _exp['koli-village-evening-walk']!;
    db.listingReviews.put(
      ListingReview(
        id: Ids.seed('lr:evening'),
        experienceId: evening.id,
        versionId: Ids.seed('version:${evening.slug}:1'),
        level: ReviewLevel.quick,
        status: ListingReviewStatus.changesRequested,
        requestedChanges: const <Map<String, dynamic>>[
          <String, dynamic>{
            'field': 'photos',
            'note': 'Please add a photo of the meeting point.',
          },
          <String, dynamic>{
            'field': 'rain_plan',
            'note': 'Say what happens if it rains.',
          },
        ],
        reviewerId: SeedIds.asha,
        decidedAt: now.subtract(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(days: 2)),
      ),
    );
  }

  void _experience(ExperienceSeed s, Random r, {int daysAgo = 400}) {
    {
      final city = citySeeds.firstWhere((c) => c.slug == s.city);
      final id = SeedIds.experience(s.slug);
      final created = now.subtract(
        Duration(
          days: s.status == 'draft'
              ? 2
              : (s.status == 'in_review_new' ? 1 : daysAgo),
        ),
      );
      final jitterLat = (r.nextDouble() - 0.5) * 0.02;
      final jitterLng = (r.nextDouble() - 0.5) * 0.02;
      var e = Experience(
        id: id,
        hostId: SeedIds.host(s.host),
        cityId: SeedIds.city(s.city),
        neighbourhoodId: s.neighbourhood == null
            ? null
            : _neighbourhoodIds['${s.city}|${s.neighbourhood}'],
        categoryId: s.category,
        title: s.title,
        slug: s.slug,
        summary: s.summary,
        description: s.description,
        inclusions: s.inclusions,
        whatToBring: s.bring,
        tags: s.tags,
        durationMinutes: s.durationMinutes,
        difficulty: DifficultyLevel.values.firstWhere(
          (d) => d.dbValue == s.difficulty,
        ),
        minAge: s.minAge,
        maxGroupSize: s.maxGroup,
        pricePaise: Money.rupees(s.priceRupees),
        meetingPointName: s.meetingPoint,
        meetingLat: s.at?.lat ?? city.lat + s.latOffset + jitterLat,
        meetingLng: s.at?.lng ?? city.lng + s.lngOffset + jitterLng,
        cancellationHours: s.cancellationHours,
        allowCancellation: s.allowCancellation,
        allowDateChange: s.allowDateChange,
        safetyNotes: s.safety,
        soloSafetyNotes: s.soloSafety,
        rainPlan: s.rain,
        draftStep: s.draftStep,
        beginnerFriendly: s.beginner,
        goodForSolo: s.solo,
        isMystery: s.mystery,
        status: _status(s.status),
        ratingAvg: s.rating,
        ratingCount: s.ratingCount,
        createdAt: created,
        updatedAt: created,
      );
      // Version 1 (live for everything that has been approved before).
      final v1Id = Ids.seed('version:${s.slug}:1');
      final hasLiveVersion = s.status == 'live' ||
          s.status == 'in_review_big_edit' ||
          s.status == 'paused';
      db.experienceVersions.put(
        ExperienceVersion(
          id: v1Id,
          experienceId: id,
          version: 1,
          snapshot: e.toJson(),
          changeKind: ChangeKind.isNew.dbValue,
          createdAt: created,
        ),
      );
      if (hasLiveVersion) e = e.copyWith(liveVersionId: v1Id);
      if (s.status == 'in_review_big_edit') {
        // The edit moves the meeting point and makes it a night trek.
        final edited = e.copyWith(
          title: 'Sinhagad night trek',
          meetingPointName: 'Kalyan Darwaja trailhead, Sinhagad Ghat road',
          description:
              '${e.description} New: we now start at midnight for a full night trek, with a river crossing at the base in monsoon.',
          updatedAt: now.subtract(const Duration(hours: 9)),
        );
        db.experienceVersions.put(
          ExperienceVersion(
            id: Ids.seed('version:${s.slug}:2'),
            experienceId: id,
            version: 2,
            snapshot: edited.copyWith(liveVersionId: v1Id).toJson(),
            changeKind: ChangeKind.bigEdit.dbValue,
            createdAt: now.subtract(const Duration(hours: 9)),
          ),
        );
        e = edited;
      }
      _exp[s.slug] = e;
      _expSeed[s.slug] = s;
      db.experiences.put(e);
      for (int i = 0; i < s.photos; i++) {
        db.experiencePhotos.put(
          ExperiencePhoto(
            id: Ids.seed('photo:${s.slug}:$i'),
            experienceId: id,
            url: i == 0
                ? (_locationCoverFor(s) ??
                    'assets/images/experiences/${s.slug}.jpg')
                : 'assets/images/experiences/${s.slug}-${i + 1}.jpg',
            sortOrder: i,
            alt: i == 0 ? s.title : '${s.title}, photo ${i + 1}',
          ),
        );
      }
      // Price history: constant for 45 days, except Dharavi (raised 20 days ago).
      if (s.slug == 'dharavi-makers-tour') {
        db.priceHistory.putAll(<PriceHistory>[
          PriceHistory(
            id: Ids.seed('ph:${s.slug}:0'),
            experienceId: id,
            pricePaise: Money.rupees(899),
            effectiveFrom: now.subtract(const Duration(days: 200)),
          ),
          PriceHistory(
            id: Ids.seed('ph:${s.slug}:1'),
            experienceId: id,
            pricePaise: e.pricePaise,
            effectiveFrom: now.subtract(const Duration(days: 20)),
          ),
        ]);
      } else {
        db.priceHistory.put(
          PriceHistory(
            id: Ids.seed('ph:${s.slug}:0'),
            experienceId: id,
            pricePaise: e.pricePaise,
            effectiveFrom: now.subtract(const Duration(days: 200)),
          ),
        );
      }
    }
  }

  // ======================================================================
  // Money rules

  void _commission() {
    final asha = SeedIds.asha;
    CommissionRule rule(
      String key,
      CommissionScope scope,
      int bps,
      int version,
      DateTime from,
      DateTime? to, {
      String? category,
      String? host,
      String? reason,
    }) =>
        CommissionRule(
          id: Ids.seed('rule:$key'),
          scope: scope,
          categoryId: category,
          hostId: host,
          rateBps: bps,
          reason: reason,
          version: version,
          effectiveFrom: from,
          effectiveTo: to,
          createdBy: asha,
          createdAt: from.subtract(const Duration(days: 31)),
        );
    final d400 = now.subtract(const Duration(days: 400));
    final d180 = now.subtract(const Duration(days: 180));
    final d90 = now.subtract(const Duration(days: 90));
    final p30 = at(30, 0);
    final rules = <CommissionRule>[
      rule(
        'default:1',
        CommissionScope.standard,
        1500,
        1,
        d400,
        d180,
        reason: 'Launch rate',
      ),
      rule(
        'default:2',
        CommissionScope.standard,
        1700,
        2,
        d180,
        d90,
        reason: 'Year-one pricing',
      ),
      rule(
        'default:3',
        CommissionScope.standard,
        1800,
        3,
        d90,
        p30,
        reason: 'Standard rate',
      ),
      rule(
        'default:4',
        CommissionScope.standard,
        1900,
        4,
        p30,
        null,
        reason: 'Covers payment gateway fees we now absorb',
      ),
      rule(
        'star:1',
        CommissionScope.starHost,
        1500,
        1,
        d400,
        null,
        reason: 'Star Host reward',
      ),
      rule(
        'cat:treks:1',
        CommissionScope.category,
        1500,
        1,
        d400,
        null,
        category: 'treks',
        reason: 'Higher safety costs for treks',
      ),
      rule(
        'cat:workshops:1',
        CommissionScope.category,
        2000,
        1,
        d400,
        null,
        category: 'workshops',
        reason: 'Materials handled by platform partners',
      ),
      rule(
        'host:omkar:1',
        CommissionScope.host,
        1000,
        1,
        now.subtract(const Duration(days: 100)),
        at(60, 0),
        host: SeedIds.host('omkar'),
        reason: 'Launch offer for new Pune hosts',
      ),
    ];
    db.commissionRules.putAll(rules);
    final increase = rules.firstWhere(
      (r) => r.version == 4 && r.scope == CommissionScope.standard,
    );
    for (final h in _hosts.values) {
      db.commissionNotices.put(
        CommissionNotice(
          id: Ids.seed('notice:${h.id}'),
          ruleId: increase.id,
          hostId: h.id,
          oldRateBps: 1800,
          newRateBps: 1900,
          effectiveFrom: increase.effectiveFrom,
          notifiedAt: now.subtract(const Duration(days: 1)),
        ),
      );
    }
  }

  void _promos() {
    PromoCode promo(
      String code,
      String title,
      PromoType type, {
      int? percent,
      int? capRupees,
      int? amountRupees,
      int minOrderRupees = 0,
      int minGuests = 1,
      bool firstOnly = false,
      String? city,
      String? category,
      int perUser = 1,
      int? total,
      int used = 0,
      FundedBy fundedBy = FundedBy.platform,
      int? budgetRupees,
      required DateTime from,
      required DateTime to,
      String? description,
    }) =>
        PromoCode(
          id: SeedIds.promo(code),
          code: code,
          title: title,
          description: description,
          type: type,
          percentOff: percent,
          maxDiscountPaise: capRupees == null ? null : Money.rupees(capRupees),
          amountOffPaise:
              amountRupees == null ? null : Money.rupees(amountRupees),
          minOrderPaise: Money.rupees(minOrderRupees),
          minGuests: minGuests,
          firstBookingOnly: firstOnly,
          cityId: city == null ? null : SeedIds.city(city),
          categoryId: category,
          perUserLimit: perUser,
          totalLimit: total,
          usedCount: used,
          fundedBy: fundedBy,
          budgetPaise: budgetRupees == null ? null : Money.rupees(budgetRupees),
          startsAt: from,
          endsAt: to,
        );
    db.promoCodes.putAll(<PromoCode>[
      promo(
        'MONSOON20',
        '20% off a Mumbai experience',
        PromoType.percent,
        percent: 20,
        capRupees: 750,
        city: 'mumbai',
        perUser: 3,
        used: 412,
        budgetRupees: 500000,
        from: now.subtract(const Duration(days: 150)),
        to: at(60, 23, 59),
        description:
            'Up to ₹750 off any Mumbai experience. Not valid with deals.',
      ),
      promo(
        'WELCOME150',
        '₹150 off your first booking',
        PromoType.fixed,
        amountRupees: 150,
        minOrderRupees: 500,
        firstOnly: true,
        used: 3120,
        from: now.subtract(const Duration(days: 365)),
        to: at(365, 0),
        description: 'For your first Elsewhrr booking of ₹500 or more.',
      ),
      promo(
        'GROUP4',
        '10% off groups of 4+',
        PromoType.percent,
        percent: 10,
        capRupees: 400,
        minGuests: 4,
        perUser: 5,
        used: 860,
        from: now.subtract(const Duration(days: 120)),
        to: at(90, 0),
        description:
            'Bring the gang: 10% off (up to ₹400) when you book 4 or more seats.',
      ),
      promo(
        'POTTERY100',
        '₹100 off workshops by Studio Mitti',
        PromoType.fixed,
        amountRupees: 100,
        category: 'workshops',
        fundedBy: FundedBy.host,
        used: 75,
        perUser: 2,
        from: now.subtract(const Duration(days: 30)),
        to: at(30, 0),
        description: 'Host-funded: ₹100 off any workshop.',
      ),
      promo(
        'DIWALI25',
        '25% off for Diwali',
        PromoType.percent,
        percent: 25,
        capRupees: 500,
        used: 2210,
        from: now.subtract(const Duration(days: 75)),
        to: now.subtract(const Duration(days: 45)),
        description: 'Festive offer (ended).',
      ),
      promo(
        'FIRST50',
        '₹50 off, first 500 users',
        PromoType.fixed,
        amountRupees: 50,
        total: 500,
        used: 500,
        from: now.subtract(const Duration(days: 60)),
        to: at(30, 0),
        description: 'Launch offer, fully claimed.',
      ),
    ]);
  }

  // ======================================================================
  // Slots and deals

  bool _visible(ExperienceSeed s) =>
      s.status == 'live' || s.status == 'in_review_big_edit';

  void _slots() {
    experienceSeeds.forEach(_sessions);
    // Deal targets need a session in the next 72 h.
    for (final slug in <String>[
      'pottery-wheel-bandra',
      'stargazing-camp-karjat',
      'kayaking-powai-lake',
      'old-delhi-food-walk',
      'chorao-mangrove-kayaking',
    ]) {
      _ensureSoonSlot(slug);
    }
  }

  void _sessions(ExperienceSeed s) {
    {
      final e = _exp[s.slug]!;
      final list = <Slot>[];
      if (s.slug == 'new-years-eve-camping-pawna') {
        final start = _nextNewYearsEve();
        list.add(_makeSlot(e, start, s.maxGroup, repeat: null));
      } else if (_visible(s) || s.status == 'paused') {
        final from = s.status == 'paused' ? -60 : -60;
        final to = s.status == 'paused' ? -1 : 20;
        for (int d = from; d <= to; d++) {
          final date = _today.add(Duration(days: d));
          if (!s.pattern.daily && !s.pattern.weekdays.contains(date.weekday))
            continue;
          for (final (h, m) in s.pattern.times) {
            final start = at(d, h, m);
            final weekdayCode = const <String>[
              'MON',
              'TUE',
              'WED',
              'THU',
              'FRI',
              'SAT',
              'SUN',
            ][date.weekday - 1];
            list.add(
              _makeSlot(
                e,
                start,
                s.pattern.capacity ?? s.maxGroup,
                repeat: s.pattern.daily ? 'daily' : 'weekly:$weekdayCode',
              ),
            );
          }
        }
      }
      _slotsByExp[s.slug] = list;
    }
  }

  Slot _makeSlot(Experience e, DateTime start, int capacity, {String? repeat}) {
    final past = start.isBefore(now);
    final slot = Slot(
      id: Ids.seed('slot:${e.slug}:${start.toIso8601String()}'),
      experienceId: e.id,
      startsAt: start,
      endsAt: start.add(Duration(minutes: e.durationMinutes)),
      capacity: capacity,
      status: past ? SlotStatus.completed : SlotStatus.open,
      repeatRule: repeat,
      createdAt: start.subtract(const Duration(days: 30)),
    );
    db.slots.put(slot);
    return slot;
  }

  Slot _ensureSoonSlot(String slug) {
    final list = _slotsByExp[slug]!;
    final existing = list
        .where(
          (s) =>
              s.startsAt.isAfter(now.add(const Duration(hours: 6))) &&
              s.startsAt.isBefore(now.add(const Duration(hours: 60))),
        )
        .toList();
    if (existing.isNotEmpty) return existing.first;
    final seed = _expSeed[slug]!;
    final (h, m) = seed.pattern.times.first;
    var start = at(1, h, m);
    if (!start.isAfter(now.add(const Duration(hours: 6)))) start = at(2, h, m);
    final slot = _makeSlot(
      _exp[slug]!,
      start,
      seed.pattern.capacity ?? seed.maxGroup,
      repeat: null,
    );
    list.add(slot);
    list.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return slot;
  }

  Slot _slotAt(String slug, DateTime start) {
    final list = _slotsByExp[slug]!;
    for (final s in list) {
      if (s.startsAt == start) return s;
    }
    final e = _exp[slug]!;
    final slot = _makeSlot(e, start, _expSeed[slug]!.maxGroup);
    list.add(slot);
    return slot;
  }

  /// Tomorrow 6:00 am Koli walk slot.
  Slot get _koliTomorrow => _slotAt('koli-village-sunrise-walk', at(1, 6));

  final Map<String, SlotDiscount> _dealBySlot = <String, SlotDiscount>{};

  void _deals() {
    void deal(Slot slot, int pct, String hostKey) {
      final e = db.experiences.require(slot.experienceId);
      final reference = e.pricePaise;
      final price = Money.floorToRupee(reference * (100 - pct) ~/ 100);
      final d = SlotDiscount(
        id: Ids.seed('deal:${slot.id}'),
        slotId: slot.id,
        percentOff: pct,
        referencePricePaise: reference,
        dealPricePaise: price,
        startsAt: now.subtract(Duration(hours: 2 + _r.nextInt(10))),
        endsAt: slot.startsAt,
        createdBy: _hosts[hostKey]!.userId,
      );
      _dealBySlot[slot.id] = d;
      db.slotDiscounts.put(d);
    }

    deal(_koliTomorrow, 30, 'ravi');
    deal(_ensureSoonSlot('pottery-wheel-bandra'), 20, 'anaya');
    deal(_ensureSoonSlot('stargazing-camp-karjat'), 20, 'mahesh');
    deal(_ensureSoonSlot('kayaking-powai-lake'), 20, 'kavya');
    deal(_ensureSoonSlot('old-delhi-food-walk'), 15, 'ayesha');
    deal(_ensureSoonSlot('chorao-mangrove-kayaking'), 25, 'maria');
  }

  // ======================================================================
  // Gamification definitions

  void _gamificationDefs() {
    const levels = <(int, String, int)>[
      (1, 'Newbie', 0),
      (2, 'Wanderer', 300),
      (3, 'Explorer', 900),
      (4, 'Local Legend', 2000),
      (5, 'City Insider', 4000),
    ];
    for (final (id, name, xp) in levels) {
      db.levels.put(Level(id: id, name: name, minXp: xp));
    }
    const perks = <int, List<(String, String)>>{
      1: <(String, String)>[
        ('Welcome credit', '₹150 off your first booking with WELCOME150'),
      ],
      2: <(String, String)>[
        (
          'Early deal alerts',
          'Hear about last-minute deals 1 hour before everyone else',
        ),
      ],
      3: <(String, String)>[
        ('Free date swaps', 'Change dates for free up to 12 hours before'),
        ('Explorer badge frame', 'A blue frame on your profile'),
      ],
      4: <(String, String)>[
        ('Host meetups', 'Invites to quarterly host and guest meetups'),
      ],
      5: <(String, String)>[
        ('Insider previews', 'Try new experiences before they go live'),
        ('Birthday credit', '₹500 credit on your birthday'),
      ],
    };
    for (final e in perks.entries) {
      for (int i = 0; i < e.value.length; i++) {
        db.levelPerks.put(
          LevelPerk(
            id: Ids.seed('perk:${e.key}:$i'),
            levelId: e.key,
            title: e.value[i].$1,
            description: e.value[i].$2,
          ),
        );
      }
    }
    for (final e in triviaSeeds.entries) {
      for (int i = 0; i < e.value.length; i++) {
        final t = e.value[i];
        db.triviaQuestions.put(
          TriviaQuestion(
            id: Ids.seed('trivia:${e.key}:$i'),
            experienceId: SeedIds.experience(e.key),
            question: t.question,
            options: _shuffleOptions(t.options, t.correct, '${e.key}$i').$1,
            correctIndex: _shuffleOptions(
              t.options,
              t.correct,
              '${e.key}$i',
            ).$2,
            explanation: t.explanation,
          ),
        );
      }
    }
  }

  (List<String>, int) _shuffleOptions(
    List<String> options,
    int correct,
    String seed,
  ) {
    final r = Random(seed.hashCode);
    final idx = List<int>.generate(options.length, (i) => i)..shuffle(r);
    return (<String>[for (final i in idx) options[i]], idx.indexOf(correct));
  }

  // ======================================================================
  // Bookings

  ResolvedCommission _commissionFor(Experience e, bool isDeal, DateTime at) {
    final host = db.hosts.require(e.hostId);
    return CommissionResolver.resolve(
      rules: db.commissionRules.all,
      hostId: host.id,
      isStarHost: host.isStarHost,
      categoryId: e.categoryId,
      isDeal: isDeal,
      at: at,
    )!;
  }

  /// Creates a booking with guests, payments/shares, redemption and payout.
  Booking _book({
    required String userKey,
    required Slot slot,
    required List<String> guestNames,
    required DateTime createdAt,
    String? promoCode,
    List<(String name, String? userKey, bool paid)> friends = const <(
      String,
      String?,
      bool
    )>[],
    BookingStatus? status,
    bool checkIn = true,
    DateTime? holdExpiresAt,
    int creditsUsed = 0,
    Map<int, String> notes = const <int, String>{},
    List<String?> guestUserKeys = const <String?>[],
  }) {
    final e = db.experiences.require(slot.experienceId);
    final deal = _dealBySlot[slot.id];
    final isDeal = PricingEngine.dealActive(deal, createdAt);
    final commission = _commissionFor(e, isDeal, createdAt);
    PromoCheck? promoCheck;
    PromoCode? promo;
    if (promoCode != null) {
      promo = db.promoCodes.require(SeedIds.promo(promoCode));
      promoCheck = PromoCheck.ok(
        PromoValidator.discountFor(promo, e.pricePaise * guestNames.length),
        promo.fundedBy,
      );
    }
    final quote = PricingEngine.quote(
      PricingInput(
        experiencePricePaise: e.pricePaise,
        guests: guestNames.length,
        at: createdAt,
        deal: deal,
        promo: promoCheck,
        payers: 1 + friends.length,
        organiserCreditsAvailablePaise: creditsUsed,
        useCredits: creditsUsed > 0,
        commission: commission,
      ),
    );
    final past = slot.startsAt.isBefore(now);
    final allPaid = friends.every((f) => f.$3);
    final st = status ??
        (past
            ? BookingStatus.completed
            : (allPaid
                ? BookingStatus.confirmed
                : BookingStatus.awaitingFriends));
    final id = Ids.seed('booking:${slot.id}:$userKey:${_bookingSeq + 1}');
    final booking = Booking(
      id: id,
      code: _code(),
      userId: SeedIds.user(userKey),
      slotId: slot.id,
      experienceId: e.id,
      hostId: e.hostId,
      guests: guestNames.length,
      seatPricePaise: quote.seatPricePaise,
      isDeal: quote.isDeal,
      subtotalPaise: quote.subtotalPaise,
      promoCodeId: promo?.id,
      promoDiscountPaise: quote.promoDiscountPaise,
      promoFundedBy: quote.promoFundedBy,
      totalPaise: quote.totalPaise,
      creditsUsedPaise: quote.creditsUsedPaise,
      commissionBasePaise: quote.commissionBasePaise,
      commissionRateBps: quote.commissionRateBps,
      commissionRule: quote.commissionScope,
      commissionVersionId: quote.commissionRuleId,
      commissionPaise: quote.commissionPaise,
      hostSharePaise: quote.hostSharePaise,
      cancellationHours: e.cancellationHours,
      allowCancellation: e.allowCancellation,
      allowDateChange: e.allowDateChange,
      isSplit: quote.isSplit,
      holdExpiresAt: holdExpiresAt,
      status: st,
      cancelledAt: st == BookingStatus.cancelledByUser
          ? createdAt.add(const Duration(days: 2))
          : null,
      cancelReason:
          st == BookingStatus.cancelledByUser ? 'Plans changed' : null,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    db.bookings.put(booking);

    // Guests.
    for (int i = 0; i < guestNames.length; i++) {
      final checked = st == BookingStatus.completed && checkIn;
      final guestUser = i == 0
          ? userKey
          : (i < guestUserKeys.length ? guestUserKeys[i] : null);
      db.bookingGuests.put(
        BookingGuest(
          id: Ids.seed('guest:$id:$i'),
          bookingId: id,
          userId: guestUser == null ? null : SeedIds.user(guestUser),
          name: guestNames[i],
          isOrganiser: i == 0,
          note: notes[i],
          status: st == BookingStatus.cancelledByUser
              ? GuestStatus.cancelled
              : (checked
                  ? GuestStatus.checkedIn
                  : (st == BookingStatus.completed
                      ? GuestStatus.noShow
                      : GuestStatus.booked)),
          checkedInAt:
              checked ? slot.startsAt.add(Duration(minutes: 5 + i)) : null,
          qrToken:
              'qr_${sha1.convert(utf8.encode('$id:$i')).toString().substring(0, 20)}',
        ),
      );
    }

    // Payments / shares.
    String method() =>
        _pick(<String>['upi_app', 'upi_app', 'card', 'upi_id', 'netbanking']);
    PaymentMethodType methodType(String m) =>
        PaymentMethodType.values.firstWhere((t) => t.dbValue == m);
    if (quote.isSplit) {
      final shares = quote.shares;
      final payers = <(String, String?, bool)>[
        (guestNames.first, userKey, true),
        ...friends,
      ];
      for (int i = 0; i < payers.length; i++) {
        final (name, uk, paid) = payers[i];
        final shareId = Ids.seed('share:$id:$i');
        final credits = i == 0 ? quote.creditsUsedPaise : 0;
        db.paymentShares.put(
          PaymentShare(
            id: shareId,
            bookingId: id,
            payerUserId: uk == null ? null : SeedIds.user(uk),
            payerName: name,
            amountPaise: shares[i],
            creditsUsedPaise: credits,
            status: paid ? ShareStatus.paid : ShareStatus.pending,
            paymentLinkUrl: i == 0
                ? null
                : 'https://elsewhrr.com/pay/${Ids.seed('link:$shareId').substring(0, 13)}',
            paidAt: paid ? createdAt.add(Duration(minutes: 3 + i * 17)) : null,
            reminderSentAt:
                !paid ? createdAt.add(const Duration(hours: 1)) : null,
          ),
        );
        if (paid && shares[i] - credits > 0) {
          db.payments.put(
            Payment(
              id: Ids.seed('payment:$shareId'),
              bookingId: id,
              shareId: shareId,
              gatewayOrderId: 'order_mock_${shareId.substring(0, 12)}',
              gatewayPaymentId: 'pay_mock_${shareId.substring(24)}',
              method: methodType(method()),
              amountPaise: shares[i] - credits,
              status: PaymentStatus.captured,
              createdAt: createdAt.add(Duration(minutes: 2 + i * 17)),
              capturedAt: createdAt.add(Duration(minutes: 3 + i * 17)),
            ),
          );
        }
      }
    } else if (quote.organiserCashPaise > 0) {
      db.payments.put(
        Payment(
          id: Ids.seed('payment:$id'),
          bookingId: id,
          gatewayOrderId: 'order_mock_${id.substring(0, 12)}',
          gatewayPaymentId: 'pay_mock_${id.substring(24)}',
          method: methodType(method()),
          amountPaise: quote.organiserCashPaise,
          status: st == BookingStatus.cancelledByUser
              ? PaymentStatus.refunded
              : PaymentStatus.captured,
          createdAt: createdAt.subtract(const Duration(minutes: 1)),
          capturedAt: createdAt,
        ),
      );
    }
    if (quote.creditsUsedPaise > 0) {
      db.creditLedger.put(
        CreditLedger(
          id: Ids.seed('credit:use:$id'),
          userId: SeedIds.user(userKey),
          amountPaise: -quote.creditsUsedPaise,
          reason: CreditReason.bookingUse,
          bookingId: id,
          note: 'Used on ${e.title}',
          createdAt: createdAt,
        ),
      );
    }
    if (promo != null) {
      db.promoRedemptions.put(
        PromoRedemption(
          id: Ids.seed('redeem:$id'),
          promoCodeId: promo.id,
          userId: SeedIds.user(userKey),
          bookingId: id,
          discountPaise: quote.promoDiscountPaise,
          createdAt: createdAt,
        ),
      );
    }

    // Seats and payouts.
    if (st != BookingStatus.cancelledByUser) {
      final s = db.slots.require(slot.id);
      final held = st == BookingStatus.awaitingFriends;
      db.slots.put(
        s.copyWith(
          seatsBooked: s.seatsBooked + (held ? 0 : guestNames.length),
          seatsHeld: s.seatsHeld + (held ? guestNames.length : 0),
        ),
      );
      final release = PayoutSchedule.releaseAt(slot.endsAt);
      final completed = st == BookingStatus.completed;
      db.payouts.put(
        Payout(
          id: Ids.seed('payout:$id'),
          hostId: e.hostId,
          bookingId: id,
          amountPaise: quote.hostSharePaise,
          status: completed
              ? (release.isBefore(now)
                  ? PayoutStatus.paid
                  : PayoutStatus.scheduled)
              : PayoutStatus.onHold,
          releaseAt: release,
          gatewayTransferId: completed && release.isBefore(now)
              ? 'trf_mock_${id.substring(0, 10)}'
              : null,
          paidAt: completed && release.isBefore(now) ? release : null,
        ),
      );
    }
    return booking;
  }

  final List<(Booking, String)> _rohanCompleted = <(Booking, String)>[];

  void _rohanWorld() {
    // ---- Upcoming: Koli walk tomorrow 6 am, 4 guests split, MONSOON20.
    final koli = _koliTomorrow;
    final hold = koli.startsAt.subtract(const Duration(hours: 2));
    _book(
      userKey: 'rohan',
      slot: koli,
      guestNames: const <String>[
        'Rohan Mehta',
        'Aditi Rao',
        'Sahil Khan',
        'Neha Iyer',
      ],
      guestUserKeys: const <String?>['rohan', 'aditi', 'sahil', 'neha'],
      createdAt: now.subtract(const Duration(days: 3)),
      promoCode: 'MONSOON20',
      friends: const <(String, String?, bool)>[
        ('Aditi Rao', 'aditi', true),
        ('Sahil Khan', 'sahil', false),
        ('Neha Iyer', 'neha', false),
      ],
      holdExpiresAt: hold.isAfter(now.add(const Duration(hours: 3)))
          ? hold
          : now.add(const Duration(hours: 3)),
      notes: const <int, String>{
        0: 'Bringing a camera. Happy to help anyone with photos!',
      },
    );
    // Other guests on the same slot (3 seats → 5 left of 12).
    _book(
      userKey: 'arjun',
      slot: koli,
      guestNames: const <String>['Arjun Nair', 'Meghna Nair'],
      createdAt: now.subtract(const Duration(days: 5)),
      notes: const <int, String>{
        1: 'Vegetarian, please skip the fish tasting for me',
      },
    );
    _book(
      userKey: 'pooja',
      slot: koli,
      guestNames: const <String>['Pooja Desai'],
      createdAt: now.subtract(const Duration(days: 2)),
      notes: const <int, String>{0: 'First time in Mumbai!'},
    );

    // ---- NYE camping, 3 guests, 2 friends still to pay, hold in 1h20m.
    final nyeSlot = _slotsByExp['new-years-eve-camping-pawna']!.first;
    _book(
      userKey: 'rohan',
      slot: nyeSlot,
      guestNames: const <String>['Rohan Mehta', 'Aditi Rao', 'Sahil Khan'],
      guestUserKeys: const <String?>['rohan', 'aditi', 'sahil'],
      createdAt: now.subtract(const Duration(minutes: 40)),
      friends: const <(String, String?, bool)>[
        ('Aditi Rao', 'aditi', false),
        ('Sahil Khan', 'sahil', false),
      ],
      holdExpiresAt: now.add(const Duration(hours: 1, minutes: 20)),
    );
    // 14 going (incl. Rohan's 3): 6 solo + a pair + a trio.
    for (final k in <String>[
      'zoya',
      'tanvi',
      'harsh',
      'riya',
      'nikhil',
      'divya',
    ]) {
      _book(
        userKey: k,
        slot: nyeSlot,
        guestNames: <String>[_profiles[k]!.fullName],
        createdAt: now.subtract(Duration(days: 3 + _r.nextInt(10))),
        notes: const <int, String>{0: 'Coming solo'},
      );
    }
    _book(
      userKey: 'vikrams',
      slot: nyeSlot,
      guestNames: const <String>['Vikram Shetty', 'Anjali Shetty'],
      createdAt: now.subtract(const Duration(days: 8)),
    );
    _book(
      userKey: 'fatima',
      slot: nyeSlot,
      guestNames: const <String>[
        'Fatima Sheikh',
        'Sana Sheikh',
        'Imran Sheikh',
      ],
      createdAt: now.subtract(const Duration(days: 12)),
    );

    // ---- Completed: 7 experiences across 5 consecutive months.
    final kayakStart = at(-24, 7);
    final k = kayakStart.istDate;
    DateTime monthDay(int monthsBack, int day, int h) {
      final m = DateTime.utc(k.year, k.month - monthsBack, 1);
      final last = DateTime.utc(m.year, m.month + 1, 0).day;
      return fromIst(m.year, m.month, day > last ? last : day, h);
    }

    final juhuDay = k.day > 2
        ? fromIst(k.year, k.month, k.day - 2, 6, 15)
        : fromIst(k.year, k.month, k.day + 1, 6, 15);
    final completed = <(
      String slug,
      DateTime start,
      List<String> guests,
      List<String?> guestUsers,
    )>[
      (
        'kayaking-powai-lake',
        kayakStart,
        <String>['Rohan Mehta', 'Sahil Khan', 'Neha Iyer'],
        <String?>['rohan', 'sahil', 'neha'],
      ),
      (
        'juhu-sunrise-yoga',
        juhuDay,
        <String>['Rohan Mehta'],
        <String?>['rohan'],
      ),
      (
        'monsoon-food-crawl-mohammed-ali-road',
        monthDay(1, 18, 19),
        <String>['Rohan Mehta', 'Aditi Rao'],
        <String?>['rohan', 'aditi'],
      ),
      (
        'kalavantin-sunrise-trek',
        monthDay(1, 7, 7),
        <String>['Rohan Mehta', 'Sahil Khan'],
        <String?>['rohan', 'sahil'],
      ),
      (
        'dharavi-makers-tour',
        monthDay(2, 12, 10),
        <String>['Rohan Mehta'],
        <String?>['rohan'],
      ),
      (
        'girgaon-wadis-heritage-walk',
        monthDay(3, 8, 8),
        <String>['Rohan Mehta', 'Neha Iyer', 'Aditi Rao'],
        <String?>['rohan', 'neha', 'aditi'],
      ),
      (
        'art-deco-kala-ghoda-walk',
        monthDay(4, 15, 8),
        <String>['Rohan Mehta'],
        <String?>['rohan'],
      ),
    ];
    final companions = <String>[
      'arjun',
      'pooja',
      'vikrams',
      'zoya',
      'tanvi',
      'dev',
    ];
    var ci = 0;
    for (final (slug, start, guests, users) in completed) {
      final slot = _slotAt(slug, start);
      final b = _book(
        userKey: 'rohan',
        slot: slot,
        guestNames: guests,
        guestUserKeys: users,
        createdAt: start.subtract(Duration(days: 4 + _r.nextInt(6))),
        creditsUsed: slug == 'monsoon-food-crawl-mohammed-ali-road'
            ? Money.rupees(100)
            : 0,
      );
      _rohanCompleted.add((b, slug));
      // "People you went with".
      final c = companions[ci % companions.length];
      ci++;
      _book(
        userKey: c,
        slot: slot,
        guestNames: <String>[_profiles[c]!.fullName],
        createdAt: start.subtract(const Duration(days: 3)),
      );
    }

    // ---- Cancelled with refund: stargazing camp.
    final starSlot = _slotsByExp['stargazing-camp-karjat']!.lastWhere(
      (s) => s.startsAt.isBefore(now.subtract(const Duration(days: 3))),
    );
    final cancelled = _book(
      userKey: 'rohan',
      slot: starSlot,
      guestNames: const <String>['Rohan Mehta', 'Neha Iyer'],
      createdAt: starSlot.startsAt.subtract(const Duration(days: 9)),
      status: BookingStatus.cancelledByUser,
    );
    db.refunds.put(
      Refund(
        id: Ids.seed('refund:${cancelled.id}'),
        bookingId: cancelled.id,
        paymentId: Ids.seed('payment:${cancelled.id}'),
        amountPaise: cancelled.totalPaise,
        reason:
            'Cancelled by guest more than ${_exp['stargazing-camp-karjat']!.cancellationHours} h before start',
        status: RefundStatus.processed,
        gatewayRefundId: 'rfnd_mock_${cancelled.id.substring(0, 10)}',
        createdAt: cancelled.cancelledAt!,
        processedAt: cancelled.cancelledAt!.add(const Duration(seconds: 2)),
      ),
    );

    // ---- Credits: ₹600, ₹200 expiring in 9 days.
    final rohanId = SeedIds.rohan;
    db.creditLedger.putAll(<CreditLedger>[
      CreditLedger(
        id: Ids.seed('credit:rohan:welcome'),
        userId: rohanId,
        amountPaise: 10000,
        reason: CreditReason.welcome,
        note: 'Welcome to Elsewhrr',
        expiresAt: now.subtract(const Duration(days: 20)),
        createdAt: now.subtract(const Duration(days: 400)),
      ),
      CreditLedger(
        id: Ids.seed('credit:rohan:ref-aditi'),
        userId: rohanId,
        amountPaise: 20000,
        reason: CreditReason.referral,
        note: 'Aditi completed her first trip',
        expiresAt: now.add(const Duration(days: 9)),
        createdAt: now.subtract(const Duration(days: 80)),
      ),
      CreditLedger(
        id: Ids.seed('credit:rohan:ref-neha'),
        userId: rohanId,
        amountPaise: 20000,
        reason: CreditReason.referral,
        note: 'Neha completed her first trip',
        expiresAt: now.add(const Duration(days: 120)),
        createdAt: now.subtract(const Duration(days: 50)),
      ),
      CreditLedger(
        id: Ids.seed('credit:rohan:prize'),
        userId: rohanId,
        amountPaise: 20000,
        reason: CreditReason.prize,
        note: 'Monsoon photo contest',
        expiresAt: now.add(const Duration(days: 60)),
        createdAt: now.subtract(const Duration(days: 30)),
      ),
    ]);
    // Fix up the booking_use row date so it consumes the welcome bucket.
    final use = db.creditLedger.firstWhere(
      (c) => c.userId == rohanId && c.reason == CreditReason.bookingUse,
    );
    if (use != null)
      db.creditLedger.put(
        use.copyWith(createdAt: now.subtract(const Duration(days: 40))),
      );
    assert(
      CreditAllocator.balance(
            db.creditLedger.where((c) => c.userId == rohanId),
            now,
          ) ==
          60000,
      'Rohan should have ₹600',
    );

    _rohanGamification();
  }

  void _rohanGamification() {
    final rohanId = SeedIds.rohan;
    var xp = 0;
    void xpEvent(
      XpSource source,
      int amount,
      String? ref,
      DateTime at,
      String key,
    ) {
      xp += amount;
      db.xpEvents.put(
        XpEvent(
          id: Ids.seed('xp:rohan:$key'),
          userId: rohanId,
          source: source,
          amount: amount,
          refId: ref,
          createdAt: at,
        ),
      );
    }

    var streak = const StreakState(
      currentMonths: 0,
      bestMonths: 0,
      lastMonth: null,
      freezesLeft: 1,
    );
    DateTime startOf(Booking b) => db.slots.require(b.slotId).startsAt;
    final sorted = _rohanCompleted.toList()
      ..sort((a, b) => startOf(a.$1).compareTo(startOf(b.$1)));
    for (final (b, slug) in sorted) {
      final slot = db.slots.require(b.slotId);
      final when = slot.startsAt.add(const Duration(minutes: 5));
      xpEvent(XpSource.checkIn, 100, b.id, when, 'checkin:$slug');
      streak = StreakRules.onCheckIn(streak, when);
      // Reviews for all but the most recent (kayaking).
      if (slug != 'kayaking-powai-lake') {
        xpEvent(
          XpSource.review,
          30,
          b.id,
          when.add(const Duration(hours: 20)),
          'review:$slug',
        );
      }
    }
    xpEvent(
      XpSource.trivia,
      30,
      null,
      now.subtract(const Duration(days: 23)),
      'trivia:1',
    );
    xpEvent(
      XpSource.trivia,
      30,
      null,
      now.subtract(const Duration(days: 40)),
      'trivia:2',
    );
    // Gold in Colaba and Dongri.
    xpEvent(
      XpSource.quest,
      XpRules.areaGold,
      null,
      now.subtract(const Duration(days: 75)),
      'gold:colaba',
    );
    xpEvent(
      XpSource.quest,
      XpRules.areaGold,
      null,
      now.subtract(const Duration(days: 110)),
      'gold:dongri',
    );
    xpEvent(
      XpSource.referral,
      100,
      null,
      now.subtract(const Duration(days: 80)),
      'referral:aditi',
    );

    db.streaks.put(
      Streak(
        userId: rohanId,
        currentMonths: streak.currentMonths,
        bestMonths: streak.bestMonths,
        lastMonth: streak.lastMonth,
        freezesLeft: streak.freezesLeft,
      ),
    );
    final rohan = db.profiles.require(rohanId);
    final level = db.levels.all.where((l) => l.minXp <= xp).fold<Level>(
          db.levels.require('1'),
          (a, b) => b.minXp > a.minXp ? b : a,
        );
    db.profiles.put(rohan.copyWith(xp: xp, levelId: level.id));

    // Friends' XP for leaderboards.
    const friendXp = <String, int>{
      'aditi': 1480,
      'sahil': 980,
      'neha': 760,
      'arjun': 620,
      'pooja': 340,
      'zoya': 1120,
      'tanvi': 2100,
      'vikrams': 450,
    };
    for (final e in friendXp.entries) {
      final p = db.profiles.require(SeedIds.user(e.key));
      final lvl = db.levels.all.where((l) => l.minXp <= e.value).fold<Level>(
            db.levels.require('1'),
            (a, b) => b.minXp > a.minXp ? b : a,
          );
      db.profiles.put(p.copyWith(xp: e.value, levelId: lvl.id));
      db.xpEvents.put(
        XpEvent(
          id: Ids.seed('xp:${e.key}:month'),
          userId: p.id,
          source: XpSource.checkIn,
          amount: (e.value ~/ 5) ~/ 10 * 10,
          createdAt: now.subtract(Duration(days: 1 + _r.nextInt(10))),
        ),
      );
    }
  }

  void _fillerBookings() {
    final bookers = _fillerPool;
    for (final s in experienceSeeds) {
      if (s.slug == 'new-years-eve-camping-pawna') continue;
      for (final slot in _slotsByExp[s.slug]!) {
        if (slot.id == _koliTomorrow.id) continue;
        final current = db.slots.require(slot.id);
        final past = slot.startsAt.isBefore(now);
        final fillTo = (slot.capacity *
                (past
                    ? 0.35 + _r.nextDouble() * 0.55
                    : 0.05 + _r.nextDouble() * 0.55))
            .floor();
        // A few future sessions are full, a few have 1–5 left.
        final roll = _r.nextDouble();
        var target = !past && roll < 0.08
            ? slot.capacity
            : (!past && roll < 0.25
                ? slot.capacity - 1 - _r.nextInt(5)
                : fillTo);
        if (_dealBySlot.containsKey(slot.id))
          target = min(target, slot.capacity - 3 - _r.nextInt(3));
        var seats = current.seatsBooked + current.seatsHeld;
        var guard = 0;
        while (seats < target && guard++ < 12) {
          final g = min(1 + _r.nextInt(3), target - seats);
          if (g <= 0) break;
          final k = _pick(bookers);
          final p = _profiles[k]!;
          final names = <String>[
            p.fullName,
            for (int i = 1; i < g; i++)
              '${_pick(_guestFirstNames)} ${p.fullName.split(' ').last}',
          ];
          _book(
            userKey: k,
            slot: slot,
            guestNames: names,
            createdAt: _bookedBefore(
              slot.startsAt,
              Duration(days: 1 + _r.nextInt(12), hours: _r.nextInt(12)),
            ),
            checkIn: _r.nextDouble() > 0.04,
            promoCode: !past
                ? null
                : (_r.nextDouble() < 0.06 && g >= 4 ? 'GROUP4' : null),
          );
          seats += g;
        }
        final updated = db.slots.require(slot.id);
        if (!past &&
            updated.seatsBooked + updated.seatsHeld >= updated.capacity) {
          db.slots.put(updated.copyWith(status: SlotStatus.full));
        }
      }
    }
  }

  /// When a booking was made: [lead] before the session, but never in the
  /// future. Sessions weeks away were booked [lead] ago instead.
  DateTime _bookedBefore(DateTime start, Duration lead) {
    final at = start.subtract(lead);
    return at.isAfter(now) ? now.subtract(lead) : at;
  }

  static const List<String> _guestFirstNames = <String>[
    'Aarav',
    'Ishita',
    'Kunal',
    'Sana',
    'Rhea',
    'Yash',
    'Mira',
    'Tara',
    'Omar',
    'Kiara',
    'Nakul',
    'Esha',
  ];

  void _reviews() {
    final authors = <String, String>{
      for (final e in _profiles.entries) SeedIds.user(e.key): e.value.fullName,
    };
    // Rohan's reviews.
    var i = 0;
    for (final (b, slug) in _rohanCompleted) {
      if (slug == 'kayaking-powai-lake') continue;
      _review(b, 5 - (i == 3 ? 1 : 0), i++, withReply: true);
    }
    // 144 more from completed filler bookings, spread across experiences.
    final completed = db.bookings
        .where(
          (b) =>
              b.status == BookingStatus.completed &&
              b.userId != SeedIds.rohan &&
              authors.containsKey(b.userId),
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final byExp = <String, List<Booking>>{};
    for (final b in completed) {
      byExp.putIfAbsent(b.experienceId, () => <Booking>[]).add(b);
    }
    final reviewed = <String>{};
    var added = 0;
    var round = 0;
    while (added < 144 && round < 40) {
      for (final list in byExp.values) {
        if (added >= 144) break;
        if (round >= list.length) continue;
        final b = list[round];
        if (reviewed.contains('${b.userId}|${b.experienceId}')) continue;
        reviewed.add('${b.userId}|${b.experienceId}');
        final roll = _r.nextDouble();
        final rating = roll < 0.68 ? 5 : (roll < 0.92 ? 4 : 3);
        _review(b, rating, added + 10, withReply: _r.nextDouble() < 0.45);
        added++;
      }
      round++;
    }
  }

  void _review(Booking b, int rating, int seed, {bool withReply = false}) {
    final slot = db.slots.require(b.slotId);
    // Never in the future, even for a session that ended this morning.
    final wanted = slot.endsAt.add(Duration(hours: 4 + seed % 30));
    final latest = now.subtract(Duration(minutes: 45 + seed % 90));
    final created = wanted.isBefore(latest) ? wanted : latest;
    final answered =
        withReply && created.add(const Duration(hours: 6)).isBefore(now);
    final body = switch (rating) {
      5 => reviewBodies5[seed % reviewBodies5.length],
      4 => reviewBodies4[seed % reviewBodies4.length],
      _ => reviewBodies3[seed % reviewBodies3.length],
    };
    final tags = <String>{
      reviewTags[seed % reviewTags.length],
      if (rating == 5) reviewTags[(seed * 3 + 1) % reviewTags.length],
    }.toList();
    db.reviews.put(
      Review(
        id: Ids.seed('review:${b.id}'),
        bookingId: b.id,
        experienceId: b.experienceId,
        userId: b.userId,
        rating: rating,
        tags: tags,
        body: body,
        showName: seed % 9 != 0,
        hostReply: answered ? hostReplies[seed % hostReplies.length] : null,
        hostRepliedAt: answered ? created.add(const Duration(hours: 6)) : null,
        helpfulCount: (seed * 7) % 23,
        createdAt: created,
        updatedAt: created,
      ),
    );
  }

  // ======================================================================
  // Social

  void _social() {
    final rohan = SeedIds.rohan;
    String a(String k) => SeedIds.user(k);
    void friends(String x, String y, int daysAgo) {
      final ids = <String>[a(x), a(y)]..sort();
      db.friendships.put(
        Friendship(
          userA: ids[0],
          userB: ids[1],
          createdAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }

    friends('rohan', 'aditi', 300);
    friends('rohan', 'sahil', 250);
    friends('rohan', 'neha', 240);
    friends('aditi', 'sahil', 200);
    friends('sahil', 'neha', 190);
    friends('aditi', 'neha', 180);
    db.friendRequests.putAll(<FriendRequest>[
      FriendRequest(
        id: Ids.seed('fr:ishaan'),
        fromUserId: a('ishaan'),
        toUserId: rohan,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      FriendRequest(
        id: Ids.seed('fr:meera'),
        fromUserId: a('meera'),
        toUserId: rohan,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      FriendRequest(
        id: Ids.seed('fr:aditi-old'),
        fromUserId: a('aditi'),
        toUserId: rohan,
        status: FriendRequestStatus.accepted,
        createdAt: now.subtract(const Duration(days: 301)),
      ),
    ]);
    final squad = Squad(
      id: Ids.seed('squad:weekend-wanderers'),
      name: 'Weekend Wanderers',
      ownerId: rohan,
      emoji: '🌧️',
      createdAt: now.subtract(const Duration(days: 200)),
    );
    db.squads.put(squad);
    for (final k in <String>['rohan', 'aditi', 'sahil', 'neha']) {
      db.squadMembers.put(
        SquadMember(squadId: squad.id, userId: a(k), joinedAt: squad.createdAt),
      );
    }
    // Referrals.
    String hash(String phone) => sha256.convert(utf8.encode(phone)).toString();
    db.referrals.putAll(<Referral>[
      Referral(
        id: Ids.seed('ref:aditi'),
        referrerId: rohan,
        inviteeId: a('aditi'),
        status: 'rewarded',
        createdAt: now.subtract(const Duration(days: 310)),
      ),
      Referral(
        id: Ids.seed('ref:neha'),
        referrerId: rohan,
        inviteeId: a('neha'),
        status: 'rewarded',
        createdAt: now.subtract(const Duration(days: 260)),
      ),
      Referral(
        id: Ids.seed('ref:ishaan'),
        referrerId: rohan,
        inviteeId: a('ishaan'),
        status: 'joined',
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      Referral(
        id: Ids.seed('ref:pending1'),
        referrerId: rohan,
        inviteePhoneHash: hash('+919820044556'),
        status: 'invited',
        remindedAt: now.subtract(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 6)),
      ),
    ]);
    // Someone Rohan blocked a while ago.
    db.blocks.put(
      Block(
        blockerId: rohan,
        blockedId: a('karan'),
        createdAt: now.subtract(const Duration(days: 39)),
      ),
    );
    // A report for admin.
    db.reports.put(
      Report(
        id: Ids.seed('report:1'),
        reporterId: a('zoya'),
        targetType: ReportTarget.review,
        targetId: db.reviews.all.first.id,
        reason: 'Spam',
        details: 'Looks like a copy-paste review.',
        createdAt: now.subtract(const Duration(hours: 20)),
      ),
    );
  }

  // ======================================================================
  // Content: FAQs, legal, notifications, support, messages

  void _content() {
    for (int i = 0; i < faqSeeds.length; i++) {
      final f = faqSeeds[i];
      final topicStart = faqSeeds.indexWhere((x) => x.topic == f.topic);
      db.faqArticles.put(
        FaqArticle(
          id: Ids.seed('faq:$i'),
          topic: f.topic,
          title: f.title,
          bodyMd: f.body,
          actionLabel: f.action,
          actionDeepLink: f.link,
          relatedIds: <String>[
            for (int j = topicStart;
                j < topicStart + 5 && j < faqSeeds.length;
                j++)
              if (j != i && faqSeeds[j].topic == f.topic) Ids.seed('faq:$j'),
          ].take(3).toList(),
          isPopular: f.popular,
          helpfulYes: 20 + (i * 13) % 90,
          helpfulNo: (i * 7) % 9,
          updatedAt: now.subtract(Duration(days: 10 + i)),
        ),
      );
    }
    for (final l in legalSeeds) {
      final doc = LegalDocument(
        id: Ids.seed('legal:${l.type}:1'),
        type: LegalDocType.values.firstWhere((t) => t.dbValue == l.type),
        version: 1,
        title: l.title,
        bodyMd: l.body,
        publishedAt: now.subtract(const Duration(days: 400)),
      );
      db.legalDocuments.put(doc);
      for (final p in _profiles.values) {
        if (p.id == SeedIds.kabir) continue;
        db.legalAcceptances.put(
          LegalAcceptance(
            userId: p.id,
            documentId: doc.id,
            acceptedAt: p.createdAt,
          ),
        );
      }
    }

    // Notifications for Rohan (20).
    final rohan = SeedIds.rohan;
    final koliBooking = db.bookings.firstWhere(
      (b) => b.userId == rohan && b.slotId == _koliTomorrow.id,
    )!;
    db.bookings.put(koliBooking.copyWith(whatsappReminder: true));
    final nye = db.bookings.firstWhere(
      (b) =>
          b.userId == rohan &&
          b.experienceId == SeedIds.experience('new-years-eve-camping-pawna'),
    )!;
    final kayak =
        _rohanCompleted.firstWhere((x) => x.$2 == 'kayaking-powai-lake').$1;
    final notes = <(NotificationType, String, String, String, int, bool)>[
      (
        NotificationType.payment,
        'Waiting on 2 friends',
        'Aditi and Sahil haven’t paid for New Year’s Eve camping yet. The hold ends soon.',
        '/booking/${nye.code}',
        30,
        false,
      ),
      (
        NotificationType.trip,
        'Tomorrow: Koli village sunrise walk',
        'Meet Ravi at Worli Koliwada main gate at 6:00 am. Bring shoes that can get wet.',
        '/booking/${koliBooking.code}',
        60,
        false,
      ),
      (
        NotificationType.deal,
        '30% off a walk on your wishlist',
        'Koli village sunrise walk tomorrow at 6 am is now ₹629 (was ₹899). 5 seats left.',
        'elsewhrr://experience/koli-village-sunrise-walk',
        120,
        false,
      ),
      (
        NotificationType.payment,
        'Aditi paid her share',
        'Aditi Rao paid ₹719 for the Koli village sunrise walk.',
        '/booking/${koliBooking.code}',
        60 * 24 * 2,
        true,
      ),
      (
        NotificationType.friend,
        'Ishaan wants to be friends',
        'Ishaan Verma sent you a friend request.',
        '/social/friends?tab=requests',
        300,
        false,
      ),
      (
        NotificationType.friend,
        'Meera wants to be friends',
        'Meera Joshi sent you a friend request.',
        '/social/friends?tab=requests',
        60 * 24,
        false,
      ),
      (
        NotificationType.quest,
        'Bronze in Ghatkopar',
        '4 of 10 done. 2 more to Silver.',
        '/passport/area/ghatkopar',
        60 * 24 * 3,
        true,
      ),
      (
        NotificationType.trip,
        'How was kayaking?',
        'Rate Kayaking at Powai lake. It helps the next guest choose.',
        '/trips/review/${kayak.code}',
        60 * 24 * 23,
        false,
      ),
      (
        NotificationType.deal,
        'Weekend drop: monsoon treks',
        'Three new treks near Mumbai this weekend. Seats are going fast.',
        '/deals',
        60 * 24 * 4,
        true,
      ),
      (
        NotificationType.system,
        'Your credits are expiring',
        '₹200 of your credit expires in 9 days. Use it on your next booking.',
        '/account/credits',
        60 * 24,
        false,
      ),
      (
        NotificationType.friend,
        'Neha went on a walk',
        'Neha checked in on the Girgaon wadis walk.',
        '/friend/neha.iyer',
        60 * 24 * 5,
        true,
      ),
      (
        NotificationType.quest,
        'Silver in Girgaon',
        '7 of 10 done. 3 more to gold.',
        '/passport/area/girgaon',
        60 * 24 * 6,
        true,
      ),
      (
        NotificationType.payment,
        'Refund processed',
        'Your refund for Stargazing camp, Karjat has been processed to your UPI.',
        '/account/payments',
        60 * 24 * 7,
        true,
      ),
      (
        NotificationType.trip,
        'Your trivia is ready',
        'Answer 3 questions about Kayaking at Powai lake for up to 30 XP.',
        '/trips/trivia/${kayak.code}',
        60 * 24 * 23,
        true,
      ),
      (
        NotificationType.system,
        'Your Passport is now a map',
        'Pick an area of Mumbai and collect its stamp.',
        '/passport',
        60 * 24 * 2,
        true,
      ),
      (
        NotificationType.friend,
        'Sahil joined Weekend Wanderers',
        'Your squad now has 4 members.',
        '/social/squad',
        60 * 24 * 100,
        true,
      ),
      (
        NotificationType.deal,
        'Pottery is 20% off',
        'Pottery wheel in Bandra has a last-minute deal this week.',
        'elsewhrr://experience/pottery-wheel-bandra',
        60 * 24,
        true,
      ),
      (
        NotificationType.system,
        'Streak: 5 months!',
        'You’ve explored something every month for 5 months. Keep it going.',
        '/passport/levels',
        60 * 24 * 10,
        true,
      ),
      (
        NotificationType.trip,
        'Booking confirmed',
        'Koli village sunrise walk, 4 guests. Booking code ${koliBooking.code}.',
        '/booking/${koliBooking.code}',
        60 * 24 * 3,
        true,
      ),
    ];
    for (int i = 0; i < notes.length; i++) {
      final (type, title, body, link, minsAgo, read) = notes[i];
      final created = now.subtract(Duration(minutes: minsAgo));
      db.notifications.put(
        AppNotification(
          id: Ids.seed('notif:rohan:$i'),
          userId: rohan,
          type: type,
          title: title,
          body: body,
          deepLink: link,
          readAt: read ? created.add(const Duration(minutes: 30)) : null,
          createdAt: created,
        ),
      );
    }
    // A couple for Ravi.
    final raviUser = _hosts['ravi']!.userId;
    db.notifications.putAll(<AppNotification>[
      AppNotification(
        id: Ids.seed('notif:ravi:1'),
        userId: raviUser,
        type: NotificationType.host,
        title: 'New booking: 4 guests tomorrow',
        body: 'Rohan Mehta booked the Koli village sunrise walk for 4.',
        deepLink: '/host',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      AppNotification(
        id: Ids.seed('notif:ravi:2'),
        userId: raviUser,
        type: NotificationType.host,
        title: 'Commission change in 30 days',
        body:
            'The standard rate changes from 18% to 19%. See what it means for you.',
        deepLink: '/host/commission',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: Ids.seed('notif:ravi:3'),
        userId: raviUser,
        type: NotificationType.host,
        title: 'Listing in review',
        body:
            'Sassoon Dock fish market at dawn is in review. Usually under 12 hours.',
        deepLink: '/host/listings',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
    ]);

    // Conversations and messages.
    final ravi = _hosts['ravi']!;
    Conversation convo(
      String key, {
      String? bookingId,
      String? hostId,
      required String userId,
      String? ticketId,
    }) {
      final c = Conversation(
        id: Ids.seed('conv:$key'),
        kind: ticketId == null
            ? ConversationKind.direct
            : ConversationKind.support,
        bookingId: bookingId,
        hostId: hostId,
        userId: userId,
        ticketId: ticketId,
        createdAt: now.subtract(const Duration(days: 3)),
      );
      db.conversations.put(c);
      return c;
    }

    var mi = 0;
    void msg(
      Conversation c,
      MessageSenderType t,
      String? sender,
      String body,
      int minsAgo, {
      bool flagged = false,
      String? flagReason,
      bool read = true,
    }) {
      final created = now.subtract(Duration(minutes: minsAgo));
      db.messages.put(
        Message(
          id: Ids.seed('msg:${c.id}:${mi++}'),
          conversationId: c.id,
          senderType: t,
          senderId: sender,
          body: body,
          isFlagged: flagged,
          flagReason: flagReason,
          readAt: read ? created.add(const Duration(minutes: 2)) : null,
          createdAt: created,
        ),
      );
      final latest = db.conversations.require(c.id);
      if (latest.lastMessageAt == null ||
          created.isAfter(latest.lastMessageAt!)) {
        db.conversations.put(latest.copyWith(lastMessageAt: created));
      }
    }

    final c1 = convo(
      'rohan-ravi',
      bookingId: koliBooking.id,
      hostId: ravi.id,
      userId: rohan,
    );
    msg(
      c1,
      MessageSenderType.user,
      rohan,
      'Hi Ravi! We’re 4 for tomorrow. Is it okay to bring a tripod?',
      60 * 26,
    );
    msg(
      c1,
      MessageSenderType.host,
      ravi.userId,
      'Of course! Sunrise from the fort is perfect for it. Wear shoes that can get wet, the jetty is slippery.',
      60 * 25,
    );
    msg(
      c1,
      MessageSenderType.user,
      rohan,
      'Perfect, see you at the gate at 6!',
      60 * 24,
    );
    msg(
      c1,
      MessageSenderType.host,
      ravi.userId,
      'See you! I’ll be in a yellow Elsewhrr cap.',
      60 * 3,
      read: false,
    );

    final arjunBooking = db.bookings.firstWhere(
      (b) => b.userId == SeedIds.user('arjun') && b.slotId == _koliTomorrow.id,
    )!;
    final c2 = convo(
      'arjun-ravi',
      bookingId: arjunBooking.id,
      hostId: ravi.id,
      userId: SeedIds.user('arjun'),
    );
    msg(
      c2,
      MessageSenderType.user,
      SeedIds.user('arjun'),
      'Hi, my wife is vegetarian. Can she skip the fish tasting?',
      60 * 30,
    );
    msg(
      c2,
      MessageSenderType.host,
      ravi.userId,
      'No problem at all, we’ll have kanda poha for her.',
      60 * 29,
    );

    final poojaBooking = db.bookings.firstWhere(
      (b) => b.userId == SeedIds.user('pooja') && b.slotId == _koliTomorrow.id,
    )!;
    final c3 = convo(
      'pooja-ravi',
      bookingId: poojaBooking.id,
      hostId: ravi.id,
      userId: SeedIds.user('pooja'),
    );
    msg(
      c3,
      MessageSenderType.user,
      SeedIds.user('pooja'),
      'Hi! First time in Mumbai. Can I pay you directly on GPay next time? My number is 98200 33445',
      60 * 5,
      flagged: true,
      flagReason: 'Phone number and off-platform payment request',
      read: false,
    );
    msg(
      c3,
      MessageSenderType.system,
      null,
      'For your safety, please keep payments and contact details on Elsewhrr. Payments outside the app aren’t covered by our refund guarantee.',
      60 * 5 - 1,
    );

    // Support tickets.
    final t1 = SupportTicket(
      id: Ids.seed('ticket:1'),
      userId: rohan,
      bookingId: db.bookings
          .firstWhere(
            (b) =>
                b.userId == rohan && b.status == BookingStatus.cancelledByUser,
          )!
          .id,
      topic: 'Refund for Stargazing camp',
      status: TicketStatus.resolved,
      assignedTo: SeedIds.priya,
      createdAt: now.subtract(const Duration(days: 8)),
      resolvedAt: now.subtract(const Duration(days: 7)),
    );
    final t2 = SupportTicket(
      id: Ids.seed('ticket:2'),
      userId: rohan,
      topic: 'Change name on invoice',
      status: TicketStatus.waitingOnAgent,
      createdAt: now.subtract(const Duration(hours: 6)),
    );
    final t3 = SupportTicket(
      id: Ids.seed('ticket:3'),
      userId: SeedIds.user('zoya'),
      topic: 'Trek leader left part of the group behind',
      priority: TicketPriority.safety,
      status: TicketStatus.open,
      createdAt: now.subtract(const Duration(minutes: 35)),
    );
    db.supportTickets.putAll(<SupportTicket>[t1, t2, t3]);
    final s1 = convo('ticket1', userId: rohan, ticketId: t1.id);
    msg(
      s1,
      MessageSenderType.user,
      rohan,
      'Hi, I cancelled my stargazing camp. When will the refund arrive?',
      60 * 24 * 8,
    );
    msg(
      s1,
      MessageSenderType.assistant,
      null,
      'Your refund of ${Money.format(db.refunds.all.first.amountPaise)} was processed to your UPI. UPI refunds usually arrive within 2 working days.',
      60 * 24 * 8 - 1,
    );
    msg(
      s1,
      MessageSenderType.agent,
      SeedIds.priya,
      'Hi Rohan, Priya here. I can see the refund reached your bank this morning. Anything else I can help with?',
      60 * 24 * 7,
    );
    final s2 = convo('ticket2', userId: rohan, ticketId: t2.id);
    msg(
      s2,
      MessageSenderType.user,
      rohan,
      'Can I get my company name on the invoice for the Koli walk?',
      60 * 6,
    );
    msg(
      s2,
      MessageSenderType.assistant,
      null,
      'I’ve passed this to our team. Someone will reply here shortly.',
      60 * 6 - 1,
    );
    final s3 = convo('ticket3', userId: SeedIds.user('zoya'), ticketId: t3.id);
    msg(
      s3,
      MessageSenderType.user,
      SeedIds.user('zoya'),
      'On today’s trek the leader went ahead and 3 of us were left behind for 40 minutes without network.',
      35,
    );
    msg(
      s3,
      MessageSenderType.system,
      null,
      'Safety report received. A person from our team will reply within 15 minutes.',
      34,
    );

    // Admin audit log.
    db.adminAuditLog.putAll(<AdminAuditLog>[
      AdminAuditLog(
        id: Ids.seed('audit:1'),
        adminId: SeedIds.asha,
        action: 'commission.schedule',
        targetType: 'commission_rules',
        targetId: Ids.seed('rule:default:4'),
        before: const <String, dynamic>{'rate_bps': 1800},
        after: const <String, dynamic>{'rate_bps': 1900},
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AdminAuditLog(
        id: Ids.seed('audit:2'),
        adminId: SeedIds.asha,
        action: 'listing.reject',
        targetType: 'experiences',
        targetId: SeedIds.experience('amber-elephant-ride'),
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      AdminAuditLog(
        id: Ids.seed('audit:3'),
        adminId: SeedIds.asha,
        action: 'host_application.schedule_trial',
        targetType: 'host_applications',
        targetId: Ids.seed('app:dev'),
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ]);

    // Wishlist for Rohan.
    for (final slug in <String>[
      'koli-village-sunrise-walk',
      'waterfall-rappel-karjat',
      'pottery-wheel-bandra',
      'dharavi-makers-tour',
      'monsoon-food-crawl-mohammed-ali-road',
    ]) {
      db.wishlists.put(
        Wishlist(
          userId: rohan,
          experienceId: SeedIds.experience(slug),
          createdAt: now.subtract(const Duration(days: 20)),
        ),
      );
    }
  }

  void _listingReviews() {
    String vid(String slug, int v) => Ids.seed('version:$slug:$v');
    List<Map<String, dynamic>> flagsFor(Experience e) {
      final medianPool = db.experiences
          .where(
            (x) =>
                x.cityId == e.cityId &&
                x.categoryId == e.categoryId &&
                x.id != e.id &&
                x.status == ExperienceStatus.live,
          )
          .map((x) => x.pricePaise)
          .toList()
        ..sort();
      final median =
          medianPool.isEmpty ? null : medianPool[medianPool.length ~/ 2];
      return ReviewLevelDecider.preCheck(
        whatToBring: e.whatToBring,
        cancellationHours: e.cancellationHours,
        meetingPointName: e.meetingPointName,
        pricePaise: e.pricePaise,
        medianPricePaise: median,
        text: '${e.title} ${e.summary} ${e.description} ${e.tags.join(' ')}',
      ).map((f) => f.toJson()).toList();
    }

    final fish = _exp['koli-fish-market-at-dawn']!;
    final sinhagad = _exp['sinhagad-night-trek']!;
    final beer = _exp['indiranagar-craft-beer-walk']!;
    final elephant = _exp['amber-elephant-ride']!;
    final pottery = _exp['pottery-wheel-bandra']!;
    // Star Host small edit sampled for spot check.
    final potteryV2 = ExperienceVersion(
      id: vid(pottery.slug, 2),
      experienceId: pottery.id,
      version: 2,
      snapshot: pottery
          .copyWith(
            summary: '${pottery.summary} Now with an evening slot on Fridays.',
          )
          .toJson(),
      changeKind: ChangeKind.smallEdit.dbValue,
      createdAt: now.subtract(const Duration(hours: 2)),
    );
    db.experienceVersions.put(potteryV2);
    db.listingReviews.putAll(<ListingReview>[
      ListingReview(
        id: Ids.seed('lr:fish'),
        experienceId: fish.id,
        versionId: vid(fish.slug, 1),
        level: ReviewLevel.quick,
        aiFlags: flagsFor(fish),
        submittedAt: now.subtract(const Duration(hours: 3)),
      ),
      ListingReview(
        id: Ids.seed('lr:sinhagad'),
        experienceId: sinhagad.id,
        versionId: vid(sinhagad.slug, 2),
        level: ReviewLevel.quick,
        aiFlags: flagsFor(sinhagad),
        submittedAt: now.subtract(const Duration(hours: 9)),
      ),
      ListingReview(
        id: Ids.seed('lr:pottery'),
        experienceId: pottery.id,
        versionId: potteryV2.id,
        level: ReviewLevel.spotCheck,
        aiFlags: flagsFor(pottery),
        submittedAt: now.subtract(const Duration(hours: 2)),
      ),
      ListingReview(
        id: Ids.seed('lr:beer'),
        experienceId: beer.id,
        versionId: vid(beer.slug, 1),
        level: ReviewLevel.full,
        status: ListingReviewStatus.changesRequested,
        aiFlags: flagsFor(beer),
        requestedChanges: const <Map<String, dynamic>>[
          <String, dynamic>{
            'field': 'meeting_point_name',
            'note': 'Add the exact meeting point.',
          },
          <String, dynamic>{
            'field': 'what_to_bring',
            'note': 'Add “Government ID (21+)” to what to bring.',
          },
          <String, dynamic>{
            'field': 'description',
            'note': 'Describe how you make sure guests get home safely.',
          },
        ],
        reviewerId: SeedIds.asha,
        decidedAt: now.subtract(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(days: 2)),
      ),
      ListingReview(
        id: Ids.seed('lr:elephant'),
        experienceId: elephant.id,
        versionId: vid(elephant.slug, 1),
        level: ReviewLevel.quick,
        status: ListingReviewStatus.rejected,
        aiFlags: flagsFor(elephant),
        reviewerId: SeedIds.asha,
        rejectReason:
            'We don’t list animal rides. Elephant rides harm animal welfare and break our community rules.',
        decidedAt: now.subtract(const Duration(days: 4)),
        submittedAt: now.subtract(const Duration(days: 5)),
      ),
    ]);
  }

  void _finalizeSlots() {
    // Full sessions get the right status; past sessions are completed.
    for (final s in db.slots.all) {
      if (s.startsAt.isBefore(now)) {
        if (s.status != SlotStatus.completed)
          db.slots.put(s.copyWith(status: SlotStatus.completed));
      } else if (s.seatsBooked + s.seatsHeld >= s.capacity &&
          s.status == SlotStatus.open) {
        db.slots.put(s.copyWith(status: SlotStatus.full));
      }
    }
  }

  // ======================================================================
  // Admin queues: payment issues, a second finance admin, weekend drops.
  // Built last so the earlier random picks don't move.

  void _adminQueues() {
    // A second finance admin: payouts need two different people to approve.
    final farah = _profile(
      'farah',
      'Farah Shaikh',
      'farah.finance',
      'mumbai',
      phone: SeedIds.farahPhone,
      daysAgo: 420,
    );
    for (final role in <AppRole>[AppRole.admin, AppRole.adminFinance]) {
      db.userRoles.put(
        UserRole(userId: farah.id, role: role, grantedAt: farah.createdAt),
      );
    }

    final ravi = db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!.id;
    final done = db.bookings
        .where(
          (b) =>
              b.status == BookingStatus.completed &&
              b.userId != SeedIds.rohan &&
              b.hostId != ravi,
        )
        .toList()
      ..sort(
        (a, b) => db.slots
            .require(b.slotId)
            .startsAt
            .compareTo(db.slots.require(a.slotId).startsAt),
      );
    final friday = PayoutSchedule.releaseAt(now, waitHours: 0);
    final inBatch = done.where(
      (b) => db.payouts
          .where(
            (p) =>
                p.bookingId == b.id &&
                p.status == PayoutStatus.scheduled &&
                !p.releaseAt.isAfter(friday),
          )
          .isNotEmpty,
    );

    // 1. A goodwill refund the bank bounced.
    final bounced = done.firstWhere(
      (b) =>
          !inBatch.contains(b) &&
          db.payments.where((p) => p.bookingId == b.id).isNotEmpty,
    );
    final half = (bounced.totalPaise ~/ 2) ~/ 100 * 100;
    final refund = Refund(
      id: Ids.seed('refund:failed:${bounced.id}'),
      bookingId: bounced.id,
      paymentId: db.payments.firstWhere((p) => p.bookingId == bounced.id)!.id,
      amountPaise: half,
      reason: 'Goodwill: the session was cut short by rain',
      status: RefundStatus.failed,
      createdAt: now.subtract(const Duration(days: 2, hours: 3)),
    );
    db.refunds.put(refund);
    db.paymentIssues.put(
      PaymentIssue(
        id: Ids.seed('issue:refund'),
        kind: PaymentIssueKind.refundFailed,
        bookingId: bounced.id,
        refundId: refund.id,
        title: bounced.code,
        amountPaise: half,
        detail:
            'Bank rejected the refund: account closed. The guest asked for credits instead.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    );

    // 2. A chargeback on a session the guest checked in to. Holds that payout.
    final disputed = inBatch.first;
    db.paymentIssues.put(
      PaymentIssue(
        id: Ids.seed('issue:dispute'),
        kind: PaymentIssueKind.dispute,
        bookingId: disputed.id,
        title: disputed.code,
        amountPaise: disputed.totalPaise,
        detail:
            'The guest says the session didn’t happen. Check-in shows they attended. Host payout held.',
        respondBy: fromIst(now.ist.year, now.ist.month, now.ist.day + 11, 18),
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
      ),
    );

    // 3. Paid four minutes after the hold ended on a full session.
    final nye = db.slots
        .where(
          (s) =>
              s.experienceId ==
              SeedIds.experience('new-years-eve-camping-pawna'),
        )
        .firstOrNull;
    final source = db.bookings.firstWhere(
      (b) => b.userId != SeedIds.rohan && b.status == BookingStatus.confirmed,
    )!;
    if (nye != null) {
      final e = db.experiences.require(nye.experienceId);
      final heldAt = now.subtract(const Duration(hours: 20));
      final late = source.copyWith(
        id: Ids.seed('booking:late'),
        code: _code(),
        slotId: nye.id,
        experienceId: e.id,
        hostId: e.hostId,
        guests: 1,
        seatPricePaise: e.pricePaise,
        subtotalPaise: e.pricePaise,
        totalPaise: e.pricePaise,
        promoCodeId: null,
        promoDiscountPaise: 0,
        creditsUsedPaise: 0,
        isSplit: false,
        isDeal: false,
        status: BookingStatus.expired,
        holdExpiresAt: heldAt.add(const Duration(minutes: 15)),
        createdAt: heldAt,
        updatedAt: heldAt.add(const Duration(minutes: 19)),
      );
      db.bookings.put(late);
      final pay = Payment(
        id: Ids.seed('payment:late'),
        bookingId: late.id,
        gatewayOrderId: 'order_mock_late',
        gatewayPaymentId: 'pay_mock_late',
        method: PaymentMethodType.upiApp,
        amountPaise: late.totalPaise,
        status: PaymentStatus.refunded,
        createdAt: heldAt,
        capturedAt: heldAt.add(const Duration(minutes: 19)),
      );
      db.payments.put(pay);
      db.refunds.put(
        Refund(
          id: Ids.seed('refund:late'),
          bookingId: late.id,
          paymentId: pay.id,
          amountPaise: pay.amountPaise,
          reason: 'Paid twice or after the hold ended',
          status: RefundStatus.processed,
          gatewayRefundId: 'rfnd_mock_late',
          createdAt: pay.capturedAt!,
          processedAt: pay.capturedAt!.add(const Duration(seconds: 3)),
        ),
      );
      db.paymentIssues.put(
        PaymentIssue(
          id: Ids.seed('issue:late'),
          kind: PaymentIssueKind.latePayment,
          bookingId: late.id,
          title: late.code,
          amountPaise: pay.amountPaise,
          detail:
              'Paid 4 minutes after the seat hold ended and the session was full. Refunded automatically.',
          createdAt: pay.capturedAt!,
        ),
      );
    }

    // 4. Yesterday's settlement doesn't match the ledger.
    final y = now.subtract(const Duration(days: 1)).ist;
    db.paymentIssues.put(
      PaymentIssue(
        id: Ids.seed('issue:ledger'),
        kind: PaymentIssueKind.ledgerMismatch,
        title: 'Razorpay settlement ${y.day} ${const <String>[
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ][y.month - 1]}',
        amountPaise: 234000,
        detail:
            'Two refunds in Razorpay are missing from our ledger. Most likely a delayed refund webhook.',
        createdAt: now.subtract(const Duration(hours: 7)),
      ),
    );

    // The latest webhooks, each handled once.
    final captured = db.payments
        .where(
          (p) =>
              p.capturedAt != null &&
              p.status == PaymentStatus.captured &&
              p.gatewayPaymentId != null,
        )
        .toList()
      ..sort((a, b) => b.capturedAt!.compareTo(a.capturedAt!));
    for (final p in captured.take(4)) {
      db.webhookEvents.put(
        WebhookEvent(
          id: 'evt_${p.gatewayPaymentId}',
          type: 'payment.captured',
          payload: <String, dynamic>{
            'order_id': p.gatewayOrderId,
            'refund_id': null,
          },
          processedAt: p.capturedAt!.add(const Duration(seconds: 2)),
        ),
      );
    }
    for (final r in db.refunds.where(
      (r) => r.status == RefundStatus.processed && r.processedAt != null,
    )) {
      db.webhookEvents.put(
        WebhookEvent(
          id: 'evt_${r.gatewayRefundId ?? r.id}',
          type: 'refund.processed',
          payload: <String, dynamic>{'order_id': null, 'refund_id': r.id},
          processedAt: r.processedAt!,
        ),
      );
    }

    // Two weekend drops that went out on earlier Fridays.
    final reached = db.profiles
        .where(
          (p) =>
              p.homeCityId == SeedIds.mumbai &&
              db.notificationPreferences.get(p.id)?.deals == true,
        )
        .length;
    final ist = now.ist;
    final lastFriday = fromIst(
      ist.year,
      ist.month,
      ist.day -
          ((ist.weekday - DateTime.friday) % 7 == 0
              ? 7
              : (ist.weekday - DateTime.friday) % 7),
      18,
    );
    for (final (i, title, body) in <(int, String, String)>[
      (
        0,
        'Weekend drops: 9 deals under ₹500',
        'Nine experiences under ₹500 this weekend, from a Bandra food walk to a Sewri flamingo ride.',
      ),
      (
        1,
        'Sunrise season is here',
        'Cooler mornings are back. Koli village walks and Sanjay Gandhi treks start at 6 am.',
      ),
    ]) {
      final at = lastFriday.subtract(Duration(days: 7 * i));
      db.weekendDrops.put(
        WeekendDrop(
          id: Ids.seed('drop:$i'),
          cityId: SeedIds.mumbai,
          title: title,
          body: body,
          deepLink: '/deals',
          sendAt: at,
          sentAt: at,
          recipients: reached,
          createdBy: SeedIds.asha,
          createdAt: at.subtract(const Duration(days: 1)),
        ),
      );
    }
  }
}
