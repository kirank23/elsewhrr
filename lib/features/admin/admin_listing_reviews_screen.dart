import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../core/paging.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_date_filter.dart';
import 'admin_page.dart';

/// Listings waiting for review (oldest first) and every past decision, with
/// search, dates and pages. Side by side where there's room.
class AdminListingReviewsScreen extends ConsumerStatefulWidget {
  const AdminListingReviewsScreen({super.key});

  static String waiting(Duration d) => d.inHours >= 1 ? '${d.inHours} h waiting' : '${d.inMinutes} min waiting';

  static String kind(String k) => switch (k) {
    'new' => 'New',
    'big_edit' => 'Big edit',
    'small_edit' => 'Small edit',
    _ => k,
  };

  static (String, Color) decision(ListingReviewStatus s) => switch (s) {
    ListingReviewStatus.pending => ('Pending', AppColors.skyLight),
    ListingReviewStatus.approved => ('Approved', AppColors.greenLight),
    ListingReviewStatus.changesRequested => ('Changes requested', AppColors.sunLight),
    ListingReviewStatus.rejected => ('Rejected', AppColors.dangerLight),
  };

  @override
  ConsumerState<AdminListingReviewsScreen> createState() => _AdminListingReviewsScreenState();
}

class _AdminListingReviewsScreenState extends ConsumerState<AdminListingReviewsScreen> {
  ListingQueueFilter _filter = ListingQueueFilter.all;
  bool _decided = false;
  final _search = TextEditingController();
  Timer? _debounce;
  String _text = '';
  DateFilter _dates = DateFilter.any;
  int _page = 0;
  Paged<ListingReviewVm>? _last;

  /// A changed filter starts again from the first page.
  void _set(VoidCallback change) => setState(() {
    change();
    _page = 0;
  });

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => mounted ? _set(() => _text = v.trim()) : null);
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    _set(() {
      _text = '';
      _dates = DateFilter.any;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ListingReviewQuery(
      filter: _decided ? ListingQueueFilter.all : _filter,
      decided: _decided,
      text: _text,
      from: _dates.from,
      to: _dates.to,
      page: _page,
    );
    final queue = ref.watch(listingReviewsProvider(query));
    final page = _last = queue.value ?? _last;
    final searching = _text.isNotEmpty || _dates.span != DateSpan.any;
    return AdminPage(
      title: 'Listing reviews',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: ContentWidth(
              maxWidth: 1200,
              child: SearchField(controller: _search, hint: 'Listing or host', onChanged: _onSearch),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ChipRow(
            children: <Widget>[
              for (final (f, label) in <(ListingQueueFilter, String)>[
                (ListingQueueFilter.all, 'All pending'),
                (ListingQueueFilter.newListing, 'New listings'),
                (ListingQueueFilter.bigEdit, 'Big edits'),
                (ListingQueueFilter.spotCheck, 'Spot checks'),
              ])
                AppChip(
                  label: label,
                  selected: !_decided && _filter == f,
                  onTap: () => _set(() {
                    _decided = false;
                    _filter = f;
                  }),
                ),
              AppChip(label: 'Decided', selected: _decided, onTap: () => _set(() => _decided = true)),
            ],
          ),
          AdminDateChips(
            value: _dates,
            spans: const <DateSpan>[DateSpan.any, DateSpan.today, DateSpan.last30, DateSpan.month, DateSpan.year, DateSpan.custom],
            future: false,
            onChanged: (d) => _set(() => _dates = d),
          ),
          Expanded(
            child: AsyncView<Paged<ListingReviewVm>>(
              value: queue.isLoading && page != null ? AsyncValue<Paged<ListingReviewVm>>.data(page) : queue,
              onRetry: () => ref.invalidate(listingReviewsProvider(query)),
              skeleton: const SkeletonList(count: 5),
              isEmpty: (l) => l.total == 0,
              empty: EmptyState(
                icon: Icons.task_alt_rounded,
                title: searching ? 'No matches' : (_decided ? 'No decisions yet' : 'Queue is clear'),
                message: searching
                    ? 'No listings fit this search and these dates.'
                    : (_decided ? 'Approved and rejected listings appear here.' : 'Nothing waiting for review. Nice.'),
                actionLabel: searching ? 'Clear filters' : null,
                onAction: _clear,
              ),
              builder: (context, list) => AdminBody(
                key: ValueKey<ListingReviewQuery>(query),
                children: <Widget>[
                  Text('${Money.groupIndian(list.total)} ${list.total == 1 ? 'listing' : 'listings'}', style: AppText.caption),
                  const SizedBox(height: AppSpacing.sm),
                  AdminGrid(
                    minTileWidth: 420,
                    children: <Widget>[
                      for (final r in list.items)
                        AdminRow(
                          leading: ExperienceImage(
                            url: r.experience.id,
                            categoryId: r.experience.categoryId,
                            alt: r.experience.title,
                            width: 56,
                            height: 56,
                            borderRadius: AppRadii.smR,
                            cacheWidth: 160,
                          ),
                          title: r.experience.title,
                          subtitle:
                              '${r.hostName} · ${AdminListingReviewsScreen.kind(r.changeKind)}${_decided ? '' : ' · ${AdminListingReviewsScreen.waiting(r.waiting)}'}',
                          pills: <Widget>[
                            if (_decided)
                              StatusPill(
                                label: AdminListingReviewsScreen.decision(r.review.status).$1,
                                color: AdminListingReviewsScreen.decision(r.review.status).$2,
                              ),
                            if (r.review.aiFlags.isNotEmpty) StatusPill(label: '${r.review.aiFlags.length} AI flags', color: AppColors.dangerLight),
                            if (!_decided && r.waiting.inHours >= 12) const StatusPill(label: 'Over SLA', color: AppColors.sunLight),
                          ],
                          onTap: () => context.push(Routes.adminListingReview(r.review.id)),
                        ),
                    ],
                  ),
                  Pager(page: list, onPage: (p) => setState(() => _page = p)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
