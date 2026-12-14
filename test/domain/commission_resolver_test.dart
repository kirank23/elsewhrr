import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/data/models/models.dart';
import 'package:experiences/domain/commission/commission_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final rules = <CommissionRule>[
    rule('default', CommissionScope.standard, 1800),
    rule('star', CommissionScope.starHost, 1500),
    rule('treks', CommissionScope.category, 1500, categoryId: 'treks'),
    rule('workshops', CommissionScope.category, 2000, categoryId: 'workshops'),
    rule('omkar', CommissionScope.host, 1000, hostId: 'omkar', to: t0.add(const Duration(days: 60))),
  ];

  ResolvedCommission resolve({
    String hostId = 'ravi',
    bool star = false,
    String category = 'walks',
    bool isDeal = false,
    DateTime? at,
    List<CommissionRule>? r,
  }) => CommissionResolver.resolve(rules: r ?? rules, hostId: hostId, isStarHost: star, categoryId: category, isDeal: isDeal, at: at ?? t0)!;

  group('priority: host → star host → category → default', () {
    test('default', () => expect(resolve().rateBps, 1800));
    test('category beats default', () => expect(resolve(category: 'workshops').scope, CommissionScope.category));
    test('star host beats category', () {
      final r = resolve(star: true, category: 'workshops');
      expect(r.rateBps, 1500);
      expect(r.scope, CommissionScope.starHost);
    });
    test('special host rate beats everything', () {
      final r = resolve(hostId: 'omkar', star: true, category: 'workshops');
      expect(r.rateBps, 1000);
      expect(r.ruleId, 'omkar');
    });
    test('special host rate ends on its end date', () {
      expect(resolve(hostId: 'omkar', at: t0.add(const Duration(days: 60))).rateBps, 1800);
    });
  });

  group('deals', () {
    test('without a deal rule, a deal keeps the host’s rate', () {
      expect(resolve(isDeal: true, category: 'treks').rateBps, 1500);
    });
    test('a deal rule replaces the result', () {
      final r = resolve(isDeal: true, hostId: 'omkar', r: <CommissionRule>[...rules, rule('deal', CommissionScope.deal, 1200)]);
      expect(r.rateBps, 1200);
      expect(r.scope, CommissionScope.deal);
    });
  });

  group('effective dates (one second either side)', () {
    final from = t0.add(const Duration(days: 30));
    final versions = <CommissionRule>[
      rule('d1', CommissionScope.standard, 1700, version: 1, from: t0.subtract(const Duration(days: 400)), to: t0.subtract(const Duration(days: 100))),
      rule('d2', CommissionScope.standard, 1800, version: 2, from: t0.subtract(const Duration(days: 100)), to: from),
      rule('d3', CommissionScope.standard, 1900, version: 3, from: from),
    ];

    test('1 s before effective_from uses the old version', () {
      final r = resolve(r: versions, at: from.subtract(const Duration(seconds: 1)));
      expect(r.rateBps, 1800);
      expect(r.ruleId, 'd2');
    });
    test('exactly at effective_from uses the new version', () => expect(resolve(r: versions, at: from).ruleId, 'd3'));
    test('1 s after effective_from uses the new version', () => expect(resolve(r: versions, at: from.add(const Duration(seconds: 1))).rateBps, 1900));
    test('history: the oldest version applied in its window', () => expect(resolve(r: versions, at: t0.subtract(const Duration(days: 200))).rateBps, 1700));
    test('isEffective is [from, to)', () {
      expect(CommissionResolver.isEffective(versions[1], from), isFalse);
      expect(CommissionResolver.isEffective(versions[1], from.subtract(const Duration(seconds: 1))), isTrue);
      expect(CommissionResolver.isEffective(versions[2], from.subtract(const Duration(seconds: 1))), isFalse);
    });
    test('same start: higher version wins', () {
      final r = resolve(r: <CommissionRule>[rule('a', CommissionScope.standard, 1800, version: 1), rule('b', CommissionScope.standard, 1750, version: 2)]);
      expect(r.ruleId, 'b');
    });
    test('no rule → null', () {
      expect(CommissionResolver.resolve(rules: const <CommissionRule>[], hostId: 'h', isStarHost: false, categoryId: 'c', isDeal: false, at: t0), isNull);
    });
  });

  group('changes', () {
    String? check(int oldBps, int newBps, Duration startsIn) =>
        CommissionResolver.validateChange(oldRateBps: oldBps, newRateBps: newBps, effectiveFrom: t0.add(startsIn), now: t0, noticeDays: 30);

    test('increases need the notice period', () {
      expect(check(1800, 1900, const Duration(days: 29)), contains('30 days'));
      expect(check(1800, 1900, const Duration(days: 30)), isNull);
    });
    test('decreases can start now', () => expect(check(1800, 1500, Duration.zero), isNull));
    test('no start dates in the past', () => expect(check(1800, 1500, const Duration(days: -1)), isNotNull));
    test('rates stay within 0–50%', () {
      expect(check(1800, 5001, const Duration(days: 40)), isNotNull);
      expect(check(1800, -1, const Duration(days: 40)), isNotNull);
    });
  });
}
