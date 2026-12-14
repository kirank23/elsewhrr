import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../repositories/demo_repository.dart';

/// Latency, errors and offline mode for showing every state in the demo.
class FaultInjector {
  FaultInjector({FaultSettings initial = const FaultSettings(), Random? random})
      : _settings = initial,
        _random = random ?? Random();

  FaultSettings _settings;
  final Random _random;
  final StreamController<FaultSettings> _controller = StreamController<FaultSettings>.broadcast();

  FaultSettings get settings => _settings;
  Stream<FaultSettings> get stream => _controller.stream;

  void update(FaultSettings s) {
    _settings = s;
    _controller.add(s);
  }

  Duration nextLatency() => switch (_settings.latency) {
        LatencyMode.off => Duration.zero,
        LatencyMode.normal => Duration(milliseconds: 300 + _random.nextInt(601)),
        LatencyMode.slow => const Duration(seconds: 3),
      };

  /// Wraps a repository call: waits, then fails if offline / an error is
  /// queued, else runs [op]. Exceptions become friendly failures.
  Future<AppResult<T>> run<T>(FutureOr<AppResult<T>> Function() op, {bool latency = true}) async {
    if (latency) {
      final d = nextLatency();
      if (d > Duration.zero) await Future<void>.delayed(d);
    }
    if (_settings.offline) return const AppResult.err(AppFailure.offline());
    if (_settings.failNext) {
      update(_settings.copyWith(failNext: false));
      return const AppResult.err(AppFailure.server());
    }
    try {
      return await op();
    } on AppFailure catch (f) {
      return AppResult.err(f);
    } on Object catch (e, st) {
      debugPrint('Mock backend error: $e\n$st');
      return const AppResult.err(AppFailure.server());
    }
  }

  void dispose() => unawaited(_controller.close());
}
