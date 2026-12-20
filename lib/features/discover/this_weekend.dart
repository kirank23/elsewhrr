import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/quick_filter.dart';
import '../../domain/discovery/ranking.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/travel.dart';
import 'discover_tile.dart';
import 'home_filters.dart';
import 'see_all_screen.dart';
import 'weekend_deck.dart';

enum WeekendView { list, swipe }

/// List or swipe on Home. Kept until the app closes.
final weekendViewProvider = NotifierProvider<WeekendViewChoice, WeekendView>(WeekendViewChoice.new);

class WeekendViewChoice extends Notifier<WeekendView> {
  @override
  WeekendView build() => WeekendView.list;

  void pick(WeekendView v) => state = v;
}

/// What the list shows: one day, or the whole weekend.
enum _Day { weekend, today, tomorrow, picked }

/// The top of Home: what's open soon, as a list with quick filters or as cards
/// to swipe.
class ThisWeekend extends ConsumerStatefulWidget {
  const ThisWeekend({super.key, required this.city, required this.cards});

  final City city;

  /// For the swipe view.
  final List<WeekendCardVm> cards;

  /// How many the list shows before "Show all".
  static const int short = 4;

  @override
  ConsumerState<ThisWeekend> createState() => _ThisWeekendState();
}

class _ThisWeekendState extends ConsumerState<ThisWeekend> {
  _Day _day = _Day.weekend;

  /// The day from the calendar, for [_Day.picked].
  DateTime? _date;
  PriceRange _price = anyPrice;
  Set<QuickFilter> _quick = const <QuickFilter>{};
  bool _offers = false;
  bool _near = false;
  bool _all = false;
  bool _locating = false;

  static const PriceRange _under = (min: null, max: 100000);

  /// Offers are few, so they come from every date until a day is picked.
  bool get _anyDay => _offers && _day == _Day.weekend;

  /// Anything besides the day.
  bool get _narrowed => _price != anyPrice || _quick.isNotEmpty || _offers || _near;
  bool get _filtered => _day != _Day.weekend || _narrowed;

  void _pickDay(_Day d) => setState(() {
    _day = _day == d ? _Day.weekend : d;
    _all = false;
  });

  void _set(VoidCallback change) => setState(() {
    change();
    _all = false;
  });

  void _toggleQuick(QuickFilter f) => _set(() {
    _quick = _quick.contains(f) ? (<QuickFilter>{..._quick}..remove(f)) : (<QuickFilter>{..._quick, f}..remove(f.opposite));
  });

  DateTime _today() => (ref.read(nowProvider).value ?? ref.read(clockProvider).now()).istDate;

  Future<void> _openDates() async {
    final t = _today();
    final today = DateTime(t.year, t.month, t.day);
    final r = await showDateSheet(
      context,
      today: today,
      selected: switch (_day) {
        _Day.today => today,
        _Day.tomorrow => DateUtils.addDaysToDate(today, 1),
        _Day.picked => _date,
        _Day.weekend => null,
      },
    );
    if (r == null || !mounted) return;
    _set(() {
      _date = r.date;
      _day = switch (r.date) {
        null => _Day.weekend,
        final d when DateUtils.isSameDay(d, today) => _Day.today,
        final d when DateUtils.isSameDay(d, DateUtils.addDaysToDate(today, 1)) => _Day.tomorrow,
        _ => _Day.picked,
      };
    });
  }

  Future<void> _openPrice() async {
    final r = await showPriceSheet(context, _price);
    if (r != null && mounted) _set(() => _price = r);
  }

  /// "Sat 26 Dec".
  String get _dateText => DateFormat('EEE d MMM', 'en_US').format(_date!);

  /// The only place Home asks where you are.
  Future<void> _toggleNear() async {
    if (_locating) return;
    if (!_near && ref.read(sharedPositionProvider) == null) {
      setState(() => _locating = true);
      final problem = await ref.read(sharedPositionProvider.notifier).find();
      if (!mounted) return;
      setState(() => _locating = false);
      if (problem != null) return Toast.show(context, problem, kind: ToastKind.error);
    }
    setState(() {
      _near = !_near;
      _all = false;
    });
  }

