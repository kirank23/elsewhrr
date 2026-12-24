import '../../core/paging.dart';
import '../../core/result.dart';
import '../../domain/deals/deal_rules.dart';
import '../../domain/hosts/star_host_rules.dart';
import '../../domain/travel/meeting_spot.dart';
import '../enums/enums.dart';
import '../models/models.dart';

/// Editable listing fields (the listing editor's form state).
class ListingDraft {
  const ListingDraft({
    this.experienceId,
    required this.title,
    required this.summary,
    required this.description,
    required this.categoryId,
    required this.cityId,
    this.neighbourhoodId,
    required this.inclusions,
    required this.whatToBring,
    required this.tags,
    required this.durationMinutes,
    required this.difficulty,
    this.minAge,
    required this.maxGroupSize,
    required this.pricePaise,
    required this.meetingPointName,
    this.meetingSpot,
    required this.cancellationHours,
    required this.beginnerFriendly,
    required this.goodForSolo,
    this.allowCancellation = true,
    this.allowDateChange = true,
    this.safetyNotes,
    this.soloSafetyNotes,
    this.rainPlan,
    this.photoUrls = const <String>[],
    this.draftStep = 1,
    this.status = ExperienceStatus.draft,
    this.hasLiveVersion = false,
  });

  static const int steps = 4;
  static const int minPhotos = 5;
  static const int maxPhotos = 10;

  final String? experienceId;
  final String title;
  final String summary;
  final String description;
  final String categoryId;
  final String cityId;
  final String? neighbourhoodId;
  final List<String> inclusions;
  final List<String> whatToBring;
  final List<String> tags;
  final int durationMinutes;
  final String difficulty;
  final int? minAge;
  final int maxGroupSize;
  final int pricePaise;
  final String meetingPointName;

  /// Null until the host has set it.
  final Spot? meetingSpot;
  final int cancellationHours;
  final bool beginnerFriendly;
  final bool goodForSolo;
  final bool allowCancellation;
  final bool allowDateChange;
  final String? safetyNotes;

  /// For women and solo guests.
  final String? soloSafetyNotes;
  final String? rainPlan;

  /// The first one is the cover.
  final List<String> photoUrls;

  /// 1 to 4: the step to carry on from.
  final int draftStep;
  final ExperienceStatus status;

  /// Guests still see the last approved version while an edit is checked.
  final bool hasLiveVersion;

  /// Drafts save on every Next. Edits to a listing guests can see don't: they
  /// go to review in one piece at the end.
  bool get savesAsYouGo => status == ExperienceStatus.draft || status == ExperienceStatus.changesRequested && !hasLiveVersion;
}

/// AI listing writer output.
class ListingSuggestion {
  const ListingSuggestion({
    required this.title,
    required this.summary,
    required this.description,
    required this.inclusions,
    required this.tags,
    required this.missing,
  });

  final String title;
  final String summary;
  final String description;
  final List<String> inclusions;
  final List<String> tags;

  /// Missing-info flags the host should fill in.
  final List<String> missing;
}

class ListingVm {
  const ListingVm({
    required this.experience,
    required this.statusLabel,
    required this.coverImage,
    this.pendingReview,
    this.upcomingSlots = 0,
    this.seatsBookedNext7Days = 0,
    this.nextSlotAt,
    this.reviewedAt,
    this.submittedAt,
  });

  final Experience experience;
  final String statusLabel;
  final String coverImage;
  final ListingReview? pendingReview;
  final int upcomingSlots;
  final int seatsBookedNext7Days;
  final DateTime? nextSlotAt;
  final DateTime? reviewedAt;
  final DateTime? submittedAt;
}

class SubmitResult {
  const SubmitResult({required this.experience, required this.level, required this.etaLabel, required this.liveNow, required this.flags});

  final Experience experience;
  final String level;
  final String etaLabel;
  final bool liveNow;
  final List<Map<String, dynamic>> flags;
}

/// A guest on a session (check-in list).
class SessionGuestVm {
  const SessionGuestVm({required this.guest, required this.booking, this.greatGuest = false});

  final BookingGuest guest;
  final Booking booking;
  final bool greatGuest;
}

class SessionVm {
  const SessionVm({required this.slot, required this.experience, required this.guests, this.deal});

