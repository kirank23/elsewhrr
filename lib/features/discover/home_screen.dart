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
import '../../core/result.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/ranking.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import '../common/gamification_providers.dart';
import '../common/travel.dart';
import 'city_button.dart';
import 'day_phrases.dart';
import 'explore_state.dart';
import 'night_sky.dart';
import 'offers_strip.dart';
import 'search_screen.dart';
import 'see_all_screen.dart';
import 'your_trip_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(exploreProvider);
    final error = feed.error;
    final offline = feed.hasValue && (ref.watch(isOfflineProvider) || (error is AppFailure && error.isOffline));
    return AppScaffold(
      hasFloatingNav: true,
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () {
          ref.read(sharedPositionProvider.notifier).refresh().ignore();
          ref.invalidate(discoverListProvider);
          ref.invalidate(homeFeedProvider);
          return ref.refresh(exploreProvider.future);
        },
        child: CustomScrollView(
          slivers: <Widget>[
            if (offline) const SliverToBoxAdapter(child: OfflineBanner()),
            const SliverToBoxAdapter(child: _HomeHeader()),
            // With the rest of the page, not ahead of it.
            if (feed.hasValue) const SliverToBoxAdapter(child: YourTripCard()),
            SliverToBoxAdapter(
              child: AsyncView<HomeFeed>(
                value: feed,
                onRetry: () => ref
                  ..invalidate(homeFeedProvider)
                  ..invalidate(exploreProvider),
                skeleton: const _HomeSkeleton(),
                // It's at the top of the page, as on other screens.
                showOfflineBanner: false,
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
final visitorSeedProvider = Provider<String>(
  (_) => '${math.Random().nextInt(1 << 30)}',
);

/// Today in India. Moves on at midnight, when the app
/// comes back to the front, and with demo time travel.
final _todayProvider = Provider.autoDispose<DateTime>((ref) {
  ref.watch(nowProvider);
  final today = ref.watch(clockProvider).now().ist;
  final sinceMidnight = Duration(
    hours: today.hour,
    minutes: today.minute,
    seconds: today.second,
  );
  final midnight = Timer(
    const Duration(days: 1, seconds: 1) - sinceMidnight,
    ref.invalidateSelf,
  );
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
    final phrases = DayPhrases.of(
      today,
      ref.watch(sessionProvider.select((s) => s.value?.userId)) ??
          ref.watch(visitorSeedProvider),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  // Mumbai is the only open city, so it shows while the real one loads.
                  child: CityButton(
                    city: city?.name ?? 'Mumbai',
                    onTap: canChangeCity
                        ? () => showCityPicker(context, ref)
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (me != null &&
                  me.streakMonths > 0 &&
                  gameOn(ref, LaterGame.streaks)) ...<Widget>[
                _StreakPill(months: me.streakMonths),
                const SizedBox(width: AppSpacing.sm),
              ],
              _Bell(label: l.notifications, unread: unread),
              const SizedBox(width: AppSpacing.sm),
              _ProfileButton(
                name: me?.profile.fullName,
                url: me?.profile.avatarUrl,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _Headline(
            day: DateFormat('EEEE', 'en_US').format(today),
            answer: phrases.answer,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(phrases.line, style: AppText.body),
          const SizedBox(height: AppSpacing.md),
          _StartSearch(label: l.searchHint),
          const SizedBox(height: AppSpacing.md),
          _DayShortcuts(city: city, today: today),
        ],
      ),
    );
  }
}

/// Straight to what's on, without the search steps.
class _DayShortcuts extends ConsumerWidget {
  const _DayShortcuts({required this.city, required this.today});

  /// Null while it loads.
  final City? city;

  /// In IST, at midnight UTC.
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open({DateTime? date, bool weekend = false}) {
      final c = city;
      if (c == null) return;
      final s = ExploreSearch(cityId: c.id, cityName: c.name, date: date, weekend: weekend);
      ref.read(recentSearchesProvider.notifier).remember(s);
      context.push(Routes.searchResults(s.toParams()));
    }

    return Wrap(
      spacing: AppSpacing.sm,
      children: <Widget>[
        AppChip(label: 'Today', onTap: () => open(date: today)),
        AppChip(label: 'Tomorrow', onTap: () => open(date: today.add(const Duration(days: 1)))),
        AppChip(label: 'This weekend', onTap: () => open(weekend: true)),
      ],
    );
  }
}

/// "What’s the plan?": opens where, when and who, then the filters.
class _StartSearch extends StatelessWidget {
  const _StartSearch({required this.label});

  final String label;

  Future<void> _open(BuildContext context) async {
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final s = await SearchScreen.open(context, origin);
    if (s != null && context.mounted)
      await context.push(Routes.searchResults(s.toParams()));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: () => _open(context),
        builder: (context, pressed) => Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadii.pillR,
            border: Border.all(color: AppColors.ink, width: AppSizes.outline),
            boxShadow: pressed ? AppShadows.none : AppShadows.pop,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const AppIcon(Icons.search_rounded,
                  color: AppColors.ink, size: AppSizes.iconLg),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                  child: Text(label,
                      style: AppText.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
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
    final style = AppText.display.copyWith(fontSize: 32, letterSpacing: -0.65);
    return LayoutBuilder(
      builder: (context, c) {
        final lines = TextPainter(
          text: TextSpan(
            text: '$day?\n$answer',
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = lines.width;
        lines.dispose();
        // A pixel to spare for rounding.
        final fit = width < c.maxWidth ? 1.0 : (c.maxWidth - 1) / width;
        return HighlightText(
          '$day?\n$answer',
          style: style.copyWith(
            fontSize: 32 * fit,
            letterSpacing: -0.65 * fit,
          ),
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
              decoration: const BoxDecoration(
                color: AppColors.ink,
                borderRadius: AppRadii.pillR,
              ),
              child: Row(
                children: <Widget>[
                  const FlickeringFlame(),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    // Short when large text leaves no room for the word.
                    MediaQuery.sizeOf(context).width /
                                MediaQuery.textScalerOf(context).scale(1) <
                            320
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
        BellButton(
          label: unread > 0 ? '$label, $unread unread' : label,
          unread: unread,
          onOpen: () => context.push(Routes.notifications),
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
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                ),
                child: n.isEmpty
                    ? const AppIcon(
                        Icons.person_rounded,
                        color: AppColors.onInk,
                        size: AppSizes.iconMd,
                      )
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
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              for (final c in list)
                SettingsRow(
                  title: c.name,
                  subtitle: c.isLive ? c.state : '${c.state} · coming soon',
                  icon: Icons.location_city_rounded,
                  enabled: c.isLive,
                  trailing: c.id == current
                      ? const AppIcon(
                          Icons.check_circle_rounded,
                          color: AppColors.green,
                        )
                      : null,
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

/// Explore: carry on where you left off, offers, then rows of experiences,
/// then Passport and Mystery.
class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.feed});

  final HomeFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = feed.city;
    final all = ref.watch(cityExperiencesProvider(city.id)).value ??
        const <ExperienceCardVm>[];
    final trending =
        ref.watch(trendingIdsProvider(city.id)).value ?? const <String>{};
    final popular = <ExperienceCardVm>[
      for (final c in all)
        if (trending.contains(c.experience.id)) c,
    ];
    final planned = ref.watch(forYouCardsProvider(city.id)).value ??
        const <ExperienceCardVm>[];
    final forYou = planned.isNotEmpty
        ? planned
        : feed.personalised
            ? <ExperienceCardVm>[for (final i in feed.picked) i.card]
            : const <ExperienceCardVm>[];
    final originals = ref.watch(originalsProvider(city.id)).value ??
        const <ExperienceCardVm>[];
    final recent =
        ref.watch(browsingOnlyProvider).value ?? const <ExperienceCardVm>[];
    final lastSearch = ref.watch(recentSearchesProvider).firstOrNull;
    // Cards that already led a row above wait behind the others, so each row
    // opens with something new.
    final led = <String>{for (final c in recent.take(2)) c.experience.id};
    List<ExperienceCardVm> fresh(List<ExperienceCardVm> items) {
      bool seen(ExperienceCardVm c) => led.contains(c.experience.id);
      final row = <ExperienceCardVm>[
        ...items.where((c) => !seen(c)),
        ...items.where(seen),
      ];
      led.addAll(row.take(2).map((c) => c.experience.id));
      return row;
    }

    final allRow = fresh(all);
    final popularRow = fresh(popular);
    final forYouRow = fresh(forYou);
    final originalsRow = fresh(originals);
    void results([ExploreSearch? s]) => context.push(Routes.searchResults(
        (s ?? ExploreSearch(cityId: city.id, cityName: city.name)).toParams()));
    final cards = <Widget>[
      if (feed.mystery case final m?) _MysteryCard(vm: m),
      if (feed.areaNudge case final a?) _AreaCard(vm: a),
      if (feed.wrapped case final w? when gameOn(ref, LaterGame.wrapped))
        _WrappedCard(vm: w),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (lastSearch != null)
          Padding(
            padding: AppSpacing.pageInsets.copyWith(top: AppSpacing.xl),
            child: _ContinueSearch(
                search: lastSearch,
                cover: recent.firstOrNull ?? all.firstOrNull,
                onTap: () => results(lastSearch)),
          ),
        if (recent.isNotEmpty)
          _Rail(
            title: 'Recently viewed',
            items: recent,
            scope: 'recent',
            small: true,
            durationLine: true,
            onAll: () => context.push(Routes.wishlistGroup('recent')),
          ),
        OffersStrip(bestDealPercent: feed.bestDealPercent, cityId: city.id),
        _Rail(
          title: 'All experiences in ${city.name}',
          items: allRow,
          scope: 'all',
          onAll: results,
        ),
        _Rail(
          title: 'Popular experiences in ${city.name}',
          items: popularRow,
          scope: 'popular',
          onAll: () => context.push(Routes.seeAll(DiscoverRail.trending.name)),
        ),
        if (forYou.isNotEmpty)
          _Rail(
            title: 'For you',
            subtitle: planned.isNotEmpty
                ? 'From your Plan my day answers'
                : 'Based on what you like',
            items: forYouRow,
            scope: 'for-you',
            onAll: () => context.push(Routes.seeAll(DiscoverRail.forYou.name)),
          )
        else
          Padding(
            padding: AppSpacing.pageInsets.copyWith(top: AppSpacing.xxl),
            child: _PlanPrompt(onTap: () => context.go(Routes.plan)),
          ),
        _Rail(
          title: 'Elsewhrr Originals',
          subtitle: 'Hosted by ${city.name}’s Star Hosts',
          items: originalsRow,
          scope: 'originals',
          onAll: () => context.push(
            Routes.searchResults(<String, String>{
              ...ExploreSearch(cityId: city.id, cityName: city.name).toParams(),
              'originals': '1',
            }),
          ),
        ),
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

/// A row of photo cards that scrolls sideways, ending in "See all".
class _Rail extends StatelessWidget {
  const _Rail({
    required this.title,
    required this.items,
    required this.scope,
    this.subtitle,
    this.small = false,
    this.durationLine = false,
    this.onAll,
  });

  final String title;
  final String? subtitle;
  final List<ExperienceCardVm> items;
  final String scope;

  /// Three to a screen instead of two.
  final bool small;
  final bool durationLine;
  final VoidCallback? onAll;

  static const int _most = 10;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final width = activityCardWidth(context, small: small);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                          header: true, child: Text(title, style: AppText.h3)),
                      if (subtitle case final s?)
                        Text(s, style: AppText.smallMuted),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: AppSpacing.pageInsets,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final (i, item) in items.take(_most).indexed) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  SizedBox(
                    width: width,
                    child: ExperienceTile(
                      vm: item,
                      heroScope: scope,
                      durationLine: durationLine,
                    ),
                  ),
                ],
                if (onAll != null && items.length > 2) ...<Widget>[
                  const SizedBox(width: AppSpacing.md),
                  _SeeAllCard(
                      items: items.take(3).toList(),
                      width: width,
                      onTap: onAll!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Three photos fanned out over "See all", the same size as a card's photo.
class _SeeAllCard extends StatelessWidget {
  const _SeeAllCard(
      {required this.items, required this.width, required this.onTap});

  final List<ExperienceCardVm> items;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final photo = width * 0.42;
    return Semantics(
      button: true,
      label: 'See all',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: width,
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.md),
          // Large text shrinks the fan and label together rather than spill.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  width: photo * 1.7,
                  height: photo * 1.25,
                  child: Stack(
                    children: <Widget>[
                      for (final (i, item) in items.indexed)
                        Positioned(
                          left: i * photo * 0.35,
                          top: (i.isEven ? 0.18 : 0.0) * photo,
                          child: Transform.rotate(
                            angle: (i - 1) * 0.12,
                            child: Container(
                              width: photo,
                              height: photo,
                              decoration: BoxDecoration(
                                borderRadius: AppRadii.mdR,
                                border: Border.all(
                                    color: AppColors.surface, width: 3),
                                boxShadow: AppShadows.card,
                              ),
                              child: ExperienceImage(
                                url: item.coverImage,
                                categoryId: item.category.id,
                                alt: item.experience.title,
                                borderRadius: AppRadii.smR,
                                cacheWidth: 200,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text('See all', style: AppText.title),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Continue your search · Mumbai · Sat 27 Dec".
class _ContinueSearch extends StatelessWidget {
  const _ContinueSearch(
      {required this.search, required this.cover, required this.onTap});

  final ExploreSearch search;
  final ExperienceCardVm? cover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final line = <String>[
      search.whereLabel,
      if (search.date != null || search.weekend) search.dateLabel,
      if (search.guests > 1) '${search.guests} guests',
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      semanticLabel: 'Continue your search. $line',
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const AppIcon(Icons.explore_outlined,
                        size: AppSizes.iconSm, color: AppColors.muted),
                    const SizedBox(width: AppSpacing.xs),
                    Text('Experiences',
                        style:
                            AppText.caption.copyWith(color: AppColors.muted)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text('Continue your search', style: AppText.h3),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: <Widget>[
                    Flexible(
                        child: Text(line,
                            style: AppText.smallMuted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)),
                    const AppIcon(Icons.chevron_right_rounded,
                        size: AppSizes.iconMd, color: AppColors.muted),
                  ],
                ),
              ],
            ),
          ),
          if (cover case final c?) ...<Widget>[
            const SizedBox(width: AppSpacing.md),
            Transform.rotate(
              angle: 0.05,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: AppRadii.mdR,
                  border: Border.all(color: AppColors.surface, width: 3),
                  boxShadow: AppShadows.card,
                ),
                child: ExperienceImage(
                  url: c.coverImage,
                  categoryId: c.category.id,
                  alt: c.experience.title,
                  borderRadius: AppRadii.smR,
                  cacheWidth: 200,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Before any plan: what "For you" needs.
class _PlanPrompt extends StatelessWidget {
  const _PlanPrompt({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
        color: AppColors.sunLight,
        pop: true,
        onTap: onTap,
        semanticLabel:
            'For you. Plan your day and we’ll pick experiences for you.',
        child: const _RowCardBody(
          icon: Icons.auto_awesome_rounded,
          iconColor: AppColors.ink,
          tile: AppColors.sun,
          tileBorder: true,
          overline: 'FOR YOU',
          overlineColor: AppColors.ink,
          title: 'Plan your day for picks that fit',
          titleColor: AppColors.ink,
          line: 'Tell us who’s coming and what you’re into.',
          lineColor: AppColors.inkSoft,
          chevron: AppColors.ink,
        ),
      );
}

/// The Passport area closest to its next stamp. Opens the listings that still
/// count toward it.
class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.vm});

  final AreaNudgeVm vm;

  @override
  Widget build(BuildContext context) {
    final progress = '${vm.done} of ${vm.goldAt} done';
    final left = vm.listings == 1
        ? '1 experience counts toward it'
        : '${vm.listings} experiences count toward it';
    final label = vm.done == 0
        ? 'START AN AREA'
        : '${vm.toNext} MORE TO ${vm.next.toUpperCase()}';
    return AppCard(
      pop: true,
      onTap: () =>
          context.push(Routes.seeAll(DiscoverRail.quest.name, area: vm.slug)),
      semanticLabel: '${vm.name}. $progress. $label. $left.',
      color: AppColors.mintLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _RowCardBody(
            icon: Icons.map_rounded,
            iconColor: AppColors.ink,
            tile: AppColors.mint,
            tileBorder: true,
            overline: label,
            overlineColor: AppColors.green,
            title: '${vm.name} · $progress',
            titleColor: AppColors.ink,
            line: left,
            lineColor: AppColors.inkSoft,
            chevron: AppColors.ink,
          ),
          const SizedBox(height: AppSpacing.md),
          _QuestTrail(done: vm.done, total: vm.goldAt),
        ],
      ),
    );
  }
}

/// A step for each quest, filled in as they're done, leading to the gold
/// stamp. The card reads the numbers out.
class _QuestTrail extends StatelessWidget {
  const _QuestTrail({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          children: <Widget>[
            for (var i = 0; i < total; i++) ...<Widget>[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: i < done ? AppColors.green : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: i < done ? AppColors.green : AppColors.mint,
                      width: AppSizes.outline),
                ),
              ),
              Expanded(
                  child: Container(
                      height: 2,
                      color: i + 1 < done ? AppColors.green : AppColors.mint)),
            ],
            Image.asset(AppIcon.goldStamp,
                width: AppSizes.iconXl, height: AppSizes.iconXl),
          ],
        ),
      );
}

class _MysteryCard extends StatelessWidget {
  const _MysteryCard({required this.vm});

  final MysteryVm vm;

  @override
  Widget build(BuildContext context) {
    final slot = vm.card.nextSlot;
    final reveal = DateFormat('EEEE', 'en_US').format(vm.revealAt.ist);
    final left = slot?.seatsLeft ?? 0;
    final title = vm.bookingCode != null
        ? 'You’re in. Check your clues'
        : (slot == null
            ? 'Book blind, trust the clues'
            : 'Book blind, find out $reveal');
    final line = slot == null
        ? 'New dates soon'
        : vm.bookingCode != null
            ? slot.slot.startsAt.dayTime
            : '${Money.format(vm.card.pricePaise)} · $left ${left == 1 ? 'spot' : 'spots'} left · ${slot.slot.startsAt.dayMonth}';
    return AppCard(
      color: AppColors.ink,
      padding: EdgeInsets.zero,
      onTap: () => context.push(Routes.mystery),
      semanticLabel: 'Mystery Saturday. $title. $line.',
      child: NightSky(
          child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
              child: _RowCardBody(
                icon: Icons.auto_fix_high_rounded,
                iconColor: AppColors.onInk,
                tile: AppColors.sun,
                overline: 'MYSTERY SATURDAY',
                overlineColor: AppColors.sky,
                title: title,
                titleColor: AppColors.sun,
                line: line,
                lineColor: AppColors.mutedOnInk,
                chevron: AppColors.onInk,
              ))),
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
            border:
                tileBorder ? Border.all(color: AppColors.ink, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: MovingIcon(icon, color: iconColor, size: AppSizes.iconLg),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                overline,
                style: AppText.overline.copyWith(color: overlineColor),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(title, style: AppText.title.copyWith(color: titleColor)),
              const SizedBox(height: AppSpacing.xxs),
              Text(line, style: AppText.small.copyWith(color: lineColor)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        AppIcon(Icons.chevron_right_rounded, color: chevron),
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
      if (context.mounted)
        Toast.show(
          context,
          'Couldn’t open sharing on this device.',
          kind: ToastKind.error,
        );
    }
  }

  static String _count(int n, String one) => '$n $one${n == 1 ? '' : 's'}.';

  @override
  Widget build(BuildContext context) {
    final month = DateFormat('MMMM', 'en_US').format(vm.month.ist);
    final first = vm.neighbourhoods > 0
        ? _count(vm.neighbourhoods, 'neighbourhood')
        : _count(vm.trips, 'trip');
    final second =
        '${vm.sunrises > 0 ? '${_count(vm.sunrises, 'sunrise')} ' : ''}0 regrets.';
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
                decoration: const BoxDecoration(
                  color: AppColors.sun,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(
                      right: AppSpacing.huge * 1.5,
                    ),
                    child: Text(
                      'YOUR ${month.toUpperCase()}, WRAPPED',
                      style: AppText.overline.copyWith(color: AppColors.sky),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final line in <String>[first, second])
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        line,
                        style: AppText.h2.copyWith(color: AppColors.onInk),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton.secondary(
                    label: 'Share to your story',
                    expand: false,
                    onPressed: () => _share(
                      context,
                      'My $month on Elsewhrr: $first $second',
                    ),
                  ),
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
          Padding(
            padding: AppSpacing.pageInsets,
            child: SkeletonBox(width: 180, height: 24),
          ),
          SizedBox(height: AppSpacing.lg),
          Padding(
            padding: AppSpacing.pageInsets,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                SkeletonBox(
                  width: 90,
                  height: AppSizes.chipHeight,
                  radius: AppRadii.pill,
                ),
                SkeletonBox(
                  width: 90,
                  height: AppSizes.chipHeight,
                  radius: AppRadii.pill,
                ),
                SkeletonBox(
                  width: 90,
                  height: AppSizes.chipHeight,
                  radius: AppRadii.pill,
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.md),
          Padding(
            padding: AppSpacing.pageInsets,
            child: SkeletonBox(
                width: double.infinity, height: 240, radius: AppRadii.card),
          ),
        ],
      ),
    );
  }
}
