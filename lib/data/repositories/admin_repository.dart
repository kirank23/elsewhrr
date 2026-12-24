import '../../core/paging.dart';
import '../../core/result.dart';
import '../../domain/commission/host_link.dart';
import '../../domain/discovery/ranking.dart';
import '../../features/passport/domain/area_progress.dart';
import '../enums/enums.dart';
import '../models/models.dart';
import 'config_repository.dart';

class KpiPoint {
  const KpiPoint(this.day, this.value);
  final DateTime day;
  final int value;
}

class AdminOverviewVm {
  const AdminOverviewVm({
    required this.activeHosts,
    required this.pendingReviews,
    required this.pendingApplications,
    required this.openSafetyTickets,
    required this.attention,
  });

  final int activeHosts;
  final int pendingReviews;
  final int pendingApplications;
  final int openSafetyTickets;
  final AttentionVm attention;
}

/// Paid bookings made between two days in India, both included, optionally
/// only those of hosts or experiences matching [text].
class SalesQuery {
  const SalesQuery({required this.from, required this.to, this.text = ''});

  final DateTime from;
  final DateTime to;
  final String text;

  @override
  bool operator ==(Object other) => other is SalesQuery && other.from == from && other.to == to && other.text == text;

  @override
  int get hashCode => Object.hash(from, to, text);
}

class SalesVm {
  const SalesVm({
    required this.gmvPaise,
    required this.bookings,
    required this.commissionPaise,
    required this.takeRateBps,
    required this.byMonth,
    required this.gmvPoints,
    required this.bookingPoints,
  });

  final int gmvPaise;
  final int bookings;
  final int commissionPaise;
  final int takeRateBps;

  /// One point a month instead of one a day, for long spans.
  final bool byMonth;
  final List<KpiPoint> gmvPoints;
  final List<KpiPoint> bookingPoints;
}

/// The Overview's "Needs attention" tiles.
class AttentionVm {
  const AttentionVm({
    required this.paymentIssues,
    required this.disputes,
    this.nextRespondBy,
    this.oldestApplication,
    required this.editsToLive,
    required this.fridayPayoutPaise,
    required this.payoutsReady,
    required this.payoutsWaiting,
  });

  final int paymentIssues;
  final int disputes;

  /// The earliest date a dispute must be answered by.
  final DateTime? nextRespondBy;

  /// When the oldest open host application came in.
  final DateTime? oldestApplication;

  /// Listings in review that are edits to a live listing.
  final int editsToLive;
  final int fridayPayoutPaise;

  /// Hosts ready to be paid, and hosts whose payout is waiting (KYC or a hold).
  final int payoutsReady;
  final int payoutsWaiting;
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
    required this.slot,
    required this.refunds,
    required this.payments,
  });

  final Booking booking;
  final Profile customer;
  final String experienceTitle;
  final String hostName;
  final DateTime slotStart;
  final Slot slot;
  final List<Refund> refunds;
  final List<Payment> payments;

  int get platformNetPaise =>
      booking.earnedCommissionPaise - (booking.promoFundedBy == FundedBy.platform ? booking.promoDiscountPaise : 0) - booking.creditsUsedPaise;
}

class AdminPayoutVm {
  const AdminPayoutVm({required this.payout, required this.hostName, required this.bookingCode, required this.experienceTitle});

  final Payout payout;
  final String hostName;
  final String bookingCode;
  final String experienceTitle;
}

/// What the admin is looking for on the bookings page. Dates are days in
/// India, both included: the session's, or the day it was booked.
class BookingQuery {
  const BookingQuery({this.text = '', this.from, this.to, this.byBookedDay = false, this.status, this.page = 0});

  /// Booking code, or the guest's name, username or phone.
  final String text;
  final DateTime? from;
  final DateTime? to;
  final bool byBookedDay;
  final BookingStatus? status;
  final int page;

  bool get isEmpty => text.isEmpty && from == null && to == null && status == null;

  @override
  bool operator ==(Object other) =>
      other is BookingQuery &&
      other.text == text &&
      other.from == from &&
      other.to == to &&
      other.byBookedDay == byBookedDay &&
      other.status == status &&
      other.page == page;