  final Slot slot;
  final Experience experience;
  final List<SessionGuestVm> guests;
  final SlotDiscount? deal;

  int get checkedIn => guests.where((g) => g.guest.checkedInAt != null).length;
}

/// What a check-in did for the guest.
class CheckInResult {
  const CheckInResult({required this.guestName, required this.xpAwarded, this.areaName, this.areaProgress, this.stamp, this.alreadyCheckedIn = false});

  final String guestName;
  final int xpAwarded;

  /// The Passport area this counted toward, and "5/10".
  final String? areaName;
  final String? areaProgress;

  /// "Silver", when it earned a stamp.
  final String? stamp;
  final bool alreadyCheckedIn;
}

/// The host's money at a glance. Payouts themselves come a page at a time from
/// [HostRepository.watchPayouts].
class EarningsVm {
  const EarningsVm({
    required this.nextPayoutPaise,
    this.nextPayoutAt,
    required this.onHoldPaise,
    this.months = const <MonthEarningsVm>[],
    this.payoutStatus = HostPayoutStatus.notStarted,
    this.rateBps = 0,
    this.starRateBps = 0,
  });

  final int nextPayoutPaise;
  final DateTime? nextPayoutAt;
  final int onHoldPaise;

  /// Every month from the first with money in it to the current one, oldest
  /// first. Never empty for a host.
  final List<MonthEarningsVm> months;
  final HostPayoutStatus payoutStatus;
  final int rateBps;
  final int starRateBps;
}

class HostLinkVm {
  const HostLinkVm({required this.on, this.bookings = 0, this.savedPaise = 0});

  /// Off hides the link; an admin decides.
  final bool on;
  final int bookings;

  /// Commission and GST the host would have paid at their usual rate, minus
  /// the payment fee they did pay.
  final int savedPaise;
}

/// One IST month. Bookings count in the month their session runs.
class MonthEarningsVm {
  const MonthEarningsVm({
    required this.month,
    this.grossPaise = 0,
    this.commissionPaise = 0,
    this.feeGstPaise = 0,
    this.linkFeePaise = 0,
    this.paidPaise = 0,
    this.sessions = 0,
    this.guests = 0,
  });

  /// The first of the month (fields only).
  final DateTime month;
  final int grossPaise;
  final int commissionPaise;
  final int feeGstPaise;

  /// Payment fees on bookings from the host's own link.
  final int linkFeePaise;

  /// Sent to the host in this month, whenever the sessions were.
  final int paidPaise;
  final int sessions;
  final int guests;

  int get sharePaise => grossPaise - commissionPaise - feeGstPaise - linkFeePaise;
}

/// A host's payouts, filtered. [month] is when they were paid or are due.
class HostPayoutQuery {
  const HostPayoutQuery({this.month, this.status, this.text = '', this.page = 0, this.pageSize = 10});

  final DateTime? month;
  final PayoutStatus? status;

  /// Booking code or experience.
  final String text;
  final int page;
  final int pageSize;

  @override
  bool operator ==(Object other) =>
      other is HostPayoutQuery && other.month == month && other.status == status && other.text == text && other.page == page && other.pageSize == pageSize;

  @override
  int get hashCode => Object.hash(month, status, text, page, pageSize);
}

/// What cancelling a session would do, shown before the host confirms.
class CancelSessionVm {
  const CancelSessionVm({
    required this.slot,
    required this.experience,
    required this.guests,
    required this.bookings,
    required this.refundPaise,
    required this.hostSharePaise,
    required this.movingGuests,
    required this.otherDates,
    required this.rateBps,
    required this.rateAfterBps,
  });

  final Slot slot;
  final Experience experience;
  final int guests;
  final int bookings;

  /// Cash and credits that go back to guests.
  final int refundPaise;
  final int hostSharePaise;

  /// Guests who have paid in full and can be offered another date.
  final int movingGuests;

  /// Sessions with room for all of them, soonest first.
  final List<Slot> otherDates;

  /// The host's cancellation rate now, and if this one counts.
  final int rateBps;
  final int rateAfterBps;
}

/// Every review of a host's listings, newest first.
class HostReviewsVm {
  const HostReviewsVm({required this.average, required this.count, required this.distribution, required this.reviews});

  /// Replies can be changed this long after they were first posted.
  static const Duration replyEditFor = Duration(hours: 48);

