import 'dart:async';
import 'dart:math' as math;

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
import '../../domain/discovery/ranking.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import '../common/travel.dart';
import 'category_picker.dart';
import 'city_button.dart';
import 'day_phrases.dart';
import 'discover_tile.dart';
import 'offers_strip.dart';
import 'see_all_screen.dart';
import 'this_weekend.dart';
import 'your_trip_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(homeFeedProvider);
    return AppScaffold(
      hasFloatingNav: true,
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () {
          ref.read(sharedPositionProvider.notifier).refresh().ignore();
          ref.invalidate(discoverListProvider);
          return ref.refresh(homeFeedProvider.future);
        },
        child: CustomScrollView(
          slivers: <Widget>[
            const SliverToBoxAdapter(child: _HomeHeader()),
            const SliverToBoxAdapter(child: YourTripCard()),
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

/// A visitor has no account to tell them apart, so each launch rolls the dice.
final visitorSeedProvider = Provider<String>((_) => '${math.Random().nextInt(1 << 30)}');

/// Today in India. Moves on at midnight, when the app
/// comes back to the front, and with demo time travel.
final _todayProvider = Provider.autoDispose<DateTime>((ref) {
  ref.watch(nowProvider);
  final today = ref.watch(clockProvider).now().ist;
  final sinceMidnight = Duration(hours: today.hour, minutes: today.minute, seconds: today.second);
  final midnight = Timer(const Duration(days: 1, seconds: 1) - sinceMidnight, ref.invalidateSelf);
  final resume = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    midnight.cancel();
    resume.dispose();
  });
  return DateTime.utc(today.year, today.month, today.day);
});

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(currentCityProvider).value;
    final canChangeCity = (ref.watch(citiesProvider).value?.length ?? 0) > 1;
    final me = ref.watch(meProvider).value;
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    final l = AppLocalizations.of(context);
    final today = ref.watch(_todayProvider);
    final phrases = DayPhrases.of(today, ref.watch(sessionProvider.select((s) => s.value?.userId)) ?? ref.watch(visitorSeedProvider));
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
                  // Mumbai is the only open city, so it shows while the real one loads.
                  child: CityButton(city: city?.name ?? 'Mumbai', onTap: canChangeCity ? () => showCityPicker(context, ref) : null),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (me != null && me.streakMonths > 0 && gameOn(ref, LaterGame.streaks)) ...<Widget>[
                _StreakPill(months: me.streakMonths),
                const SizedBox(width: AppSpacing.sm),
              ],
              _Bell(label: l.notifications, unread: unread),
              const SizedBox(width: AppSpacing.sm),
              _ProfileButton(name: me?.profile.fullName, url: me?.profile.avatarUrl),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _Headline(day: DateFormat('EEEE', 'en_US').format(today), answer: phrases.answer),
          const SizedBox(height: AppSpacing.sm),
          Text(phrases.line, style: AppText.body),
          const SizedBox(height: AppSpacing.md),
          SearchField(
            hint: l.searchHint,
            readOnly: true,
            onTap: () => context.push(Routes.search()),
            trailing: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: AppIconButton(icon: Icons.grid_view_rounded, label: 'Categories', onPressed: () => showCategoryPicker(context)),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Thursday? Sorted." Shrinks only when a line is wider than the screen
/// (Wednesday on a small phone with large text), so it never breaks mid-word.
class _Headline extends StatelessWidget {
  const _Headline({required this.day, required this.answer});

  final String day;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final style = AppText.display.copyWith(fontSize: 35, letterSpacing: -0.7);
    return LayoutBuilder(
      builder: (context, c) {
        final lines = TextPainter(
          text: TextSpan(text: '$day?\n$answer', style: DefaultTextStyle.of(context).style.merge(style)),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = lines.width;
        lines.dispose();
        // A pixel to spare for rounding.
        final fit = width < c.maxWidth ? 1.0 : (c.maxWidth - 1) / width;
        return HighlightText(
          '$day?\n$answer',
          style: style.copyWith(fontSize: 35 * fit, letterSpacing: -0.7 * fit),
        );
      },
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
              height: AppSizes.tapTarget,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.pillR),
              child: Row(
                children: <Widget>[
                  const FlickeringFlame(),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    // Short when large text leaves no room for the word.
                    MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) < 320
                        ? '$months'
                        : '$months ${months == 1 ? 'month' : 'months'}',
                    style: AppText.chip.copyWith(color: AppColors.sun),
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
        BellButton(label: unread > 0 ? '$label, $unread unread' : label, unread: unread, onOpen: () => context.push(Routes.notifications)),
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

/// What to book comes first. Games sit at the end.
class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.feed});

  final HomeFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Already at the top of the list.
    final above = <String>{for (final w in feed.weekend.take(ThisWeekend.short)) w.card.experience.id};
    final picked = feed.picked.where((i) => !above.contains(i.card.experience.id)).toList();
    final cards = <Widget>[
      if (feed.mystery case final m?) _MysteryCard(vm: m),
      if (feed.areaNudge case final a?) _AreaCard(vm: a),
      if (feed.wrapped case final w? when gameOn(ref, LaterGame.wrapped)) _WrappedCard(vm: w),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.lg),
        ThisWeekend(key: ValueKey<String>(feed.city.id), city: feed.city, cards: feed.weekend),
        OffersStrip(bestDealPercent: feed.bestDealPercent, cityId: feed.city.id),
        if (picked.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: feed.personalised ? 'Picked for you' : 'Popular in ${feed.city.name}',
            onAction: () => context.push(Routes.seeAll((feed.personalised ? DiscoverRail.forYou : DiscoverRail.trending).name)),
          ),
          const SizedBox(height: AppSpacing.md),
          PickedStrip(items: picked),
        ],
        const SizedBox(height: AppSpacing.md),
        for (final c in cards)
          Padding(
            padding: AppSpacing.pageInsets.copyWith(top: AppSpacing.md),
            child: c,
          ),
      ],
    );
  }
}

/// The Passport area closest to its next stamp. Opens the listings that still
/// count toward it.
class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.vm});

  final AreaNudgeVm vm;

  @override
  Widget build(BuildContext context) {
    final progress = '${vm.done} of ${vm.goldAt} done';
    final left = vm.listings == 1 ? '1 experience counts toward it' : '${vm.listings} experiences count toward it';
    final label = vm.done == 0 ? 'START AN AREA' : '${vm.toNext} MORE TO ${vm.next.toUpperCase()}';
    return AppCard(
      pop: true,
      onTap: () => context.push(Routes.seeAll(DiscoverRail.quest.name, area: vm.slug)),
      semanticLabel: '${vm.name}. $progress. $label. $left.',
      child: _RowCardBody(
        icon: Icons.map_rounded,
        iconColor: AppColors.ink,
        tile: AppColors.violetLight,
        tileBorder: true,
        overline: label,
        overlineColor: AppColors.violet,
        title: '${vm.name} · $progress',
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
        : '${Money.format(vm.card.pricePaise)} · $left ${left == 1 ? 'spot' : 'spots'} left · ${slot.slot.startsAt.dayMonth}';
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
          alignment: Alignment.center,
          child: MovingIcon(icon, color: iconColor, size: AppSizes.iconLg),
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
    void open() => context.go(Routes.passport);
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
                width: 120,
                height: 120,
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

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: AppSpacing.lg),
          Padding(padding: AppSpacing.pageInsets, child: SkeletonBox(width: 180, height: 24)),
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
          SizedBox(height: AppSpacing.md),
          Padding(padding: AppSpacing.pageInsets, child: WeekendListSkeleton()),
        ],
      ),
    );
  }
}