  /// The swipe view shares only the day and the price: the moods do the rest,
  /// and more filters would leave a card or two.
  DiscoverRequest _request(DateTime now, {bool swipe = false}) {
    var filters = swipe
        ? ExperienceQuery(minPricePaise: _price.min, maxPricePaise: _price.max)
        : ExperienceQuery(minPricePaise: _price.min, maxPricePaise: _price.max, quick: _quick, dealsOnly: _offers);
    if (_day != _Day.weekend) {
      final t = now.istDate;
      final days = switch (_day) {
        _Day.today || _Day.weekend => 0,
        _Day.tomorrow => 1,
        _Day.picked => DateTime.utc(_date!.year, _date!.month, _date!.day).difference(t).inDays,
      };
      final from = startOfIstDay(now).add(Duration(days: days));
      filters = filters.copyWith(from: () => from, to: () => from.add(const Duration(days: 1)));
    }
    return DiscoverRequest(
      rail: _day == _Day.weekend && (swipe || !_anyDay) ? DiscoverRail.nearWeekend : DiscoverRail.forYou,
      cityId: widget.city.id,
      filters: filters,
      sort: _near && !swipe ? DiscoverSort.nearest : DiscoverSort.recommended,
      position: _near && !swipe ? ref.watch(sharedPositionProvider) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Turning the location off takes "Near me" off too.
    ref.listen(sharedPositionProvider, (_, here) => here == null && _near ? setState(() => _near = false) : null);
    final view = ref.watch(weekendViewProvider);
    // Loaded early, so the first card is right when swiping starts.
    ref.watch(swipeSkipsProvider);
    final title = switch (_day) {
      _Day.weekend => _anyDay && view == WeekendView.list ? 'Offers' : 'This weekend',
      _Day.today => 'Today',
      _Day.tomorrow => 'Tomorrow',
      _Day.picked => _dateText,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: AppSpacing.pageInsets,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(header: true, child: Text(title, style: AppText.h3)),
              ),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                width: 132,
                child: SegmentedTabs<WeekendView>(
                  tabs: const <(WeekendView, String)>[(WeekendView.list, 'List'), (WeekendView.swipe, 'Swipe')],
                  selected: view,
                  onChanged: ref.read(weekendViewProvider.notifier).pick,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (view == WeekendView.swipe) _deck() else ..._list(),
      ],
    );
  }

  Widget _deck() {
    final filtered = _day != _Day.weekend || _price != anyPrice;
    final provider = swipeCardsProvider(_request(ref.watch(nowProvider).value ?? ref.read(clockProvider).now(), swipe: true));
    return WeekendDeck(
      cards: filtered ? ref.watch(provider) : AsyncData<List<WeekendCardVm>>(widget.cards),
      filterKey: (_day, _day == _Day.picked ? _date : null, _price),
      when: _when,
      onRetry: () => ref.invalidate(provider),
      onClear: filtered
          ? () => _set(() {
              _day = _Day.weekend;
              _date = null;
              _price = anyPrice;
            })
          : null,
      filters: <Widget>[
        AppChip(
          key: const ValueKey<String>('date'),
          label: switch (_day) {
            _Day.weekend => 'Date',
            _Day.today => 'Today',
            _Day.tomorrow => 'Tomorrow',
            _Day.picked => _dateText,
          },
          icon: Icons.calendar_today_rounded,
          selected: _day != _Day.weekend,
          onTap: _openDates,
        ),
        AppChip(
          key: const ValueKey<String>('price'),
          label: _price == anyPrice ? 'Price' : priceRangeText(_price),
          icon: Icons.tune_rounded,
          selected: _price != anyPrice,
          onTap: _openPrice,
        ),
      ],
    );
  }