  final double average;
  final int count;

  /// Stars → number of reviews, among [reviews].
  final Map<int, int> distribution;
  final List<HostReviewVm> reviews;
}

class HostReviewVm {
  const HostReviewVm({required this.vm, required this.experienceTitle, required this.canEditReply});

  final ReviewVm vm;
  final String experienceTitle;
  final bool canEditReply;
}

class PayoutVm {
  const PayoutVm({required this.payout, required this.booking, required this.experienceTitle});

  final Payout payout;
  final Booking booking;
  final String experienceTitle;
}

class StarHostVm {
  const StarHostVm({required this.host, required this.criteria, required this.overall, required this.currentRateBps, required this.starRateBps});

  final Host host;
  final List<StarCriterion> criteria;
  final double overall;
  final int currentRateBps;
  final int starRateBps;
}

/// Deal preview per slot when filling empty seats.
class DealPreview {
  const DealPreview({required this.slot, required this.check, required this.earningPerSeatPaise, required this.rateBps});

  final SlotVm slot;
  final DealCheck check;
  final int earningPerSeatPaise;
  final int rateBps;
}

abstract interface class HostRepository {
  Stream<Host?> watchMyHost();
  Stream<HostDashboardVm?> watchDashboard();
  Stream<List<ListingVm>> watchListings();

  /// What the host's own link has brought in.
  Stream<HostLinkVm> watchHostLink();
  Future<AppResult<ListingDraft>> draftFor(String? experienceId);
  Future<AppResult<ListingSuggestion>> writeListing(String roughNotes, {String? categoryId});
  Future<AppResult<Experience>> saveDraft(ListingDraft draft);
  Future<AppResult<SubmitResult>> submit(ListingDraft draft);
  Future<AppResult<void>> deleteDraft(String experienceId);

  /// Pausing hides a listing and stops new bookings. Booked sessions stay.
  Future<AppResult<void>> setPaused(String experienceId, {required bool paused});

  /// The fee on a new booking in this category, in basis points.
  Future<AppResult<int>> commissionRateFor(String categoryId);

  Stream<List<SlotVm>> watchCalendar(String experienceId);
  Future<AppResult<int>> addSlots({required String experienceId, required DateTime startsAt, required int capacity, bool repeatWeekly, int weeks});
  Future<AppResult<int>> blockDay(String experienceId, DateTime day);

  Future<AppResult<CancelSessionVm>> cancelPreview(String slotId);

  /// Refunds every guest in full with a goodwill credit, or first offers them
  /// the session [offerSlotId] for free. Returns the number of guests.
  Future<AppResult<int>> cancelSession(String slotId, String reason, {String? offerSlotId});

  Future<AppResult<List<DealPreview>>> previewDeals(List<String> slotIds, int percentOff);
  Future<AppResult<int>> createDeals(List<String> slotIds, int percentOff);
  Future<AppResult<List<SlotVm>>> emptySeatSlots();

  Stream<List<SessionVm>> watchSessions({DateTime? day});
  Stream<SessionVm?> watchSession(String slotId);
  Future<AppResult<CheckInResult>> checkIn({String? qrToken, String? guestId});
  Future<AppResult<void>> markNoShow(String guestId);

  /// What guests see on trip day, from 3 hours before the start.
  Future<AppResult<void>> setLiveStatus(String slotId, HostLiveStatus status);
  Future<AppResult<void>> giveGreatGuest(String guestId);

  Stream<EarningsVm> watchEarnings();

  /// Newest first.
  Stream<Paged<PayoutVm>> watchPayouts(HostPayoutQuery query);
  Stream<HostReviewsVm> watchReviews();
  Future<AppResult<StarHostVm>> starHost();

  Future<AppResult<HostApplication>> apply({
    required String businessName,
    required String cityId,
    required List<String> categories,
    required int yearsRunning,
    String? instagramUrl,
    String? websiteUrl,
    required String about,
  });
  Stream<HostApplication?> watchMyApplication();

  /// Free visit by the team to one of the host's sessions.
  Future<AppResult<void>> bookTrialVisit(DateTime at);

  /// Razorpay tells us how its own check went. We only ever get the status
  /// and an account reference, never bank or PAN numbers.
  Future<AppResult<void>> payoutSetupReturned(VendorType kind, HostPayoutStatus status);
}
