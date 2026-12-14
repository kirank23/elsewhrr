import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/domain/credits/credit_allocator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  // Rohan's seed shape: ₹400 that never expires soon + ₹200 expiring in 9 days.
  final ledger = [credit('referral', 40000, expires: t0.add(const Duration(days: 300))), credit('prize', 20000, expires: t0.add(const Duration(days: 9)))];

  test('balance sums unexpired buckets', () {
    expect(CreditAllocator.balance(ledger, t0), 60000);
    expect(CreditAllocator.expiringSoon(ledger, t0, const Duration(days: 14)), 20000);
    expect(CreditAllocator.nextExpiry(ledger, t0), t0.add(const Duration(days: 9)));
  });

  test('expired credit drops out of the balance at its expiry instant', () {
    final at = t0.add(const Duration(days: 9));
    expect(CreditAllocator.balance(ledger, at.subtract(const Duration(seconds: 1))), 60000);
    expect(CreditAllocator.balance(ledger, at), 40000);
  });

  test('allocation uses the oldest-expiring bucket first', () {
    final a = CreditAllocator.allocate(ledger, 25000, t0);
    expect(a.totalPaise, 25000);
    expect(a.draws.first.sourceId, 'prize');
    expect(a.draws.first.amountPaise, 20000);
    expect(a.draws.last.sourceId, 'referral');
    expect(a.draws.last.amountPaise, 5000);
  });

  test('allocation is capped at the balance', () => expect(CreditAllocator.allocate(ledger, 100000, t0).totalPaise, 60000));

  test('spends consume oldest-expiring buckets', () {
    final withSpend = [...ledger, credit('use', -25000, at: t0.subtract(const Duration(days: 1)), reason: CreditReason.bookingUse)];
    expect(CreditAllocator.balance(withSpend, t0), 35000);
    expect(CreditAllocator.expiringSoon(withSpend, t0, const Duration(days: 14)), 0);
  });

  test('a spend cannot draw on credit earned after it', () {
    final l = [
      credit('use', -10000, at: t0.subtract(const Duration(days: 10)), reason: CreditReason.bookingUse),
      credit('later', 20000, at: t0.subtract(const Duration(days: 5))),
    ];
    expect(CreditAllocator.balance(l, t0), 20000);
  });

  test('credits without expiry are spent last', () {
    final l = [credit('forever', 10000), credit('soon', 10000, expires: t0.add(const Duration(days: 3)))];
    expect(CreditAllocator.allocate(l, 10000, t0).draws.single.sourceId, 'soon');
    expect(CreditAllocator.nextExpiry([credit('forever', 10000)], t0), isNull);
  });

  test('returned credits keep the original expiry, or get 30 days if it has passed', () {
    final future = t0.add(const Duration(days: 9));
    expect(CreditAllocator.returnExpiry(future, t0), future);
    expect(CreditAllocator.returnExpiry(t0.subtract(const Duration(days: 1)), t0), t0.add(const Duration(days: 30)));
    expect(CreditAllocator.returnExpiry(null, t0), isNull);
  });
}
