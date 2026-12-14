import '../../core/money.dart';
import '../../data/models/credit_ledger.dart';

/// One bucket of spendable credit (an earning row with what's left of it).
class CreditBucket {
  const CreditBucket({required this.sourceId, required this.remainingPaise, this.expiresAt});

  final String sourceId;
  final Paise remainingPaise;
  final DateTime? expiresAt;
}

/// How much to take from which bucket.
class CreditDraw {
  const CreditDraw({required this.sourceId, required this.amountPaise, this.expiresAt});

  final String sourceId;
  final Paise amountPaise;
  final DateTime? expiresAt;
}

class CreditAllocation {
  const CreditAllocation(this.draws);

  final List<CreditDraw> draws;

  Paise get totalPaise => draws.fold(0, (a, d) => a + d.amountPaise);
}

/// Credits: balance = sum of unexpired; spending uses oldest-expiring first.
abstract final class CreditAllocator {
  /// Rebuilds spendable buckets from the ledger. Earnings (+) form buckets;
  /// spends (−) consume buckets oldest-expiring first (FIFO by expiry).
  static List<CreditBucket> buckets(Iterable<CreditLedger> ledger, DateTime now) {
    final earns = ledger.where((e) => e.amountPaise > 0).toList()..sort(_byExpiry);
    final remaining = <String, int>{for (final e in earns) e.id: e.amountPaise};
    final spends = ledger.where((e) => e.amountPaise < 0).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final s in spends) {
      var toConsume = -s.amountPaise;
      for (final e in earns) {
        if (toConsume == 0) break;
        // Only buckets that existed and were unexpired when the spend happened.
        if (e.createdAt.isAfter(s.createdAt)) continue;
        if (e.expiresAt != null && !s.createdAt.isBefore(e.expiresAt!)) continue;
        final left = remaining[e.id]!;
        if (left == 0) continue;
        final take = left < toConsume ? left : toConsume;
        remaining[e.id] = left - take;
        toConsume -= take;
      }
    }
    return <CreditBucket>[
      for (final e in earns)
        if (remaining[e.id]! > 0 && (e.expiresAt == null || now.isBefore(e.expiresAt!)))
          CreditBucket(sourceId: e.id, remainingPaise: remaining[e.id]!, expiresAt: e.expiresAt),
    ];
  }

  static Paise balance(Iterable<CreditLedger> ledger, DateTime now) =>
      buckets(ledger, now).fold(0, (a, b) => a + b.remainingPaise);

  /// Credit expiring within [within] (e.g. 14 days) — "₹200 expiring in 9 days".
  static Paise expiringSoon(Iterable<CreditLedger> ledger, DateTime now, Duration within) => buckets(ledger, now)
      .where((b) => b.expiresAt != null && b.expiresAt!.isBefore(now.add(within)))
      .fold(0, (a, b) => a + b.remainingPaise);

  static DateTime? nextExpiry(Iterable<CreditLedger> ledger, DateTime now) {
    final withExpiry = buckets(ledger, now).where((b) => b.expiresAt != null).toList();
    if (withExpiry.isEmpty) return null;
    return withExpiry.map((b) => b.expiresAt!).reduce((a, b) => a.isBefore(b) ? a : b);
  }

  /// Uses min(balance, share), oldest-expiring first.
  static CreditAllocation allocate(Iterable<CreditLedger> ledger, Paise share, DateTime now) {
    var need = share;
    final draws = <CreditDraw>[];
    for (final b in buckets(ledger, now)) {
      if (need <= 0) break;
      final take = b.remainingPaise < need ? b.remainingPaise : need;
      draws.add(CreditDraw(sourceId: b.sourceId, amountPaise: take, expiresAt: b.expiresAt));
      need -= take;
    }
    return CreditAllocation(draws);
  }

  /// Credits returned on refund keep their original expiry, or get 30 days
  /// if that expiry has already passed.
  static DateTime? returnExpiry(DateTime? original, DateTime now) {
    if (original == null) return null;
    return original.isAfter(now) ? original : now.add(const Duration(days: 30));
  }

  static int _byExpiry(CreditLedger a, CreditLedger b) {
    if (a.expiresAt == null && b.expiresAt == null) return a.createdAt.compareTo(b.createdAt);
    if (a.expiresAt == null) return 1;
    if (b.expiresAt == null) return -1;
    final c = a.expiresAt!.compareTo(b.expiresAt!);
    return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
  }
}
