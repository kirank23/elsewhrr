import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/listing_languages.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import '../common/travel.dart';
import 'explore_state.dart';
import 'search_screen.dart';

/// Listings for one search, as rows, with the filters above them.
class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key, required this.params});

  /// From `ExploreSearch.toParams`. Without a city, the current city.
  final Map<String, String> params;

  @override
  ConsumerState<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late ExploreSearch? _search = ExploreSearch.fromParams(widget.params);

  /// Only the filters: where, when and who come from [_search].
  late ExperienceQuery _filters = ExperienceQuery(originalsOnly: widget.params['originals'] == '1');

  ExperienceQuery _query(ExploreSearch s) {
    final base = s.toQuery(now: ref.read(clockProvider).now());
    return _filters.copyWith(
      cityId: base.cityId,
      text: base.text,
      neighbourhoodIds: base.neighbourhoodIds,
      from: () => base.from,
      to: () => base.to,
      guests: base.guests,
    );
  }

  Future<void> _edit(ExploreSearch s) async {
    final next = await SearchScreen.edit(context, s);
    if (next != null && mounted) setState(() => _search = next);
  }

  Future<void> _openFilters(ExploreSearch s, {FilterPart? only}) async {
    final result = await BottomSheetX.show<ExperienceQuery>(
      context,
      overNav: true,
      builder: (_) => FiltersSheet(
        initial: _query(s),
        scope: s.toQuery(),
        only: only,
        title: switch (only) {
          FilterPart.type => 'Experience type',
          FilterPart.time => 'Time of day',
          null => 'Filters',
        },
      ),
    );
    if (result != null && mounted) setState(() => _filters = result);
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(currentCityProvider).value;
    final s = _search ?? (city == null ? null : ExploreSearch(cityId: city.id, cityName: city.name));
    if (s == null) return const AppScaffold(body: SkeletonList(count: 4));
    final q = _query(s);
    final results = ref.watch(searchResultsProvider(q));
    final hasOriginals = (ref.watch(originalsProvider(s.cityId)).value ?? const <ExperienceCardVm>[]).isNotEmpty;
    final from = s.nearby ? ref.watch(sharedPositionProvider) : null;
    final types = _filters.types.length;
    final times = _filters.timeOfDay.where((t) => t != ExperienceTimeOfDay.night).length;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.explore),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 0),
            child: Row(
              children: <Widget>[
                AppIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onPressed: () => context.canPop() ? context.pop() : context.go(Routes.explore),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: _SearchPill(search: s, onTap: () => _edit(s))),
                const SizedBox(width: AppSpacing.xs),
                AppIconButton(
                  icon: Icons.tune_rounded,
                  label: 'Filters',
                  outlined: true,
                  badgeCount: _filters.refineCount,
                  onPressed: () => _openFilters(s),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ChipRow(
            children: <Widget>[
              if (hasOriginals || _filters.originalsOnly)
                AppChip(
                  label: 'Star Hosts',
                  icon: Icons.auto_awesome_rounded,
                  selected: _filters.originalsOnly,
                  onTap: () => setState(() => _filters = _filters.copyWith(originalsOnly: !_filters.originalsOnly)),
                ),
              AppChip(
                label: types == 0 ? 'Type' : 'Type · $types',
                selected: types > 0,
                trailing: const AppIcon(Icons.keyboard_arrow_down_rounded, size: AppSizes.iconMd),
                onTap: () => _openFilters(s, only: FilterPart.type),
              ),
              AppChip(
                label: times == 0 ? 'Time of day' : 'Time of day · $times',
                selected: times > 0,
                trailing: const AppIcon(Icons.keyboard_arrow_down_rounded, size: AppSizes.iconMd),
                onTap: () => _openFilters(s, only: FilterPart.time),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: AsyncView<List<ExperienceCardVm>>(
              value: results,
              onRetry: () => ref.invalidate(searchResultsProvider(q)),
              skeleton: SkeletonPhotoRows(photo: ExperienceRow.photoOf(context)),
              isEmpty: (l) => l.isEmpty,
              empty: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing matches yet',
                message: _filters.refineCount > 0
                    ? 'Try removing a filter or two.'
                    : s.text != null
                    ? 'Try another word, another day or fewer guests.'
                    : 'Try another day, fewer guests, or the whole city.',
                actionLabel: _filters.refineCount > 0 ? 'Clear filters' : 'Change search',
                onAction: _filters.refineCount > 0
                    ? () => setState(() => _filters = const ExperienceQuery())
                    : () => _edit(s),
              ),
              builder: (context, list) {
                final sorted = from == null ? list : _byDistance(list, from);
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.navClearance),
                  itemCount: sorted.length + 1,
                  separatorBuilder: (_, i) => SizedBox(height: i == 0 ? AppSpacing.md : AppSpacing.xl),
                  itemBuilder: (context, i) => i == 0
                      ? Text(
                          '${sorted.length} ${sorted.length == 1 ? 'experience' : 'experiences'}',
                          style: AppText.smallMuted,
                        )
                      : ExperienceRow(
                          vm: sorted[i - 1],
                          heroScope: 'search',
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static List<ExperienceCardVm> _byDistance(List<ExperienceCardVm> list, (double, double) from) {
    double km(ExperienceCardVm c) {
      final e = c.experience;
      final lat = (e.meetingLat - from.$1) * 111.2;
      final lng = (e.meetingLng - from.$2) * 111.2 * math.cos(from.$1 * math.pi / 180);
      return math.sqrt(lat * lat + lng * lng);
    }

    return <ExperienceCardVm>[...list]..sort((a, b) => km(a).compareTo(km(b)));
  }
}

/// "Experiences in Mumbai · Sat 27 Dec · 2 guests". Opens the search again.
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.search, required this.onTap});

  final ExploreSearch search;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${search.title}. ${search.subtitle}. Change search',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        builder: (context, pressed) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadii.pillR,
            border: Border.all(color: AppColors.ink, width: AppSizes.outline),
            boxShadow: pressed ? AppShadows.none : AppShadows.popSmall,
          ),
          child: Column(
            children: <Widget>[
              Text(search.title, style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(search.subtitle, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

/// A listing as a row: square photo on the left, the facts on the right.
class ExperienceRow extends ConsumerWidget {
  const ExperienceRow({super.key, required this.vm, this.heroScope = ''});

  final ExperienceCardVm vm;
  final String heroScope;

  static double photoOf(BuildContext context) => MediaQuery.sizeOf(context).width < 360 ? 120 : 148;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = vm.experience;
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? vm.isWishlisted));
    final when = vm.nextSlot?.slot.startsAt;
    final meta = <String>[formatDurationMinutes(e.durationMinutes), if (when != null) when.time].join(' · ');
    final rating = e.ratingCount == 0
        ? 'New'
        : '${e.ratingAvg.toStringAsFixed(2)} · ${e.ratingCount} ${e.ratingCount == 1 ? 'rating' : 'ratings'}';
    final photo = photoOf(context);
    final open = (vm.nextSlot?.seatsLeft ?? 0) > 0 ? when?.nextOn(watchNow(ref)) : null;
    return Semantics(
      button: true,
      label: '${e.title}. $meta. ${e.ratingCount == 0 ? 'New' : 'Rated $rating'}. From ${Money.format(vm.pricePaise)} per guest'
          '${vm.percentOff == null ? '' : ', ${vm.percentOff}% off'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.cardR,
        onTap: () => context.push(Routes.experience(e.slug), extra: heroScope),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: photo,
              height: photo,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ExperienceImage(
                    url: vm.coverImage,
                    categoryId: vm.category.id,
                    alt: e.title,
                    heroTag: experienceHeroTag(e.id, heroScope),
                    borderRadius: AppRadii.cardR,
                    cacheWidth: 420,
                  ),
                  if (open != null)
                    Positioned(
                      left: AppSpacing.md,
                      top: AppSpacing.md,
                      right: AppSizes.tapTarget,
                      child: IgnorePointer(child: Align(alignment: Alignment.centerLeft, child: PhotoTag(open))),
                    ),
                  Positioned(
                    right: AppSpacing.xxs,
                    top: AppSpacing.xxs,
                    child: AppIconButton(
                      icon: Icons.favorite_rounded,
                      label: wished ? 'Remove from wishlist' : 'Save to wishlist',
                      onPressed: () => toggleWishlist(context, ref, e.id, wasWished: wished),
                      child: HeartIcon(saved: wished, onPhoto: true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(e.title, style: AppText.title, maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(meta, style: AppText.smallMuted),
                  if (e.ratingCount == 0)
                    Text(rating, style: AppText.smallMuted)
                  else
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          starRatingSpan(e.ratingAvg.toStringAsFixed(2), AppText.smallMuted),
                          TextSpan(text: ' · ${e.ratingCount} ${e.ratingCount == 1 ? 'rating' : 'ratings'}'),
                        ],
                      ),
                      style: AppText.smallMuted,
                    ),
                  const SizedBox(height: AppSpacing.xxs),
                  ActivityPrice(vm, showRating: false),
                  if (vm.percentOff case final p?) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    OfferTag(p),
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

/// Part of the Filters sheet, for the Type and Time of day chips.
enum FilterPart { type, time }

typedef _Option = ({String key, String label, IconData icon});

const List<_Option> _experienceTypes = <_Option>[
  (key: 'architecture', label: 'Architecture', icon: Icons.architecture_rounded),
  (key: 'art_workshops', label: 'Art workshops', icon: Icons.brush_rounded),
  (key: 'beauty', label: 'Beauty', icon: Icons.spa_outlined),
  (key: 'cooking', label: 'Cooking', icon: Icons.soup_kitchen_rounded),
  (key: 'cultural_tours', label: 'Cultural tours', icon: Icons.account_balance_rounded),
  (key: 'dining', label: 'Dining', icon: Icons.restaurant_rounded),
  (key: 'flying', label: 'Flying', icon: Icons.paragliding_rounded),
  (key: 'food_tours', label: 'Food tours', icon: Icons.ramen_dining_rounded),
  (key: 'galleries', label: 'Galleries', icon: Icons.photo_library_outlined),
  (key: 'landmarks', label: 'Landmarks', icon: Icons.flag_outlined),
  (key: 'museums', label: 'Museums', icon: Icons.museum_outlined),
  (key: 'outdoors', label: 'Outdoors', icon: Icons.landscape_rounded),
  (key: 'performances', label: 'Performances', icon: Icons.theater_comedy_outlined),
  (key: 'shopping_fashion', label: 'Shopping & fashion', icon: Icons.shopping_bag_outlined),
  (key: 'tastings', label: 'Tastings', icon: Icons.wine_bar_outlined),
  (key: 'water_sports', label: 'Water sports', icon: Icons.kayaking_rounded),
  (key: 'wellness', label: 'Wellness', icon: Icons.self_improvement_rounded),
  (key: 'wildlife', label: 'Wildlife', icon: Icons.pets_rounded),
  (key: 'workouts', label: 'Workouts', icon: Icons.fitness_center_rounded),
];

const List<_Option> _goodFor = <_Option>[
  (key: 'kids', label: 'Kids', icon: Icons.child_care_rounded),
  (key: 'big_groups', label: 'Big groups', icon: Icons.groups_rounded),
  (key: 'going_solo', label: 'Going solo', icon: Icons.person_outline_rounded),
  (key: 'couples', label: 'Couples', icon: Icons.people_outline_rounded),
  (key: 'first_timers', label: 'First timers', icon: Icons.emoji_people_rounded),
  (key: 'locals', label: 'Locals', icon: Icons.home_outlined),
];

const List<_Option> _accessibility = <_Option>[
  (key: 'step-free access', label: 'Step-free access', icon: Icons.accessible_rounded),
  (key: 'sign language options', label: 'Sign language options', icon: Icons.sign_language_rounded),
  (key: 'designated sighted guide', label: 'Designated sighted guide', icon: Icons.visibility_outlined),
  (key: 'no extreme sensory stimuli', label: 'No extreme sensory stimuli', icon: Icons.hearing_rounded),
];

/// Morning before 12:00, afternoon until 17:00, evening after.
const List<(ExperienceTimeOfDay, String, String)> _times = <(ExperienceTimeOfDay, String, String)>[
  (ExperienceTimeOfDay.morning, 'Morning', 'Before 12:00'),
  (ExperienceTimeOfDay.afternoon, 'Afternoon', 'Between 12:00 and 17:00'),
  (ExperienceTimeOfDay.evening, 'Evening', 'After 17:00'),
];

/// Food culture: eating your way round. Day trips: five hours or more.
const Set<String> _foodTypes = <String>{'food_tours', 'dining', 'cooking', 'tastings'};
const int _dayTrip = 300;

typedef _Featured = (
  String label,
  IconData icon,
  bool Function(ExperienceQuery) isOn,
  ExperienceQuery Function(ExperienceQuery) turnOn,
  ExperienceQuery Function(ExperienceQuery) turnOff,
);

final List<_Featured> _featured = <_Featured>[
  (
    'Food culture',
    Icons.ramen_dining_rounded,
    (q) => q.types.containsAll(_foodTypes),
    (q) => q.copyWith(types: <String>{...q.types, ..._foodTypes}),
    (q) => q.copyWith(types: q.types.difference(_foodTypes)),
  ),
  (
    'Day trips',
    Icons.directions_bus_rounded,
    (q) => (q.minDurationMinutes ?? 0) >= _dayTrip,
    (q) => q.copyWith(minDurationMinutes: () => _dayTrip, maxDurationMinutes: () => null),
    (q) => q.copyWith(minDurationMinutes: () => null),
  ),
];

/// Duration stops in minutes; the last means that long or more.
const List<int> _durationStops = <int>[30, 60, 90, 120, 180, 240, 300];

String _stopLabel(int m) => switch (m) {
      300 => '5h+',
      < 60 => '${m}m',
      _ => m % 60 == 0 ? '${m ~/ 60}h' : '${m / 60}h',
    };

/// Every filter, or only the [only] part. Offers only what listings in
/// [scope] actually have, plus whatever is already picked.
class FiltersSheet extends ConsumerStatefulWidget {
  const FiltersSheet({super.key, required this.initial, this.scope, this.showCount = true, this.only, this.title});

  final ExperienceQuery initial;

  /// The listings the options come from. Defaults to the current city.
  final ExperienceQuery? scope;

  /// Search knows how many listings match; a "See all" row doesn't.
  final bool showCount;
  final FilterPart? only;

  /// Shown with a close button. Leave out when the sheet already has one.
  final String? title;

  @override
  ConsumerState<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<FiltersSheet> {
  late ExperienceQuery _q = widget.initial;
  bool _allLanguages = false;
  bool _openAccess = false;

  @override
  void initState() {
    super.initState();
    _openAccess = widget.initial.accessibility.isNotEmpty;
  }

  /// One option on its own, against [scope]: does anything have it?
  bool _has(ExperienceQuery scope, ExperienceQuery Function(ExperienceQuery) with_) {
    final r = ref.watch(searchResultsProvider(with_(scope)));
    if (!r.hasValue) _waiting = true;
    return (r.value ?? const <ExperienceCardVm>[]).isNotEmpty;
  }

  /// Some option is still being checked: the sheet shows a placeholder until
  /// all are, so chips don't appear one at a time.
  bool _waiting = false;

  void _toggle<T>(Set<T> current, T key, ExperienceQuery Function(Set<T>) apply) => setState(() {
        final next = <T>{...current};
        next.contains(key) ? next.remove(key) : next.add(key);
        _q = apply(next);
      });

  @override
  Widget build(BuildContext context) {
    _waiting = false;
    final cityId = widget.scope?.cityId ?? widget.initial.cityId ?? ref.watch(currentCityProvider).value?.id;
    final scope = (widget.scope ?? const ExperienceQuery()).copyWith(cityId: cityId);
    // The listings here, with no filter.
    final listings = ref.watch(searchResultsProvider(ExperienceQuery(cityId: cityId, neighbourhoodIds: scope.neighbourhoodIds))).value;
    final count = widget.showCount ? ref.watch(searchResultsProvider(_q.copyWith(cityId: cityId))).value?.length : null;

    final types = <_Option>[
      for (final t in _experienceTypes)
        if (_q.types.contains(t.key) || _has(scope, (s) => s.copyWith(types: <String>{t.key}))) t,
    ];
    final times = <(ExperienceTimeOfDay, String, String)>[
      for (final t in _times)
        if (_q.timeOfDay.contains(t.$1) || _has(scope, (s) => s.copyWith(timeOfDay: _timesFor(t.$1)))) t,
    ];

    final List<Widget> sections = switch (widget.only) {
      FilterPart.type => <Widget>[_typeChips(types)],
      FilterPart.time => <Widget>[_timeRows(times)],
      null => _all(scope, listings, types, times),
    };
    final loading = _waiting || listings == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.title case final t?)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.md, 0),
            child: Row(
              children: <Widget>[
                Expanded(child: Semantics(header: true, child: Text(t, style: AppText.h2))),
                AppIconButton(icon: Icons.close_rounded, label: 'Close', onPressed: () => Navigator.of(context).pop()),
              ],
            ),
          ),
        Flexible(
          child: ListView(
            // As tall as the options, up to the sheet's limit.
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xl),
            children: loading ? <Widget>[_Loading(rows: widget.only == null ? 3 : 1)] : sections,
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.lg),
            child: Row(
              children: <Widget>[
                AppButton.ghost(
                  label: 'Clear all',
                  expand: false,
                  onPressed: () => setState(() {
                    _q = switch (widget.only) {
                      FilterPart.type => _q.copyWith(types: const <String>{}),
                      FilterPart.time => _q.copyWith(timeOfDay: const <ExperienceTimeOfDay>{}),
                      null => _q.cleared(),
                    };
                  }),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: count == null ? 'Show results' : 'Show $count ${count == 1 ? 'result' : 'results'}',
                    onPressed: () => Navigator.of(context).pop(_q),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Evening takes in night sessions too.
  static Set<ExperienceTimeOfDay> _timesFor(ExperienceTimeOfDay t) =>
      t == ExperienceTimeOfDay.evening ? <ExperienceTimeOfDay>{t, ExperienceTimeOfDay.night} : <ExperienceTimeOfDay>{t};

  List<Widget> _all(
    ExperienceQuery scope,
    List<ExperienceCardVm>? listings,
    List<_Option> types,
    List<(ExperienceTimeOfDay, String, String)> times,
  ) {
    final goodFor = <_Option>[
      for (final g in _goodFor)
        if (_q.goodFor.contains(g.key) || _has(scope, (s) => s.copyWith(goodFor: <String>{g.key}))) g,
    ];
    final access = <_Option>[
      for (final a in _accessibility)
        if (_q.accessibility.contains(a.key) || (listings?.any((c) => c.experience.tags.contains(a.key)) ?? false)) a,
    ];
    final spoken = <String>{
      for (final c in listings ?? const <ExperienceCardVm>[]) ...ListingLanguages.of(c.experience.tags),
      ..._q.languages,
    };
    final languages = <String>[for (final l in ListingLanguages.all) if (spoken.contains(l)) l];
    final out = <Widget>[];
    void section(String title, Widget body, {String? note}) {
      if (out.isNotEmpty) out.add(const Divider(height: AppSpacing.xxxl * 1.5, color: AppColors.line));
      out
        ..add(Semantics(header: true, child: Text(title, style: AppText.h3)))
        ..add(SizedBox(height: note == null ? AppSpacing.md : AppSpacing.xxs));
      if (note != null) out.addAll(<Widget>[Text(note, style: AppText.smallMuted), const SizedBox(height: AppSpacing.md)]);
      out.add(body);
    }

    final featured = <_Featured>[
      for (final f in _featured)
        if (f.$3(_q) || _has(scope, f.$4)) f,
    ];
    if (featured.isNotEmpty) {
      section(
        'Featured',
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final (label, icon, isOn, turnOn, turnOff) in featured)
              AppChip(
                label: label,
                icon: icon,
                selected: isOn(_q),
                onTap: () => setState(() => _q = isOn(_q) ? turnOff(_q) : turnOn(_q)),
              ),
          ],
        ),
      );
    }
    if (types.isNotEmpty) section('Experience type', _typeChips(types));
    if (goodFor.isNotEmpty) {
      section(
        'Good for',
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final g in goodFor)
              AppChip(
                label: g.label,
                icon: g.icon,
                selected: _q.goodFor.contains(g.key),
                onTap: () => _toggle(_q.goodFor, g.key, (n) => _q.copyWith(goodFor: n)),
              ),
          ],
        ),
      );
    }
    final prices = <int>[for (final c in listings ?? const <ExperienceCardVm>[]) c.pricePaise];
    if (prices.isNotEmpty) {
      section('Price per guest', _PriceRange(prices: prices, query: _q, onChanged: (q) => setState(() => _q = q)),
          note: 'Before fees and taxes');
    }
    final durations = <int>{for (final c in listings ?? const <ExperienceCardVm>[]) c.experience.durationMinutes};
    if (durations.isNotEmpty || _q.minDurationMinutes != null || _q.maxDurationMinutes != null) {
      section('Duration', _DurationRange(stops: _durationStops, query: _q, onChanged: (q) => setState(() => _q = q)));
    }
    if (times.isNotEmpty) section('Time of day', _timeRows(times));
    if (languages.length > 1) {
      final shown = _allLanguages ? languages : languages.take(3).toList();
      section(
        'Language offered',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final l in shown)
              _CheckRow(
                title: ListingLanguages.label(l),
                value: _q.languages.contains(l),
                onChanged: () => _toggle(_q.languages, l, (n) => _q.copyWith(languages: n)),
              ),
            if (languages.length > 3)
              AppButton.ghost(
                label: _allLanguages ? 'Show less' : 'Show more',
                trailingIcon: _allLanguages ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                size: AppButtonSize.small,
                expand: false,
                onPressed: () => setState(() => _allLanguages = !_allLanguages),
              ),
          ],
        ),
      );
    }
    if (access.isNotEmpty) {
      if (out.isNotEmpty) out.add(const Divider(height: AppSpacing.xxxl * 1.5, color: AppColors.line));
      out.add(
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: _openAccess,
            onExpansionChanged: (v) => _openAccess = v,
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            iconColor: AppColors.ink,
            collapsedIconColor: AppColors.ink,
            title: const Text('Accessibility features', style: AppText.h3),
            children: <Widget>[
              for (final a in access)
                _CheckRow(
                  title: a.label,
                  value: _q.accessibility.contains(a.key),
                  onChanged: () => _toggle(_q.accessibility, a.key, (n) => _q.copyWith(accessibility: n)),
                ),
            ],
          ),
        ),
      );
    }
    if (out.isEmpty) out.add(const Text('No filters for these listings yet.', style: AppText.bodyMuted));
    return out;
  }

  Widget _typeChips(List<_Option> types) => types.isEmpty
      ? const Text('No experience types here yet.', style: AppText.bodyMuted)
      : Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final t in types)
              AppChip(
                label: t.label,
                icon: t.icon,
                selected: _q.types.contains(t.key),
                onTap: () => _toggle(_q.types, t.key, (n) => _q.copyWith(types: n)),
              ),
          ],
        );

  Widget _timeRows(List<(ExperienceTimeOfDay, String, String)> times) => times.isEmpty
      ? const Text('No sessions to choose from here yet.', style: AppText.bodyMuted)
      : Column(
          children: <Widget>[
            for (final (value, title, note) in times)
              _CheckRow(
                title: title,
                subtitle: note,
                value: _q.timeOfDay.contains(value),
                onChanged: () => setState(() {
                  final next = <ExperienceTimeOfDay>{..._q.timeOfDay};
                  final add = _timesFor(value);
                  next.contains(value) ? next.removeAll(add) : next.addAll(add);
                  _q = _q.copyWith(timeOfDay: next);
                }),
              ),
          ],
        );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.title, required this.value, required this.onChanged, this.subtitle});

  final String title;
  final String? subtitle;
  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
        checked: value,
        label: subtitle == null ? title : '$title, $subtitle',
        excludeSemantics: true,
        child: InkWell(
          onTap: onChanged,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle case final s?) Text(s, style: AppText.smallMuted),
                    ],
                  ),
                ),
                Checkbox(
                  value: value,
                  onChanged: (_) => onChanged(),
                  activeColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.ink, width: AppSizes.outline),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadii.xsR),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Bars for how many listings sit at each price, with two handles under them.
