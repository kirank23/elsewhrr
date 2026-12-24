import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/become_host_card.dart';
import 'legal_line.dart';
import 'welcome_points.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const List<(PointArt, String)> _points = <(PointArt, String)>[
    (PointArt.verified, 'Verified hosts'),
    (PointArt.split, 'Split bills'),
    (PointArt.quest, 'Earn stamps'),
  ];

  /// Clear air between one group and the next.
  static const double _section = 36;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppScaffold(
      gradientHeight: 420,
      body: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.xxxl, AppSpacing.xxl, AppSpacing.xxxl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight - AppSpacing.xxxl * 2),
            child: ContentWidth(
              maxWidth: 480,
              child: WelcomeLoop(
                builder: (context, art) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _Collage(maxHeight: c.maxHeight * 0.28),
                    const SizedBox(height: _section),
                    const Center(child: BrandLogo(BrandMark.horizontal, height: 54)),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l.welcomeTitle, style: AppText.h2, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l.welcomeSubtitle, style: AppText.bodyMuted, textAlign: TextAlign.center),
                    const SizedBox(height: _section),
                    // Straight in as a visitor. Booking and saving ask for sign-in.
                    AppButton(
                      label: l.tabExplore,
                      trailing: art(PointArt.start, color: AppColors.onInk),
                      onPressed: () => context.go(Routes.explore),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton.secondary(label: l.getStarted, onPressed: () => context.push(Routes.login)),
                    const SizedBox(height: _section),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final (kind, text) in _points)
                          Expanded(
                            child: Column(
                              children: <Widget>[
                                art(kind),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  text,
                                  style: AppText.small.copyWith(fontWeight: FontWeight.w700),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: _section),
                    // Asks for sign-in first, then opens the application.
                    BecomeHostCard(title: l.becomeAHost, line: 'Earn from what you love.', onTap: () => context.go(Routes.hostApply)),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton.ghost(
                      label: 'Try a demo account',
                      icon: Icons.play_circle_outline_rounded,
                      expand: true,
                      onPressed: () => context.push(Routes.demo),
                    ),
                    const SizedBox(height: AppSpacing.lg),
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

/// Four tilted moving pictures. The words are under them.
class _Collage extends StatelessWidget {
  const _Collage({required this.maxHeight});

  /// Kept short, so the buttons under it show without scrolling.
  final double maxHeight;

  static const List<(WelcomeScene, double)> _tiles = <(WelcomeScene, double)>[
    (WelcomeScene.trek, -AppTilt.tile),
    (WelcomeScene.chai, AppTilt.tile),
    (WelcomeScene.pottery, AppTilt.tile),
    (WelcomeScene.squad, -AppTilt.tile),
  ];

  /// Enough that tilted tiles and their shadows never touch.
  static const double _gap = 26;

  @override
  Widget build(BuildContext context) {
    return WelcomeSceneLoop(
      builder: (context, picture) => LayoutBuilder(
        builder: (context, c) {
          final w = math.min(c.maxWidth * 0.36, (maxHeight - _gap) / 2.2).clamp(76.0, 156.0);
          final h = w * 1.1;
          return Center(
            child: SizedBox(
              width: w * 2 + _gap,
              height: h * 2 + _gap,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  for (final (i, (scene, angle)) in _tiles.indexed)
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
