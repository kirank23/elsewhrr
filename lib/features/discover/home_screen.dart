import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/mood.dart';
import '../../domain/discovery/ranking.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'discover_tile.dart';
import 'weekend_deck.dart';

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
    final canChangeCity = (ref.watch(citiesProvider).value?.length ?? 0) > 1;
    final me = ref.watch(meProvider).value;
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    final l = AppLocalizations.of(context);
    // Sunday is too late for Saturday.
    final day = ref.watch(clockProvider).now().ist.weekday == DateTime.sunday ? 'Sunday' : 'Saturday';
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    button: canChangeCity,
                    label: 'City: ${city?.name ?? 'choose'}${canChangeCity ? '. Change city' : ''}',
                    excludeSemantics: true,
                    child: Material(
                      color: AppColors.surface.withValues(alpha: 0.85),
                      borderRadius: AppRadii.pillR,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: canChangeCity ? () => showCityPicker(context, ref) : null,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Flexible(
                                  child: Text(city?.name ?? 'Choose city', style: AppText.chip, maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                                if (canChangeCity) const Icon(Icons.keyboard_arrow_down_rounded, size: AppSizes.iconMd, color: AppColors.ink),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (me != null && me.streakMonths > 0) ...<Widget>[_StreakPill(months: me.streakMonths), const SizedBox(width: AppSpacing.sm)],
              _Bell(label: l.notifications, unread: unread),
              const SizedBox(width: AppSpacing.sm),
              _ProfileButton(name: me?.profile.fullName, url: me?.profile.avatarUrl),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          HighlightText('Go offbeat\nthis $day.', highlight: 'offbeat', style: AppText.display.copyWith(fontSize: 38, letterSpacing: -0.76)),
          const SizedBox(height: AppSpacing.sm),
          const Text('Pick a mood. Swipe till something feels right.', style: AppText.body),
          const SizedBox(height: AppSpacing.md),
          SearchField(hint: l.searchHint, readOnly: true, onTap: () => context.push(Routes.search())),
        ],
      ),
    );
  }
}

/// "5 months". Opens levels and streak.
class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.months});

  final int months;

  @override
  Widget build(BuildContext context) {
    void open() => context.push(Routes.levels);
    return Semantics(
      button: true,
      label: '$months-month streak',
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        borderRadius: AppRadii.pillR,
        onTap: open,
        child: SizedBox(
          height: AppSizes.tapTarget,
          child: Center(
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.pillR),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.local_fire_department_rounded, size: AppSizes.iconSm, color: AppColors.sun),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    // Short when large text leaves no room for the word.
                    MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) < 320
                        ? '$months'
                        : '$months ${months == 1 ? 'month' : 'months'}',
                    style: AppText.caption.copyWith(color: AppColors.sun, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell({required this.label, required this.unread});

  final String label;
  final int unread;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        AppIconButton(
          filled: true,
          icon: Icons.notifications_none_rounded,
          label: unread > 0 ? '$label, $unread unread' : label,
          onPressed: () => context.push(Routes.notifications),
        ),
        if (unread > 0)
          Positioned(
            top: 9,
            right: 10,
            child: IgnorePointer(
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Your photo, your initial, or a person when signed out.
class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.name, required this.url});

  final String? name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final n = name ?? '';
    void open() => context.push(Routes.profile);
    return Semantics(
      button: true,
      label: 'Profile',
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: open,
        child: url != null
            ? Avatar(name: n, url: url, size: AppSizes.tapTarget)
            : Container(
                width: AppSizes.tapTarget,
                height: AppSizes.tapTarget,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
                child: n.isEmpty
                    ? const Icon(Icons.person_rounded, color: AppColors.onInk, size: AppSizes.iconMd)
                    : Text(
                        n[0].toUpperCase(),
                        style: AppText.title.copyWith(color: AppColors.onInk),
                        textScaler: TextScaler.noScaling,
                      ),
              ),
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
                  trailing: c.id == current ? const Icon(Icons.check_circle_rounded, color: AppColors.green) : null,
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
        WeekendDeck(key: ValueKey<String>(feed.city.id), cards: feed.weekend),
        if (feed.picked.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: feed.personalised ? 'Picked for you' : 'Popular in ${feed.city.name}',
            onAction: () => context.push(Routes.seeAll((feed.personalised ? DiscoverRail.forYou : DiscoverRail.trending).name)),
          ),
          const SizedBox(height: AppSpacing.md),
          PickedStrip(items: feed.picked),
        ],
        if (feed.activeQuest case final q?) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          Padding(
            padding: AppSpacing.pageInsets,
            child: _QuestCard(vm: q, count: feed.questCount),
          ),
        ],
        if (feed.mystery case final m?) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: AppSpacing.pageInsets,
            child: _MysteryCard(vm: m),
          ),
        ],
        if (feed.budget.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          _BudgetRow(items: feed.budget, hasDeals: feed.hasDeals),
        ] else if (feed.hasDeals) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: l.lastMinuteDeals, subtitle: 'Tonight, tomorrow and this weekend', onAction: () => context.push(Routes.deals)),
        ],
        if (feed.wrapped case final w?) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          Padding(
            padding: AppSpacing.pageInsets,
            child: _WrappedCard(vm: w),
          ),
        ],
      ],
    );
  }
}

