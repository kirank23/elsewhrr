import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/discover/day_phrases.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  // What follows the weekday changes from person to person.
  Finder day(String name) => find.byWidgetPredicate((w) => w is Text && (w.textSpan?.toPlainText() ?? w.data ?? '').startsWith(RegExp('$name\\?[ \n]')));

  test('phrases: right for the weekday, steady all day, different between people and weeks', () {
    final all = <String>{};
    for (var d = 0; d < 7; d++) {
      final date = DateTime.utc(2026, 12, 14 + d);
      final said = <String>{for (var p = 0; p < 60; p++) DayPhrases.of(date, 'person$p').answer};
      expect(said.length, greaterThan(3), reason: 'weekday ${date.weekday}');
      expect(all.intersection(said), isEmpty, reason: 'no day borrows another day’s words');
      all.addAll(said);
      for (var p = 0; p < 60; p++) {
        final now = DayPhrases.of(date, 'person$p');
        expect(DayPhrases.of(DateTime.utc(2026, 12, 14 + d, 23), 'person$p'), now);
        final later = DayPhrases.of(date.add(const Duration(days: 7)), 'person$p');
        expect(later.answer, isNot(now.answer));
        expect(later.line, isNot(now.line));
      }
    }
  });

  testWidgets('the home headline names today, and moves on at midnight in India', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    await tester.pump(const Duration(seconds: 2));
    expect(day('Thursday'), findsOneWidget);

    // 10 am to 11:59 pm: still Thursday.
    final clock = h.backend.clock as FixedClock..travel(const Duration(hours: 13, minutes: 59));
    h.backend.db.notify(<String>{'clock'});
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(day('Thursday'), findsOneWidget);

    // Past midnight with nothing else happening: the timer moves it on.
    clock.travel(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(day('Friday'), findsOneWidget);
  });

  testWidgets('the longest day stays on one line on a small phone with large text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(320, 690), textScale: 1.3);
    (h.backend.clock as FixedClock).travel(const Duration(days: 6));
    h.backend.db.notify(<String>{'clock'});
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    final text = tester.renderObject<RenderParagraph>(find.descendant(of: day('Wednesday'), matching: find.byType(RichText)).first);
    final headline = text.text.toPlainText();
    final start = headline.indexOf('Wednesday');
    final lines = text.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: 'Wednesday?'.length)).map((b) => b.top.round()).toSet();
    expect(lines, hasLength(1));
  });
}
