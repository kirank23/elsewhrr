import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/providers.dart';
import 'fetch.dart';

final myHostProvider = StreamProvider.autoDispose<Host?>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(hostRepositoryProvider).watchMyHost();
});

final hostDashboardProvider = StreamProvider.autoDispose<HostDashboardVm?>((ref) => ref.watch(hostRepositoryProvider).watchDashboard());

final hostListingsProvider = StreamProvider.autoDispose<List<ListingVm>>((ref) => ref.watch(hostRepositoryProvider).watchListings());

final listingDraftProvider = FutureProvider.autoDispose.family<ListingDraft, String?>(
  (ref, id) => fetchCached(ref, 'draft:${id ?? 'new'}', () => ref.read(hostRepositoryProvider).draftFor(id)),
);

final hostCalendarProvider = StreamProvider.autoDispose.family<List<SlotVm>, String>((ref, id) => ref.watch(hostRepositoryProvider).watchCalendar(id));

final emptySeatSlotsProvider = FutureProvider.autoDispose<List<SlotVm>>(
  (ref) => fetchCached(ref, 'empty-seats', () => ref.read(hostRepositoryProvider).emptySeatSlots()),
);

final hostSessionsProvider = StreamProvider.autoDispose<List<SessionVm>>((ref) => ref.watch(hostRepositoryProvider).watchSessions());

final hostSessionProvider = StreamProvider.autoDispose.family<SessionVm?, String>((ref, slotId) => ref.watch(hostRepositoryProvider).watchSession(slotId));

final hostEarningsProvider = StreamProvider.autoDispose<EarningsVm>((ref) => ref.watch(hostRepositoryProvider).watchEarnings());

final starHostProvider = FutureProvider.autoDispose<StarHostVm>((ref) => fetchCached(ref, 'star-host', () => ref.read(hostRepositoryProvider).starHost()));

final hostCommissionProvider = FutureProvider.autoDispose<HostCommissionVm>(
  (ref) => fetchCached(ref, 'host-commission', () => ref.read(commissionRepositoryProvider).forMyHost()),
);

final myApplicationProvider = StreamProvider.autoDispose<HostApplication?>((ref) => ref.watch(hostRepositoryProvider).watchMyApplication());
