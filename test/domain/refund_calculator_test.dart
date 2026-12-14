import 'package:experiences/domain/promos/promo_validator.dart';
import 'package:experiences/domain/refunds/refund_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final start = t0.add(const Duration(hours: 48));
  const organiser = PayerPaid(shareId: 's0', userId: 'rohan', payerName: 'Rohan', cashPaise: 52000, creditsPaise: 20000);
  final split = <PayerPaid>[
    organiser,
    const PayerPaid(shareId: 's1', userId: 'aditi', payerName: 'Aditi', cashPaise: 71900, creditsPaise: 0),
    const PayerPaid(shareId: 's2', userId: null, payerName: 'Sahil', cashPaise: 71900, creditsPaise: 0),
  ];

  group('full cancellation', () {
    test('at least cancellation_hours before start → each payer gets their own money back', () {
      final q = RefundCalculator.full(payers: split, now: start.subtract(const Duration(hours: 24)), startsAt: start, cancellationHours: 24);
      expect(q.eligible, isTrue);
      expect(q.payerRefunds.map((r) => r.cashPaise), <int>[52000, 71900, 71900]);
      expect(q.payerRefunds.first.creditsPaise, 20000);
      expect(q.cashPaise, 195800);
      expect(q.creditsPaise, 20000);
      expect(q.goodwillCreditPaise, 0);
    });

    test('1 s inside the window → no refund', () {
      final q = RefundCalculator.full(
        payers: split,
        now: start.subtract(const Duration(hours: 24)).add(const Duration(seconds: 1)),
        startsAt: start,
        cancellationHours: 24,
      );
      expect(q.eligible, isFalse);
      expect(q.totalPaise, 0);
      expect(q.reason, contains('no refund'));
    });

    test('host cancellation: always full + ₹200 goodwill', () {
      final q = RefundCalculator.full(payers: split, now: start.subtract(const Duration(hours: 1)), startsAt: start, cancellationHours: 24, byHost: true);
      expect(q.eligible, isTrue);
      expect(q.cashPaise, 195800);
      expect(q.goodwillCreditPaise, 20000);
      expect(q.reason, contains('₹200'));
    });
  });

  group('partial cancellation', () {
    const seat = 89900;
    test('promo still qualifies: refund the difference in totals', () {
      // MONSOON20 on 4 → 3 guests: 3596−719=2877 → 2697−539=2158, refund ₹719.
      final oldD = PromoValidator.discountFor(promo(), seat * 4);
      final newD = PromoValidator.discountFor(promo(), seat * 3);
      final q = RefundCalculator.partial(
        organiser: const PayerPaid(shareId: null, payerName: 'Rohan', cashPaise: 287700, creditsPaise: 0),
        seatPricePaise: seat,
        oldGuests: 4,
        newGuests: 3,
        oldDiscountPaise: oldD,
        newDiscountPaise: newD,
        promoStillQualifies: true,
        now: t0,
        startsAt: start,
        cancellationHours: 24,
      );
      expect(q.newTotalPaise, 215800);
      expect(q.cashPaise, 71900);
      expect(q.lostDiscountPaise, 0);
    });

    test('promo no longer qualifies: lost discount is deducted and shown', () {
      // GROUP4 needs 4 guests: 4 → 3 loses the whole discount.
      final p = promo(code: 'GROUP4', percentOff: 10, maxDiscountPaise: 40000, minGuests: 4);
      final oldD = PromoValidator.discountFor(p, seat * 4);
      final newD = PromoValidator.discountFor(p, seat * 3);
      final q = RefundCalculator.partial(
        organiser: const PayerPaid(shareId: null, payerName: 'Rohan', cashPaise: 323700, creditsPaise: 0),
        seatPricePaise: seat,
        oldGuests: 4,
        newGuests: 3,
        oldDiscountPaise: oldD,
        newDiscountPaise: newD,
        promoStillQualifies: false,
        now: t0,
        startsAt: start,
        cancellationHours: 24,
      );
      expect(oldD, 35900);
      expect(q.newTotalPaise, 269700);
      expect(q.cashPaise, 54000);
      expect(q.lostDiscountPaise, 26900);
      // Refund + lost discount = what the refund would have been had the promo still applied.
      expect(q.cashPaise + q.lostDiscountPaise, 323700 - (269700 - 26900));
    });

    test('cash is refunded before credits', () {
      final q = RefundCalculator.partial(
        organiser: const PayerPaid(shareId: null, payerName: 'Rohan', cashPaise: 50000, creditsPaise: 129800),
        seatPricePaise: seat,
        oldGuests: 2,
        newGuests: 1,
        oldDiscountPaise: 0,
        newDiscountPaise: 0,
        promoStillQualifies: true,
        now: t0,
        startsAt: start,
        cancellationHours: 24,
      );
      expect(q.cashPaise, 50000);
      expect(q.creditsPaise, 39900);
    });

    test('inside the window nothing is refunded', () {
      final q = RefundCalculator.partial(
        organiser: const PayerPaid(shareId: null, payerName: 'Rohan', cashPaise: 179800, creditsPaise: 0),
        seatPricePaise: seat,
        oldGuests: 2,
        newGuests: 1,
        oldDiscountPaise: 0,
        newDiscountPaise: 0,
        promoStillQualifies: true,
        now: start.subtract(const Duration(hours: 2)),
        startsAt: start,
        cancellationHours: 24,
      );
      expect(q.eligible, isFalse);
      expect(q.totalPaise, 0);
    });
  });

  test('resplit keeps shares summing to the total', () {
    final (o, f) = RefundCalculator.resplit(215800, 3);
    expect(o + 2 * f, 215800);
  });
}
