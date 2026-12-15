import 'package:experiences/app/routes.dart';
import 'package:experiences/data/mock/seed/seed_builder.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/app_harness.dart';

/// Frame times while scrolling the heaviest screens. Run on a real phone:
/// `flutter drive --profile --driver=test_driver/integration_test.dart
///   --target=integration_test/performance_test.dart -d DEVICE_ID`
/// Results land in build/integration_response_data.json.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  final screens = <(String, String)>[
    ('explore', Routes.explore),
    ('experience', Routes.experience('koli-village-sunrise-walk')),
    ('passport', Routes.passport),
    ('search', Routes.search()),
  ];

  testWidgets('Scrolling stays smooth', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    final report = <String, dynamic>{};
    for (final (name, route) in screens) {
      h.router.go(route);
      await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 10)).catchError((Object _) => 0);
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      final from = Offset(size.width / 2, size.height * 0.7);
      final timings = <FrameTiming>[];
      void collect(List<FrameTiming> t) => timings.addAll(t);
      SchedulerBinding.instance.addTimingsCallback(collect);
      for (var i = 0; i < 3; i++) {
        await tester.timedDragFrom(from, Offset(0, -size.height * 0.5), const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 500));
      }
      for (var i = 0; i < 3; i++) {
        await tester.timedDragFrom(Offset(from.dx, size.height * 0.3), Offset(0, size.height * 0.5), const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 500));
      }
      // The engine reports timings in batches, at most a second apart.
      await tester.pump(const Duration(milliseconds: 1200));
      SchedulerBinding.instance.removeTimingsCallback(collect);
      expect(timings, isNotEmpty, reason: name);
      report[name] = <String, Object>{
        'frames': timings.length,
        'build_ms_p50': _percentile(timings.map((t) => t.buildDuration), 50),
        'build_ms_p90': _percentile(timings.map((t) => t.buildDuration), 90),
        'raster_ms_p50': _percentile(timings.map((t) => t.rasterDuration), 50),
        'raster_ms_p90': _percentile(timings.map((t) => t.rasterDuration), 90),
        'build_over_16ms': timings.where((t) => t.buildDuration.inMicroseconds > 16667).length,
      };
    }
    binding.reportData = report;
  });
}

double _percentile(Iterable<Duration> values, int p) {
  final sorted = values.map((d) => d.inMicroseconds).toList()..sort();
  return sorted[(sorted.length - 1) * p ~/ 100] / 1000;
}
