import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import '../discover/home_screen.dart' show QuestProgressCard;
import 'badge_sheet.dart';

/// Passport tab: level, streak, quests, badges, games and the referral card.
class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passport = ref.watch(passportProvider);
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: 'Passport',
        showBack: false,
        actions: <Widget>[
          if (gameOn(ref, LaterGame.squads))
            AppIconButton(icon: Icons.leaderboard_outlined, label: 'Squad and leaderboard', filled: true, onPressed: () => context.push(Routes.squad)),
        ],
      ),
      body: AsyncView<PassportVm?>(
        value: passport,
        onRetry: () => ref.invalidate(passportProvider),
        skeleton: const SkeletonList(count: 5),
        isEmpty: (v) => v == null,
        empty: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
          child: EmptyState(
            icon: Icons.workspace_premium_outlined,
            title: 'Your passport is waiting',
            message: 'Log in to collect badges and XP from every trip.',
            actionLabel: 'Log in',
            onAction: () => requireSignIn(context, ref, SignInReason.account),
          ),
        ),
        builder: (context, v) => _PassportBody(vm: v!),
      ),
    );
  }
}

class _PassportBody extends ConsumerStatefulWidget {
  const _PassportBody({required this.vm});

  final PassportVm vm;

  @override
  ConsumerState<_PassportBody> createState() => _PassportBodyState();
}

class _PassportBodyState extends ConsumerState<_PassportBody> {
  bool _allQuests = false;

  PassportVm get vm => widget.vm;