/// "Broke but bored?": small cards with the price as a sticker.
class _BudgetRow extends ConsumerWidget {
  const _BudgetRow({required this.items, required this.hasDeals});

  final List<DiscoverItem> items;
  final bool hasDeals;

  static const double _width = 150;
  static const List<(Color, double)> _stickers = <(Color, double)>[(AppColors.surface, -4), (AppColors.sun, 3), (AppColors.coral, -3)];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider).now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: AppSpacing.pageInsets,
          child: Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text: 'Broke but bored? ',
                style: AppText.h3,
                children: <InlineSpan>[
                  TextSpan(
                    text: 'Under ${Money.format(Mood.budgetPaise)}',
                    style: const TextStyle(color: AppColors.royal),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasDeals)
          Padding(
            padding: AppSpacing.pageInsets,
            child: InkWell(
              onTap: () => context.push(Routes.deals),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text('See last-minute deals', style: AppText.link),
                ),
              ),
            ),
          )
        else
          const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: AppSpacing.pageInsets,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (i, item) in items.indexed) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                SizedBox(width: _width, child: _card(context, item, _stickers[i % _stickers.length], now)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context, DiscoverItem item, (Color, double) look, DateTime now) {
    final c = item.card;
    final e = c.experience;
    final when = c.nextSlot?.slot.startsAt.shortTime(now) ?? 'No open dates';
    final price = Money.format(c.pricePaise);
    void open() => context.push(Routes.experience(e.slug), extra: 'budget');
    return Semantics(
      button: true,
      label: '${e.title}. $when. $price',
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        borderRadius: AppRadii.mdR,
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ExperienceImage(
                  url: c.coverImage,
                  categoryId: c.category.id,
                  alt: e.title,
                  width: _width,
                  height: 200,
                  heroTag: experienceHeroTag(e.id, 'budget'),
                  borderRadius: AppRadii.groupR,
                  cacheWidth: 450,
                ),
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: Sticker(price, color: look.$1, angle: look.$2),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(e.title, style: AppText.bodyStrong, maxLines: 3, overflow: TextOverflow.ellipsis),
            Text('$when · $inclTaxes', style: AppText.smallMuted),
          ],
        ),
      ),
    );
  }
}

/// The quest closest to done. Opens the listings that still count toward it.
class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.vm, required this.count});

  final QuestProgressVm vm;
  final int count;

  @override
  Widget build(BuildContext context) {
    final progress = '${vm.done} of ${vm.target} done';
    final left = count == 1 ? '1 experience counts toward it' : '$count experiences count toward it';
    final label = vm.done == 0 ? 'START A QUEST' : 'CONTINUE YOUR QUEST';
    return AppCard(
      pop: true,
      onTap: () => context.push(Routes.seeAll(DiscoverRail.quest.name, questId: vm.quest.id)),
      semanticLabel: '$label. ${vm.quest.name}. $progress. $left.',
      child: _RowCardBody(
        icon: Icons.auto_awesome_rounded,
        iconColor: AppColors.ink,
        tile: AppColors.violetLight,
        tileBorder: true,
        overline: label,
        overlineColor: AppColors.violet,
        title: '${vm.quest.name} · $progress',
        titleColor: AppColors.ink,
        line: left,
        lineColor: AppColors.muted,
        chevron: AppColors.ink,
      ),
    );
  }
}

class _MysteryCard extends StatelessWidget {
  const _MysteryCard({required this.vm});

  final MysteryVm vm;

