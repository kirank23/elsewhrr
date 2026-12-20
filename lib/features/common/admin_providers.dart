import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../passport/domain/area_progress.dart';
import 'fetch.dart';

final adminOverviewProvider = FutureProvider.autoDispose<AdminOverviewVm>(
  (ref) => fetchCached(ref, 'admin-overview', () => ref.read(adminRepositoryProvider).overview()),
);

final listingQueueProvider = StreamProvider.autoDispose.family<List<ListingReviewVm>, ListingQueueFilter>(
  (ref, f) => ref.watch(listingReviewRepositoryProvider).watchQueue(filter: f),
);

final listingDecidedProvider = StreamProvider.autoDispose<List<ListingReviewVm>>((ref) => ref.watch(listingReviewRepositoryProvider).watchDecided());

/// One review from either the queue or the decided list.
final listingReviewProvider = Provider.autoDispose.family<AsyncValue<ListingReviewVm?>, String>((ref, id) {
  final q = ref.watch(listingQueueProvider(ListingQueueFilter.all));
  final d = ref.watch(listingDecidedProvider);
  if (q.isLoading || d.isLoading) return const AsyncValue<ListingReviewVm?>.loading();
  if (q.hasError) return AsyncValue<ListingReviewVm?>.error(q.error!, q.stackTrace ?? StackTrace.current);
  final all = <ListingReviewVm>[...?q.value, ...?d.value];
  return AsyncValue<ListingReviewVm?>.data(all.where((r) => r.review.id == id).firstOrNull);
});

final hostApplicationsProvider = StreamProvider.autoDispose<List<HostApplicationVm>>((ref) => ref.watch(adminRepositoryProvider).watchApplications());

final adminBookingSearchProvider = FutureProvider.autoDispose.family<List<AdminBookingVm>, String>(
  (ref, q) => fetchCached(ref, 'admin-bookings:$q', () => ref.read(adminRepositoryProvider).searchBookings(q)),
);

final adminBookingProvider = FutureProvider.autoDispose.family<AdminBookingVm, String>(
  (ref, id) => fetchCached(ref, 'admin-booking:$id', () => ref.read(adminRepositoryProvider).booking(id)),
);

final reportsProvider = StreamProvider.autoDispose<List<Report>>((ref) => ref.watch(adminRepositoryProvider).watchReports());

final deletionRequestsProvider = StreamProvider.autoDispose<List<DeletionRequest>>((ref) => ref.watch(adminRepositoryProvider).watchDeletionRequests());

final adminPayoutsProvider = StreamProvider.autoDispose.family<List<AdminPayoutVm>, PayoutStatus>(
  (ref, s) => ref.watch(adminRepositoryProvider).watchPayouts(s),
);

final commissionRulesProvider = StreamProvider.autoDispose<List<CommissionRule>>((ref) => ref.watch(commissionRepositoryProvider).watchRules());

final commissionNoticesProvider = StreamProvider.autoDispose<List<CommissionNotice>>((ref) => ref.watch(commissionRepositoryProvider).watchNotices());

final adminPromosProvider = StreamProvider.autoDispose<List<PromoStatsVm>>((ref) => ref.watch(adminRepositoryProvider).watchPromos());

final dealsOnHomeProvider = StreamProvider.autoDispose<bool>((ref) => ref.watch(adminRepositoryProvider).watchDealsOnHome());

final adminAreasProvider = StreamProvider.autoDispose.family<List<AdminAreaVm>, String>((ref, cityId) => ref.watch(adminRepositoryProvider).watchAreas(cityId));

final supportInboxProvider = StreamProvider.autoDispose<List<TicketVm>>((ref) => ref.watch(supportRepositoryProvider).watchInbox());

final analyticsProvider = FutureProvider.autoDispose<AnalyticsVm>(
  (ref) => fetchCached(ref, 'admin-analytics', () => ref.read(adminRepositoryProvider).analytics()),
);

final auditProvider = StreamProvider.autoDispose<List<AuditVm>>((ref) => ref.watch(adminRepositoryProvider).watchAudit());

final adminFaqsProvider = FutureProvider.autoDispose<HelpCenterVm>(
  (ref) => fetchCached(ref, 'admin-faqs', () => ref.read(supportRepositoryProvider).helpCenter()),
);

final adminLegalProvider = FutureProvider.autoDispose<List<LegalDocument>>(
  (ref) => fetchCached(ref, 'admin-legal', () => ref.read(legalRepositoryProvider).latest()),
);

final hostNamesProvider = FutureProvider.autoDispose<Map<String, String>>(
  (ref) => fetchCached(ref, 'host-names', () => ref.read(adminRepositoryProvider).hostNames()),
);

final paymentIssuesProvider = StreamProvider.autoDispose<PaymentIssuesVm>((ref) => ref.watch(adminRepositoryProvider).watchPaymentIssues());

final payoutBatchProvider = StreamProvider.autoDispose<PayoutBatchVm>((ref) => ref.watch(adminRepositoryProvider).watchPayoutBatch());

final weekendDropsProvider = StreamProvider.autoDispose<List<WeekendDropVm>>((ref) => ref.watch(adminRepositoryProvider).watchWeekendDrops());

final homeRankingProvider = StreamProvider.autoDispose<HomeRankingVm>((ref) => ref.watch(adminRepositoryProvider).watchHomeRanking());

/// Counts shown next to menu items: payment issues needing action and host
/// applications waiting for a decision.
final adminMenuCountsProvider = Provider.autoDispose<Map<String, int>>((ref) {
  final issues = ref.watch(paymentIssuesProvider).value?.needAction ?? 0;
  final apps = ref.watch(hostApplicationsProvider).value ?? const <HostApplicationVm>[];
  final waiting = apps
      .where((a) => a.application.status == HostApplicationStatus.submitted || a.application.status == HostApplicationStatus.trialScheduled)
      .length;
  return <String, int>{Routes.adminPayments: issues, Routes.adminApplications: waiting};
});

final adminPassportRulesProvider = StreamProvider.autoDispose<PassportRules>((ref) => ref.watch(adminRepositoryProvider).watchPassportRules());