  @override
  int get hashCode => Object.hash(text, from, to, byBookedDay, status, page);
}

/// Payouts of one status, by host, booking code or experience, and by the days
/// in India they were paid on (or are due on), both included.
class PayoutQuery {
  const PayoutQuery({this.status = PayoutStatus.paid, this.text = '', this.from, this.to, this.page = 0});

  final PayoutStatus status;
  final String text;
  final DateTime? from;
  final DateTime? to;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is PayoutQuery && other.status == status && other.text == text && other.from == from && other.to == to && other.page == page;

  @override
  int get hashCode => Object.hash(status, text, from, to, page);
}

class PromoStatsVm {
  const PromoStatsVm({
    required this.promo,
    required this.redemptions,
    required this.discountGivenPaise,
    this.spent = false,
    this.onHome = true,
    this.isCardOffer = false,
  });

  final PromoCode promo;
  final int redemptions;
  final int discountGivenPaise;

  /// Its budget has nothing left, so it has stopped working.
  final bool spent;

  /// Shown under "Offers for you" on Home while it runs.
  final bool onHome;

  /// A bank or card offer: shown openly. Other codes are scratch cards.
  final bool isCardOffer;
}

/// What the Analytics page looks at. Days in India, both included.
class AnalyticsQuery {
  const AnalyticsQuery({required this.from, required this.to, this.cityId, this.text = ''});

  final DateTime from;
  final DateTime to;
  final String? cityId;

  /// Host or experience.
  final String text;

  @override
  bool operator ==(Object other) => other is AnalyticsQuery && other.from == from && other.to == to && other.cityId == cityId && other.text == text;

  @override
  int get hashCode => Object.hash(from, to, cityId, text);
}

/// What a chart can show over time.
enum AnalyticsMetric {
  gmv('GMV'),
  bookings('Bookings'),
  guests('Guests'),
  commission('Commission'),
  newCustomers('New customers');

  const AnalyticsMetric(this.label);
  final String label;

  bool get isMoney => this == gmv || this == commission;
}

enum AnalyticsGroup {
  experience('Experiences'),
  host('Hosts'),
  category('Categories'),
  city('Cities');

  const AnalyticsGroup(this.label);
  final String label;
}

class AnalyticsRow {
  const AnalyticsRow({
    required this.id,
    required this.label,
    required this.bookings,
    required this.guests,
    required this.gmvPaise,
    required this.commissionPaise,
  });

  final String id;
  final String label;
  final int bookings;
  final int guests;
  final int gmvPaise;
  final int commissionPaise;
}

/// The totals of one stretch of days, by the day a booking was made.
class AnalyticsTotals {
  const AnalyticsTotals({
    required this.gmvPaise,
    required this.bookings,
    required this.guests,
    required this.commissionPaise,
    required this.customers,
    required this.newCustomers,
    required this.cancelled,
    required this.refundedPaise,
    required this.dealBookings,
    required this.promoPaise,
    required this.creditsPaise,
    required this.linkBookings,
    required this.linkGivenUpPaise,
    required this.seats,
    required this.seatsBooked,
  });

  final int gmvPaise;
  final int bookings;
  final int guests;
  final int commissionPaise;
  final int customers;

  /// Booked for the first time ever.
  final int newCustomers;
  final int cancelled;
  final int refundedPaise;
  final int dealBookings;

  /// Discounts and credits Elsewhrr paid for.
  final int promoPaise;
  final int creditsPaise;

  /// New customers' bookings from hosts' own links, and the commission they'd
  /// have earned.
  final int linkBookings;
  final int linkGivenUpPaise;

  /// In sessions already held.
  final int seats;
  final int seatsBooked;

  int get averagePaise => bookings == 0 ? 0 : gmvPaise ~/ bookings;
  int get keptPaise => commissionPaise - promoPaise - creditsPaise;
  int get cancelledPct => bookings + cancelled == 0 ? 0 : (cancelled * 100 / (bookings + cancelled)).round();
  int get dealPct => bookings == 0 ? 0 : (dealBookings * 100 / bookings).round();
  int get filledPct => seats == 0 ? 0 : (seatsBooked * 100 / seats).round();
}

