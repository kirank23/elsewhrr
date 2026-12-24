import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/domain/gamification/level_rules.dart';
import 'package:elsewhrr/domain/gamification/streak_rules.dart';
import 'package:elsewhrr/domain/gamification/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime ist(int y, int m, int d, [int h = 10]) => DateTime.utc(y, m, d, h).subtract(const Duration(hours: 5, minutes: 30));

void main() {
  group('XP', () {
    test('fixed amounts', () {
      expect(XpRules.fixedFor(XpSource.checkIn), 100);
      expect(XpRules.fixedFor(XpSource.review), 30);
      expect(XpRules.fixedFor(XpSource.referral), 100);
      expect(XpRules.fixedFor(XpSource.greatGuest), 50);
    });
    test('trivia: 10 per correct answer, capped at 30 a day', () {
      expect(XpRules.trivia(correct: false, earnedTodayFromTrivia: 0), 0);
      expect(XpRules.trivia(correct: true, earnedTodayFromTrivia: 0), 10);
      expect(XpRules.trivia(correct: true, earnedTodayFromTrivia: 25), 5);
      expect(XpRules.trivia(correct: true, earnedTodayFromTrivia: 30), 0);
    });
    test('review XP once per booking', () {
      expect(XpRules.reviewXp(alreadyAwardedForBooking: false), 30);
      expect(XpRules.reviewXp(alreadyAwardedForBooking: true), 0);
    });
  });

  group('levels', () {
    const levels = <Level>[
      Level(id: 3, name: 'Local Legend', minXp: 1500),
      Level(id: 1, name: 'Newcomer', minXp: 0),
      Level(id: 2, name: 'Explorer', minXp: 500),
    ];
    test('picks the highest level reached', () {
      expect(LevelRules.levelFor(0, levels).name, 'Newcomer');
      expect(LevelRules.levelFor(499, levels).name, 'Newcomer');
      expect(LevelRules.levelFor(500, levels).name, 'Explorer');
      expect(LevelRules.levelFor(9999, levels).name, 'Local Legend');
    });
    test('progress to the next level', () {
      final p = LevelRules.progress(1240, levels);
      expect(p.current.name, 'Explorer');
      expect(p.next!.name, 'Local Legend');
      expect(p.xpToNext, 260);
      expect(p.fraction, closeTo(740 / 1000, 1e-9));
    });
    test('top level is full', () {
      final p = LevelRules.progress(2000, levels);
      expect(p.next, isNull);
      expect(p.xpToNext, isNull);
      expect(p.fraction, 1);
    });
  });

  group('monthly streak (IST calendar)', () {
    const empty = StreakState(currentMonths: 0, bestMonths: 0, lastMonth: null, freezesLeft: 1);

    test('the timeline shows trips, the month a free pass saved, now and next', () {
      final trips = <DateTime>{};
      var s = empty;
      for (final m in <int>[8, 9, 11]) {
        s = StreakRules.onCheckIn(s, ist(2025, m, 10));
        trips.add(DateTime.utc(2025, m));
      }
      List<StreakMonth> at(DateTime now) => <StreakMonth>[for (final (_, m) in StreakRules.timeline(s, trips, now)) m];
      const trip = StreakMonth.trip;
      expect(at(ist(2025, 12, 5)), <StreakMonth>[trip, trip, StreakMonth.saved, trip, StreakMonth.now, StreakMonth.next]);
      // Broken: the pass is spent and two months went by, so nothing is saved.
      expect(at(ist(2026, 3, 5)), <StreakMonth>[trip, StreakMonth.missed, StreakMonth.missed, StreakMonth.missed, StreakMonth.now, StreakMonth.next]);
    });

    test('first check-in starts a 1-month streak', () {
      final s = StreakRules.onCheckIn(empty, ist(2025, 10, 4));
      expect(s.currentMonths, 1);
      expect(s.lastMonth, DateTime.utc(2025, 10));
    });

    test('months are IST: 31 Oct 23:00 IST is October even though UTC is the same day', () {
      expect(StreakRules.monthOf(ist(2025, 10, 31, 23)), DateTime.utc(2025, 10));
      // 1 Nov 02:00 IST is still 31 Oct in UTC.
      final earlyNov = ist(2025, 11, 1, 2);
      expect(earlyNov.day, 31);
      expect(StreakRules.monthOf(earlyNov), DateTime.utc(2025, 11));
    });

    test('second check-in in the same month changes nothing', () {
      final s = StreakRules.onCheckIn(empty, ist(2025, 10, 4));
      expect(StreakRules.onCheckIn(s, ist(2025, 10, 25)), s);
    });

    test('consecutive months grow the streak and the best', () {
      var s = empty;
      for (final m in <int>[7, 8, 9, 10]) {
        s = StreakRules.onCheckIn(s, ist(2025, m, 15));
      }
      expect(s.currentMonths, 4);
      expect(s.bestMonths, 4);
      expect(s.freezesLeft, 1);
    });

    test('one missed month uses the freeze', () {
      var s = StreakRules.onCheckIn(empty, ist(2025, 8, 15));
      s = StreakRules.onCheckIn(s, ist(2025, 10, 2));
      expect(s.currentMonths, 2);
      expect(s.freezesLeft, 0);
    });

    test('a second gap with no freeze resets to 1, keeping the best', () {
      var s = StreakRules.onCheckIn(empty, ist(2025, 5, 15));
      s = StreakRules.onCheckIn(s, ist(2025, 6, 15));
      s = StreakRules.onCheckIn(s, ist(2025, 8, 15)); // freeze used
      s = StreakRules.onCheckIn(s, ist(2025, 10, 15)); // no freeze left
      expect(s.currentMonths, 1);
      expect(s.bestMonths, 3);
    });

    test('a gap of two or more months resets even with a freeze', () {
      var s = StreakRules.onCheckIn(empty, ist(2025, 5, 15));
      s = StreakRules.onCheckIn(s, ist(2025, 8, 15));
      expect(s.currentMonths, 1);
      expect(s.freezesLeft, 1);
    });

    test('a fresh freeze each year can bridge a gap across the new year', () {
      const used = StreakState(currentMonths: 6, bestMonths: 6, lastMonth: null, freezesLeft: 0);
      final s = StreakRules.onCheckIn(
        StreakState(currentMonths: used.currentMonths, bestMonths: used.bestMonths, lastMonth: DateTime.utc(2025, 12), freezesLeft: 0),
        ist(2026, 2, 10),
      );
      expect(s.currentMonths, 7);
      expect(s.freezesLeft, 0);
    });

    test('display: shown while the freeze can still bridge, 0 once broken', () {
      final s = StreakState(currentMonths: 4, bestMonths: 4, lastMonth: DateTime.utc(2025, 10), freezesLeft: 1);
      expect(StreakRules.displayMonths(s, ist(2025, 11, 30)), 4);
      expect(StreakRules.displayMonths(s, ist(2025, 12, 31)), 4);
      expect(StreakRules.displayMonths(s, ist(2026, 1, 1)), 0);
      final noFreeze = StreakState(currentMonths: 4, bestMonths: 4, lastMonth: DateTime.utc(2025, 10), freezesLeft: 0);
      expect(StreakRules.displayMonths(noFreeze, ist(2025, 12, 1)), 0);
      expect(StreakRules.displayMonths(empty, ist(2025, 12, 1)), 0);
    });
  });
}
