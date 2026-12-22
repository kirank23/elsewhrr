import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/responsive.dart';
import '../data/providers.dart';
import '../features/account/app_languages.dart';
import '../features/common/customer_providers.dart';
import '../features/passport/celebration_listener.dart';
import '../features/safety/sos_sharing.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'router.dart';

/// Root widget: theme, router, localisation (English + Hindi).
class ElsewhrrApp extends ConsumerWidget {
  const ElsewhrrApp({super.key});

  static const double _compactTextScale = 0.9;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps an open SOS alert's location up to date on every screen.
    ref.listen(sosSharingProvider, (_, _) {});
    ref.watch(ticketSaverProvider);
    final router = ref.watch(routerProvider);
    final languageCode = ref.watch(_languageProvider);
    return MaterialApp.router(
      title: 'Elsewhrr',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final widthScale = AppResponsive.scaleForWidth(media.size.shortestSide);
        final systemScale = media.textScaler.scale(1);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(
              systemScale * widthScale * _compactTextScale,
            ),
          ),
          child: CelebrationListener(
            router: router,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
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

/// The signed-in user's language, if the app is fully translated into it.
final _languageProvider = Provider<String>((ref) {
  return AppLanguages.shown(ref.watch(_meLanguageProvider).value);
});

final _meLanguageProvider = StreamProvider<String?>(
  (ref) => ref
      .watch(profileRepositoryProvider)
      .watchMe()
      .map((m) => m?.profile.languageCode),
);