  @override
  Widget build(BuildContext context) {
    final slot = vm.card.nextSlot;
    final reveal = DateFormat('EEEE', 'en_US').format(vm.revealAt.ist);
    final left = slot?.seatsLeft ?? 0;
    final title = vm.bookingCode != null ? 'You’re in. Check your clues' : (slot == null ? 'Book blind, trust the clues' : 'Book blind, find out $reveal');
    final line = slot == null
        ? 'New dates soon'
        : vm.bookingCode != null
        ? slot.slot.startsAt.dayTime
        : '${Money.format(vm.card.pricePaise)} $inclTaxes · $left ${left == 1 ? 'spot' : 'spots'} left · ${slot.slot.startsAt.dayMonth}';
    return AppCard(
      color: AppColors.ink,
      onTap: () => context.push(Routes.mystery),
      semanticLabel: 'Mystery Saturday. $title. $line.',
      child: _RowCardBody(
        icon: Icons.question_mark_rounded,
        iconColor: AppColors.ink,
        tile: AppColors.sun,
        overline: 'MYSTERY SATURDAY',
        overlineColor: AppColors.sky,
        title: title,
        titleColor: AppColors.sun,
        line: line,
        lineColor: AppColors.mutedOnInk,
        chevron: AppColors.onInk,
      ),
    );
  }
}

class _RowCardBody extends StatelessWidget {
  const _RowCardBody({
    required this.icon,
    required this.iconColor,
    required this.tile,
    required this.overline,
    required this.overlineColor,
    required this.title,
    required this.titleColor,
    required this.line,
    required this.lineColor,
    required this.chevron,
    this.tileBorder = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color tile;
  final bool tileBorder;
  final String overline;
  final Color overlineColor;
  final String title;
  final Color titleColor;
  final String line;
  final Color lineColor;
  final Color chevron;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: tile,
            borderRadius: AppRadii.mdR,
            border: tileBorder ? Border.all(color: AppColors.ink, width: 2) : null,
          ),
          child: Icon(icon, color: iconColor),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(overline, style: AppText.overline.copyWith(color: overlineColor)),
              const SizedBox(height: AppSpacing.xxs),
              Text(title, style: AppText.title.copyWith(color: titleColor)),
              const SizedBox(height: AppSpacing.xxs),
              Text(line, style: AppText.small.copyWith(color: lineColor)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Icon(Icons.chevron_right_rounded, color: chevron),
      ],
    );
  }
}

/// The month in numbers. Opens the stories those trips unlocked.
class _WrappedCard extends StatelessWidget {
  const _WrappedCard({required this.vm});

  final WrappedVm vm;

  static Future<void> _share(BuildContext context, String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } on Object {
      if (context.mounted) Toast.show(context, 'Couldn’t open sharing on this device.', kind: ToastKind.error);
    }
  }

  static String _count(int n, String one) => '$n $one${n == 1 ? '' : 's'}.';

  @override
  Widget build(BuildContext context) {
    final month = DateFormat('MMMM', 'en_US').format(vm.month.ist);
    final first = vm.neighbourhoods > 0 ? _count(vm.neighbourhoods, 'neighbourhood') : _count(vm.trips, 'trip');
    final second = '${vm.sunrises > 0 ? '${_count(vm.sunrises, 'sunrise')} ' : ''}0 regrets.';
    void open() => context.push(Routes.storyCards);
    return AppCard(
      color: AppColors.ink,
      padding: EdgeInsets.zero,
      onTap: open,
      child: ClipRRect(
        borderRadius: AppRadii.cardR,
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -36,
              top: -48,
              child: Container(
                width: 130,
                height: 130,
                decoration: const BoxDecoration(color: AppColors.sun, shape: BoxShape.circle),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.huge * 1.5),
                    child: Text('YOUR ${month.toUpperCase()}, WRAPPED', style: AppText.overline.copyWith(color: AppColors.sky)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final line in <String>[first, second])
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(line, style: AppText.h2.copyWith(color: AppColors.onInk)),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton.secondary(label: 'Share to your story', expand: false, onPressed: () => _share(context, 'My $month on Elsewhrr: $first $second')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quest card used on Passport.
class QuestProgressCard extends StatelessWidget {
  const QuestProgressCard({super.key, required this.vm});

  final QuestProgressVm vm;

  @override
  Widget build(BuildContext context) {
    final next = vm.nextItem;
    return AppCard(
      pop: true,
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
          Padding(padding: AppSpacing.pageInsets, child: SkeletonBox(width: 180, height: 24)),
          SizedBox(height: AppSpacing.md),
          Padding(
            padding: AppSpacing.pageInsets,
            child: SkeletonBox(height: 470, radius: AppRadii.sheet),
          ),
        ],
      ),
    );
  }
}
