import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/paging.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import 'fetch.dart';

final myHostProvider = StreamProvider.autoDispose<Host?>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(hostRepositoryProvider).watchMyHost();
});

final hostDashboardProvider = StreamProvider.autoDispose<HostDashboardVm?>((ref) => ref.watch(hostRepositoryProvider).watchDashboard());

final hostLinkProvider = StreamProvider.autoDispose<HostLinkVm>((ref) => ref.watch(hostRepositoryProvider).watchHostLink());

final hostListingsProvider = StreamProvider.autoDispose<List<ListingVm>>((ref) => ref.watch(hostRepositoryProvider).watchListings());

final listingDraftProvider = FutureProvider.autoDispose.family<ListingDraft, String?>(
  (ref, id) async => (await ref.read(hostRepositoryProvider).draftFor(id)).fold((v) => v, (f) => throw f),
);

final hostCalendarProvider = StreamProvider.autoDispose.family<List<SlotVm>, String>((ref, id) => ref.watch(hostRepositoryProvider).watchCalendar(id));

/// Sessions across every listing that can take bookings, for the Calendar tab.
final hostAllSlotsProvider = Provider.autoDispose<AsyncValue<List<SlotVm>>>((ref) {
  final listings = ref.watch(hostListingsProvider);
  final list = listings.value;
  if (list == null) return listings.whenData((_) => const <SlotVm>[]);
  final all = <SlotVm>[];
  for (final l in list) {
    final slots = ref.watch(hostCalendarProvider(l.experience.id));
    final value = slots.value;
    if (value == null) return slots;
    all.addAll(value);
  }
  return AsyncData<List<SlotVm>>(all);
});

final emptySeatSlotsProvider = FutureProvider.autoDispose<List<SlotVm>>(
  (ref) => fetchCached(ref, 'empty-seats', () => ref.read(hostRepositoryProvider).emptySeatSlots()),
);

final hostSessionsProvider = StreamProvider.autoDispose<List<SessionVm>>((ref) => ref.watch(hostRepositoryProvider).watchSessions());

final hostSessionProvider = StreamProvider.autoDispose.family<SessionVm?, String>((ref, slotId) => ref.watch(hostRepositoryProvider).watchSession(slotId));

final hostPayoutsProvider = StreamProvider.autoDispose.family<Paged<PayoutVm>, HostPayoutQuery>(
  (ref, q) => ref.watch(hostRepositoryProvider).watchPayouts(q),
);

final hostEarningsProvider = StreamProvider.autoDispose<EarningsVm>((ref) => ref.watch(hostRepositoryProvider).watchEarnings());

final hostReviewsProvider = StreamProvider.autoDispose<HostReviewsVm>((ref) => ref.watch(hostRepositoryProvider).watchReviews());

/// Fresh every time: who has booked can change at any moment.
final cancelPreviewProvider = FutureProvider.autoDispose.family<CancelSessionVm, String>(
  (ref, slotId) async => (await ref.read(hostRepositoryProvider).cancelPreview(slotId)).fold((v) => v, (f) => throw f),
);

/// Our fee on a new booking, per category.
final feeRateProvider = FutureProvider.autoDispose.family<int, String>(
  (ref, categoryId) async => (await ref.read(hostRepositoryProvider).commissionRateFor(categoryId)).fold((v) => v, (f) => throw f),
);

final starHostProvider = FutureProvider.autoDispose<StarHostVm>((ref) => fetchCached(ref, 'star-host', () => ref.read(hostRepositoryProvider).starHost()));

final _rateChangesProvider = StreamProvider.autoDispose<List<CommissionRule>>((ref) => ref.watch(commissionRepositoryProvider).watchRules());

final hostCommissionProvider = FutureProvider.autoDispose<HostCommissionVm>(
  (ref) {
    // Only an admin changes rates; read them again whenever one does.
    ref.watch(_rateChangesProvider);
    return fetchCached(ref, 'host-commission', () => ref.read(commissionRepositoryProvider).forMyHost());
  },
);

final myApplicationProvider = StreamProvider.autoDispose<HostApplication?>((ref) => ref.watch(hostRepositoryProvider).watchMyApplication());
