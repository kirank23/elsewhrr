import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/quick_filter.dart';
import '../common/customer_providers.dart';

/// What a search on Explore asked for: where, when and who.
class ExploreSearch {
  const ExploreSearch({
    required this.cityId,
    required this.cityName,
    this.areaId,
    this.areaName,
    this.text,
    this.date,
    this.weekend = false,
    this.guests = 1,
    this.nearby = false,
  });

  final String cityId;
  final String cityName;

  /// A neighbourhood, when one was picked instead of the whole city.
  final String? areaId;
  final String? areaName;

  /// An activity, type or host, when one was typed instead of a place.
  final String? text;

  /// The day, in IST, at midnight UTC. Null with [weekend] false is any date.
  final DateTime? date;

  /// From Friday evening to Sunday night.
  final bool weekend;
  final int guests;

  /// Sorted by how far each meeting point is from you.
  final bool nearby;

  /// "Experiences in Bandra", "Experiences near you".
  String get title => text != null
      ? '“$text” in ${areaName ?? cityName}'
      : nearby
          ? 'Experiences near you'
          : 'Experiences in ${areaName ?? cityName}';

  /// "“pottery”", "Nearby", "Bandra" or "Mumbai".
  String get whereLabel =>
      text != null ? '“$text”' : (nearby ? 'Nearby' : (areaName ?? cityName));

  /// "Sat 27 Dec", "This weekend" or "Any date".
  String get dateLabel => weekend
      ? 'This weekend'
      : date == null
          ? 'Any date'
          : DateFormat('EEE d MMM', 'en_US').format(date!);

  /// "2 guests", or "Add guests" for one.
  String get guestsLabel =>
      guests <= 1 ? 'Add guests' : '$guests guests';

  String get subtitle => '$dateLabel · $guestsLabel';

  /// The listings it covers, before any filter.
  ExperienceQuery toQuery({DateTime? now}) {
    final (from, to) = _window(now);
    return ExperienceQuery(
      cityId: cityId,
      text: text ?? '',
      neighbourhoodIds: areaId == null ? const <String>{} : <String>{areaId!},
      from: from,
      to: to,
      guests: guests,
    );
  }

  (DateTime?, DateTime?) _window(DateTime? now) {
    if (date case final d?) {
      final start = fromIst(d.year, d.month, d.day);
      return (start, start.add(const Duration(days: 1)));
    }
    if (!weekend || now == null) return (null, null);
    final today = now.istDate;
    final friday = today.add(Duration(days: (DateTime.friday - today.weekday) % 7));
    final from = fromIst(friday.year, friday.month, friday.day, 17);
    final to = fromIst(friday.year, friday.month, friday.day).add(const Duration(days: 3));
    return (from.isBefore(now) ? now : from, to);
  }

  ExploreSearch copyWith({
    DateTime? Function()? date,
    bool? weekend,
    int? guests,
  }) =>
      ExploreSearch(
        cityId: cityId,
        cityName: cityName,
        areaId: areaId,
        areaName: areaName,
        text: text,
        date: date != null ? date() : this.date,
        weekend: weekend ?? this.weekend,
        guests: guests ?? this.guests,
        nearby: nearby,
      );

  /// For the results route.
  Map<String, String> toParams() => <String, String>{
        'city': cityId,
        'cityName': cityName,
        'area': ?areaId,
        'areaName': ?areaName,
        'q': ?text,
        if (date case final d?) 'date': DateFormat('yyyy-MM-dd').format(d),
        if (weekend) 'weekend': '1',
        if (guests > 1) 'guests': '$guests',
        if (nearby) 'near': '1',
      };

  static ExploreSearch? fromParams(Map<String, String> p) {
    final city = p['city'];
    if (city == null || city.isEmpty) return null;
    final date = DateTime.tryParse(p['date'] ?? '');
    return ExploreSearch(
      cityId: city,
      cityName: p['cityName'] ?? '',
      areaId: p['area'],
      areaName: p['areaName'],
      text: (p['q'] ?? '').trim().isEmpty ? null : p['q']!.trim(),
      date: date == null ? null : DateTime.utc(date.year, date.month, date.day),
      weekend: p['weekend'] == '1',
      guests: int.tryParse(p['guests'] ?? '')?.clamp(1, 20) ?? 1,
      nearby: p['near'] == '1',
    );
  }

  bool sameWhere(ExploreSearch o) =>
      o.cityId == cityId && o.areaId == areaId && o.nearby == nearby && o.text == text;
}

