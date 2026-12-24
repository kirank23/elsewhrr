import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/paging.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../passport/domain/area_progress.dart';
import 'fetch.dart';

final adminOverviewProvider = FutureProvider.autoDispose<AdminOverviewVm>(
  (ref) => fetchCached(ref, 'admin-overview', () => ref.read(adminRepositoryProvider).overview()),
);

final salesProvider = FutureProvider.autoDispose.family<SalesVm, SalesQuery>(
  (ref, q) => fetchCached(ref, 'admin-sales:${q.from}:${q.to}:${q.text}', () => ref.read(adminRepositoryProvider).sales(q)),
);

final listingReviewsProvider = StreamProvider.autoDispose.family<Paged<ListingReviewVm>, ListingReviewQuery>(
  (ref, q) => ref.watch(listingReviewRepositoryProvider).watchReviews(q),
);

final listingReviewProvider = StreamProvider.autoDispose.family<ListingReviewVm?, String>(
  (ref, id) => ref.watch(listingReviewRepositoryProvider).watchReview(id),
);

final nextListingReviewProvider = StreamProvider.autoDispose.family<String?, String>(
  (ref, id) => ref.watch(listingReviewRepositoryProvider).watchNextWaiting(id),
);

final hostApplicationsProvider = StreamProvider.autoDispose<List<HostApplicationVm>>((ref) => ref.watch(adminRepositoryProvider).watchApplications());

final adminBookingSearchProvider = FutureProvider.autoDispose.family<Paged<AdminBookingVm>, BookingQuery>(
  (ref, q) => fetchCached(ref, 'admin-bookings:${q.hashCode}', () => ref.read(adminRepositoryProvider).searchBookings(q)),
);

final adminBookingProvider = FutureProvider.autoDispose.family<AdminBookingVm, String>(
  (ref, id) => fetchCached(ref, 'admin-booking:$id', () => ref.read(adminRepositoryProvider).booking(id)),
);

final reportsProvider = StreamProvider.autoDispose<List<Report>>((ref) => ref.watch(adminRepositoryProvider).watchReports());

final deletionRequestsProvider = StreamProvider.autoDispose<List<DeletionRequest>>((ref) => ref.watch(adminRepositoryProvider).watchDeletionRequests());

final adminPayoutsProvider = StreamProvider.autoDispose.family<Paged<AdminPayoutVm>, PayoutQuery>(
  (ref, q) => ref.watch(adminRepositoryProvider).watchPayouts(q),
);

final commissionRulesProvider = StreamProvider.autoDispose<List<CommissionRule>>((ref) => ref.watch(commissionRepositoryProvider).watchRules());

final adminPromosProvider = StreamProvider.autoDispose<List<PromoStatsVm>>((ref) => ref.watch(adminRepositoryProvider).watchPromos());

final scratchCardsOnProvider = StreamProvider.autoDispose<bool>((ref) => ref.watch(adminRepositoryProvider).watchScratchCardsOn());

final hostLinksOnProvider = StreamProvider.autoDispose<bool>((ref) => ref.watch(adminRepositoryProvider).watchHostLinksOn());

final dealsOnHomeProvider = StreamProvider.autoDispose<bool>((ref) => ref.watch(adminRepositoryProvider).watchDealsOnHome());

final adminAreasProvider = StreamProvider.autoDispose.family<List<AdminAreaVm>, String>((ref, cityId) => ref.watch(adminRepositoryProvider).watchAreas(cityId));

final supportInboxProvider = StreamProvider.autoDispose<List<TicketVm>>((ref) => ref.watch(supportRepositoryProvider).watchInbox());

final analyticsProvider = FutureProvider.autoDispose.family<AnalyticsVm, AnalyticsQuery>(
  (ref, q) => fetchCached(ref, 'admin-analytics:${q.from}:${q.to}:${q.cityId}:${q.text}', () => ref.read(adminRepositoryProvider).analytics(q)),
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
