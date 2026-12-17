import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/extensions/iterable_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/ranking.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/fetch.dart';
import '../common/gamification_providers.dart';
import 'discover_tile.dart';
import 'search_results_screen.dart';

/// Where the person is, kept for this session once they've sorted by distance.
final sharedPositionProvider = NotifierProvider<SharedPosition, (double, double)?>(SharedPosition.new);

class SharedPosition extends Notifier<(double, double)?> {
  @override
  (double, double)? build() => null;

  /// Asks the phone. Returns what went wrong, or null.
  Future<String?> find() async => (await ref.read(locationRepositoryProvider).current()).fold((p) {
    state = (p.lat, p.lng);
    return null;
  }, (f) => f.message);
}

class DiscoverList {
  const DiscoverList({required this.items, this.nextCursor, this.sponsored, this.failed = false});

  final List<DiscoverItem> items;
  final String? nextCursor;
  final SponsoredItem? sponsored;

  /// The last try for more didn't work.
  final bool failed;
}

final discoverListProvider = AsyncNotifierProvider.autoDispose.family<DiscoverListController, DiscoverList, DiscoverRequest>(DiscoverListController.new);

/// Loads a ranked list 20 at a time.
class DiscoverListController extends AsyncNotifier<DiscoverList> {
  DiscoverListController(this.request);

  final DiscoverRequest request;
  bool _loading = false;

  @override
  Future<DiscoverList> build() async {
    _loading = false;
    final p = await fetchCached(ref, 'discover:${request.hashCode}', () => ref.read(experienceRepositoryProvider).discover(request));
    return DiscoverList(items: p.items, nextCursor: p.nextCursor, sponsored: p.sponsored);
  }

  Future<void> loadMore() async {
    final before = state.value;
    if (_loading || before?.nextCursor == null) return;
    _loading = true;
    final r = await ref.read(experienceRepositoryProvider).discover(request, cursor: before!.nextCursor);
    // Left the page, or it reloaded, while waiting.
    if (!ref.mounted || !identical(state.value, before)) return;
    _loading = false;
    state = AsyncData<DiscoverList>(
      r.fold((p) {
        // Scores can move between pages: never show a card twice.
        final seen = <String>{for (final i in before.items) i.card.experience.id, ?before.sponsored?.item.card.experience.id};
        return DiscoverList(
          items: <DiscoverItem>[...before.items, ...p.items.where((i) => !seen.contains(i.card.experience.id))],
          nextCursor: p.nextCursor,
          sponsored: before.sponsored,
        );
      }, (_) => DiscoverList(items: before.items, nextCursor: before.nextCursor, sponsored: before.sponsored, failed: true)),
    );
  }
}

/// Every listing in a Home row, ranked, with sort chips and filters.
class SeeAllScreen extends ConsumerStatefulWidget {
  const SeeAllScreen({super.key, required this.rail, this.questId});

  final DiscoverRail rail;
  final String? questId;

  @override
  ConsumerState<SeeAllScreen> createState() => _SeeAllScreenState();
}

class _SeeAllScreenState extends ConsumerState<SeeAllScreen> {
  ExperienceQuery _filters = const ExperienceQuery();
  DiscoverSort _sort = DiscoverSort.recommended;
  bool _locating = false;

  static const Map<DiscoverSort, String> _sorts = <DiscoverSort, String>{
    DiscoverSort.recommended: 'Recommended',
    DiscoverSort.nearest: 'Nearest',
    DiscoverSort.price: 'Price',
    DiscoverSort.rating: 'Top rated',
  };

  /// The paid card sits third.
  static const int _adIndex = 2;

  Future<void> _pickSort(DiscoverSort s) async {
    if (_locating) return;
    if (s == DiscoverSort.nearest && ref.read(sharedPositionProvider) == null) {
      setState(() => _locating = true);
      final problem = await ref.read(sharedPositionProvider.notifier).find();
      if (!mounted) return;
      setState(() => _locating = false);
      if (problem != null) return Toast.show(context, problem, kind: ToastKind.error);
    }
    setState(() => _sort = s);
  }

  Future<void> _openFilters() async {
    final result = await BottomSheetX.show<ExperienceQuery>(
      context,
      title: 'Filters',
      fullHeight: true,
      builder: (_) => FiltersSheet(initial: _filters, showCount: false),
    );
    if (result != null && mounted) setState(() => _filters = result);
  }

