import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/asset_catalog.dart';
import 'core/clock.dart';
import 'core/device_online.dart';
import 'core/sounds.dart';
import 'data/local/saved_tickets.dart';
import 'data/mock/mock_backend.dart';
import 'data/mock/mock_store.dart';
import 'data/mock/session_store.dart';
import 'data/providers.dart';
import 'features/passport/data/map_license.dart';
import 'features/states/app_error_screen.dart';
import 'features/states/splash_screen.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      // Global error boundary: log every framework error and never show the
      // red error box; a widget that fails to build shows a calm placeholder.
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        debugPrint('Flutter error: ${details.exceptionAsString()}');
      };
      ErrorWidget.builder = (details) => const AppErrorView();

      // The logo intro plays first, because loading the data blocks the main
      // thread and would freeze it; the finished logo stays while that runs.
      // The timeout covers an app sent to the background, where nothing animates.
      final intro = Completer<void>();
      runApp(SplashApp(onIntroDone: intro.complete));
      await Future.wait(<Future<void>>[AssetCatalog.load(), intro.future.timeout(const Duration(seconds: 3), onTimeout: () {})]);

      registerMapLicense();
      Sounds.output = DeviceSounds().call;

      // Demo time travel shifts this clock; everything reads "now" from it.
      final clock = DemoClock();
      final backend = MockBackend(
        clock: clock,
        store: defaultMockStore(),
        sessionStore: SessionStore(useSecureStorage: !kIsWeb),
      );
      await backend.init();

      runApp(
        ProviderScope(
          retry: noAutoRetry,
          overrides: [
            clockProvider.overrideWithValue(clock),
            mockBackendProvider.overrideWithValue(backend),
            deviceOnlineProvider.overrideWith((ref) => deviceOnline()),
            if (!kIsWeb) savedTicketsProvider.overrideWithValue(SavedTickets(const SecureTicketVault())),
          ],
          child: const _Bootstrap(),
        ),
      );
    },
    (error, stack) {
      debugPrint('Uncaught error: $error\n$stack');
    },
  );
}

/// Creates the mock functions (which register the background tick) before
/// the first frame, then shows the app.
class _Bootstrap extends ConsumerWidget {
  const _Bootstrap();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(mockFunctionsProvider);
    return const ElsewhrrApp();
  }
}
