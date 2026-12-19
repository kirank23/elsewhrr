import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('the home headline names today, and moves on at midnight in India', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Thursday?\nSorted.'), findsOneWidget);

    // 10 am to 11:59 pm: still Thursday.
    final clock = h.backend.clock as FixedClock..travel(const Duration(hours: 13, minutes: 59));
    h.backend.db.notify(<String>{'clock'});
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Thursday?\nSorted.'), findsOneWidget);

    // Past midnight with nothing else happening: the timer moves it on.
    clock.travel(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(find.text('Friday?\nSorted.'), findsOneWidget);
  });

  testWidgets('the longest day stays on one line on a small phone with large text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(320, 690), textScale: 1.3);
    (h.backend.clock as FixedClock).travel(const Duration(days: 6));
    h.backend.db.notify(<String>{'clock'});
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    const headline = 'Wednesday?\nSorted.';
    final text = tester.renderObject<RenderParagraph>(find.descendant(of: find.text(headline), matching: find.byType(RichText)));
    final start = headline.indexOf('Wednesday');
    final lines = text.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: 'Wednesday?'.length)).map((b) => b.top.round()).toSet();
    expect(lines, hasLength(1));
  });
}