class _PriceRange extends StatelessWidget {
  const _PriceRange({required this.prices, required this.query, required this.onChanged});

  /// In paise.
  final List<int> prices;
  final ExperienceQuery query;
  final ValueChanged<ExperienceQuery> onChanged;

  static const int _bars = 18;

  @override
  Widget build(BuildContext context) {
    // Whole hundreds of rupees.
    final low = (prices.reduce(math.min) / Money.paisePerRupee / 100).floor() * 100.0;
    final high = math.max((prices.reduce(math.max) / Money.paisePerRupee / 100).ceil() * 100.0, low + 500);
    final span = math.max(high - low, 100);
    final counts = List<int>.filled(_bars, 0);
    for (final p in prices) {
      final r = p / Money.paisePerRupee;
      counts[((r - low) / span * _bars).floor().clamp(0, _bars - 1)]++;
    }
    final most = counts.reduce(math.max);
    final start = ((query.minPricePaise ?? Money.rupees(low.round())) / Money.paisePerRupee).clamp(low, high).toDouble();
    final end = ((query.maxPricePaise ?? Money.rupees(high.round())) / Money.paisePerRupee).clamp(low, high).toDouble();
    String say(double r, {bool top = false}) => '${Money.format(Money.rupees(r.round()))}${top ? '+' : ''}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ExcludeSemantics(
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < _bars; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Container(
                          height: counts[i] == 0 ? 0 : 8 + 56 * counts[i] / most,
                          decoration: BoxDecoration(
                            color: _inRange(low + span * (i + 0.5) / _bars, start, end) ? AppColors.royal : AppColors.line,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        RangeSlider(
          values: RangeValues(start, end),
          min: low,
          max: high,
          divisions: math.max(1, ((high - low) / 100).round()),
          activeColor: AppColors.ink,
          inactiveColor: AppColors.line,
          labels: RangeLabels(say(start), say(end, top: end >= high)),
          onChanged: (v) => onChanged(query.copyWith(
            minPricePaise: () => v.start <= low ? null : Money.rupees(v.start.round()),
            maxPricePaise: () => v.end >= high ? null : Money.rupees(v.end.round()),
          )),
        ),
        Row(
          children: <Widget>[
            _Box(label: 'Minimum', value: say(start)),
            const Spacer(),
            _Box(label: 'Maximum', value: say(end, top: end >= high)),
          ],
        ),
      ],
    );
  }

