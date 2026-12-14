import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  static const List<(String, String, String)> _working = <(String, String, String)>[('en', 'English', 'English'), ('hi', 'हिन्दी', 'Hindi')];
  static const List<(String, String)> _soon = <(String, String)>[
    ('मराठी', 'Marathi'),
    ('தமிழ்', 'Tamil'),
    ('తెలుగు', 'Telugu'),
    ('ಕನ್ನಡ', 'Kannada'),
    ('বাংলা', 'Bengali'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(meProvider).value?.profile.languageCode ?? 'en';
    return AppScaffold(
      topBar: TopBar(title: l.language, fallbackRoute: Routes.accountSettings),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                RowGroup(
                  children: <Widget>[
                    for (final (code, native, english) in _working)
                      SettingsRow(
                        title: native,
                        subtitle: english,
                        trailing: Icon(
                          code == current ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                          color: code == current ? AppColors.ink : AppColors.muted,
                        ),
                        onTap: () async {
                          final r = await ref.read(profileRepositoryProvider).update(languageCode: code);
                          if (!context.mounted) return;
                          final f = r.failureOrNull;
                          if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                RowGroup(
                  title: l.comingSoon,
                  children: <Widget>[for (final (native, english) in _soon) SettingsRow(title: native, subtitle: '$english · ${l.comingSoon}', enabled: false)],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l.languageNote, style: AppText.caption, textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
