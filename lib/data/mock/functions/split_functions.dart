import '../../../core/extensions/iterable_x.dart';
import '../../../core/result.dart';
import '../../../domain/pricing/pricing_engine.dart';
import '../../../domain/refunds/refund_calculator.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'booking_functions.dart';
import 'function_base.dart';
import 'refund_writer.dart';

/// Why a seat left a split booking.
enum DropReason { organiser, friend, deadline }

/// `drop-split-seats`: unpaid seats go back on sale. What people already paid
/// stays the same; the platform covers a group discount that no longer
/// applies. Confirms the booking once nobody is left to pay.
class DropSplitSeatsFn extends MockFunction {
  DropSplitSeatsFn(super.backend, this.webhook);

  final PaymentWebhookFn webhook;

  @override
  String get name => 'drop-split-seats';

  Future<void> call(String bookingId, Set<String> shareIds, {required DropReason reason}) => db.transaction(() async {
    final b = db.bookings.require(bookingId);
    if (b.status != BookingStatus.awaitingFriends) throw const AppFailure.conflict('This booking is no longer waiting for friends.');
    final shares = db.paymentShares.where((s) => s.bookingId == b.id && (s.status == ShareStatus.pending || s.status == ShareStatus.paid));
    final dropped = shares.where((s) => shareIds.contains(s.id) && s.status == ShareStatus.pending && s.paymentLinkUrl != null).toList();
    if (dropped.isEmpty) throw const AppFailure.conflict('They’ve already paid.');
    final kept = shares.where((s) => !dropped.contains(s)).toList();
    final r = PricingEngine.afterDrop(
      guests: b.guests,
      payers: shares.length,
      payersLeft: kept.length,
      totalPaise: b.totalPaise,
      keptPaise: kept.fold<int>(0, (a, s) => a + s.amountPaise),
    );
    final removed = b.guests - r.guests;
    final subtotal = b.seatPricePaise * r.guests;
    final discount = (subtotal - r.totalPaise).clamp(0, subtotal);
    final promo = b.promoCodeId == null ? null : db.promoCodes.get(b.promoCodeId!);
    final qualifies = promo != null && r.guests >= promo.minGuests && subtotal >= promo.minOrderPaise;
    // A few rupees left over by whole-rupee shares are ours to cover, except on
    // a host's link, where we give nothing.
    final fundedBy = discount == 0 ? null : (qualifies ? b.promoFundedBy : (b.viaHostLink ? FundedBy.host : FundedBy.platform));
    final base = PricingEngine.commissionBase(subtotal: subtotal, total: r.totalPaise, promoFundedBy: fundedBy);
    final (:commission, :hostShare) = backend.commissionOn(b, base);

    for (final s in dropped) {
      db.paymentShares.put(s.copyWith(status: ShareStatus.expired));
    }
    _removeGuests(b, dropped, kept, removed);
    final slot = db.slots.require(b.slotId);
    db.slots.put(
      slot.copyWith(seatsHeld: (slot.seatsHeld - removed).clamp(0, slot.capacity), status: slot.status == SlotStatus.full ? SlotStatus.open : slot.status),
    );
    if (r.refundPaise > 0) {
      final writer = RefundWriter(this);
      final quote = RefundCalculator.shareOut(payers: <PayerPaid>[writer.payersOf(b).first], amountPaise: r.refundPaise, reason: 'Seats dropped');
      writer.apply(b, quote, webhook, reason: 'Seats dropped');
      final mine = kept.firstWhere((s) => s.paymentLinkUrl == null);
      db.paymentShares.put(mine.copyWith(amountPaise: mine.amountPaise - r.refundPaise));
    }
    db.bookings.put(
      b.copyWith(
        guests: r.guests,
        subtotalPaise: subtotal,
        promoDiscountPaise: discount,
        promoFundedBy: fundedBy,
        totalPaise: r.totalPaise,
        commissionBasePaise: base,
        commissionPaise: commission,
        hostSharePaise: hostShare,
        updatedAt: now,
      ),
    );
    _tell(b, dropped, reason);
    await webhook.settle(b.id);
  });

  void _removeGuests(Booking b, List<PaymentShare> dropped, List<PaymentShare> kept, int removed) {
    final guests = db.bookingGuests.where((g) => g.bookingId == b.id && !g.isOrganiser && g.status == GuestStatus.booked).toList();
    bool isPayer(BookingGuest g, List<PaymentShare> l) =>
        l.any((s) => s.payerUserId != null && g.userId != null ? s.payerUserId == g.userId : s.payerName == g.name);
    final order = <BookingGuest>[
      ...guests.where((g) => isPayer(g, dropped)),
      // Then their plus-ones, and only then anyone else.
      ...guests.reversed.where((g) => !isPayer(g, dropped) && !isPayer(g, kept)),
    ];
    for (final g in order.take(removed)) {
      db.bookingGuests.put(g.copyWith(status: GuestStatus.cancelled));
    }
  }

  void _tell(Booking b, List<PaymentShare> dropped, DropReason reason) {
    final title = db.experiences.require(b.experienceId).title;
    final names = joinNames(dropped.map((s) => s.payerName.split(' ').first));
    if (reason == DropReason.friend) {
      notify(
        b.userId,
        NotificationType.payment,
        '$names can’t make it',
        'Their seat on $title is back on sale. They weren’t charged.',
        '/booking/${b.code}/waiting',
      );
      return;
    }
    if (reason == DropReason.deadline) {
      notify(
        b.userId,
        NotificationType.payment,
        'Time’s up for $names',
        'They hadn’t paid for $title, so we dropped ${dropped.length == 1 ? 'that seat' : 'those seats'}. Everyone who paid is going.',
        '/booking/${b.code}',
      );
    }
    for (final s in dropped) {
      if (s.payerUserId == null) continue;
      notify(
        s.payerUserId!,
        NotificationType.payment,
        'Your seat was released',
        'Your share for $title wasn’t paid. You haven’t been charged.',
        Uri.parse(s.paymentLinkUrl!).path,
      );
    }
  }
}
