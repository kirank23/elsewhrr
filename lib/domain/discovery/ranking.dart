import 'dart:math' as math;

/// The rows `discover()` can list.
enum DiscoverRail { forYou, nearWeekend, quest, trending }

/// Default weights (DISCOVERY_RANKING_ADDENDUM §3). The server reads them from
/// `app_config` → `ranking`.
abstract final class RankingWeights {
  static const double quality = 0.30;
  static const double demand = 0.25;
  static const double reliability = 0.15;
  static const double freshness = 0.15;
  static const double availability = 0.15;
  static const double starHost = 0.05;
  static const double interest = 0.25;
  static const double affinity = 0.30;
  static const double distance = 0.20;
  static const double ratingPriorMean = 4.3;
  static const double ratingPriorWeight = 10;
  static const int newListingDays = 30;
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

  double freshness(DateTime now) => (1 - now.difference(createdAt).inMinutes / (RankingWeights.newListingDays * 24 * 60)).clamp(0, 1).toDouble();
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
  static Map<String, double> baseScores(Iterable<ListingSignals> live, DateTime now) {
    final top = live.fold<double>(0, (m, s) => math.max(m, s.demandRaw));
    return <String, double>{for (final s in live) s.id: _base(s, top, now)};
  }

  static double _base(ListingSignals s, double topDemand, DateTime now) {
    const prior = RankingWeights.ratingPriorWeight;
    final adjusted = (prior * RankingWeights.ratingPriorMean + s.ratingAvg * s.ratingCount) / (prior + s.ratingCount);
    final quality = ((adjusted - 3) / 2).clamp(0, 1);
    final reply = s.responseMinutes ?? 60;
    final reliability = (1 - s.cancellationBps / 2000).clamp(0, 1) * (reply <= 60 ? 1 : (reply <= 240 ? 0.85 : 0.7));
    return RankingWeights.quality * quality +
        RankingWeights.demand * (topDemand == 0 ? 0 : s.demandRaw / topDemand) +
        RankingWeights.reliability * reliability +
        RankingWeights.freshness * s.freshness(now) +
        RankingWeights.availability * math.min(1, s.seats14d / 8) +
        (s.isStarHost ? RankingWeights.starHost : 0);
  }

  /// Best first.
  static List<RankedListing> rank(
    DiscoverRail rail,
    List<ListingSignals> items, {
    required Map<String, double> base,
    required ViewerSignals viewer,
    required DateTime now,
  }) {
    final personal = !viewer.isEmpty && rail != DiscoverRail.trending;
    double raw(ListingSignals s) =>
        (base[s.id] ?? 0) +
        (personal
            ? (viewer.interests.contains(s.categoryId) ? RankingWeights.interest : 0) + RankingWeights.affinity * (viewer.affinity[s.categoryId] ?? 0)
            : 0) +
        (s.km == null ? 0 : RankingWeights.distance * math.max(0, 1 - s.km! / 30)) +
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
          RankingWeights.hostRepeatPenalty * math.max(0, host - RankingWeights.maxPerHost) -
          (mixed ? RankingWeights.categoryRepeatPenalty * math.max(0, category - RankingWeights.categoryFreeSlots) : 0);
      out.add(RankedListing(s.id, value, reasonFor(s, viewer, now)));
    }
    return out..sort((a, b) => _order(a.score, a.id, b.score, b.id));
  }

  static int _order(double a, String aId, double b, String bId) {
    final c = b.compareTo(a);
    return c != 0 ? c : bId.compareTo(aId);
  }

  /// Why this listing is here, in the words the server uses.
  static String? reasonFor(ListingSignals s, ViewerSignals viewer, DateTime now) {
    if (viewer.interests.contains(s.categoryId)) return 'Matches your interests';
    if ((viewer.affinity[s.categoryId] ?? 0) >= 0.5) return 'Because you liked similar trips';
    if (s.km != null && s.km! < 5) return 'Near you';
    if (s.freshness(now) > 0.5) return 'New on Elsewhrr';
    if (s.bookings30d >= 5) return 'Popular this month';
    return null;
  }

  /// One page after [cursor] (`score|id`), and the cursor for the next one.
  /// Null when this is the last page.
  static (List<RankedListing>, String?) page(List<RankedListing> sorted, {String? cursor, int limit = RankingWeights.pageSize}) {
    var rest = sorted;
    if (cursor != null) {
      final bar = cursor.indexOf('|');
      final score = double.parse(cursor.substring(0, bar));
      final id = cursor.substring(bar + 1);
      rest = sorted.where((r) => _order(score, id, r.score, r.id) < 0).toList();
    }
    final items = rest.take(limit.clamp(1, RankingWeights.pageSizeMax)).toList();
    return (items, rest.length > items.length ? '${items.last.score}|${items.last.id}' : null);
  }

  static double kmBetween(double lat1, double lng1, double lat2, double lng2) {
    double rad(double d) => d * math.pi / 180;
    final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
    return 6371 * 2 * math.asin(math.sqrt(a.toDouble()));
  }
}
