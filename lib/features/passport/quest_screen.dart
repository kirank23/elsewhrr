import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';

/// A quest: badge, progress, the experiences that count, and the reward.
class QuestScreen extends ConsumerWidget {
  const QuestScreen({super.key, required this.questId});

  final String questId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quest = ref.watch(questProvider(questId));
    final now = ref.watch(clockProvider).now();
    return AppScaffold(
      topBar: TopBar(title: quest.value?.quest.name ?? 'Quest', fallbackRoute: Routes.passport),
      body: AsyncView<QuestProgressVm>(
        value: quest,
        onRetry: () => ref.invalidate(questProvider(questId)),
        skeleton: const SkeletonList(count: 5),
        builder: (context, v) {
          final q = v.quest;
          final daysLeft = q.endsAt.difference(now).inDays;
          final next = v.nextItem;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: BadgeMedal(
                        category: v.badge.category,
                        tier: v.badge.tier,
                        label: v.badge.name,
                        city: v.cityName,
                        size: 132,
                        state: v.isComplete ? BadgeMedalState.earned : BadgeMedalState.progress,
                        progress: v.fraction,
                        shine: v.isComplete,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(q.name, style: AppText.h1, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      <String>[
                        ?v.cityName,
                        if (v.isComplete) 'Completed ${v.completedAt!.longDate}' else if (daysLeft >= 0) '$daysLeft days left' else 'Ended',
                      ].join(' · '),
                      style: AppText.bodyMuted,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(q.description, style: AppText.body, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xl),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(child: Text('${v.done} of ${v.target} done', style: AppText.title)),
                              Text(q.rule == QuestRule.all ? 'Do them all' : 'Any ${q.requiredCount}', style: AppText.caption),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ProgressBar(
                            value: v.fraction,
                            color: v.isComplete ? AppColors.success : AppColors.sun,
                            semanticLabel: '${v.done} of ${v.target} done',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text('Progress counts when your host checks you in.', style: AppText.caption),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (final (i, e) in v.items.indexed)
                      StaggerIn(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _QuestItem(
                            title: e.title,
                            cover: v.covers[e.id] ?? '',
                            categoryId: e.categoryId,
                            done: v.completedIds.contains(e.id),
                            onTap: () => context.push(Routes.experience(e.slug)),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      color: AppColors.sunLight,
                      shadow: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text('Rewards', style: AppText.title),
                          const SizedBox(height: AppSpacing.sm),
                          _Reward(icon: Icons.military_tech_rounded, text: '${v.badge.name} badge'),
                          _Reward(icon: Icons.bolt_rounded, text: '+${q.xpReward} XP'),
                          if (v.rewardCode != null)
                            _Reward(icon: Icons.local_offer_rounded, text: 'Promo code ${v.rewardCode}${v.isComplete ? ' (yours to use)' : ''}'),
                        ],
                      ),
                    ),
                    if (!v.isComplete && next != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(label: 'Book next: ${next.title}', onPressed: () => context.push(Routes.experience(next.slug))),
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

class _QuestItem extends StatelessWidget {
  const _QuestItem({required this.title, required this.cover, required this.categoryId, required this.done, required this.onTap});

  final String title;
  final String cover;
  final String categoryId;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      semanticLabel: '$title, ${done ? 'done' : 'not done yet'}',
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: <Widget>[
          ExperienceImage(url: cover, categoryId: categoryId, alt: title, width: 64, height: 64, borderRadius: AppRadii.smR, cacheWidth: 200),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(title, style: AppText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: done ? AppColors.success : AppColors.muted,
            semanticLabel: done ? 'Done' : 'To do',
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: <Widget>[
          Icon(icon, size: AppSizes.iconSm),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppText.small)),
        ],
      ),
    );
  }
}
