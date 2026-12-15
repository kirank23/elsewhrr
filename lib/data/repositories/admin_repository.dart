import '../../core/result.dart';
import '../enums/enums.dart';
import '../models/models.dart';

class KpiPoint {
  const KpiPoint(this.day, this.value);
  final DateTime day;
  final int value;
}

class AdminOverviewVm {
  const AdminOverviewVm({
    required this.gmv30dPaise,
    required this.bookings30d,
    required this.commission30dPaise,
    required this.takeRateBps,
    required this.activeHosts,
    required this.pendingReviews,
    required this.pendingApplications,
    required this.openSafetyTickets,
    required this.gmvDaily,
    required this.bookingsDaily,
  });

  final int gmv30dPaise;
  final int bookings30d;
  final int commission30dPaise;
  final int takeRateBps;
  final int activeHosts;
  final int pendingReviews;
  final int pendingApplications;
  final int openSafetyTickets;
  final List<KpiPoint> gmvDaily;
  final List<KpiPoint> bookingsDaily;
}

class HostApplicationVm {
  const HostApplicationVm({required this.application, required this.applicantName, required this.cityName, required this.checklist});

  final HostApplication application;
  final String applicantName;
  final String cityName;
  final Map<String, bool> checklist;
}

class AdminBookingVm {
  const AdminBookingVm({
    required this.booking,
    required this.customer,
    required this.experienceTitle,
    required this.hostName,
    required this.slotStart,
    required this.refunds,
    required this.payments,
  });

  final Booking booking;
  final Profile customer;
  final String experienceTitle;
  final String hostName;
  final DateTime slotStart;
  final List<Refund> refunds;
  final List<Payment> payments;

  int get platformNetPaise =>
      booking.commissionPaise - (booking.promoFundedBy == FundedBy.platform ? booking.promoDiscountPaise : 0) - booking.creditsUsedPaise;
}

class AdminPayoutVm {
  const AdminPayoutVm({required this.payout, required this.hostName, required this.bookingCode, required this.experienceTitle});

  final Payout payout;
  final String hostName;
  final String bookingCode;
  final String experienceTitle;
}

class PromoStatsVm {
  const PromoStatsVm({required this.promo, required this.redemptions, required this.discountGivenPaise});

  final PromoCode promo;
  final int redemptions;
  final int discountGivenPaise;
}

class AnalyticsVm {
  const AnalyticsVm({
    required this.lossMaking,
    required this.dealBookings,
    required this.dealSharePct,
    required this.topExperiences,
    required this.overusingDeals,
  });

  final List<AdminBookingVm> lossMaking;
  final int dealBookings;
  final int dealSharePct;
  final List<(Experience, int bookings, int gmvPaise)> topExperiences;
  final List<Experience> overusingDeals;
}

class AuditVm {
  const AuditVm({required this.entry, required this.adminName});
  final AdminAuditLog entry;
  final String adminName;
}

abstract interface class AdminRepository {
  Future<AppResult<AdminOverviewVm>> overview();
  Stream<List<HostApplicationVm>> watchApplications();
  Future<AppResult<void>> scheduleTrial(String applicationId, DateTime at);
  Future<AppResult<void>> decideApplication(String applicationId, {required bool approve, String? note});

  Future<AppResult<List<AdminBookingVm>>> searchBookings(String query);
  Future<AppResult<AdminBookingVm>> booking(String bookingId);
  Future<AppResult<void>> manualRefund(String bookingId, int amountPaise, String reason);
  Stream<List<DeletionRequest>> watchDeletionRequests();
  Stream<List<Report>> watchReports();
  Future<AppResult<void>> resolveReport(String reportId);

  Stream<List<AdminPayoutVm>> watchPayouts(PayoutStatus status);
  Future<AppResult<int>> releasePayouts(List<String> payoutIds);

  Stream<List<PromoStatsVm>> watchPromos();
  Future<AppResult<PromoCode>> savePromo(PromoCode promo);
  Future<AppResult<void>> setPromoActive(String id, bool active);

  Future<AppResult<Quest>> createQuest({
    required String name,
    required String cityId,
    required String description,
    required DateTime startsAt,
    required DateTime endsAt,
    required List<String> experienceIds,
    required QuestRule rule,
    required int requiredCount,
    required BadgeCategory badgeCategory,
    required BadgeTier badgeTier,
    String? rewardPromoId,
    required int xpReward,
  });

  Future<AppResult<FaqArticle>> saveFaq(FaqArticle article);
  Future<AppResult<LegalDocument>> publishLegal(LegalDocType type, String title, String bodyMd);

  /// Sends a "weekend drop" notification to everyone in a city; returns recipients.
  Future<AppResult<int>> broadcast({required String cityId, required String title, required String body, required String deepLink});

  Future<AppResult<AnalyticsVm>> analytics();

  /// Host id → display name, for labelling host-specific rows.
  Future<AppResult<Map<String, String>>> hostNames();
  Stream<List<AuditVm>> watchAudit();
}
