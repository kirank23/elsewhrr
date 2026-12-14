import 'dart:math';

import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/domain/pricing/pricing_engine.dart';
import 'package:experiences/domain/promos/promo_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  group('golden cases (BUILD_PROMPT §10)', () {
    test('4 × ₹899, MONSOON20 platform-funded, split 4 ways at 18%', () {
      final q = PricingEngine.quote(
        PricingInput(experiencePricePaise: 89900, guests: 4, at: t0, promo: const PromoCheck.ok(71900, FundedBy.platform), payers: 4, commission: rate(1800)),
      );
      expect(q.subtotalPaise, 359600);
      expect(q.promoDiscountPaise, 71900);
      expect(q.totalPaise, 287700);
      expect(q.friendSharePaise, 71900);
      expect(q.organiserSharePaise, 72000);
      expect(q.shares, <int>[72000, 71900, 71900, 71900]);
      expect(q.commissionBasePaise, 359600);
      expect(q.commissionPaise, 64700);
      expect(q.hostSharePaise, 294900);
      expect(q.platformNetPaise, -7200);
      expect(q.isLossMaking, isTrue);
    });

    test('same, host-funded: commission ₹518, host ₹2,359', () {
      final q = PricingEngine.quote(
        PricingInput(experiencePricePaise: 89900, guests: 4, at: t0, promo: const PromoCheck.ok(71900, FundedBy.host), payers: 4, commission: rate(1800)),
      );
      expect(q.totalPaise, 287700);
      expect(q.commissionBasePaise, 287700);
      expect(q.commissionPaise, 51800);
      expect(q.hostSharePaise, 235900);
      expect(q.isLossMaking, isFalse);
    });

    test('deal 4 × ₹629 = ₹2,516, no promo: commission ₹453, host ₹2,063', () {
      final q = PricingEngine.quote(PricingInput(experiencePricePaise: 89900, guests: 4, at: t0, deal: deal(), commission: rate(1800)));
      expect(q.isDeal, isTrue);
      expect(q.seatPricePaise, 62900);
      expect(q.referencePricePaise, 89900);
      expect(q.subtotalPaise, 251600);
      expect(q.totalPaise, 251600);
      expect(q.commissionPaise, 45300);
      expect(q.hostSharePaise, 206300);
    });

    test('split rounding for 2–8 payers on 20 random totals always sums to the total', () {
      final rng = Random(42);
      for (int i = 0; i < 20; i++) {
        final total = (rng.nextInt(20000) + 300) * 100 + (i.isEven ? 0 : 100);
        for (int payers = 2; payers <= 8; payers++) {
          final (organiser, friend) = PricingEngine.split(total, payers);
          expect(organiser + friend * (payers - 1), total, reason: 'total $total, $payers payers');
          expect(friend % 100, 0, reason: 'friend shares are whole rupees');
          expect(organiser, greaterThanOrEqualTo(friend));
          expect(organiser - friend, lessThan(100 * payers));
        }
      }
    });
  });

  group('steps', () {
    test('no split: organiser pays everything', () {
      expect(PricingEngine.split(287700, 1), (287700, 0));
    });

    test('commission rounds half up to whole rupees', () {
      expect(PricingEngine.commission(100000, 1850), 18500);
      expect(PricingEngine.commission(2700, 1800), 500); // ₹4.86 → ₹5
      expect(PricingEngine.commission(250000, 1500), 37500);
      expect(PricingEngine.commission(300, 1667), 100); // ₹0.50 → ₹1 (half up)
      expect(PricingEngine.commission(100, 1800), 0);
    });

    test('commission base: platform promo and none → subtotal; host promo → total', () {
      expect(PricingEngine.commissionBase(subtotal: 1000, total: 800, promoFundedBy: FundedBy.platform), 1000);
      expect(PricingEngine.commissionBase(subtotal: 1000, total: 800, promoFundedBy: null), 1000);
      expect(PricingEngine.commissionBase(subtotal: 1000, total: 800, promoFundedBy: FundedBy.host), 800);
    });

    test('credits apply only to the organiser share, capped by balance', () {
      final q = PricingEngine.quote(
        PricingInput(
          experiencePricePaise: 89900,
          guests: 4,
          at: t0,
          payers: 4,
          organiserCreditsAvailablePaise: 60000,
          useCredits: true,
          commission: rate(1800),
        ),
      );
      expect(q.organiserSharePaise, 89900);
      expect(q.creditsUsedPaise, 60000);
      expect(q.organiserCashPaise, 29900);
      // Credits never reduce the commission base.
      expect(q.commissionBasePaise, q.subtotalPaise);
      expect(q.platformFundedPaise, 60000);
    });

    test('credits covering the whole share make a ₹0 gateway payment', () {
      final q = PricingEngine.quote(
        PricingInput(experiencePricePaise: 50000, guests: 1, at: t0, organiserCreditsAvailablePaise: 80000, useCredits: true, commission: rate(1800)),
      );
      expect(q.creditsUsedPaise, 50000);
      expect(q.organiserCashPaise, 0);
    });

    test('credits are ignored when the toggle is off', () {
      final q = PricingEngine.quote(
        PricingInput(experiencePricePaise: 50000, guests: 1, at: t0, organiserCreditsAvailablePaise: 80000, commission: rate(1800)),
      );
      expect(q.creditsUsedPaise, 0);
    });

    test('a discount larger than the subtotal is capped', () {
      final q = PricingEngine.quote(
        PricingInput(experiencePricePaise: 10000, guests: 1, at: t0, promo: const PromoCheck.ok(15000, FundedBy.platform), commission: rate(1800)),
      );
      expect(q.promoDiscountPaise, 10000);
      expect(q.totalPaise, 0);
    });

    test('a failed promo check is ignored', () {
      final q = PricingEngine.quote(
        PricingInput(experiencePricePaise: 89900, guests: 2, at: t0, promo: const PromoCheck.fail(PromoFailure.expired), commission: rate(1800)),
      );
      expect(q.promoDiscountPaise, 0);
      expect(q.promoFundedBy, isNull);
    });

    test('guest and payer bounds', () {
      expect(() => PricingEngine.quote(PricingInput(experiencePricePaise: 100, guests: 0, at: t0, commission: rate(1800))), throwsArgumentError);
      expect(() => PricingEngine.quote(PricingInput(experiencePricePaise: 100, guests: 21, at: t0, commission: rate(1800))), throwsArgumentError);
      expect(() => PricingEngine.quote(PricingInput(experiencePricePaise: 100, guests: 2, payers: 3, at: t0, commission: rate(1800))), throwsArgumentError);
    });

    test('stores scope and rule id from the resolved commission', () {
      final q = PricingEngine.quote(
        PricingInput(
          experiencePricePaise: 89900,
          guests: 1,
          at: t0,
          commission: rate(1500, scope: CommissionScope.starHost),
        ),
      );
      expect(q.commissionScope, CommissionScope.starHost);
      expect(q.commissionRuleId, 'r1500');
      expect(q.commissionRateBps, 1500);
    });
  });

  group('deal activity', () {
    test('active between start (inclusive) and end (exclusive)', () {
      final d = deal(startsAt: t0, endsAt: t0.add(const Duration(hours: 2)));
      expect(PricingEngine.dealActive(d, t0.subtract(const Duration(seconds: 1))), isFalse);
      expect(PricingEngine.dealActive(d, t0), isTrue);
      expect(PricingEngine.dealActive(d, t0.add(const Duration(hours: 2)) - const Duration(seconds: 1)), isTrue);
      expect(PricingEngine.dealActive(d, t0.add(const Duration(hours: 2))), isFalse);
    });

    test('inactive deals and missing deals use the list price', () {
      expect(PricingEngine.seatPrice(89900, deal(active: false), t0), 89900);
      expect(PricingEngine.seatPrice(89900, null, t0), 89900);
      expect(PricingEngine.seatPrice(89900, deal(), t0), 62900);
    });

    test('a deal that ends while paying is honoured for orders created before the end', () {
      final d = deal(endsAt: t0.add(const Duration(minutes: 5)));
      final orderAt = t0.add(const Duration(minutes: 4));
      expect(PricingEngine.seatPrice(89900, d, orderAt), 62900);
    });
  });
}

extension on DateTime {
  DateTime operator -(Duration d) => subtract(d);
}
