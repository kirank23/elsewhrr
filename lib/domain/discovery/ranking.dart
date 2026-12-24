import 'dart:math' as math;

/// The rows `discover()` can list.
enum DiscoverRail { forYou, nearWeekend, quest, trending }

/// The scoring weights admins can tune on Home and ranking. The defaults
/// follow DISCOVERY_RANKING_ADDENDUM §3; the server reads overrides from
/// `app_config` → `ranking_weights` at the hourly refresh.
class RankingWeights {
  const RankingWeights({
    this.quality = 0.30,
    this.demand = 0.25,
    this.reliability = 0.15,
    this.freshness = 0.15,
    this.availability = 0.15,
    this.starHost = 0.05,
    this.interest = 0.25,
    this.affinity = 0.30,
    this.distance = 0.20,
  });

  factory RankingWeights.fromJson(Map<String, dynamic>? json) {
    double v(String k, double d) => (json?[k] as num?)?.toDouble() ?? d;
    const d = defaults;
    return RankingWeights(
      quality: v('quality', d.quality),
      demand: v('demand', d.demand),
      reliability: v('reliability', d.reliability),
      freshness: v('freshness', d.freshness),
      availability: v('availability', d.availability),
      starHost: v('star_host', d.starHost),
      interest: v('interest', d.interest),
      affinity: v('affinity', d.affinity),
      distance: v('distance', d.distance),
    );
  }

  static const RankingWeights defaults = RankingWeights();

  /// Each weight is between 0 and this.
  static const double max = 0.5;

  /// Key, label, in the order the admin page shows them.
  static const List<(String, String)> labels = <(String, String)>[
    ('quality', 'Quality (rating, adjusted for review count)'),
    ('demand', 'Demand (bookings, saves, views)'),
    ('reliability', 'Reliability (cancellations, reply time)'),
    ('freshness', 'Freshness (new listing boost)'),
    ('availability', 'Availability (open seats in 14 days)'),
    ('star_host', 'Star host'),
    ('interest', 'Matches picked interests'),
    ('affinity', 'Matches learned interests'),
    ('distance', 'Distance'),
  ];

  final double quality;
  final double demand;
  final double reliability;
  final double freshness;
  final double availability;
  final double starHost;
  final double interest;
  final double affinity;
  final double distance;

  /// What every listing can score before anything personal.
  double get baseTotal => quality + demand + reliability + freshness + availability;

  Map<String, double> toJson() => <String, double>{
    'quality': quality,
    'demand': demand,
    'reliability': reliability,
    'freshness': freshness,
    'availability': availability,
    'star_host': starHost,
    'interest': interest,
    'affinity': affinity,
    'distance': distance,
  };

  RankingWeights withValue(String key, double value) => RankingWeights.fromJson(<String, dynamic>{...toJson(), key: value});

  double operator [](String key) => toJson()[key]!;

  @override
  bool operator ==(Object other) => other is RankingWeights && _eq(toJson(), other.toJson());

  static bool _eq(Map<String, double> a, Map<String, double> b) => a.keys.every((k) => (a[k]! - b[k]!).abs() < 1e-9);

  @override
  int get hashCode => Object.hashAll(toJson().values.map((v) => (v * 1000).round()));
}

/// Fixed ranking settings (not tunable from the admin page).
abstract final class RankingRules {
  static const double ratingPriorMean = 4.3;
  static const double ratingPriorWeight = 10;
  static const int newListingDays = 30;

  /// Went live in the last [newListingDays] days.
  static bool isNew(DateTime liveSince, DateTime now) => liveSince.isAfter(now.subtract(const Duration(days: newListingDays)));

  static const int maxPerHost = 2;
  static const double hostRepeatPenalty = 0.15;
  static const int categoryFreeSlots = 6;
  static const double categoryRepeatPenalty = 0.03;
  static const double nearKm = 15;
  static const int pageSize = 20;
  static const int pageSizeMax = 50;
}

/// What ranking needs to know about one listing.
class ListingSignals {
  const ListingSignals({
    required this.id,
    required this.hostId,
    required this.categoryId,
    required this.createdAt,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.bookings30d = 0,
    this.saves30d = 0,
    this.cancellationBps = 0,
    this.responseMinutes,
    this.isStarHost = false,
    this.seats14d = 0,
    this.km,
  });

  final String id;
  final String hostId;
  final String categoryId;
  final DateTime createdAt;
  final double ratingAvg;
  final int ratingCount;
  final int bookings30d;
  final int saves30d;
  final int cancellationBps;
  final int? responseMinutes;
  final bool isStarHost;
  final int seats14d;

  /// From the person, when the app knows where they are.
  final double? km;

  double get demandRaw => math.log(1 + bookings30d) * 3 + math.log(1 + saves30d) * 1.5;

  double freshness(DateTime now) => (1 - now.difference(createdAt).inMinutes / (RankingRules.newListingDays * 24 * 60)).clamp(0, 1).toDouble();
}

/// What ranking knows about the person. Empty for visitors, and for people who
/// turned personalised suggestions off.
class ViewerSignals {
  const ViewerSignals({this.interests = const <String>{}, this.affinity = const <String, double>{}});

  /// Categories picked at sign-up.
  final Set<String> interests;

  /// Category → 0..1, from bookings and saves.
  final Map<String, double> affinity;

  bool get isEmpty => interests.isEmpty && affinity.isEmpty;

