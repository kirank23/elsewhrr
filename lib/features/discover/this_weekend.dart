import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/mood.dart';
import '../../domain/discovery/ranking.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/travel.dart';
import 'discover_tile.dart';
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
enum _Day { weekend, today, tomorrow }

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
  bool _cheap = false;
  bool _near = false;
  bool _all = false;
  bool _locating = false;

  bool get _filtered => _day != _Day.weekend || _cheap || _near;

  void _pickDay(_Day d) => setState(() {
    _day = _day == d ? _Day.weekend : d;
    _all = false;
  });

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

  DiscoverRequest _request(DateTime now) {
    var filters = ExperienceQuery(maxPricePaise: _cheap ? Mood.budgetPaise - 1 : null);
    if (_day != _Day.weekend) {
      final from = startOfIstDay(now).add(Duration(days: _day == _Day.today ? 0 : 1));
      filters = filters.copyWith(from: () => from, to: () => from.add(const Duration(days: 1)));
    }
    return DiscoverRequest(
      rail: _day == _Day.weekend ? DiscoverRail.nearWeekend : DiscoverRail.forYou,
      cityId: widget.city.id,
      filters: filters,
      sort: _near ? DiscoverSort.nearest : DiscoverSort.recommended,
      position: _near ? ref.watch(sharedPositionProvider) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Turning the location off takes "Near me" off too.
    ref.listen(sharedPositionProvider, (_, here) => here == null && _near ? setState(() => _near = false) : null);
    final view = ref.watch(weekendViewProvider);
    final title = view == WeekendView.swipe
        ? 'This weekend'
        : switch (_day) {
            _Day.weekend => 'This weekend',
            _Day.today => 'Today',
            _Day.tomorrow => 'Tomorrow',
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
                width: 144,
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
        if (view == WeekendView.swipe) WeekendDeck(cards: widget.cards) else ..._list(),
      ],
    );
  }

  List<Widget> _list() {
    final request = _request(ref.watch(nowProvider).value ?? ref.read(clockProvider).now());
    final provider = discoverListProvider(request);
    return <Widget>[
      ChipRow(
        children: <Widget>[
          AppChip(label: 'Today', selected: _day == _Day.today, onTap: () => _pickDay(_Day.today)),
          AppChip(label: 'Tomorrow', selected: _day == _Day.tomorrow, onTap: () => _pickDay(_Day.tomorrow)),
          AppChip(
            label: 'Under ${Money.format(Mood.budgetPaise)}',
            selected: _cheap,
            onTap: () => setState(() {
              _cheap = !_cheap;
              _all = false;
            }),
          ),
          AppChip(label: _locating ? 'Finding you' : 'Near me', icon: Icons.near_me_outlined, selected: _near, onTap: _toggleNear),
        ],
      ),
      const Padding(padding: AppSpacing.pageInsets, child: LocationRow()),
      const SizedBox(height: AppSpacing.xs),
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
        if (!i.card.experience.isMystery && (!_near || (i.distanceKm ?? 0) <= RankingWeights.nearKm)) i,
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

  Widget _empty() {
    final when = switch (_day) {
      _Day.weekend => 'this weekend',
      _Day.today => 'today',
      _Day.tomorrow => 'tomorrow',
    };
    final what = <String>[if (_cheap) 'under ${Money.format(Mood.budgetPaise)}', if (_near) 'near you', when].join(' ');
    return EmptyState(
      compact: true,
      icon: Icons.event_busy_rounded,
      title: 'Nothing open $what',
      message: _filtered ? 'Take a filter off, or see what’s on next.' : 'Seats go fast. See what’s on next instead.',
      actionLabel: _filtered ? 'Clear filters' : 'Browse all',
      onAction: _filtered
          ? () => setState(() {
              _day = _Day.weekend;
              _cheap = false;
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
          SkeletonBox(height: DiscoverTile.photo + AppSpacing.xl, radius: AppRadii.card),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: DiscoverTile.photo + AppSpacing.xl, radius: AppRadii.card),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: DiscoverTile.photo + AppSpacing.xl, radius: AppRadii.card),
        ],
      ),
    );
  }
}
