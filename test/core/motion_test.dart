import 'package:elsewhrr/core/motion/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    MotionSettings.instance
      ..setHaptics(true)
      ..setReduceMotion(false);
  });

  test('motion tokens match the phase one specification', () {
    expect(MotionTokens.press, const Duration(milliseconds: 90));
    expect(MotionTokens.quick, const Duration(milliseconds: 160));
    expect(MotionTokens.base, const Duration(milliseconds: 240));
    expect(MotionTokens.slow, const Duration(milliseconds: 400));
    expect(MotionTokens.map, const Duration(milliseconds: 520));
    expect(MotionTokens.hero, const Duration(milliseconds: 700));
  });

  test('haptics respect settings and the 80 ms throttle', () async {
    var calls = 0;
    var now = DateTime(2026);
    final haptics = Haptics(
      now: () => now,
      selection: () async => calls++,
    );

    await haptics.selectionClick();
    await haptics.selectionClick();
    expect(calls, 1);
    now = now.add(const Duration(milliseconds: 80));
    await haptics.selectionClick();
    expect(calls, 2);
    haptics.enabled = false;
    await haptics.selectionClick();
    expect(calls, 2);
  });

  testWidgets('PressableSticker moves by its shadow offset while pressed',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PressableSticker(
          shadowOffset: 4,
          onPressed: () => taps++,
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
    );

    final gesture = await tester
        .startGesture(tester.getCenter(find.byType(PressableSticker)));
    await tester.pump();
    final container =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(container.transform!.getTranslation().x, 4);
    expect(container.transform!.getTranslation().y, 4);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    final released =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(released.transform!.getTranslation().x, 0);
    expect(released.transform!.getTranslation().y, 0);
  });

  testWidgets('entrance widgets become static when reduce motion is enabled',
      (tester) async {
    MotionSettings.instance.setReduceMotion(true);
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: <Widget>[
            SlapIn(child: Text('slap')),
            RiseIn(child: Text('rise')),
            RollingNumber(value: 4),
          ],
        ),
      ),
    );
    expect(find.text('slap'), findsOneWidget);
    expect(find.text('rise'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('TicketTear completes and can be skipped', (tester) async {
    var completed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: TicketTear(
          onComplete: () => completed++,
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
    );
    await tester.tap(find.byType(TicketTear));
    await tester.pump();
    expect(completed, 1);
    await tester.tap(find.byType(TicketTear));
    expect(completed, 1);
  });

  testWidgets('TicketTear supports the reverse stub-lock animation',
      (tester) async {
    var completed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: TicketTear(
          reverse: true,
          onComplete: () => completed++,
          child: const Text('joined'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(completed, 1);
    expect(find.text('joined'), findsOneWidget);
  });

  testWidgets('StampDrop reaches its end state and respects reduce motion',
      (tester) async {
    var completed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StampDrop(
          kind: StampKind.silver,
          onComplete: () => completed++,
          child: const Text('stamp'),
        ),
      ),
    );
    await tester.tap(find.byType(StampDrop));
    await tester.pump();
    expect(completed, 1);

    MotionSettings.instance.setReduceMotion(true);
    await tester.pumpWidget(
      const MaterialApp(
        home: StampDrop(child: Text('still stamp')),
      ),
    );
    await tester.pump();
    expect(find.text('still stamp'), findsOneWidget);
  });

  for (final (name, child) in const <(String, Widget)>[
    ('StampDrop', StampDrop(child: SizedBox(width: 80, height: 80))),
    ('SlapIn', SlapIn(child: SizedBox(width: 80, height: 80))),
  ]) {
    for (final still in <bool>[false, true]) {
      testWidgets(
          '$name builds every frame without an error, platform reduce motion $still',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: still),
              child: Center(child: child),
            ),
          ),
        );
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          expect(tester.takeException(), isNull, reason: 'frame $i');
        }
      });
    }
  }
}
