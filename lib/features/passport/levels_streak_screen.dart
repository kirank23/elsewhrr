import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';

/// Levels with perks, the monthly streak and recent XP.
class LevelsStreakScreen extends ConsumerWidget {
  const LevelsStreakScreen({super.key});

  static String sourceLabel(XpSource s) => switch (s) {
    XpSource.checkIn => 'Checked in on a trip',
    XpSource.review => 'Wrote a review',
    XpSource.trivia => 'Trip trivia',
    XpSource.guessPlace => 'Guess the place',
    XpSource.quest => 'Turned an area gold',
    XpSource.referral => 'Friend joined and went on a trip',
    XpSource.greatGuest => 'Great Guest award',
    XpSource.streak => 'Streak bonus',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final levels = ref.watch(levelsProvider);
    final xp = gameOn(ref, LaterGame.xpLevels);
    final streaks = gameOn(ref, LaterGame.streaks);
    final now = ref.watch(clockProvider).now();
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.passport),
      topBar: TopBar(title: !streaks ? 'Levels' : (xp ? 'Levels and streak' : 'Your streak'), fallbackRoute: Routes.passport),
      body: AsyncView<LevelsVm?>(
        value: levels,
        onRetry: () => ref.invalidate(levelsProvider),
        skeleton: const SkeletonList(count: 6),
        isEmpty: (v) => v == null,
        empty: const EmptyState(icon: Icons.local_fire_department_outlined, title: 'Nothing here yet', message: 'Go on a trip to start your streak.'),
        builder: (context, vm) {
          final v = vm!;
          final p = v.progress;
          final streak = v.streak;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (xp) ...<Widget>[
                      AppCard(
                        pop: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Text('LEVEL', style: AppText.overline),
                            Row(
                              children: <Widget>[
                                Text('${p.current.id}', style: AppText.hero),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(child: Text(p.current.name, style: AppText.h2)),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            CountUp(value: p.xp, format: (x) => '${Money.groupIndian(x)} XP'),
                            const SizedBox(height: AppSpacing.md),
                            ProgressBar(
                              value: p.fraction.clamp(0, 1).toDouble(),
                              semanticLabel: p.next == null ? 'Top level' : '${Money.groupIndian(p.xpToNext!)} XP to ${p.next!.name}',
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              p.next == null ? 'You’ve reached the top level.' : '${Money.groupIndian(p.xpToNext!)} XP to ${p.next!.name}',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (streaks)
                      _StreakCard(
                        streakMonths: v.displayStreak,
                        best: streak?.bestMonths ?? v.displayStreak,
                        freezes: streak?.freezesLeft ?? 0,
                        last: streak?.lastMonth,
                        now: now,
                      ),
                    if (xp) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(
                        title: 'Levels and perks',
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      ),
                      for (final l in v.levels)
                        _LevelRow(level: l, perks: v.perks[l.id] ?? const <LevelPerk>[], reached: p.xp >= l.minXp, current: l.id == p.current.id),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(
                        title: 'Recent XP',
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      ),
                      if (v.recentXp.isEmpty)
                        const EmptyState(compact: true, icon: Icons.bolt_outlined, title: 'No XP yet', message: 'Check in on a trip for +100 XP.')
                      else
                        AppCard(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                          child: Column(
                            children: <Widget>[
                              for (final x in v.recentXp)
                                KeyValueRow(label: '${sourceLabel(x.source)} · ${x.createdAt.dayMonth}', value: '+${x.amount} XP', valueColor: AppColors.green),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      const Text(
                        'XP only comes from things you actually do: check-ins (+100), reviews (+30), trivia (+10 a correct answer, up to 30 a day) and gold area stamps.',
                        style: AppText.caption,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (gameOn(ref, LaterGame.squads)) AppButton.secondary(label: 'See your squad leaderboard', onPressed: () => context.push(Routes.squad)),
                    ],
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

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streakMonths, required this.best, required this.freezes, required this.last, required this.now});

  final int streakMonths;
  final int best;
  final int freezes;
  final DateTime? last;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final nowIst = now.ist;
    final months = <DateTime>[for (var i = 5; i >= 0; i--) DateTime(nowIst.year, nowIst.month - i)];
    final lastIst = last == null ? null : DateTime(last!.year, last!.month);
    bool active(DateTime m) {
      if (lastIst == null || streakMonths == 0) return false;
      final diff = (lastIst.year - m.year) * 12 + (lastIst.month - m.month);
      return diff >= 0 && diff < streakMonths;
    }

    final thisMonthDone = lastIst != null && lastIst.year == nowIst.year && lastIst.month == nowIst.month;
    return AppCard(
      color: AppColors.coral,
      pop: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const FlickeringFlame(color: AppColors.onInk, size: 32),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('$streakMonths-month streak', style: AppText.h2.copyWith(color: AppColors.onInk)),
                    Text(
                      'Best: $best months · ${freezes == 1 ? '1 freeze' : '$freezes freezes'} left this year',
                      style: AppText.small.copyWith(color: AppColors.onInk, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              for (final m in months)
                Expanded(
                  child: Semantics(
                    label: '${DateFormat('MMMM', 'en_US').format(m)}: ${active(m) ? 'trip done' : 'no trip'}',
                    excludeSemantics: true,
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            borderRadius: AppRadii.smR,
                            color: active(m) ? AppColors.sun : AppColors.surface,
                            border: Border.all(width: AppSizes.outline),
                          ),
                          child: active(m) ? const AppIcon(Icons.check_rounded, size: 18) : null,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormat('MMM', 'en_US').format(m),
                          style: AppText.caption.copyWith(color: AppColors.onInk, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            thisMonthDone
                ? 'This month is done. See you next month!'
                : 'Go on one trip before the month ends to keep your streak. A freeze covers one missed month a year.',
            style: AppText.bodyStrong.copyWith(color: AppColors.onInk),
          ),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.level, required this.perks, required this.reached, required this.current});

  final Level level;
  final List<LevelPerk> perks;
  final bool reached;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        color: current ? AppColors.sun : (reached ? AppColors.surface : AppColors.bg),
        pop: current,
        shadow: reached,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: reached ? AppColors.ink : AppColors.line),
              child: Text('${level.id}', style: AppText.title.copyWith(color: reached ? AppColors.onInk : AppColors.muted)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(level.name, style: AppText.bodyStrong),
                      if (current) const StatusPill(label: 'You’re here', color: AppColors.surface),
                    ],
                  ),
                  Text('${Money.groupIndian(level.minXp)} XP', style: AppText.caption),
                  for (final perk in perks) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppIcon(reached ? Icons.check_rounded : Icons.lock_outline_rounded, size: 16, color: reached ? AppColors.green : AppColors.muted),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: Text('${perk.title}: ${perk.description}', style: AppText.small)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
