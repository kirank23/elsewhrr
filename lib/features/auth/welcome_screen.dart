import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const List<(IconData, String)> _points = <(IconData, String)>[
    (Icons.verified_user_rounded, 'Every host is verified with a trial visit'),
    (Icons.groups_rounded, 'Split the bill with friends in one tap'),
    (Icons.emoji_events_rounded, 'Collect badges and quests as you explore'),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppScaffold(
      gradientHeight: 420,
      body: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xxl, AppSpacing.page, AppSpacing.xxl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight - AppSpacing.xxl * 2),
            child: ContentWidth(
              maxWidth: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: AppSizes.avatarMd,
                        height: AppSizes.avatarMd,
                        decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.mdR),
                        child: const Icon(Icons.explore_rounded, color: AppColors.sun),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Flexible(
                        child: Text(l.appName, style: AppText.h2, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const Center(child: EmptyIllustration(icon: Icons.wb_twilight_rounded, size: 200)),
                  const SizedBox(height: AppSpacing.xxl),
                  Semantics(header: true, child: Text(l.welcomeTitle, style: AppText.display)),
                  const SizedBox(height: AppSpacing.md),
                  Text(l.welcomeSubtitle, style: AppText.bodyMuted),
                  const SizedBox(height: AppSpacing.xl),
                  for (final (icon, text) in _points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: const BoxDecoration(color: AppColors.sunLight, shape: BoxShape.circle),
                            child: Icon(icon, size: AppSizes.iconMd, color: AppColors.ink),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text(text, style: AppText.body)),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(label: l.getStarted, trailingIcon: Icons.arrow_forward_rounded, onPressed: () => context.push(Routes.login)),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(label: 'Try a demo account', icon: Icons.play_circle_outline_rounded, onPressed: () => context.push(Routes.demo)),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('By continuing you agree to our Terms and Privacy policy.', style: AppText.caption, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
