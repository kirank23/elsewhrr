import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/domain/promos/promo_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

PromoContext ctx({
  int subtotal = 359600,
  int guests = 4,
  String cityId = 'mumbai',
  String categoryId = 'walks',
  bool isDeal = false,
  int prior = 2,
  int used = 0,
  int given = 0,
  DateTime? now,
}) => PromoContext(
  now: now ?? t0,
  subtotalPaise: subtotal,
  guests: guests,
  cityId: cityId,
  categoryId: categoryId,
  isDeal: isDeal,
  userCompletedOrPaidBookings: prior,
  userRedemptionsOfThisCode: used,
  givenPaise: given,
);

void main() {
  PromoFailure? failure(PromoCode? p, PromoContext c) => PromoValidator.validate(p, c).failure;

  test('MONSOON20 on 4 × ₹899 gives −₹719, platform-funded', () {
    final r = PromoValidator.validate(promo(cityId: 'mumbai'), ctx());
    expect(r.isOk, isTrue);
    expect(r.discountPaise, 71900);
    expect(r.fundedBy, FundedBy.platform);
  });

  group('discount formulas', () {
    test('percent floors to the rupee and respects the cap', () {
      expect(PromoValidator.discountFor(promo(percentOff: 20, maxDiscountPaise: 75000), 359600), 71900);
      expect(PromoValidator.discountFor(promo(percentOff: 20, maxDiscountPaise: 75000), 500000), 75000);
      expect(PromoValidator.discountFor(promo(percentOff: 10, maxDiscountPaise: null), 89950), 8900);
    });

    test('fixed never exceeds the subtotal', () {
      final p = promo(type: PromoType.fixed, amountOffPaise: 15000, maxDiscountPaise: null);
      expect(PromoValidator.discountFor(p, 89900), 15000);
      expect(PromoValidator.discountFor(p, 10000), 10000);
    });

    test('GROUP4: 10% capped at ₹400 with min 4 guests', () {
      final p = promo(code: 'GROUP4', percentOff: 10, maxDiscountPaise: 40000, minGuests: 4);
      expect(PromoValidator.validate(p, ctx()).discountPaise, 35900);
      expect(PromoValidator.validate(p, ctx(subtotal: 800000)).discountPaise, 40000);
    });
  });

  group('failure reasons', () {
    test('not found', () => expect(failure(null, ctx()), PromoFailure.notFound));

    test('expired: before start, at end, or paused', () {
      expect(failure(promo(startsAt: t0.add(const Duration(seconds: 1))), ctx()), PromoFailure.expired);
      expect(failure(promo(endsAt: t0), ctx()), PromoFailure.expired);
      expect(failure(promo(endsAt: t0.add(const Duration(seconds: 1))), ctx()), isNull);
      expect(failure(promo(isActive: false), ctx()), PromoFailure.expired);
    });

    test('total limit reached', () => expect(failure(promo(totalLimit: 100, usedCount: 100), ctx()), PromoFailure.limitReached));

    test('per-user limit reached', () {
      final r = PromoValidator.validate(promo(perUserLimit: 1), ctx(used: 1));
      expect(r.failure, PromoFailure.limitReached);
      expect(r.message, contains('already used'));
    });

    test('first booking only', () {
      final p = promo(code: 'WELCOME150', type: PromoType.fixed, amountOffPaise: 15000, firstBookingOnly: true, minOrderPaise: 50000);
      expect(failure(p, ctx(prior: 1)), PromoFailure.firstBookingOnly);
      expect(failure(p, ctx(prior: 0)), isNull);
    });

    test('wrong city', () => expect(failure(promo(cityId: 'mumbai'), ctx(cityId: 'pune')), PromoFailure.wrongCity));

    test('wrong category', () => expect(failure(promo(categoryId: 'workshops'), ctx(categoryId: 'walks')), PromoFailure.wrongCategory));

    test('does not stack with deals unless allowed', () {
      expect(failure(promo(), ctx(isDeal: true)), PromoFailure.notWithDeals);
      expect(failure(promo(stacksWithDeals: true), ctx(isDeal: true)), isNull);
    });

    test('minimum guests', () {
      final r = PromoValidator.validate(promo(minGuests: 4), ctx(guests: 3, subtotal: 269700));
      expect(r.failure, PromoFailure.minGuests);
      expect(r.message, contains('4 guests'));
    });

    test('minimum order shows the amount', () {
      final r = PromoValidator.validate(promo(minOrderPaise: 50000), ctx(guests: 1, subtotal: 49900));
      expect(r.failure, PromoFailure.minOrder);
      expect(r.message, contains('₹500'));
    });

    test('budget exhausted', () => expect(failure(promo(budgetPaise: 50000), ctx()), PromoFailure.limitReached));
    test('budget counts what the code already gave', () {
      expect(failure(promo(budgetPaise: 200000), ctx(given: 128100)), isNull, reason: 'exactly used up is allowed');
      expect(failure(promo(budgetPaise: 200000), ctx(given: 128200)), PromoFailure.limitReached);
    });

    test('every failure has a friendly message and a code', () {
      for (final f in PromoFailure.values) {
        expect(f.message, isNotEmpty);
        expect(f.code, matches(RegExp(r'^[a-z_]+$')));
      }
    });
  });
}
