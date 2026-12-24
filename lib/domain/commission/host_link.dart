import '../../core/money.dart';
import '../../data/models/bookings.dart';
import '../pricing/pricing_engine.dart';

/// A host's own link. Someone new to Elsewhrr who joins from it makes their
/// first booking with that host for the payment fee alone: Elsewhrr earns
/// nothing, and gets a new customer.
abstract final class HostLink {
  /// From opening the link to booking.
  static const Duration lasts = Duration(days: 7);

  /// Razorpay's standard fee, for a figure before the money arrives.
  static const int standardFeeBps = 200;

  /// The link carries this, so an ordinary shared page doesn't count.
  static const String key = 'from';
  static const String value = 'host';

  /// Only someone who joined from this host's link, has a verified phone (one
  /// person, one number) and has never paid for a booking.
  static bool applies({
    required bool on,
    required String hostId,
    required String? joinedViaHostId,
    required DateTime? openedAt,
    required bool phoneVerified,
    required bool hasBookedBefore,
    required DateTime now,
  }) => on && phoneVerified && !hasBookedBefore && joinedViaHostId == hostId && openedAt != null && now.isBefore(openedAt.add(lasts));

  /// Razorpay's fee on [amount], tax included, and the tax in it.
  static ({Paise fee, Paise tax}) standardFee(Paise amount, {int bps = standardFeeBps}) {
    final net = Money.divRoundHalfUp(amount * bps, 10000);
    final tax = Money.divRoundHalfUp(net * PricingEngine.gstOnFeeBps, 10000);
    return (fee: net + tax, tax: tax);
  }

  /// What the host pays and keeps: the fee to the paisa, nothing on top.
  static ({Paise commission, Paise hostShare}) split(Paise base, {required Paise fee, required Paise tax}) {
    final charged = fee > base ? base : fee;
    final gst = tax > charged ? charged : tax;
    return (commission: charged - gst, hostShare: base - charged);
  }
}

extension BookingCommission on Booking {
  /// What Elsewhrr earns. On a host's link the commission only pays Razorpay.
  Paise get earnedCommissionPaise => viaHostLink ? 0 : commissionPaise;

  /// The payment fee a host paid on a booking from their link, tax included.
  Paise get linkFeePaise => viaHostLink ? commissionBasePaise - hostSharePaise : 0;
}
