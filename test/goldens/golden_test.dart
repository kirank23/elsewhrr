@Tags(<String>['golden'])
library;

import 'package:experiences/app/app.dart';
import 'package:experiences/app/routes.dart';
import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/data/mock/mock_backend.dart';
import 'package:experiences/data/mock/mock_database.dart';
import 'package:experiences/data/mock/seed/seed_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// BUILD_PROMPT §12 goldens: six key screens at three sizes.
/// Regenerate with: flutter test --update-goldens --tags golden
class GoldenScreen {
  const GoldenScreen(this.name, this.userId, this.location, {this.hostMode = false});

  final String name;
  final String userId;
  final String Function(MockBackend b) location;
  final bool hostMode;
}

String koliDealSlot(MockBackend b) {
  final koli = b.db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
  final now = b.clock.now();
  final slots = b.db.slots.where((s) => s.experienceId == koli.id && s.startsAt.isAfter(now) && s.status == SlotStatus.open).toList()
    ..sort((a, c) => a.startsAt.compareTo(c.startsAt));
  return slots.first.id;
}

final List<GoldenScreen> screens = <GoldenScreen>[
  GoldenScreen('home', SeedIds.rohan, (_) => Routes.explore),
  GoldenScreen('experience_details', SeedIds.rohan, (_) => Routes.experience('koli-village-sunrise-walk')),
  GoldenScreen('checkout', SeedIds.rohan, (b) => Routes.checkout(koliDealSlot(b))),
  GoldenScreen('passport', SeedIds.rohan, (_) => Routes.passport),
  GoldenScreen('host_dashboard', SeedIds.ravi, (_) => Routes.host, hostMode: true),
  GoldenScreen('admin_commission', SeedIds.asha, (_) => Routes.adminCommission),
];

const Map<String, Size> sizes = <String, Size>{'360x800': Size(360, 800), '430x932': Size(430, 932), '820x1180': Size(820, 1180)};

void main() {
  for (final s in screens) {
    for (final size in sizes.entries) {
      testWidgets('${s.name} @ ${size.key}', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        final h = await AppHarness.pump(tester, userId: s.userId, hostMode: s.hostMode, size: size.value);
        await h.visit(s.location(h.backend));
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 2));
        await expectLater(find.byType(WandertureApp), matchesGoldenFile('files/${s.name}_${size.key}.png'));
      });
    }
  }
}
