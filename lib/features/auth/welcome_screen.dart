import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import 'legal_line.dart';
import 'welcome_points.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const List<(PointArt, String)> _points = <(PointArt, String)>[
    (PointArt.verified, 'Every host is verified with a trial visit.'),
    (PointArt.split, 'Split the bill with friends in one tap.'),
    (PointArt.quest, 'Quests and monthly streaks as you explore.'),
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
              child: WelcomeLoop(
                builder: (context, art) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _Collage(),
                    const SizedBox(height: AppSpacing.xxl),
                    const Center(child: BrandLogo(BrandMark.horizontal, height: 58)),
                    const SizedBox(height: AppSpacing.md),
                    Text(l.welcomeTitle, style: AppText.h2, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.md),
                    Text(l.welcomeSubtitle, style: AppText.bodyMuted, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xl),
                    for (final (kind, text) in _points)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          children: <Widget>[
                            art(kind),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: Text(text, style: AppText.body)),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                    // Straight in as a visitor. Booking and saving ask for sign-in.
                    AppButton(
                      label: l.getStarted,
                      trailing: art(PointArt.start, color: AppColors.onInk),
                      onPressed: () => context.go(Routes.explore),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Asks for sign-in first, then opens the application.
                    AppButton.secondary(label: l.becomeAHost, leading: art(PointArt.host), onPressed: () => context.go(Routes.hostApply)),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton.ghost(label: 'Log in or sign up', expand: true, onPressed: () => context.push(Routes.login)),
                    AppButton.ghost(
                      label: 'Try a demo account',
                      icon: Icons.play_circle_outline_rounded,
                      expand: true,
                      onPressed: () => context.push(Routes.demo),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const LegalLine(),
                  ],
                ),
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
                child: Sticker('Quests', color: AppColors.coral, angle: AppTilt.stickerAlt),
              ),
            ],
          ),
        );
      },
    );
  }
}
