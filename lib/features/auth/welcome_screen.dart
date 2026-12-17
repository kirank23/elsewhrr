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
                  const _Collage(),
                  const SizedBox(height: AppSpacing.xxl),
                  const HighlightText('Elsewhrr', highlight: 'ture', style: AppText.display, textAlign: TextAlign.center, highlighted: true),
                  const SizedBox(height: AppSpacing.md),
                  Text(l.welcomeTitle, style: AppText.h2, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.md),
                  Text(l.welcomeSubtitle, style: AppText.bodyMuted, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xl),
                  for (final (icon, text) in _points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: <Widget>[
                          IconTile(icon),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text(text, style: AppText.body)),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(label: l.getStarted, trailingIcon: Icons.arrow_forward_rounded, onPressed: () => context.push(Routes.login)),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.ghost(label: 'Look around first', expand: true, onPressed: () => context.go(Routes.explore)),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(label: 'Try a demo account', icon: Icons.play_circle_outline_rounded, onPressed: () => context.push(Routes.demo)),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: AppButton.ghost(label: l.becomeAHost, icon: Icons.storefront_rounded, onPressed: () => context.push(Routes.login)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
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

/// Four tilted photo tiles with stickers. Uses bundled photos when present,
/// and the category art otherwise.
class _Collage extends StatelessWidget {
  const _Collage();

  static const List<(String, String, String, double)> _tiles = <(String, String, String, double)>[
    ('koli-village-sunrise-walk', 'walks', 'Sunrise walk', -AppTilt.tile),
    ('monsoon-food-crawl-mohammed-ali-road', 'food', 'Street food trail', AppTilt.tile),
    ('kalavantin-sunrise-trek', 'treks', 'Sunrise trek', AppTilt.tile),
    ('kayaking-powai-lake', 'water', 'Lake kayaking', -AppTilt.tile),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth * 0.4).clamp(110.0, 170.0);
        final h = w * 1.1;
        Widget tile(int i) {
          final (slug, category, alt, angle) = _tiles[i];
          return Transform.rotate(
            angle: AppTilt.radians(angle),
            child: Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardR,
                border: Border.all(width: AppSizes.outline),
                boxShadow: AppShadows.popLarge,
              ),
              clipBehavior: Clip.antiAlias,
              child: ExperienceImage(url: 'assets/images/experiences/$slug.jpg', categoryId: category, alt: alt, cacheWidth: 500),
            ),
          );
        }

        return SizedBox(
          height: h * 1.9,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Align(alignment: const Alignment(-0.75, -1), child: tile(0)),
              Align(alignment: const Alignment(0.75, -0.85), child: tile(1)),
              Align(alignment: const Alignment(-0.7, 0.9), child: tile(2)),
              Align(alignment: const Alignment(0.75, 1), child: tile(3)),
              const Align(
                alignment: Alignment(-0.85, -0.05),
                child: Sticker('Hosted by locals', color: AppColors.sky),
              ),
              const Align(
                alignment: Alignment(0.85, 0.1),
                child: Sticker('Earn badges', color: AppColors.coral, angle: AppTilt.stickerAlt),
              ),
            ],
          ),
        );
      },
    );
  }
}
