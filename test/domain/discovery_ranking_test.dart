import 'package:elsewhrr/domain/discovery/ranking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2025, 12, 11, 4, 30);
  final old = now.subtract(const Duration(days: 400));
  ListingSignals listing(
    String id, {
    String host = '',
    String category = 'walks',
    double rating = 4.6,
    int reviews = 50,
    int seats = 8,
    int bookings = 0,
    DateTime? at,
    double? km,
  }) => ListingSignals(
    id: id,
    hostId: host.isEmpty ? 'host-$id' : host,
    categoryId: category,
    createdAt: at ?? old,
    ratingAvg: rating,
    ratingCount: reviews,
    seats14d: seats,
    bookings30d: bookings,
    km: km,
  );
  List<String> order(List<ListingSignals> l, {DiscoverRail rail = DiscoverRail.forYou, ViewerSignals viewer = const ViewerSignals()}) => <String>[
    for (final r in DiscoveryRanking.rank(rail, l, base: DiscoveryRanking.baseScores(l, now), viewer: viewer, now: now)) r.id,
  ];

  test('two perfect reviews count less than many good ones', () {
    expect(order(<ListingSignals>[listing('few', rating: 5, reviews: 2), listing('many', rating: 4.7, reviews: 200)]), <String>['many', 'few']);
  });

  test('interests lift a category, except on the trending row', () {
    final l = <ListingSignals>[listing('walk', bookings: 4), listing('food', category: 'food', rating: 4.7)];
    const foodie = ViewerSignals(interests: <String>{'food'});
    expect(order(l, viewer: foodie).first, 'food');
    expect(order(l).first, 'walk');
    expect(order(l, rail: DiscoverRail.trending, viewer: foodie).first, 'walk');
  });

  test('sold out goes last but stays', () {
    expect(order(<ListingSignals>[listing('full', rating: 5, reviews: 300, seats: 0), listing('open', rating: 4)]), <String>['open', 'full']);
  });

  test('a host’s third listing gives way', () {
    final l = <ListingSignals>[for (var i = 0; i < 4; i++) listing('a$i', host: 'a', rating: 4.8), listing('b', rating: 4.5)];
    expect(order(l).indexOf('b'), 2);
  });

  test('reasons, strongest first', () {
    String? why(ListingSignals s, [ViewerSignals v = const ViewerSignals()]) => DiscoveryRanking.reasonFor(s, v, now);
    final fresh = listing('x', at: now.subtract(const Duration(days: 3)), km: 2);
    expect(why(fresh, const ViewerSignals(interests: <String>{'walks'}, affinity: <String, double>{'walks': 1})), 'Matches your interests');
    expect(why(fresh, const ViewerSignals(affinity: <String, double>{'walks': 0.6})), 'Because you liked similar trips');
    expect(why(fresh), 'Near you');
    expect(why(listing('x', at: now.subtract(const Duration(days: 3)))), 'New on Elsewhrr');
    expect(why(listing('x', bookings: 5)), 'Popular this month');
    expect(why(listing('x')), isNull);
  });

  test('affinity: recent bookings outweigh old saves', () {
    final a = ViewerSignals.affinityOf(
      bookings: <(String, DateTime)>[('treks', now.subtract(const Duration(days: 5)))],
      saves: <(String, DateTime)>[('food', now.subtract(const Duration(days: 60))), ('water', now.subtract(const Duration(days: 120)))],
      now: now,
    );
    expect(a['treks'], 1);
    expect(a['food'], lessThan(0.5));
    expect(a.containsKey('water'), isFalse);
  });

  test('pages cover everything once, ties included', () {
    final all = <RankedListing>[for (var i = 0; i < 47; i++) RankedListing('id${i.toString().padLeft(2, '0')}', (i ~/ 5) / 3, null)]
      ..sort((a, b) => b.score != a.score ? b.score.compareTo(a.score) : b.id.compareTo(a.id));
    final seen = <String>[];
    String? cursor;
    var pages = 0;
    do {
      final (items, next) = DiscoveryRanking.page(all, cursor: cursor);
      seen.addAll(items.map((r) => r.id));
      cursor = next;
      pages++;
    } while (cursor != null);
    expect(pages, 3);
    expect(seen, all.map((r) => r.id));
  });
}