class AnalyticsVm {
  const AnalyticsVm({
    required this.cities,
    required this.now,
    required this.before,
    required this.days,
    required this.byMonth,
    required this.points,
    required this.groups,
    required this.weekdays,
    required this.lossMaking,
    required this.overusingDeals,
  });

  /// Every city with a listing, to filter by, open to customers or not.
  final List<City> cities;

  final AnalyticsTotals now;

  /// The same number of days just before.
  final AnalyticsTotals before;
  final int days;
  final bool byMonth;
  final Map<AnalyticsMetric, List<KpiPoint>> points;
  final Map<AnalyticsGroup, List<AnalyticsRow>> groups;

  /// Guests by the weekday of their session, Monday first.
  final List<int> weekdays;
  final List<AdminBookingVm> lossMaking;
  final List<Experience> overusingDeals;
}

// ---------------------------------------------------------------- payments

/// What an admin can do about a payment issue.
enum PaymentIssueAction {
  retryRefund('Retry refund'),
  giveCredits('Give credits'),
  sendProof('Send check-in proof'),
  acceptAndRefund('Accept and refund'),
  offerAnotherDate('Offer another date'),
  fetchFromGateway('Fetch from Razorpay'),
  markDone('Mark done');

  const PaymentIssueAction(this.label);
  final String label;

  static List<PaymentIssueAction> forKind(PaymentIssueKind kind) => switch (kind) {
    PaymentIssueKind.refundFailed => const <PaymentIssueAction>[retryRefund, giveCredits],
    PaymentIssueKind.dispute => const <PaymentIssueAction>[sendProof, acceptAndRefund],
    PaymentIssueKind.latePayment => const <PaymentIssueAction>[offerAnotherDate, markDone],
    PaymentIssueKind.ledgerMismatch => const <PaymentIssueAction>[fetchFromGateway, markDone],
  };
}

class PaymentIssueVm {
  const PaymentIssueVm({required this.issue, this.bookingCode, this.guestName, this.experienceTitle, this.paymentLabel});

  final PaymentIssue issue;
  final String? bookingCode;
  final String? guestName;
  final String? experienceTitle;

  /// "Card chargeback" and similar, when it helps.
  final String? paymentLabel;

  List<PaymentIssueAction> get actions => issue.status == PaymentIssueStatus.open
      ? PaymentIssueAction.forKind(issue.kind)
      : (issue.kind == PaymentIssueKind.dispute && issue.status == PaymentIssueStatus.waiting
            ? const <PaymentIssueAction>[PaymentIssueAction.acceptAndRefund]
            : const <PaymentIssueAction>[]);
}

class WebhookEventVm {
  const WebhookEventVm({required this.event, required this.gatewayId, required this.result});

  final WebhookEvent event;
  final String gatewayId;

  /// What the event did, in words.
  final String result;
}

class PaymentIssuesVm {
  const PaymentIssuesVm({required this.issues, required this.resolved, required this.events, required this.capturedTodayPaise, required this.capturedToday});

  /// Open first, then waiting on the bank.
  final List<PaymentIssueVm> issues;

  /// Recently closed, newest first.
  final List<PaymentIssueVm> resolved;
  final List<WebhookEventVm> events;
  final int capturedTodayPaise;
  final int capturedToday;

  int get needAction => issues.where((i) => i.issue.status == PaymentIssueStatus.open).length;
  Iterable<PaymentIssueVm> get disputes => issues.where((i) => i.issue.kind == PaymentIssueKind.dispute);
  DateTime? get nextRespondBy {
    final dates = disputes.map((d) => d.issue.respondBy).whereType<DateTime>().toList()..sort();
    return dates.firstOrNull;
  }

  DateTime? get oldest => issues.isEmpty ? null : issues.map((i) => i.issue.createdAt).reduce((a, b) => a.isBefore(b) ? a : b);
}

// ---------------------------------------------------------------- payouts

/// One host's line in a Friday batch.
class PayoutBatchRowVm {
  const PayoutBatchRowVm({
    required this.hostId,
    required this.hostName,
    required this.sessions,
    required this.grossPaise,
    required this.feePaise,
    required this.gstPaise,
    required this.payoutPaise,
    required this.payoutIds,
    required this.verified,
    this.heldPaise = 0,
    this.heldFor,
  });

