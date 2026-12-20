import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

void main() {
  Future<void> settle(WidgetTester tester, [int ms = 500]) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
    await tester.pump(Duration(milliseconds: ms));
  }

  testWidgets('Trip trivia: answering shows the explanation and awards XP for correct answers', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    turnOnGames(h.backend);
    final db = h.backend.db;
    final triviaExp = db.triviaQuestions.all.map((q) => q.experienceId).toSet();
    final booking = db.bookings.all.firstWhere(
      (x) =>
          x.userId == SeedIds.rohan &&
          x.status == BookingStatus.completed &&
          triviaExp.contains(x.experienceId) &&
          db.triviaQuestions
              .where((q) => q.experienceId == x.experienceId)
              .every((q) => db.triviaAttempts.where((a) => a.questionId == q.id && a.userId == SeedIds.rohan).isEmpty),
    );
    await h.visit(Routes.trivia(booking.code));
    await tester.pump(const Duration(seconds: 2));
    final q = db.triviaQuestions.where((q) => q.experienceId == booking.experienceId).first;
    final xpBefore = db.profiles.require(SeedIds.rohan).xp;
    await tester.tap(find.text(q.options[q.correctIndex]));
    await settle(tester);
    expect(find.text(q.explanation), findsOneWidget);
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(db.profiles.require(SeedIds.rohan).xp, xpBefore + 10);
  });
}
