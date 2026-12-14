import '../../core/result.dart';
import '../../domain/deals/deal_rules.dart';
import '../../domain/hosts/star_host_rules.dart';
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
    required this.cancellationHours,
    required this.beginnerFriendly,
    required this.goodForSolo,
  });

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
  final int cancellationHours;
  final bool beginnerFriendly;
  final bool goodForSolo;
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
  });

  final Experience experience;
  final String statusLabel;
  final String coverImage;
  final ListingReview? pendingReview;
  final int upcomingSlots;
  final int seatsBookedNext7Days;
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

/// The effects of a check-in, for the celebration flow.
class CheckInResult {
  const CheckInResult({
    required this.guestName,
    required this.xpAwarded,
    this.questName,
    this.questProgress,
    this.badgeEarnedId,
    this.alreadyCheckedIn = false,
  });

  final String guestName;
  final int xpAwarded;
  final String? questName;
  final String? questProgress;
  final String? badgeEarnedId;
  final bool alreadyCheckedIn;
}

class EarningsVm {
  const EarningsVm({
    required this.nextPayoutPaise,
    this.nextPayoutAt,
    required this.onHoldPaise,
    required this.paidThisMonthPaise,
    required this.grossThisMonthPaise,
    required this.commissionThisMonthPaise,
    required this.refundsDeductedPaise,
    required this.history,
  });

  final int nextPayoutPaise;
  final DateTime? nextPayoutAt;
  final int onHoldPaise;
  final int paidThisMonthPaise;
  final int grossThisMonthPaise;
  final int commissionThisMonthPaise;
  final int refundsDeductedPaise;
  final List<PayoutVm> history;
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
  Future<AppResult<ListingDraft>> draftFor(String? experienceId);
  Future<AppResult<ListingSuggestion>> writeListing(String roughNotes, {String? categoryId});
  Future<AppResult<Experience>> saveDraft(ListingDraft draft);
  Future<AppResult<SubmitResult>> submit(ListingDraft draft);

  Stream<List<SlotVm>> watchCalendar(String experienceId);
  Future<AppResult<int>> addSlots({required String experienceId, required DateTime startsAt, required int capacity, bool repeatWeekly, int weeks});
  Future<AppResult<int>> blockDay(String experienceId, DateTime day);

  /// Host cancels a session: refunds + goodwill credit + notifications.
  Future<AppResult<int>> cancelSession(String slotId, String reason);

  Future<AppResult<List<DealPreview>>> previewDeals(List<String> slotIds, int percentOff);
  Future<AppResult<int>> createDeals(List<String> slotIds, int percentOff);
  Future<AppResult<List<SlotVm>>> emptySeatSlots();

  Stream<List<SessionVm>> watchSessions({DateTime? day});
  Stream<SessionVm?> watchSession(String slotId);
  Future<AppResult<CheckInResult>> checkIn({String? qrToken, String? guestId});
  Future<AppResult<void>> markNoShow(String guestId);
  Future<AppResult<void>> giveGreatGuest(String guestId);

  Stream<EarningsVm> watchEarnings();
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
  Future<AppResult<void>> completeOnboardingStep(String step);
}
