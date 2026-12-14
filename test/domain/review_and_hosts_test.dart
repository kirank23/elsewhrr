import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/domain/hosts/star_host_rules.dart';
import 'package:experiences/domain/reviews/review_level_decider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('listing review levels', () {
    final base = <String, dynamic>{
      'title': 'Koli village sunrise walk',
      'description': 'A gentle walk through the village.',
      'price_paise': 89900,
      'meeting_point_name': 'Worli Fort',
      'meeting_lat': 19.02,
      'meeting_lng': 72.81,
      'duration_minutes': 150,
      'difficulty': 'easy',
      'min_age': 8,
    };

    test('classify: new, small and big edits', () {
      expect(ReviewLevelDecider.classify(null, base), ChangeKind.isNew);
      expect(ReviewLevelDecider.classify(base, <String, dynamic>{...base, 'title': 'New title', 'price_paise': 99900}), ChangeKind.smallEdit);
      expect(ReviewLevelDecider.classify(base, <String, dynamic>{...base, 'meeting_point_name': 'Worli Koliwada gate'}), ChangeKind.bigEdit);
      expect(ReviewLevelDecider.classify(base, <String, dynamic>{...base, 'duration_minutes': 180}), ChangeKind.bigEdit);
      expect(ReviewLevelDecider.classify(base, <String, dynamic>{...base, 'description': 'Now with a river crossing.'}), ChangeKind.bigEdit);
    });

    test('a new host always gets full review', () {
      for (final kind in ChangeKind.values) {
        final d = ReviewLevelDecider.decide(kind: kind, hostHasApprovedListing: false, isStarHost: false, sampleCounter: 0);
        expect(d.level, ReviewLevel.full);
        expect(d.liveImmediately, isFalse);
      }
    });

    test('an approved host: new listing and big edit → quick; small edit → auto', () {
      final n = ReviewLevelDecider.decide(kind: ChangeKind.isNew, hostHasApprovedListing: true, isStarHost: false, sampleCounter: 0);
      expect(n.level, ReviewLevel.quick);
      expect(n.etaLabel, contains('12 hours'));
      final big = ReviewLevelDecider.decide(kind: ChangeKind.bigEdit, hostHasApprovedListing: true, isStarHost: false, sampleCounter: 0);
      expect(big.level, ReviewLevel.quick);
      expect(big.keepsOldVersionLive, isTrue);
      final small = ReviewLevelDecider.decide(kind: ChangeKind.smallEdit, hostHasApprovedListing: true, isStarHost: false, sampleCounter: 0);
      expect(small.level, ReviewLevel.auto);
      expect(small.liveImmediately, isTrue);
    });

    test('Star Host: auto, with every 5th change spot-checked', () {
      final levels = <ReviewLevel>[
        for (int i = 0; i < 10; i++)
          ReviewLevelDecider.decide(kind: ChangeKind.bigEdit, hostHasApprovedListing: true, isStarHost: true, sampleCounter: i).level,
      ];
      expect(levels.where((l) => l == ReviewLevel.spotCheck), hasLength(2));
      expect(levels[4], ReviewLevel.spotCheck);
      expect(levels[9], ReviewLevel.spotCheck);
      expect(levels.first, ReviewLevel.auto);
    });

    test('AI pre-check only flags', () {
      final flags = ReviewLevelDecider.preCheck(
        whatToBring: const <String>[' '],
        cancellationHours: null,
        meetingPointName: '',
        pricePaise: 250000,
        medianPricePaise: 100000,
        text: 'Includes a NIGHT TREK and a cliff jump.',
      );
      final codes = flags.map((f) => f.code).toSet();
      expect(
        codes,
        containsAll(<String>[
          'missing_what_to_bring',
          'missing_cancellation_policy',
          'missing_meeting_point',
          'price_high',
          'safety_night_trek',
          'safety_cliff',
        ]),
      );
      expect(flags.firstWhere((f) => f.code == 'price_high').label, contains('150%'));
      expect(flags.first.toJson().keys, containsAll(<String>['code', 'label', 'severity']));
    });

    test('a clean listing has no flags; very cheap prices get an info flag', () {
      expect(
        ReviewLevelDecider.preCheck(
          whatToBring: const <String>['Water'],
          cancellationHours: 24,
          meetingPointName: 'Gate 2',
          pricePaise: 100000,
          medianPricePaise: 100000,
          text: 'A walk.',
        ),
        isEmpty,
      );
      final low = ReviewLevelDecider.preCheck(
        whatToBring: const <String>['Water'],
        cancellationHours: 24,
        meetingPointName: 'Gate 2',
        pricePaise: 50000,
        medianPricePaise: 100000,
        text: '',
      );
      expect(low.single.code, 'price_low');
      expect(low.single.severity, 'info');
    });
  });

  group('Star Host', () {
    test('Ravi-like stats: rating met, short on guests', () {
      final c = StarHostRules.criteria(ratingAvg: 4.9, cancellationRateBps: 50, replyMinutesAvg: 8, guestsHosted: 1200);
      expect(c.where((x) => x.met).map((x) => x.key), <String>['rating', 'cancellations', 'replies']);
      expect(c.last.progress, closeTo(0.4, 1e-9));
      expect(StarHostRules.qualifies(c), isFalse);
      expect(StarHostRules.overall(c), closeTo(0.85, 1e-9));
    });

    test('all criteria met qualifies', () {
      final c = StarHostRules.criteria(ratingAvg: 4.8, cancellationRateBps: 100, replyMinutesAvg: 10, guestsHosted: 3000);
      expect(StarHostRules.qualifies(c), isTrue);
      expect(StarHostRules.overall(c), 1);
    });

    test('slow replies and many cancellations reduce progress proportionally', () {
      final c = StarHostRules.criteria(ratingAvg: 4.0, cancellationRateBps: 400, replyMinutesAvg: 40, guestsHosted: 0);
      expect(c[1].progress, 0.25);
      expect(c[2].progress, 0.25);
      expect(c[3].progress, 0);
      expect(c[1].currentLabel, '4.0%');
    });
  });
}