  final String hostId;
  final String hostName;
  final int sessions;
  final int grossPaise;
  final int feePaise;
  final int gstPaise;

  /// What goes to the host this Friday.
  final int payoutPaise;
  final List<String> payoutIds;

  /// Razorpay has verified the host's account (KYC).
  final bool verified;

  /// Held back for a dispute, and the booking code it's for.
  final int heldPaise;
  final String? heldFor;

  bool get ready => verified && payoutIds.isNotEmpty;
}

class PayoutBatchVm {
  const PayoutBatchVm({required this.friday, required this.cutoff, required this.rows, required this.approvers, required this.approvedByMe});

  /// Pay time (Friday 10 am) and the latest a session may end to be in it.
  final DateTime friday;
  final DateTime cutoff;
  final List<PayoutBatchRowVm> rows;

  /// Names of finance admins who approved the ready payouts.
  final List<String> approvers;
  final bool approvedByMe;

  Iterable<PayoutBatchRowVm> get ready => rows.where((r) => r.ready);
  int get readyPaise => ready.fold<int>(0, (a, r) => a + r.payoutPaise);
  int get waiting => rows.length - ready.length;
  int get totalPaise => rows.fold<int>(0, (a, r) => a + r.payoutPaise);
}

// ---------------------------------------------------------------- home and ranking

class HomeRankingVm {
  const HomeRankingVm({required this.weights, this.savedAt});
  final RankingWeights weights;
  final DateTime? savedAt;
}

// ---------------------------------------------------------------- weekend drop

class WeekendDropDraft {
  const WeekendDropDraft({
    required this.cityId,
    required this.title,
    required this.body,
    required this.deepLink,
    this.categoryIds = const <String>[],
    this.skipRecentBookers = false,
  });

  final String cityId;
  final String title;
  final String body;
  final String deepLink;

  /// Only people interested in one of these (empty: everyone).
  final List<String> categoryIds;

  /// Leave out people who booked in the last 14 days.
  final bool skipRecentBookers;
}

class WeekendDropVm {
  const WeekendDropVm({required this.drop, required this.opened});
  final WeekendDrop drop;

  /// Recipients who opened it; null when we have no record of the sends.
  final int? opened;
}

class AuditVm {
  const AuditVm({required this.entry, required this.adminName});
  final AdminAuditLog entry;
  final String adminName;
}

class AdminAreaVm {
  const AdminAreaVm({required this.area, required this.quests, required this.listings, required this.isOpen, this.offMap = const <Experience>[]});

  final Area area;
  final List<AreaQuestRow> quests;

  /// Titles of the linked listings, by id.
  final Map<String, String> listings;

  /// What customers see now: open, or "Coming soon".
  final bool isOpen;

  /// Live listings in the area that aren't a quest yet.
  final List<Experience> offMap;

  /// Opens by itself with enough quests, unless an admin holds it back.
  bool get opensItself => area.status == AreaState.live;
}

abstract interface class AdminRepository {
  Future<AppResult<AdminOverviewVm>> overview();
  Future<AppResult<SalesVm>> sales(SalesQuery query);
  Stream<List<HostApplicationVm>> watchApplications();
  Future<AppResult<void>> scheduleTrial(String applicationId, DateTime at);
  Future<AppResult<void>> decideApplication(String applicationId, {required bool approve, String? note});

  /// Newest session first when filtering by session day, else newest booking
  /// first.
  Future<AppResult<Paged<AdminBookingVm>>> searchBookings(BookingQuery query);
  Future<AppResult<AdminBookingVm>> booking(String bookingId);
  Future<AppResult<void>> manualRefund(String bookingId, int amountPaise, String reason);
  Stream<List<DeletionRequest>> watchDeletionRequests();
  Stream<List<Report>> watchReports();
  Future<AppResult<void>> resolveReport(String reportId);

  Stream<Paged<AdminPayoutVm>> watchPayouts(PayoutQuery query);

  /// The next Friday's payouts, one row per host.
  Stream<PayoutBatchVm> watchPayoutBatch();