  List<Widget> _list() {
    final request = _request(ref.watch(nowProvider).value ?? ref.read(clockProvider).now());
    final provider = discoverListProvider(request);
    return <Widget>[
      FilterChipRow(
        chips: <AppChip>[
          AppChip(key: const ValueKey<String>('today'), label: 'Today', selected: _day == _Day.today, onTap: () => _pickDay(_Day.today)),
          AppChip(key: const ValueKey<String>('tomorrow'), label: 'Tomorrow', selected: _day == _Day.tomorrow, onTap: () => _pickDay(_Day.tomorrow)),
          AppChip(
            key: const ValueKey<String>('date'),
            label: _day == _Day.picked ? _dateText : 'Date',
            icon: Icons.calendar_today_rounded,
            selected: _day == _Day.picked,
            onTap: _openDates,
          ),
          AppChip(
            key: const ValueKey<String>('price'),
            label: _price == anyPrice || _price == _under ? 'Price' : priceRangeText(_price),
            icon: Icons.tune_rounded,
            selected: _price != anyPrice && _price != _under,
            onTap: _openPrice,
          ),
          if (ref.watch(distancesEnabledProvider))
            AppChip(
              key: const ValueKey<String>('near'),
              label: _locating ? 'Finding you' : 'Near me',
              icon: Icons.near_me_outlined,
              selected: _near,
              onTap: _toggleNear,
            ),
          AppChip(
            key: const ValueKey<String>('offers'),
            label: 'Offers',
            icon: Icons.local_offer_rounded,
            selected: _offers,
            onTap: () => _set(() => _offers = !_offers),
          ),
          for (final f in QuickFilter.values) ...<AppChip>[
            if (f == QuickFilter.trending)
              AppChip(
                key: const ValueKey<String>('under'),
                label: priceRangeText(_under),
                selected: _price == _under,
                onTap: () => _set(() => _price = _price == _under ? anyPrice : _under),
              ),
            AppChip(key: ValueKey<QuickFilter>(f), label: f.label, selected: _quick.contains(f), onTap: () => _toggleQuick(f)),
          ],
        ],
      ),
      if (ref.watch(distancesEnabledProvider)) const Padding(padding: AppSpacing.pageInsets, child: LocationRow()),
      const SizedBox(height: AppSpacing.md),
      Padding(
        padding: AppSpacing.pageInsets,
        child: AsyncView<DiscoverList>(
          value: ref.watch(provider),
          // Home already shows it.
          showOfflineBanner: false,
          onRetry: () => ref.invalidate(provider),
          skeleton: const WeekendListSkeleton(),
          builder: (context, l) => _tiles(l, () => ref.read(provider.notifier).loadMore()),
        ),
      ),
    ];
  }

  Widget _tiles(DiscoverList l, VoidCallback loadMore) {
    final items = <DiscoverItem>[
      for (final i in l.items)
        // The mystery has its own card.
        if (!i.card.experience.isMystery && (!_near || (i.distanceKm ?? 0) <= RankingRules.nearKm)) i,
    ];
    if (items.isEmpty) return _empty();
    final shown = _all ? items : items.take(ThisWeekend.short);
    final hidden = items.length - shown.length;
    final more = l.nextCursor != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (n, i) in shown.indexed) ...<Widget>[
          if (n > 0) const SizedBox(height: AppSpacing.md),
          ContentWidth(
            child: DiscoverTile(item: i, scope: 'weekend'),
          ),
        ],
        if (hidden > 0 || more) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Center(
            child: AppButton.secondary(
              label: more ? 'Show more' : 'Show all ${items.length}',
              size: AppButtonSize.small,
              expand: false,
              onPressed: () {
                if (hidden > 0) return setState(() => _all = true);
                loadMore();
              },
            ),
          ),
        ],
      ],
    );
  }

  String get _when => switch (_day) {
    _Day.weekend => 'this weekend',
    _Day.today => 'today',
    _Day.tomorrow => 'tomorrow',
    _Day.picked => 'on $_dateText',
  };

  Widget _empty() {
    final when = _anyDay ? 'right now' : _when;
    return EmptyState(
      compact: true,
      icon: Icons.event_busy_rounded,
      title: _narrowed ? 'No matches $when' : 'Nothing open $when',
      message: _filtered ? 'Take a filter off, or see what’s on next.' : 'Seats go fast. See what’s on next instead.',
      actionLabel: _filtered ? 'Clear filters' : 'Browse all',
      onAction: _filtered
          ? () => setState(() {
              _day = _Day.weekend;
              _date = null;
              _price = anyPrice;
              _quick = const <QuickFilter>{};
              _offers = false;
              _near = false;
              _all = false;
            })
          : () => context.push(Routes.search()),
    );
  }
}

class WeekendListSkeleton extends StatelessWidget {
  const WeekendListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        children: <Widget>[
          SkeletonBox(height: DiscoverTile.skeletonHeight, radius: AppRadii.card),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: DiscoverTile.skeletonHeight, radius: AppRadii.card),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: DiscoverTile.skeletonHeight, radius: AppRadii.card),
        ],
      ),
    );
  }
}
