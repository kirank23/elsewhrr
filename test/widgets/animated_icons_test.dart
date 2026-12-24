import 'package:elsewhrr/core/sounds.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child, {bool still = false}) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  );

  double heart(WidgetTester tester) => tester.widget<HeartView>(find.byType(HeartView)).t;

  testWidgets('An unsaved heart beats softly now and then; saving plays its own motion, then rests', (tester) async {
    await show(tester, const HeartIcon(saved: false));
    expect(tester.hasRunningAnimations, isFalse, reason: 'lists load calmly');
    double idle() => tester.widget<HeartView>(find.byType(HeartView)).idle;
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 300));
    expect(idle(), inExclusiveRange(0, 1));
    expect(heart(tester), 1, reason: 'not the saving motion');
    await show(tester, const HeartIcon(saved: true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(heart(tester), inExclusiveRange(0, 1));
    expect(idle(), 0);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(heart(tester), 1);
    await tester.pump(const Duration(seconds: 10));
    expect(tester.hasRunningAnimations, isFalse, reason: 'a saved heart keeps still');
  });

  testWidgets('A big heart shows over the photo on saving only, then goes', (tester) async {
    final heart = find.byIcon(Icons.favorite_rounded);
    await show(tester, const HeartPop(saved: true));
    expect(heart, findsNothing, reason: 'already saved');
    await show(tester, const HeartPop(saved: false));
    await tester.pump(const Duration(milliseconds: 300));
    expect(heart, findsNothing, reason: 'removing is quiet');
    await show(tester, const HeartPop(saved: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(heart, findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(heart, findsNothing);
  });

  testWidgets('The bell moves now and then, sooner when something is unread', (tester) async {
    for (final (unread, rest) in <(int, int)>[(0, 11), (1, 7)]) {
      await show(tester, RingingBell(key: ValueKey<int>(unread), unread: unread));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(Duration(seconds: rest));
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue, reason: 'again');
    }
  });

  testWidgets('Tapping the bell rings it out loud once, then opens', (tester) async {
    final played = <String>[];
    Sounds.output = played.add;
    addTearDown(() => Sounds.output = null);
    var opened = 0;
    Widget button() => Material(
      child: BellButton(label: 'Notifications', unread: 0, onOpen: () => opened++),
    );
    await show(tester, button());
    await tester.tap(find.byType(BellButton));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(BellButton));
    expect(played, <String>[Sounds.bell]);
    expect(tester.widget<RingingBell>(find.byType(RingingBell)).loud, isTrue);
    expect(opened, 0);
    await tester.pump(BellButton.ring);
    expect(opened, 1);

    await show(tester, button(), still: true);
    await tester.tap(find.byType(BellButton));
    expect(opened, 2, reason: 'no wait with reduced motion');
  });

  testWidgets('With reduced motion every icon keeps still', (tester) async {
    Widget icons({required bool on}) => Row(
      children: <Widget>[
        HeartIcon(saved: on),
        RingingBell(unread: on ? 2 : 0),
        const FlickeringFlame(),
        for (final m in TabMotion.values) TabIcon(Icons.explore, motion: m, active: on, color: Colors.black),
      ],
    );
    await show(tester, icons(on: false), still: true);
    await show(tester, icons(on: true), still: true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