  static bool _inRange(double v, double a, double b) => v >= a && v <= b;
}

class _Box extends StatelessWidget {
  const _Box({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        children: <Widget>[
          Text(label, style: AppText.caption),
          const SizedBox(height: AppSpacing.xs),
          Container(
            constraints: const BoxConstraints(minWidth: 112),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: AppRadii.pillR,
              border: Border.all(color: AppColors.line, width: AppSizes.outline),
            ),
            child: Text(value, style: AppText.bodyStrong, textAlign: TextAlign.center),
          ),
        ],
      );
}

/// Two handles on the [stops]; the ends mean no limit.
class _DurationRange extends StatelessWidget {
  const _DurationRange({required this.stops, required this.query, required this.onChanged});

  final List<int> stops;
  final ExperienceQuery query;
  final ValueChanged<ExperienceQuery> onChanged;

  int _index(int? minutes, int fallback) {
    if (minutes == null) return fallback;
    final i = stops.indexWhere((s) => s >= minutes);
    return i < 0 ? stops.length - 1 : i;
  }

  @override
  Widget build(BuildContext context) {
    final last = stops.length - 1;
    final a = _index(query.minDurationMinutes, 0).toDouble();
    final b = _index(query.maxDurationMinutes, last).toDouble();
    return Column(
      children: <Widget>[
        RangeSlider(
          values: RangeValues(a, b),
          max: last.toDouble(),
          divisions: last,
          activeColor: AppColors.ink,
          inactiveColor: AppColors.line,
          labels: RangeLabels(_stopLabel(stops[a.round()]), _stopLabel(stops[b.round()])),
          onChanged: (v) => onChanged(query.copyWith(
            minDurationMinutes: () => v.start.round() == 0 ? null : stops[v.start.round()],
            maxDurationMinutes: () => v.end.round() == last ? null : stops[v.end.round()],
          )),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[for (final s in stops) Text(_stopLabel(s), style: AppText.caption)],
          ),
        ),
      ],
    );
  }
}

/// Where the options will be, while they load: a heading and a few chips per
/// section.
class _Loading extends StatelessWidget {
  const _Loading({required this.rows});

  final int rows;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading filters',
        child: Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = 0; i < rows; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: AppSpacing.xxl),
                const SkeletonBox(width: 140, height: 20),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final w in const <double>[110, 90, 130, 100, 120, 80])
                      SkeletonBox(width: w, height: 40, radius: AppRadii.pill),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
}
