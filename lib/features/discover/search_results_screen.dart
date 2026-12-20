import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/shells.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/travel/stations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import '../common/listing_tags.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key, this.query, this.category});

  final String? query;
  final String? category;

  @override
  ConsumerState<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late final TextEditingController _text = TextEditingController(text: widget.query ?? '');
  Timer? _debounce;
  late ExperienceQuery _query = ExperienceQuery(text: widget.query ?? '', categoryIds: widget.category == null ? const <String>{} : <String>{widget.category!});

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onText(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = _query.copyWith(text: v.trim()));
    });
  }

  void _setText(String v) {
    _text.text = v;
    setState(() => _query = _query.copyWith(text: v));
  }

  Future<void> _openFilters() async {
    final result = await BottomSheetX.show<ExperienceQuery>(
      context,
      title: 'Filters',
      fullHeight: true,
      builder: (_) => FiltersSheet(initial: _query),
    );
    if (result != null) setState(() => _query = result);
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(currentCityProvider).value;
    final q = _query.copyWith(cityId: city?.id);
    final results = ref.watch(searchResultsProvider(q));
    final filters = _query.activeFilterCount;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.explore),
      topBar: TopBar(title: city == null ? 'Search' : 'Search in ${city.name}'),
      body: Column(
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SearchField(
                    controller: _text,
                    autofocus: widget.query == null && widget.category == null,
                    onChanged: _onText,
                    onSubmitted: (v) => _setText(v.trim()),
                    trailing: _text.text.isEmpty ? null : AppIconButton(icon: Icons.close_rounded, label: 'Clear search', onPressed: () => _setText('')),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppIconButton(icon: Icons.tune_rounded, label: 'Filters', filled: true, badgeCount: filters, onPressed: _openFilters),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _SortRow(
            sort: _query.sort,
            onChanged: (s) => setState(() => _query = _query.copyWith(sort: s)),
          ),
          if (_query.text.isEmpty) _PopularSearches(onPick: _setText),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: AsyncView<List<ExperienceCardVm>>(
              value: results,
              onRetry: () => ref.invalidate(searchResultsProvider(q)),
              skeleton: const SkeletonList(count: 4),
              isEmpty: (l) => l.isEmpty,
              empty: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matches',
                message: filters > 0 ? 'Try removing a filter or two.' : 'Try a different word, like “walk” or “trek”.',
                actionLabel: filters > 0 ? 'Clear filters' : null,
                onAction: filters > 0 ? () => setState(() => _query = _query.cleared()) : null,
              ),
              builder: (context, list) => ExperienceGrid(
                items: list,
                scope: 'search',
                bottomPadding: AppSpacing.navClearance,
                header: Text('${list.length} ${list.length == 1 ? 'experience' : 'experiences'}', style: AppText.smallMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({required this.sort, required this.onChanged});

  final ExperienceSort sort;
  final ValueChanged<ExperienceSort> onChanged;

  static const Map<ExperienceSort, String> labels = <ExperienceSort, String>{
    ExperienceSort.recommended: 'Recommended',
    ExperienceSort.soonest: 'Soonest',
    ExperienceSort.priceLow: 'Price: low to high',
    ExperienceSort.priceHigh: 'Price: high to low',
    ExperienceSort.rating: 'Top rated',
  };

  @override
  Widget build(BuildContext context) {
    return ChipRow(
      children: <Widget>[for (final e in labels.entries) AppChip(label: e.value, dense: true, selected: sort == e.key, onTap: () => onChanged(e.key))],
    );
  }
}

class _PopularSearches extends ConsumerWidget {
  const _PopularSearches({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popular = ref.watch(popularSearchesProvider).value ?? const <String>[];
    if (popular.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: AppSpacing.pageInsets,
            child: Text('POPULAR NEAR YOU', style: AppText.overline),
          ),
          const SizedBox(height: AppSpacing.sm),
          ChipRow(
            children: <Widget>[for (final p in popular) AppChip(label: p, icon: Icons.trending_up_rounded, dense: true, onTap: () => onPick(p))],
          ),
        ],
      ),
    );
  }
}

enum _DateRange { any, today, weekend, week }

/// Filters for search: categories, budget, difficulty, dates and more.
class FiltersSheet extends ConsumerStatefulWidget {
  const FiltersSheet({super.key, required this.initial, this.showCount = true});

  final ExperienceQuery initial;

  /// Search knows how many listings match; a "See all" row doesn't.
  final bool showCount;

  @override
  ConsumerState<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<FiltersSheet> {
  late ExperienceQuery _q = widget.initial;
  late _DateRange _range = widget.initial.from == null ? _DateRange.any : _DateRange.week;

  static const List<int> _budgets = <int>[50000, 100000, 150000, 250000, 500000];

  void _setRange(_DateRange r) {
    final now = ref.read(clockProvider).now();
    final todayStart = startOfIstDay(now);
    final (DateTime? from, DateTime? to) = switch (r) {
      _DateRange.any => (null, null),
      _DateRange.today => (now, todayStart.add(const Duration(days: 1))),
      _DateRange.weekend => () {
        final ist = now.ist;
        final daysToSat = (DateTime.saturday - ist.weekday) % 7;
        final sat = todayStart.add(Duration(days: ist.weekday == DateTime.sunday ? -1 : daysToSat));
        final from = sat.isBefore(now) ? now : sat;
        return (from, sat.add(const Duration(days: 2)));
      }(),
      _DateRange.week => (now, now.add(const Duration(days: 7))),
    };
    setState(() {
      _range = r;
      _q = _q.copyWith(from: () => from, to: () => to);
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final city = ref.watch(currentCityProvider).value;
    final hoods = city == null ? const <Neighbourhood>[] : ref.watch(neighbourhoodsProvider(city.id)).value ?? const <Neighbourhood>[];
    // Only offer what hosts here have said about their listings.
    final listings = city == null ? null : ref.watch(cityExperiencesProvider(city.id)).value?.map((c) => c.experience).toList();
    bool offered(bool Function(Experience e) test) => listings == null || listings.any(test);
    final levels = DifficultyLevel.values.where((d) => _q.difficulties.contains(d) || offered((e) => e.difficulty == d)).toList();
    final hostTags = ListingTags.goodFor.where((t) => _q.tags.contains(t) || (listings?.any((e) => e.tags.contains(t)) ?? false)).toList();
    final count = widget.showCount ? ref.watch(searchResultsProvider(_q.copyWith(cityId: city?.id))).value?.length : null;
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xl),
            children: <Widget>[
              _label('What?'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final c in categories)
                    AppChip(
                      label: c.name,
                      icon: AppIcons.of(c.icon),
                      selected: _q.categoryIds.contains(c.id),
                      onTap: () => setState(() {
                        final next = <String>{..._q.categoryIds};
                        next.contains(c.id) ? next.remove(c.id) : next.add(c.id);
                        _q = _q.copyWith(categoryIds: next);
                      }),
                    ),
                ],
              ),
              if (hoods.isNotEmpty) ...<Widget>[
                _label('Where?'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final n in hoods.where(
                      (n) => listings == null || listings.any((e) => e.neighbourhoodId == n.id) || _q.neighbourhoodIds.contains(n.id),
                    ))
                      AppChip(
                        label: n.name,
                        selected: _q.neighbourhoodIds.contains(n.id),
                        onTap: () => setState(() {
                          final next = <String>{..._q.neighbourhoodIds};
                          next.contains(n.id) ? next.remove(n.id) : next.add(n.id);
                          _q = _q.copyWith(neighbourhoodIds: next);
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (city != null && MumbaiTrains.of(city.slug).isNotEmpty) ...<Widget>[
                ToggleRow(
                  title: 'Near a station',
                  subtitle: 'About 10 minutes’ walk or less',
                  icon: Icons.directions_transit_rounded,
                  value: _q.nearStation,
                  onChanged: (v) => setState(() => _q = _q.copyWith(nearStation: v)),
                ),
              ],
              _label('When?'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final (r, label) in <(_DateRange, String)>[
                    (_DateRange.any, 'Any time'),
                    (_DateRange.today, 'Today'),
                    (_DateRange.weekend, 'This weekend'),
                    (_DateRange.week, 'Next 7 days'),
                  ])
                    AppChip(label: label, selected: _range == r, onTap: () => _setRange(r)),
                ],
              ),
              _label('Budget per person'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  AppChip(
                    label: 'Any',
                    selected: _q.maxPricePaise == null,
                    onTap: () => setState(() => _q = _q.copyWith(maxPricePaise: () => null)),
                  ),
                  for (final b in _budgets)
                    AppChip(
                      label: 'Under ${Money.format(b)}',
                      selected: _q.maxPricePaise == b,
                      onTap: () => setState(() => _q = _q.copyWith(maxPricePaise: () => b)),
                    ),
                ],
              ),
              if (levels.isNotEmpty) _label('Difficulty'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final d in levels)
                    AppChip(
                      label: d.name.capitalise(),
                      selected: _q.difficulties.contains(d),
                      onTap: () => setState(() {
                        final next = <DifficultyLevel>{..._q.difficulties};
                        next.contains(d) ? next.remove(d) : next.add(d);
                        _q = _q.copyWith(difficulties: next);
                      }),
                    ),
                ],
              ),
              _label('Good to know'),
              if (_q.beginnerOnly || offered((e) => e.beginnerFriendly))
                ToggleRow(
                  title: 'Beginner friendly',
                  icon: Icons.child_care_rounded,
                  value: _q.beginnerOnly,
                  onChanged: (v) => setState(() => _q = _q.copyWith(beginnerOnly: v)),
                ),
              for (final t in hostTags)
                ToggleRow(
                  title: t.capitalise(),
                  icon: ListingTags.icon(t),
                  value: _q.tags.contains(t),
                  onChanged: (v) => setState(() => _q = _q.copyWith(tags: v ? <String>{..._q.tags, t} : (<String>{..._q.tags}..remove(t)))),
                ),
              ToggleRow(
                title: 'Great if you’re going solo',
                icon: Icons.person_rounded,
                value: _q.soloOnly,
                onChanged: (v) => setState(() => _q = _q.copyWith(soloOnly: v)),
              ),
              ToggleRow(
                title: 'Deals only',
                icon: Icons.local_offer_rounded,
                value: _q.dealsOnly,
                onChanged: (v) => setState(() => _q = _q.copyWith(dealsOnly: v)),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.lg),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: AppButton.secondary(
                    label: 'Clear',
                    onPressed: () => setState(() {
                      _q = _q.cleared();
                      _range = _DateRange.any;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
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

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
    child: Semantics(header: true, child: Text(text, style: AppText.title)),
  );
}

extension on String {
  String capitalise() => isEmpty ? this : this[0].toUpperCase() + substring(1);
}
