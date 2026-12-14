import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/iterable_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(homeFeedProvider);
    return AppScaffold(
      hasFloatingNav: true,
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () => ref.refresh(homeFeedProvider.future),
        child: CustomScrollView(
          slivers: <Widget>[
            const SliverToBoxAdapter(child: _HomeHeader()),
            SliverToBoxAdapter(
              child: AsyncView<HomeFeed>(
                value: feed,
                onRetry: () => ref.invalidate(homeFeedProvider),
                skeleton: const _HomeSkeleton(),
                builder: (context, f) => _HomeBody(feed: f),
              ),
            ),
            const SliverToBoxAdapter(child: NavClearance()),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(currentCityProvider).value;
    final me = ref.watch(meProvider).value;
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.sm, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'City: ${city?.name ?? 'choose'}. Change city',
                  child: InkWell(
                    borderRadius: AppRadii.pillR,
                    onTap: () => showCityPicker(context, ref),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.location_on_rounded, size: AppSizes.iconMd, color: AppColors.ink),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(city?.name ?? 'Choose city', style: AppText.title, overflow: TextOverflow.ellipsis),
                          ),
                          const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.ink),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AppIconButton(icon: Icons.favorite_border_rounded, label: 'Wishlist', onPressed: () => context.push(Routes.wishlist)),
              AppIconButton(
                icon: Icons.notifications_none_rounded,
                label: unread > 0 ? '${l.notifications}, $unread unread' : l.notifications,
                badgeCount: unread,
                onPressed: () => context.push(Routes.notifications),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Semantics(
                  button: true,
                  label: 'Profile',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push(Routes.profile),
                    child: Avatar(name: me?.profile.fullName ?? '', url: me?.profile.avatarUrl, size: AppSizes.avatarMd),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Semantics(
              header: true,
              child: Text(me == null ? 'Find your next weekend' : 'Hi ${me.profile.fullName.firstName}, where to this weekend?', style: AppText.h1),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: SearchField(hint: l.searchHint, readOnly: true, onTap: () => context.push(Routes.search())),
          ),
        ],
      ),
    );
  }
}

Future<void> showCityPicker(BuildContext context, WidgetRef ref) async {
  final picked = await BottomSheetX.show<String>(
    context,
    title: 'Choose a city',
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        final cities = ref.watch(citiesProvider);
        final current = ref.watch(currentCityProvider).value?.id;
        return AsyncView<List<City>>(
          value: cities,
          onRetry: () => ref.invalidate(citiesProvider),
          skeleton: const SkeletonList(count: 4, withAvatar: false),
          builder: (ctx, list) => ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
            children: <Widget>[
              for (final c in list)
                SettingsRow(
                  title: c.name,
                  subtitle: c.isLive ? c.state : '${c.state} · coming soon',
                  icon: Icons.location_city_rounded,
                  enabled: c.isLive,
                  trailing: c.id == current ? const Icon(Icons.check_circle_rounded, color: AppColors.success) : null,
                  onTap: c.isLive ? () => Navigator.of(ctx).pop(c.id) : null,
                ),
            ],
          ),
        );
      },
    ),
  );
  if (picked != null) await ref.read(cityRepositoryProvider).selectCity(picked);
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.feed});

  final HomeFeed feed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.lg),
        ChipRow(
          children: <Widget>[
            for (final c in feed.categories) AppChip(label: c.name, icon: AppIcons.of(c.icon), onTap: () => context.push(Routes.search('', c.id))),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const Padding(padding: AppSpacing.pageInsets, child: _PlanCard()),
        const SizedBox(height: AppSpacing.xxl),
        SectionHeader(title: l.thisWeekend, subtitle: 'Open seats near you', onAction: () => context.push(Routes.search())),
        const SizedBox(height: AppSpacing.md),
        if (feed.thisWeekend.isEmpty)
          Padding(
            padding: AppSpacing.pageInsets,
            child: EmptyState(
              compact: true,
              icon: Icons.event_busy_rounded,
              title: 'Nothing left this weekend',
              message: 'Seats go fast. See what’s on next week instead.',
              actionLabel: 'Browse all',
              onAction: () => context.push(Routes.search()),
            ),
          )
        else
          ExperienceStrip(items: feed.thisWeekend, scope: 'weekend'),
        if (feed.activeQuest != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          Padding(
            padding: AppSpacing.pageInsets,
            child: QuestProgressCard(vm: feed.activeQuest!),
          ),
        ],
        if (feed.deals.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: l.lastMinuteDeals, subtitle: 'Tonight, tomorrow and this weekend', onAction: () => context.push(Routes.deals)),
          const SizedBox(height: AppSpacing.md),
          ExperienceStrip(items: feed.deals, scope: 'deals'),
        ],
        if (feed.groupEvents.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: l.joinAGroup, subtitle: 'Go solo, leave with friends', onAction: () => context.push(Routes.search())),
          const SizedBox(height: AppSpacing.md),
          ExperienceStrip(items: feed.groupEvents, scope: 'group'),
        ],
        const SizedBox(height: AppSpacing.xxl),
        const Padding(padding: AppSpacing.pageInsets, child: _MysteryCard()),
        if (feed.recommended.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'Picked for you', subtitle: 'Based on what you enjoy', onAction: () => context.push(Routes.search())),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: AppSpacing.pageInsets,
            child: Column(
              children: <Widget>[
                for (final (i, vm) in feed.recommended.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: StaggerIn(
                      index: i,
                      child: ExperienceTile(vm: vm, compact: true, heroScope: 'rec'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.sun,
      onTap: () => context.go(Routes.plan),
      semanticLabel: 'Plan my weekend. Tell us who, when and your budget and we’ll suggest three plans.',
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Plan my weekend', style: AppText.h3),
                SizedBox(height: AppSpacing.xs),
                Text('Tell us who, when and your budget. Get three ready-to-book plans.', style: AppText.small),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded, color: AppColors.sun),
          ),
        ],
      ),
    );
  }
}

