import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/refunds/refund_calculator.dart';
import 'fetch.dart';

/// The signed-in user's profile summary.
final meProvider = StreamProvider<MeVm?>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(profileRepositoryProvider).watchMe();
});

final citiesProvider = FutureProvider<List<City>>((ref) => fetchCached(
    ref, 'cities', () => ref.read(cityRepositoryProvider).cities()));

final neighbourhoodsProvider =
    FutureProvider.family<List<Neighbourhood>, String>(
  (ref, cityId) => fetchCached(ref, 'hoods:$cityId',
      () => ref.read(cityRepositoryProvider).neighbourhoods(cityId)),
);

/// Selected city id with a safe fallback to the first live city.
final currentCityProvider = FutureProvider<City>((ref) async {
  final selected = await ref.watch(selectedCityProvider.future);
  if (selected != null) return selected;
  final all = await ref.watch(citiesProvider.future);
  return all.firstWhere((c) => c.isLive, orElse: () => all.first);
});

final categoriesProvider = FutureProvider<List<ExperienceCategory>>(
  (ref) => fetchCached(ref, 'categories',
      () => ref.read(experienceRepositoryProvider).categories()),
);

final homeFeedProvider = FutureProvider.autoDispose<HomeFeed>((ref) async {
  final city = await ref.watch(currentCityProvider.future);
  return fetchCached(ref, 'home:${city.id}',
      () => ref.read(experienceRepositoryProvider).homeFeed(city.id));
});

final searchResultsProvider =
    FutureProvider.autoDispose.family<List<ExperienceCardVm>, ExperienceQuery>(
  (ref, q) => fetchCached(ref, 'search:${q.hashCode}',
      () => ref.read(experienceRepositoryProvider).search(q)),
);

final dealsProvider = FutureProvider.autoDispose
    .family<List<ExperienceCardVm>, DealWindow>((ref, window) async {
  final city = await ref.watch(currentCityProvider.future);
  return fetchCached(ref, 'deals:${city.id}:${window.name}',
      () => ref.read(experienceRepositoryProvider).deals(city.id, window));
});

final mysteryProvider = FutureProvider.autoDispose<MysteryVm>((ref) async {
  final city = await ref.watch(currentCityProvider.future);
  return fetchCached(ref, 'mystery:${city.id}',
      () => ref.read(experienceRepositoryProvider).mystery(city.id));
});

final experienceDetailProvider =
    StreamProvider.autoDispose.family<ExperienceDetailVm?, String>(
  (ref, slug) => ref.watch(experienceRepositoryProvider).watchDetail(slug),
);

final wishlistCardsProvider =
    StreamProvider.autoDispose<List<ExperienceCardVm>>(
        (ref) => ref.watch(wishlistRepositoryProvider).watchCards());

/// In-session browsing history for the Explore surface.
class RecentlyViewedIdsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const <String>[];

  void remember(String experienceId) {
    if (state.isNotEmpty && state.first == experienceId) return;
    state = <String>[
      experienceId,
      ...state.where((id) => id != experienceId),
    ].take(12).toList();
  }

  void clear() => state = const <String>[];
}

final recentlyViewedIdsProvider =
    NotifierProvider<RecentlyViewedIdsNotifier, List<String>>(
  RecentlyViewedIdsNotifier.new,
);

final recentlyViewedCardsProvider =
    FutureProvider.autoDispose<List<ExperienceCardVm>>((ref) async {
  final ids = ref.watch(recentlyViewedIdsProvider);
  if (ids.isEmpty) return const <ExperienceCardVm>[];
  final city = await ref.watch(currentCityProvider.future);
  final cards = await ref.watch(cityExperiencesProvider(city.id).future);
  final byId = <String, ExperienceCardVm>{
    for (final card in cards) card.experience.id: card
  };
  return <ExperienceCardVm>[
    for (final id in ids)
      if (byId[id] case final card?) card
  ];
});

void rememberRecentlyViewed(WidgetRef ref, String experienceId) {
  ref.read(recentlyViewedIdsProvider.notifier).remember(experienceId);
}

final myTripsProvider = StreamProvider.autoDispose<List<TripVm>>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(bookingRepositoryProvider).watchMyTrips();
});

final bookingProvider = StreamProvider.autoDispose
    .family<BookingDetailVm?, String>(
        (ref, code) => ref.watch(bookingRepositoryProvider).watchBooking(code));

final creditSummaryProvider = StreamProvider.autoDispose<CreditSummary>(
    (ref) => ref.watch(creditRepositoryProvider).watchSummary());

final paymentMethodsProvider = StreamProvider.autoDispose<List<PaymentMethod>>(
    (ref) => ref.watch(paymentRepositoryProvider).watchMethods());

final paymentHistoryProvider =
    StreamProvider.autoDispose<List<PaymentHistoryVm>>(
        (ref) => ref.watch(paymentRepositoryProvider).watchHistory());

final myPromosProvider = FutureProvider.autoDispose<List<PromoVm>>((ref) =>
    fetchCached(
        ref, 'promos', () => ref.read(promoRepositoryProvider).myCodes()));

final shareLinkProvider = StreamProvider.autoDispose
    .family<ShareLinkVm, String>(
        (ref, token) => ref.watch(paymentRepositoryProvider).watchShare(token));

final paymentStatusProvider =
    StreamProvider.autoDispose.family<PaymentStatusVm, String>(
  (ref, orderId) => ref.watch(paymentRepositoryProvider).watchPayment(orderId),
);

/// Where a booking can move to. Keyed by the booking, so it refreshes when
/// the booking changes.
final rescheduleOptionsProvider =
    FutureProvider.autoDispose.family<List<RescheduleOption>, Booking>(
  (ref, b) async =>
      (await ref.read(bookingRepositoryProvider).rescheduleOptions(b.id))
          .fold((v) => v, (f) => throw f),
);

/// What cancelling a booking now would pay back.
final refundQuoteProvider =
    FutureProvider.autoDispose.family<RefundQuote, Booking>(
  (ref, b) async =>
      (await ref.read(bookingRepositoryProvider).refundQuote(b.id))
          .fold((v) => v, (f) => throw f),
);

final cityExperiencesProvider =
    FutureProvider.autoDispose.family<List<ExperienceCardVm>, String>(
  (ref, cityId) => fetchCached(
      ref,
      'city-exp:$cityId',
      () => ref
          .read(experienceRepositoryProvider)
          .search(ExperienceQuery(cityId: cityId))),
);