  Widget _header(City? city) {
    final name = ref.watch(meProvider).value?.profile.fullName.firstName ?? '';
    final quest = widget.questId == null ? null : ref.watch(questProvider(widget.questId!)).value;
    final (String over, String title, String highlight, String line) = switch (widget.rail) {
      DiscoverRail.forYou => (
        'PICKED FOR YOU',
        name.isEmpty ? 'Picked for you' : 'For you, $name',
        name.isEmpty ? 'you' : name,
        ref.watch(sharedPositionProvider) == null
            ? 'Ranked by your interests and what’s open soon.'
            : 'Ranked by your interests, distance and what’s open soon.',
      ),
      DiscoverRail.nearWeekend => ('OPEN SEATS', 'Near you this weekend', 'weekend', 'Friday evening to Sunday night.'),
      DiscoverRail.trending => ('MOST BOOKED', 'Popular in ${city?.name ?? 'your city'}', 'Popular', 'What people booked in the last 30 days.'),
      DiscoverRail.quest => (
        'YOUR QUEST',
        quest?.quest.name ?? 'Your quest',
        (quest?.quest.name ?? 'Your quest').split(' ').last,
        quest == null ? 'Each of these counts toward it.' : '${quest.done} of ${quest.target} done. Each of these counts toward it.',
      ),
    };
    return Padding(
      padding: AppSpacing.pageInsets,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(over, style: AppText.overline),
          HighlightText(title, highlight: highlight),
          const SizedBox(height: AppSpacing.sm),
          Text(line, style: AppText.smallMuted),
          if (widget.rail == DiscoverRail.quest && widget.questId != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: AppButton.secondary(label: 'Quest and reward', expand: false, onPressed: () => context.push(Routes.quest(widget.questId!))),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(currentCityProvider).value;
    final request = city == null
        ? null
        : DiscoverRequest(
            rail: widget.rail,
            cityId: city.id,
            questId: widget.questId,
            filters: _filters,
            sort: _sort,
            position: ref.watch(sharedPositionProvider),
          );
    final list = request == null ? const AsyncLoading<DiscoverList>() : ref.watch(discoverListProvider(request));
    final filters = _filters.activeFilterCount;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.explore),
      topBar: TopBar(
        actions: <Widget>[AppIconButton(icon: Icons.search_rounded, label: 'Search', filled: true, onPressed: () => context.push(Routes.search()))],
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(child: _header(city)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(
            child: ChipRow(
              children: <Widget>[
                for (final e in _sorts.entries) AppChip(label: e.value, selected: _sort == e.key, onTap: () => _pickSort(e.key)),
                AppChip(label: filters == 0 ? 'Filters' : 'Filters · $filters', icon: Icons.tune_rounded, selected: filters > 0, onTap: _openFilters),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          if (list.value case final l? when l.items.isNotEmpty && !list.isLoading)
            _list(l, request!)
          else
            SliverToBoxAdapter(
              child: AsyncView<DiscoverList>(
                value: list,
                onRetry: () => request == null ? ref.invalidate(currentCityProvider) : ref.invalidate(discoverListProvider(request)),
                skeleton: const SkeletonList(count: 4),
                builder: (context, _) => EmptyState(
                  icon: Icons.search_off_rounded,
                  title: filters > 0 ? 'No matches' : 'Nothing open right now',
                  message: filters > 0 ? 'Try removing a filter or two.' : 'New dates are added every day. See everything in the city instead.',
                  actionLabel: filters > 0 ? 'Clear filters' : 'Browse all',
                  onAction: filters > 0 ? () => setState(() => _filters = const ExperienceQuery()) : () => context.push(Routes.search()),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: NavClearance()),
        ],
      ),
    );
  }

  Widget _list(DiscoverList l, DiscoverRequest request) {
    final ad = l.sponsored;
    final adAt = ad == null ? -1 : (l.items.length < _adIndex ? l.items.length : _adIndex);
    final cards = l.items.length + (ad == null ? 0 : 1);
    return SliverPadding(
      padding: AppSpacing.pageInsets,
      sliver: SliverList.builder(
        itemCount: cards + 1,
        itemBuilder: (context, i) {
          if (i == cards) {
            return _Footer(list: l, onMore: () => ref.read(discoverListProvider(request).notifier).loadMore());
          }
          final tile = i == adAt
              ? DiscoverTile(key: ValueKey<String>('ad:${ad!.placementId}'), item: ad.item, sponsoredLabel: ad.label)
              : DiscoverTile(item: l.items[ad != null && i > adAt ? i - 1 : i]);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ContentWidth(child: tile),
          );
        },
      ),
    );
  }
}

/// Coming into view loads the next page; a failed page waits for a tap.
class _Footer extends StatefulWidget {
  const _Footer({required this.list, required this.onMore});

  final DiscoverList list;
  final VoidCallback onMore;

  @override
  State<_Footer> createState() => _FooterState();
}

class _FooterState extends State<_Footer> {
  void _request() {
    if (widget.list.nextCursor == null || widget.list.failed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? widget.onMore() : null);
  }

  @override
  void initState() {
    super.initState();
    _request();
  }

  @override
  void didUpdateWidget(_Footer old) {
    super.didUpdateWidget(old);
    if (!identical(old.list, widget.list)) _request();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.list;
    if (l.nextCursor == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Text('That’s everything for now', style: AppText.smallMuted, textAlign: TextAlign.center),
      );
    }
    if (l.failed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          children: <Widget>[
            const Text('Couldn’t load more', style: AppText.smallMuted),
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(label: 'Try again', expand: false, onPressed: widget.onMore),
          ],
        ),
      );
    }
    return const Column(
      children: <Widget>[
        Skeleton(
          child: SkeletonBox(height: DiscoverTile.photo + AppSpacing.xl, radius: AppRadii.card),
        ),
        SizedBox(height: AppSpacing.md),
        Text('Loading more', style: AppText.smallMuted),
      ],
    );
  }
}
