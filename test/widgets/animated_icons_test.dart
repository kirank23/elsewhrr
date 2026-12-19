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

  testWidgets('The heart beats when saved or removed, never by itself', (tester) async {
    await show(tester, const HeartIcon(saved: false));
    expect(heart(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, const HeartIcon(saved: true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(heart(tester), inExclusiveRange(0, 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(heart(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('The bell rings only while something is unread, and rests in between', (tester) async {
    await show(tester, const RingingBell(unread: 0));
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, const RingingBell(unread: 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(const Duration(seconds: 7));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue, reason: 'rings again');
    await show(tester, const RingingBell(unread: 0));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse, reason: 'all read');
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
