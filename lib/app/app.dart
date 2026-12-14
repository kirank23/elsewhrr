import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../features/passport/celebration_listener.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'router.dart';

/// Root widget: theme, router, localisation (English + Hindi).
class WandertureApp extends ConsumerWidget {
  const WandertureApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final languageCode = ref.watch(_languageProvider);
    return MaterialApp.router(
      title: 'Wanderture',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, child) => CelebrationListener(router: router, child: child ?? const SizedBox.shrink()),
      locale: Locale(languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<Object>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

/// The signed-in user's language (`en` or `hi`).
final _languageProvider = Provider<String>((ref) {
  final me = ref.watch(_meLanguageProvider).value;
  return me == 'hi' ? 'hi' : 'en';
});

final _meLanguageProvider = StreamProvider<String?>((ref) => ref.watch(profileRepositoryProvider).watchMe().map((m) => m?.profile.languageCode));