  /// `refresh_user_affinity()`: each booking or save counts less as it ages;
  /// the strongest category scores 1.
  static Map<String, double> affinityOf({
    required Iterable<(String category, DateTime at)> bookings,
    required Iterable<(String category, DateTime at)> saves,
    required DateTime now,
  }) {
    final sums = <String, double>{};
    void add(Iterable<(String, DateTime)> rows, double weight, double fadeDays, int maxDays) {
      for (final (category, at) in rows) {
        final days = now.difference(at).inMinutes / (24 * 60);
        if (days > maxDays) continue;
        sums[category] = (sums[category] ?? 0) + weight * math.exp(-days / fadeDays);
      }
    }

    add(saves, 4, 30, 90);
    add(bookings, 8, 60, 180);
    if (sums.isEmpty) return const <String, double>{};
    final top = sums.values.reduce(math.max);
    return <String, double>{for (final e in sums.entries) e.key: e.value / top};
  }
}

class RankedListing {
  const RankedListing(this.id, this.score, this.reason);

  final String id;
  final double score;
  final String? reason;
}

/// Same rules as the server's `refresh_experience_scores()` and `discover()`.
abstract final class DiscoveryRanking {
  /// The score every listing has before anyone looks at it.
  static Map<String, double> baseScores(Iterable<ListingSignals> live, DateTime now, {RankingWeights weights = RankingWeights.defaults}) {
    final top = live.fold<double>(0, (m, s) => math.max(m, s.demandRaw));
    return <String, double>{for (final s in live) s.id: _base(s, top, now, weights)};
  }

  static double _base(ListingSignals s, double topDemand, DateTime now, RankingWeights w) {
    const prior = RankingRules.ratingPriorWeight;
    final adjusted = (prior * RankingRules.ratingPriorMean + s.ratingAvg * s.ratingCount) / (prior + s.ratingCount);
    final quality = ((adjusted - 3) / 2).clamp(0, 1);
    final reply = s.responseMinutes ?? 60;
    final reliability = (1 - s.cancellationBps / 2000).clamp(0, 1) * (reply <= 60 ? 1 : (reply <= 240 ? 0.85 : 0.7));
    return w.quality * quality +
        w.demand * (topDemand == 0 ? 0 : s.demandRaw / topDemand) +
        w.reliability * reliability +
        w.freshness * s.freshness(now) +
        w.availability * math.min(1, s.seats14d / 8) +
        (s.isStarHost ? w.starHost : 0);
  }

  /// Best first.
  static List<RankedListing> rank(
    DiscoverRail rail,
    List<ListingSignals> items, {
    required Map<String, double> base,
    required ViewerSignals viewer,
    required DateTime now,
    RankingWeights weights = RankingWeights.defaults,
  }) {
    final w = weights;
    final personal = !viewer.isEmpty && rail != DiscoverRail.trending;
    double raw(ListingSignals s) =>
        (base[s.id] ?? 0) +
        (personal ? (viewer.interests.contains(s.categoryId) ? w.interest : 0) + w.affinity * (viewer.affinity[s.categoryId] ?? 0) : 0) +
        (s.km == null ? 0 : w.distance * math.max(0, 1 - s.km! / 30)) +
        (rail == DiscoverRail.trending ? 0.5 * math.log(1 + s.bookings30d) / 5 : 0) -
        (s.seats14d == 0 ? 0.5 : 0);

    final scored = <(ListingSignals, double)>[for (final s in items) (s, raw(s))]..sort((a, b) => _order(a.$2, a.$1.id, b.$2, b.$1.id));
    final perHost = <String, int>{};
    final perCategory = <String, int>{};
    final out = <RankedListing>[];
    for (final (s, score) in scored) {
      final host = perHost[s.hostId] = (perHost[s.hostId] ?? 0) + 1;
      final category = perCategory[s.categoryId] = (perCategory[s.categoryId] ?? 0) + 1;
      final mixed = personal && (rail == DiscoverRail.forYou || rail == DiscoverRail.nearWeekend);
      final value =
          score -
          RankingRules.hostRepeatPenalty * math.max(0, host - RankingRules.maxPerHost) -
          (mixed ? RankingRules.categoryRepeatPenalty * math.max(0, category - RankingRules.categoryFreeSlots) : 0);
      out.add(RankedListing(s.id, value, reasonFor(s, viewer, now)));
    }
    return out..sort((a, b) => _order(a.score, a.id, b.score, b.id));
  }

  static int _order(double a, String aId, double b, String bId) {
    final c = b.compareTo(a);
    return c != 0 ? c : bId.compareTo(aId);
  }

  static const String newReason = 'New on Elsewhrr';

  /// Why this listing is here, in the words the server uses.
  static String? reasonFor(ListingSignals s, ViewerSignals viewer, DateTime now) {
    if (viewer.interests.contains(s.categoryId)) return 'Matches your interests';
    if ((viewer.affinity[s.categoryId] ?? 0) >= 0.5) return 'Because you liked similar trips';
    if (s.km != null && s.km! < 5) return 'Near you';
    if (s.freshness(now) > 0.5) return newReason;
    if (s.bookings30d >= 5) return 'Popular this month';
    return null;
  }

  /// One page after [cursor] (`score|id`), and the cursor for the next one.
  /// Null when this is the last page.
  static (List<RankedListing>, String?) page(List<RankedListing> sorted, {String? cursor, int limit = RankingRules.pageSize}) {
    var rest = sorted;
    if (cursor != null) {
      final bar = cursor.indexOf('|');
      final score = double.parse(cursor.substring(0, bar));
      final id = cursor.substring(bar + 1);
      rest = sorted.where((r) => _order(score, id, r.score, r.id) < 0).toList();
    }
    final items = rest.take(limit.clamp(1, RankingRules.pageSizeMax)).toList();
    return (items, rest.length > items.length ? '${items.last.score}|${items.last.id}' : null);
  }

  static double kmBetween(double lat1, double lng1, double lat2, double lng2) {
    double rad(double d) => d * math.pi / 180;
    final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
    return 6371 * 2 * math.asin(math.sqrt(a.toDouble()));
  }
}