class _MysteryCard extends StatelessWidget {
  const _MysteryCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.ink,
      onTap: () => context.push(Routes.mystery),
      semanticLabel: 'Mystery experience. Book blind, get clues, find out on the day.',
      child: Row(
        children: <Widget>[
          const Icon(Icons.help_center_rounded, color: AppColors.sun, size: AppSizes.iconXl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Mystery Saturday', style: AppText.h3.copyWith(color: AppColors.onInk)),
                const SizedBox(height: AppSpacing.xs),
                Text('Book blind. Clues arrive through the week.', style: AppText.small.copyWith(color: AppColors.mutedOnInk)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.onInk),
        ],
      ),
    );
  }
}

/// Quest card used on Home and Passport.
class QuestProgressCard extends StatelessWidget {
  const QuestProgressCard({super.key, required this.vm});

  final QuestProgressVm vm;

  @override
  Widget build(BuildContext context) {
    final next = vm.nextItem;
    return AppCard(
      onTap: () => context.push(Routes.quest(vm.quest.id)),
      semanticLabel: '${vm.quest.name}. ${vm.done} of ${vm.target} done.',
      child: Row(
        children: <Widget>[
          BadgeMedal(
            category: vm.badge.category,
            tier: vm.badge.tier,
            label: vm.badge.name,
            city: vm.cityName,
            state: vm.isComplete ? BadgeMedalState.earned : BadgeMedalState.progress,
            progress: vm.fraction,
            size: 72,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('QUEST', style: AppText.overline),
                const SizedBox(height: AppSpacing.xxs),
                Text(vm.quest.name, style: AppText.title),
                const SizedBox(height: AppSpacing.sm),
                ProgressBar(value: vm.fraction, semanticLabel: '${vm.done} of ${vm.target}'),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  vm.isComplete ? 'Complete! Badge earned.' : '${vm.done} of ${vm.target} done${next == null ? '' : ' · Next: ${next.title}'}',
                  style: AppText.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: AppSpacing.lg),
          Padding(
            padding: AppSpacing.pageInsets,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                SkeletonBox(width: 90, height: AppSizes.chipHeight, radius: AppRadii.pill),
                SkeletonBox(width: 90, height: AppSizes.chipHeight, radius: AppRadii.pill),
                SkeletonBox(width: 90, height: AppSizes.chipHeight, radius: AppRadii.pill),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Padding(
            padding: AppSpacing.pageInsets,
            child: SkeletonBox(height: 96, radius: AppRadii.card),
          ),
          SizedBox(height: AppSpacing.xxl),
          Padding(padding: AppSpacing.pageInsets, child: SkeletonBox(width: 160, height: 20)),
          SizedBox(height: AppSpacing.md),
          ExperienceStripSkeleton(),
        ],
      ),
    );
  }
}