  /// Adds the signed-in finance admin's approval to the ready payouts. Money
  /// moves only once two different finance admins have approved; returns how
  /// many payouts were sent now.
  Future<AppResult<int>> approvePayoutBatch();

  Stream<PaymentIssuesVm> watchPaymentIssues();
  Future<AppResult<void>> resolvePaymentIssue(String issueId, PaymentIssueAction action);

  Stream<List<PromoStatsVm>> watchPromos();
  Future<AppResult<PromoCode>> savePromo(PromoCode promo);
  Future<AppResult<void>> setPromoActive(String id, bool active);

  /// Stops a code for good and takes it off every list. The record stays when
  /// bookings used it, so theirs still add up.
  Future<AppResult<void>> deletePromo(String id);

  /// "Offers for you" on Home: which codes show, and the last-minute deals card.
  Future<AppResult<void>> setPromoOnHome(String id, bool show);
  Future<AppResult<void>> setCardOffer(String id, bool isCardOffer);

  /// Every scratch card at once. Off hides the ones nobody has scratched yet;
  /// codes already revealed keep working.
  Stream<bool> watchScratchCardsOn();

  /// Hosts' own links: a new customer's first booking costs the host only the
  /// payment fee. Bookings already made keep what they were promised.
  Stream<bool> watchHostLinksOn();
  Future<AppResult<void>> setHostLinksOn(bool on);
  Future<AppResult<void>> setScratchCardsOn(bool on);
  Stream<bool> watchDealsOnHome();
  Future<AppResult<void>> setDealsOnHome(bool show);

  /// The pictures on a row's "See all" card. Empty goes back to the listings'
  /// own photos.
  Future<AppResult<void>> setSeeAllImages(SeeAllRow row, List<String> urls);

  /// Passport areas of a city, with every quest, live or not.
  Stream<List<AdminAreaVm>> watchAreas(String cityId);

  /// How many quests each stamp takes, and how many open an area. People who
  /// already have enough for a higher stamp get it at once.
  Stream<PassportRules> watchPassportRules();

  /// Adds an area to a city's Passport, or changes one added here. It says
  /// "Coming soon" until it has a quest.
  Future<AppResult<Area>> saveArea({
    String? id,
    required String cityId,
    required String name,
    String shortName,
    String description,
    required double lat,
    required double lng,
  });
  Future<AppResult<void>> savePassportRules({required int bronzeAt, required int silverAt, required int goldAt, required int questsToOpen});

  /// Lets an area open once it has enough quests, or keeps it "coming soon".
  Future<AppResult<void>> setAreaOpen(String areaId, bool open);
  Future<AppResult<AreaQuestRow>> saveAreaQuest(AreaQuestRow quest);

  Future<AppResult<FaqArticle>> saveFaq(FaqArticle article);
  Future<AppResult<LegalDocument>> publishLegal(LegalDocType type, String title, String bodyMd);

  Stream<List<WeekendDropVm>> watchWeekendDrops();

  /// How many people a drop would reach now.
  Future<AppResult<int>> weekendDropReach(WeekendDropDraft draft);

  /// Queues a drop. Refused between 9 pm and 9 am.
  Future<AppResult<WeekendDrop>> scheduleWeekendDrop(WeekendDropDraft draft, DateTime sendAt);
  Future<AppResult<void>> cancelWeekendDrop(String dropId);

  /// Sends the drop to the signed-in admin only.
  Future<AppResult<void>> sendWeekendDropTest(WeekendDropDraft draft);

  Stream<HomeRankingVm> watchHomeRanking();
  Future<AppResult<void>> saveRankingWeights(RankingWeights weights);

  /// Feature flags (the games held back at launch).
  Future<AppResult<void>> setFeatureFlag(String key, bool enabled);

  /// A host cancellation for an official weather warning doesn't count
  /// against the host's record once excused.
  Future<AppResult<void>> excuseCancellation(String slotId, bool excused);

  Future<AppResult<AnalyticsVm>> analytics(AnalyticsQuery query);

  /// Host id → display name, for labelling host-specific rows.
  Future<AppResult<Map<String, String>>> hostNames();
  Stream<List<AuditVm>> watchAudit();
}
