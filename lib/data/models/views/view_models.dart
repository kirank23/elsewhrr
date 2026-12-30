// VIEW-MODELS — NOT TABLES.
// These join several table rows into what a screen needs. They are built by
// repositories (mock today, Supabase views/RPCs later) and never persisted.
import '../../../domain/refunds/cancellation_policy.dart';
import '../../enums/enums.dart';
import '../areas.dart';
import '../booking_guests.dart';
import '../bookings.dart';
import '../categories.dart';
import '../cities.dart';
import '../experience_photos.dart';
import '../experiences.dart';
import '../hosts.dart';
import '../payment_shares.dart';
import '../payments.dart';
import '../profiles.dart';
import '../refunds.dart';
import '../reviews.dart';
import '../slot_discounts.dart';
import '../slots.dart';

/// A slot with its live deal (if any). Seats left are always the real number.
class SlotVm {
  const SlotVm({required this.slot, this.deal});

  final Slot slot;
  final SlotDiscount? deal;

  int get seatsLeft => (slot.capacity - slot.seatsBooked - slot.seatsHeld).clamp(0, slot.capacity);
  bool get isFull => seatsLeft == 0 || slot.status == SlotStatus.full;
  bool get hasDeal => deal != null;
}

/// Everything an `ExperienceCard` shows.
class ExperienceCardVm {
  const ExperienceCardVm({
    required this.experience,
    required this.category,
    required this.city,
    required this.hostName,
    required this.coverImage,
    this.photoUrls = const <String>[],
    this.nextSlot,
    this.areaName,
    this.isWishlisted = false,
    this.isNew = false,
    this.friendsGoing = const <String>[],
  });

  final Experience experience;
  final ExperienceCategory category;
  final City city;
  final String hostName;

  /// Asset path or file URL of the first photo.
  final String coverImage;

  /// All of its photos, the cover first.
  final List<String> photoUrls;
  final SlotVm? nextSlot;

  /// The Passport area it counts toward.
  final String? areaName;
  final bool isWishlisted;

  /// Went live in the last 30 days.
  final bool isNew;
  final List<String> friendsGoing;

  int get pricePaise => nextSlot?.deal?.dealPricePaise ?? experience.pricePaise;
  int? get referencePricePaise => nextSlot?.deal?.referencePricePaise;
  int? get percentOff => nextSlot?.deal?.percentOff;
}

/// Experience details screen.
class ExperienceDetailVm {
  const ExperienceDetailVm({
    required this.experience,
    required this.category,
    required this.city,
    required this.host,
    required this.hostProfile,
    required this.photos,
    required this.slots,
    required this.reviewsPreview,
    required this.ratingDistribution,
    this.hostActivities = const <ExperienceCardVm>[],
    this.neighbourhoodName,
    this.area,
    this.isWishlisted = false,
    this.isPopular = false,
  });

  final Experience experience;
  final ExperienceCategory category;
  final City city;
  final Host host;
  final Profile hostProfile;
  final List<ExperiencePhoto> photos;
  final List<SlotVm> slots;
  final List<ReviewVm> reviewsPreview;

  /// rating (1..5) → count.
  final Map<int, int> ratingDistribution;
  final List<ExperienceCardVm> hostActivities;
  final String? neighbourhoodName;

  /// The Passport area it counts toward.
  final Area? area;
  final bool isWishlisted;
  final bool isPopular;
}

/// A review with its author's public name.
class ReviewVm {
  const ReviewVm({required this.review, required this.authorName, this.authorAvatar, this.votedHelpful = false});

  final Review review;
  final String authorName;
  final String? authorAvatar;
  final bool votedHelpful;
}

/// The new date a host offers for a session they cancelled.
class HostOfferVm {
  const HostOfferVm({required this.slot, required this.until, required this.reason});

  final Slot slot;

  /// No answer by then means a full refund.
  final DateTime until;
  final String reason;
}

/// A booking with everything the trip screens need.
class BookingDetailVm {
  const BookingDetailVm({
    required this.booking,
    required this.experience,
    required this.slot,
    required this.host,
    required this.hostProfile,
    required this.coverImage,
    required this.guests,
    required this.shares,
    required this.payments,
    required this.refunds,
    this.promoCode,
    this.hasReview = false,
    this.offer,
  });

  final Booking booking;
  final Experience experience;
  final Slot slot;
  final Host host;
  final Profile hostProfile;
  final String coverImage;
  final List<BookingGuest> guests;
  final List<PaymentShare> shares;
  final List<Payment> payments;
  final List<Refund> refunds;
  final String? promoCode;
  final bool hasReview;

  /// Set when the host cancelled and offered another date.
  final HostOfferVm? offer;

  int get paidShares => shares.where((s) => s.status == ShareStatus.paid).length;

  /// Friends whose seat is still in the booking.
  List<PaymentShare> get friendShares => shares.where((s) => s.paymentLinkUrl != null && s.status != ShareStatus.expired).toList();
  List<PaymentShare> get unpaidShares => friendShares.where((s) => s.status == ShareStatus.pending).toList();
  DateTime get freeUntil => slot.startsAt.subtract(Duration(hours: booking.cancellationHours));

  /// Seats that aren't confirmed yet can always be given up.
  bool canCancel(DateTime now) =>
      booking.status == BookingStatus.pendingPayment ||
      booking.status == BookingStatus.awaitingFriends ||
      CancellationPolicy.isOpen(allowed: booking.allowCancellation, startsAt: slot.startsAt, hours: booking.cancellationHours, now: now);
  bool canMove(DateTime now) =>
      booking.status == BookingStatus.confirmed &&
      CancellationPolicy.isOpen(allowed: booking.allowDateChange, startsAt: slot.startsAt, hours: booking.cancellationHours, now: now);

  int get pendingShares => shares.where((s) => s.status == ShareStatus.pending).length;
}

/// Host "Today" dashboard.
class HostDashboardVm {
  const HostDashboardVm({
    required this.host,
    required this.earningsThisMonthPaise,
    required this.commissionThisMonthPaise,
    required this.nextPayoutPaise,
    required this.onHoldPaise,
    required this.currentRateBps,
    this.nextPayoutAt,
    this.nextSession,
    this.nextSessionExperience,
    this.nextSessionGuests = const <BookingGuest>[],
    this.emptySeatSlots = const <SlotVm>[],
    this.latestReview,
    this.pendingApplication = false,
  });

  final Host host;
  final int earningsThisMonthPaise;
  final int commissionThisMonthPaise;
  final int nextPayoutPaise;
  final int onHoldPaise;
  final int currentRateBps;
  final DateTime? nextPayoutAt;
  final Slot? nextSession;
  final Experience? nextSessionExperience;
  final List<BookingGuest> nextSessionGuests;
  final List<SlotVm> emptySeatSlots;
  final ReviewVm? latestReview;
  final bool pendingApplication;
}
