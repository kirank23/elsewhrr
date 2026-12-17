import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/money.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Star Host criteria with live progress and the lower commission it unlocks.
class StarHostScreen extends ConsumerWidget {
  const StarHostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(starHostProvider);
    return AppScaffold(
      nav: const HostNav(),
      topBar: const TopBar(title: 'Star Host', fallbackRoute: Routes.host),
      body: AsyncView<StarHostVm>(
        value: vm,
        onRetry: () => ref.invalidate(starHostProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, s) {
          final star = s.host.isStarHost;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      color: AppColors.ink,
                      shadow: false,
                      child: Column(
                        children: <Widget>[
                          ExcludeSemantics(
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: star ? AppColors.sun : AppColors.inkSoft,
                                border: Border.all(color: AppColors.sun, width: 4),
                              ),
                              child: Icon(Icons.star_rounded, size: 56, color: star ? AppColors.ink : AppColors.sun),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            star ? 'You’re a Star Host' : '${(s.overall * 100).round()}% of the way there',
                            style: AppText.h2.copyWith(color: AppColors.onInk),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            star
                                ? 'You pay ${Money.formatBps(s.starRateBps)} commission and get a Star badge on every listing.'
                                : 'Star Hosts pay ${Money.formatBps(s.starRateBps)} instead of ${Money.formatBps(s.currentRateBps)}, get a badge on every listing and rank higher in Explore.',
                            style: AppText.body.copyWith(color: AppColors.mutedOnInk),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        Sticker('${Money.formatBps(s.starRateBps)} commission'),
                        const Sticker('Star badge', color: AppColors.sky, angle: AppTilt.stickerAlt),
                        const Sticker('Rank higher', color: AppColors.greenLight),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    for (final (i, c) in s.criteria.indexed)
                      StaggerIn(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: AppCard(
                            semanticLabel: '${c.label}: ${c.currentLabel}, target ${c.targetLabel}${c.met ? ', met' : ''}',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Expanded(child: Text(c.label, style: AppText.bodyStrong)),
                                    Icon(
                                      c.met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                      color: c.met ? AppColors.green : AppColors.muted,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text('${c.currentLabel} · target ${c.targetLabel}', style: AppText.caption),
                                if (!c.met) ...<Widget>[const SizedBox(height: AppSpacing.sm), ProgressBar(value: c.progress.clamp(0, 1))],
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    const InfoNote('Checked every night. Status is kept for 90 days once earned.'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