/// Searches made this session, newest first. Feeds "Recent searches" and
/// "Continue your search".
class RecentSearches extends Notifier<List<ExploreSearch>> {
  @override
  List<ExploreSearch> build() => const <ExploreSearch>[];

  void remember(ExploreSearch s) => state = <ExploreSearch>[
        s,
        ...state.where((o) => !o.sameWhere(s)),
      ].take(6).toList();
}

final recentSearchesProvider =
    NotifierProvider<RecentSearches, List<ExploreSearch>>(RecentSearches.new);

/// What Plan my day suggested last, best first. "For you" on Explore starts
/// from these.
class PlanPicks extends Notifier<List<String>> {
  @override
  List<String> build() => const <String>[];

  void remember(Iterable<String> experienceIds) =>
      state = experienceIds.toSet().toList();
}

final planPicksProvider =
    NotifierProvider<PlanPicks, List<String>>(PlanPicks.new);

/// "For you": the plan's picks, then more of the same kinds of thing.
/// Empty until a day has been planned.
final forYouCardsProvider =
    FutureProvider.autoDispose.family<List<ExperienceCardVm>, String>(
  (ref, cityId) async {
    final picks = ref.watch(planPicksProvider);
    if (picks.isEmpty) return const <ExperienceCardVm>[];
    final cards = await ref.watch(cityExperiencesProvider(cityId).future);
    final byId = <String, ExperienceCardVm>{
      for (final c in cards) c.experience.id: c,
    };
    final picked = <ExperienceCardVm>[
      for (final id in picks) ?byId[id],
    ];
    final kinds = <String>{for (final c in picked) c.category.id};
    return <ExperienceCardVm>[
      ...picked,
      for (final c in cards)
        if (kinds.contains(c.category.id) && !picks.contains(c.experience.id)) c,
    ];
  },
);

/// Looked at, not booked: browsing only.
final browsingOnlyProvider =
    FutureProvider.autoDispose<List<ExperienceCardVm>>((ref) async {
  final viewed = await ref.watch(recentlyViewedCardsProvider.future);
  if (viewed.isEmpty) return viewed;
  final booked = <String>{
    for (final t in ref.watch(myTripsProvider).value ?? const <TripVm>[])
      t.experience.id,
  };
  return <ExperienceCardVm>[
    for (final c in viewed)
      if (!booked.contains(c.experience.id)) c,
  ];
});

/// The most booked listings in the city this month. They wear "Trending".
final trendingIdsProvider =
    FutureProvider.autoDispose.family<Set<String>, String>((ref, cityId) async {
  final cards = await ref.watch(
    searchResultsProvider(
      ExperienceQuery(cityId: cityId, quick: const <QuickFilter>{QuickFilter.trending}),
    ).future,
  );
  return <String>{for (final c in cards) c.experience.id};
});

/// Hosted by a Star Host.
final originalsProvider =
    FutureProvider.autoDispose.family<List<ExperienceCardVm>, String>(
  (ref, cityId) => ref.watch(
    searchResultsProvider(ExperienceQuery(cityId: cityId, originalsOnly: true))
        .future,
  ),
);

/// Everything Explore shows, loaded together: one placeholder, then the whole
/// page at once, instead of offers and rails popping in one after another.
/// Each part is cached on its own, so coming back is instant. A part that
/// fails is left out rather than holding up the rest.
final exploreProvider = FutureProvider.autoDispose<HomeFeed>((ref) async {
  final feed = await ref.watch(homeFeedProvider.future);
  final cityId = feed.city.id;
  final signedIn = ref.watch(sessionProvider.select((s) => s.value?.userId)) != null;
  Future<void> part<T>(Future<T> f) => f.then<void>((_) {}, onError: (Object _) {});
  await Future.wait(<Future<void>>[
    part(ref.watch(cityExperiencesProvider(cityId).future)),
    part(ref.watch(trendingIdsProvider(cityId).future)),
    part(ref.watch(originalsProvider(cityId).future)),
    part(ref.watch(forYouCardsProvider(cityId).future)),
    part(ref.watch(browsingOnlyProvider.future)),
    if (signedIn) ...<Future<void>>[
      part(ref.watch(meProvider.future)),
      part(ref.watch(myPromosProvider.future)),
      part(ref.watch(myTripsProvider.future)),
    ],
  ]);
  return feed;
});
