import 'package:experiences/data/models/models.dart';
import 'package:experiences/domain/deals/deal_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final steady = <PriceHistory>[PriceHistory(id: 'h1', experienceId: 'koli', pricePaise: 89900, effectiveFrom: t0.subtract(const Duration(days: 90)))];

  DealCheck check({
    int percent = 30,
    Duration startsIn = const Duration(hours: 20),
    int price = 89900,
    int min = 40000,
    List<PriceHistory>? history,
    int seatsLeft = 5,
  }) => DealRules.validate(
    now: t0,
    slotStartsAt: t0.add(startsIn),
    percentOff: percent,
    currentPricePaise: price,
    categoryMinPricePaise: min,
    history: history ?? steady,
    seatsLeft: seatsLeft,
  );

  test('₹899 at 30% off → ₹629', () {
    expect(DealRules.dealPrice(89900, 30), 62900);
    final c = check();
    expect(c.isOk, isTrue);
    expect(c.referencePricePaise, 89900);
    expect(c.dealPricePaise, 62900);
    expect(c.savingPaise, 27000);
  });

  test('deal prices floor to whole rupees', () {
    expect(DealRules.dealPrice(129900, 20), 103900);
    expect(DealRules.dealPrice(99900, 15), 84900);
  });

  group('rule errors', () {
    test('only within 72 hours', () {
      expect(check(startsIn: const Duration(hours: 72)).isOk, isTrue);
      expect(check(startsIn: const Duration(hours: 72, seconds: 1)).failure, DealFailure.outsideWindow);
    });
    test('not after the session started', () => expect(check(startsIn: Duration.zero).failure, DealFailure.alreadyStarted));
    test('max 40%', () {
      expect(check(percent: 40).isOk, isTrue);
      expect(check(percent: 41).failure, DealFailure.tooDeep);
    });
    test('at least 5%', () => expect(check(percent: 4).failure, DealFailure.tooShallow));
    test('not below the category minimum', () => expect(check(percent: 40, min: 60000).failure, DealFailure.belowMinimum));
    test('not on a full session', () => expect(check(seatsLeft: 0).failure, DealFailure.slotFull));
    test('rejected if the price was raised in the last 30 days', () {
      final raised = <PriceHistory>[
        PriceHistory(id: 'a', experienceId: 'x', pricePaise: 79900, effectiveFrom: t0.subtract(const Duration(days: 90))),
        PriceHistory(id: 'b', experienceId: 'x', pricePaise: 89900, effectiveFrom: t0.subtract(const Duration(days: 20))),
      ];
      expect(check(history: raised).failure, DealFailure.priceRaised);
    });
    test('a raise more than 30 days ago is fine', () {
      final old = <PriceHistory>[
        PriceHistory(id: 'a', experienceId: 'x', pricePaise: 79900, effectiveFrom: t0.subtract(const Duration(days: 90))),
        PriceHistory(id: 'b', experienceId: 'x', pricePaise: 89900, effectiveFrom: t0.subtract(const Duration(days: 31))),
      ];
      expect(check(history: old).isOk, isTrue);
    });
    test('a price cut in the window is fine', () {
      final cut = <PriceHistory>[
        PriceHistory(id: 'a', experienceId: 'x', pricePaise: 99900, effectiveFrom: t0.subtract(const Duration(days: 90))),
        PriceHistory(id: 'b', experienceId: 'x', pricePaise: 89900, effectiveFrom: t0.subtract(const Duration(days: 10))),
      ];
      expect(check(history: cut).isOk, isTrue);
    });
  });

  test('overuse flag: deals on more than half the month’s slots', () {
    expect(DealRules.isOverusing(slotsInMonth: 10, dealSlotsInMonth: 5), isFalse);
    expect(DealRules.isOverusing(slotsInMonth: 10, dealSlotsInMonth: 6), isTrue);
    expect(DealRules.isOverusing(slotsInMonth: 0, dealSlotsInMonth: 0), isFalse);
  });

  test('host earning per seat at the deal price', () {
    // ₹629 at 18%: commission ₹113.22 → ₹113, host ₹516.
    expect(DealRules.hostEarningPerSeat(62900, 1800), 51600);
  });

  test('every failure has a code and message', () {
    for (final f in DealFailure.values) {
      expect(f.code, isNotEmpty);
      expect(f.message, isNotEmpty);
    }
  });
}
