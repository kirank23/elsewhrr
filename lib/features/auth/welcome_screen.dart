import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import 'legal_line.dart';
import 'welcome_points.dart';
import 'welcome_scenes.dart';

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
                      label: l.tabExplore,
                      trailing: art(PointArt.start, color: AppColors.onInk),
                      onPressed: () => context.go(Routes.explore),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Asks for sign-in first, then opens the application.
                    AppButton.secondary(label: l.becomeAHost, leading: art(PointArt.host), onPressed: () => context.go(Routes.hostApply)),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => context.push(Routes.login),
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
                        foregroundColor: AppColors.ink,
                        textStyle: AppText.h2,
                      ),
                      child: Text(l.getStarted),
                    ),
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

/// Four tilted moving pictures with stickers.
class _Collage extends StatelessWidget {
  const _Collage();

  /// Picture, tilt, and the sticker on its outer edge.
  static const List<(WelcomeScene, double, Sticker)> _tiles = <(WelcomeScene, double, Sticker)>[
    (WelcomeScene.trek, -AppTilt.tile, Sticker('Hosted by locals', color: AppColors.sky)),
    (WelcomeScene.chai, AppTilt.tile, Sticker('Split the bill')),
    (WelcomeScene.pottery, AppTilt.tile, Sticker('Quests', color: AppColors.coral, angle: AppTilt.stickerAlt)),
    (WelcomeScene.streak, -AppTilt.tile, Sticker('Streaks', color: AppColors.greenLight, angle: AppTilt.stickerAlt)),
  ];

  /// Enough that tilted tiles and their shadows never touch.
  static const double _gap = 26;

  /// How far a sticker hangs off its tile.
  static const double _hang = 12;

  @override
  Widget build(BuildContext context) {
    return WelcomeSceneLoop(
      builder: (context, picture) => LayoutBuilder(
        builder: (context, c) {
          final w = (c.maxWidth * 0.39).clamp(104.0, 170.0);
          final h = w * 1.1;
          return Center(
            child: SizedBox(
              width: w * 2 + _gap,
              height: h * 2 + _gap,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  for (final (i, (scene, angle, _)) in _tiles.indexed)
                    Positioned(
                      left: i.isEven ? 0 : w + _gap,
                      top: i < 2 ? 0 : h + _gap,
                      width: w,
                      height: h,
                      child: Transform.rotate(
                        angle: AppTilt.radians(angle),
                        child: Container(
                          decoration: const BoxDecoration(borderRadius: AppRadii.cardR, boxShadow: AppShadows.popLarge),
                          // Over the picture, or its corners would cover the outline.
                          foregroundDecoration: BoxDecoration(
                            borderRadius: AppRadii.cardR,
                            border: Border.all(width: AppSizes.outline),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: picture(scene),
                        ),
                      ),
                    ),
                  // On top of every tile, along the bottom edges.
                  for (final (i, (_, _, sticker)) in _tiles.indexed)
                    Positioned(
                      left: i.isEven ? -_hang : null,
                      right: i.isOdd ? -_hang : null,
                      bottom: (i < 2 ? h + _gap : 0) - _hang,
                      child: ConstrainedBox(
                        // Half the row each, so large text can't make two collide.
                        constraints: BoxConstraints(maxWidth: w + _gap / 2 + _hang - 2),
                        child: FittedBox(fit: BoxFit.scaleDown, child: sticker),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