  @override
  Widget build(BuildContext context) {
    final l = vm.level;
    final earned = vm.badges.where((b) => b.earned).length;
    final active = vm.quests.where((q) => !q.isComplete).toList();
    final done = vm.quests.where((q) => q.isComplete).toList();
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.compact;
    final cross = wide ? 5 : 3;
    final credits = ref.watch(creditSummaryProvider).value?.balancePaise;
    final featured = active.firstOrNull;
    final xp = gameOn(ref, LaterGame.xpLevels);
    final badges = gameOn(ref, LaterGame.badges);
    final allQuests = _allQuests || !badges;
    final listed = badges ? active : active.skip(1).toList();
    final games = <_GameTile>[
      if (gameOn(ref, LaterGame.guessThePlace))
        _GameTile(
          icon: Icons.image_search_rounded,
          title: 'Guess the place',
          subtitle: xp ? 'Weekly · up to 50 XP' : 'Weekly',
          onTap: () => context.push(Routes.guessThePlace),
        ),
      if (gameOn(ref, LaterGame.neighbourhoodMap))
        _GameTile(icon: Icons.map_outlined, title: 'Neighbourhood map', subtitle: 'Fill your city', onTap: () => context.push(Routes.neighbourhoodMap)),
      if (gameOn(ref, LaterGame.storyCards))
        _GameTile(icon: Icons.auto_stories_rounded, title: 'Story cards', subtitle: 'Unlocked on trips', onTap: () => context.push(Routes.storyCards)),
      if (gameOn(ref, LaterGame.squads))
        _GameTile(icon: Icons.groups_rounded, title: 'Squad', subtitle: 'Leaderboard', onTap: () => context.push(Routes.squad)),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  if (xp)
                    AppChip(
                      label: 'Level ${l.current.id} · ${l.current.name}',
                      icon: Icons.bolt_rounded,
                      selected: true,
                      onTap: () => context.push(Routes.levels),
                    ),
                  AppChip(
                    label: credits == null ? 'Credits' : '${Money.format(credits)} credits',
                    icon: Icons.savings_rounded,
                    onTap: () => context.push(Routes.credits),
                  ),
                  AppChip(
                    label: '${vm.streakMonths}-month streak',
                    icon: Icons.local_fire_department_rounded,
                    selected: !xp,
                    onTap: () => context.push(Routes.levels),
                  ),
                ],
              ),
              if (xp) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                ProgressBar(
                  value: l.fraction.clamp(0, 1).toDouble(),
                  semanticLabel: l.next == null ? 'Top level' : '${Money.groupIndian(l.xpToNext!)} XP to ${l.next!.name}',
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${Money.groupIndian(l.xp)} XP · ${l.next == null ? 'top level reached. Legend!' : '${Money.groupIndian(l.xpToNext!)} XP to ${l.next!.name}'}',
                  style: AppText.caption,
                ),
              ],
              if (featured != null) ...<Widget>[const SizedBox(height: AppSpacing.lg), _FeaturedQuest(vm: featured)],
              if (games.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Play',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                SizedBox(
                  height: 124 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                  child: ListView(scrollDirection: Axis.horizontal, children: games),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              if (badges) ...<Widget>[
                SegmentedTabs<bool>(
                  selected: _allQuests,
                  onChanged: (v) => setState(() => _allQuests = v),
                  tabs: const <(bool, String)>[(false, 'My badges'), (true, 'All quests')],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (allQuests) ...<Widget>[
                // Without the badge tab, the featured quest isn't repeated.
                if (vm.quests.isEmpty || listed.isNotEmpty || done.isNotEmpty)
                  SectionHeader(
                    title: badges || featured == null ? 'Quests' : 'More quests',
                    subtitle: listed.isEmpty ? null : '${listed.length} in progress',
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  ),
                if (vm.quests.isEmpty)
                  const EmptyState(compact: true, icon: Icons.flag_outlined, title: 'No quests in your city yet', message: 'New quests drop every season.'),
                for (final q in listed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: QuestProgressCard(vm: q),
                  ),
                for (final q in done)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      color: AppColors.greenLight,
                      shadow: false,
                      onTap: () => context.push(Routes.quest(q.quest.id)),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.verified_rounded, color: AppColors.green),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text('${q.quest.name} · complete', style: AppText.bodyStrong)),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
              ] else ...<Widget>[
                SectionHeader(
                  title: 'Badges',
                  subtitle: '$earned earned',
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cross,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: vm.badges.length,
                  itemBuilder: (context, i) => _BadgeCell(vm: vm.badges[i]),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                color: AppColors.ink,
                shadow: false,
                onTap: () => context.push(Routes.invite),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.card_giftcard_rounded, size: 32, color: AppColors.sun),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Invite friends, get ${Money.format(vm.referralRewardPaise)}', style: AppText.h3.copyWith(color: AppColors.onInk)),
                          Text('Your code: ${vm.referralCode}', style: AppText.small.copyWith(color: AppColors.mutedOnInk)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The quest to focus on now, with its badge and a checklist.
class _FeaturedQuest extends StatelessWidget {
  const _FeaturedQuest({required this.vm});

  final QuestProgressVm vm;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      pop: true,
      onTap: () => context.push(Routes.quest(vm.quest.id)),
      semanticLabel: '${vm.quest.name}. ${vm.done} of ${vm.target} done. Open quest',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              BadgeMedal(
                category: vm.badge.category,
                tier: vm.badge.tier,
                label: vm.badge.name,
                city: vm.cityName,
                state: BadgeMedalState.progress,
                progress: vm.fraction,
                size: 88,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(vm.quest.name, style: AppText.h2),
                    const SizedBox(height: AppSpacing.xs),
                    Text('${vm.done} of ${vm.target} done', style: AppText.smallMuted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ProgressBar(value: vm.fraction, height: 14, semanticLabel: '${vm.done} of ${vm.target} done'),
          const SizedBox(height: AppSpacing.md),
          for (final e in vm.items.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  Icon(
                    vm.completedIds.contains(e.id) ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: AppSizes.iconMd,
                    color: vm.completedIds.contains(e.id) ? AppColors.green : AppColors.muted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(e.title, style: AppText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: SizedBox(
        width: 148,
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon),
              const Spacer(),
              Text(
                title,
                style: AppText.small.copyWith(fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(subtitle, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeCell extends StatelessWidget {
  const _BadgeCell({required this.vm});

  final BadgeVm vm;

  @override
  Widget build(BuildContext context) {
    final b = vm.badge;
    final hidden = b.isHidden && !vm.earned;
    final state = vm.earned ? BadgeMedalState.earned : (vm.progress > 0 ? BadgeMedalState.progress : BadgeMedalState.locked);
    final tierName = switch (b.tier) {
      BadgeTier.bronze => 'Bronze',
      BadgeTier.silver => 'Silver',
      BadgeTier.gold => 'Gold',
    };
    return Semantics(
      button: true,
      label: hidden ? 'Hidden badge' : '${b.name}, $tierName, ${vm.earned ? 'earned' : (vm.progress > 0 ? '${(vm.progress * 100).round()}%' : 'locked')}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.mdR,
        onTap: () => BadgeSheet.show(context, vm),
        child: LayoutBuilder(
          builder: (context, c) {
            final size = (c.maxWidth - AppSpacing.sm).clamp(48.0, 96.0);
            return Column(
              children: <Widget>[
                BadgeMedal(
                  category: b.category,
                  tier: b.tier,
                  label: hidden ? '?' : b.name,
                  city: vm.cityName,
                  size: size,
                  state: state,
                  progress: vm.progress,
                ),
                const SizedBox(height: AppSpacing.xs),
                Flexible(
                  child: Text(hidden ? 'Hidden' : b.name, style: AppText.caption, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
