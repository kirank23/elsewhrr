import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Listing review queue (oldest first) with filters, plus recent decisions.
class AdminListingReviewsScreen extends ConsumerStatefulWidget {
  const AdminListingReviewsScreen({super.key});

  static String waiting(Duration d) => d.inHours >= 1 ? '${d.inHours} h waiting' : '${d.inMinutes} min waiting';

  static (String, Color) decision(ListingReviewStatus s) => switch (s) {
    ListingReviewStatus.pending => ('Pending', AppColors.skyLight),
    ListingReviewStatus.approved => ('Approved', AppColors.successLight),
    ListingReviewStatus.changesRequested => ('Changes requested', AppColors.sunLight),
    ListingReviewStatus.rejected => ('Rejected', AppColors.dangerLight),
  };

  @override
  ConsumerState<AdminListingReviewsScreen> createState() => _AdminListingReviewsScreenState();
}

class _AdminListingReviewsScreenState extends ConsumerState<AdminListingReviewsScreen> {
  ListingQueueFilter _filter = ListingQueueFilter.all;
  bool _decided = false;

  @override
  Widget build(BuildContext context) {
    final queue = _decided ? ref.watch(listingDecidedProvider) : ref.watch(listingQueueProvider(_filter));
    return AdminPage(
      title: 'Listing reviews',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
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
                  onTap: () => setState(() {
                    _decided = false;
                    _filter = f;
                  }),
                ),
              AppChip(label: 'Decided', selected: _decided, onTap: () => setState(() => _decided = true)),
            ],
          ),
          Expanded(
            child: AsyncView<List<ListingReviewVm>>(
              value: queue,
              onRetry: () => ref.invalidate(listingQueueProvider(_filter)),
              skeleton: const SkeletonList(count: 5),
              isEmpty: (l) => l.isEmpty,
              empty: EmptyState(
                icon: Icons.task_alt_rounded,
                title: _decided ? 'No decisions yet' : 'Queue is clear',
                message: _decided ? 'Approved and rejected listings appear here.' : 'Nothing waiting for review. Nice.',
              ),
              builder: (context, list) => AdminBody(
                children: <Widget>[
                  for (final r in list)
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
                      subtitle: '${r.hostName} · ${r.changeKind}${_decided ? '' : ' · ${AdminListingReviewsScreen.waiting(r.waiting)}'}',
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
            ),
          ),
        ],
      ),
    );
  }
}
