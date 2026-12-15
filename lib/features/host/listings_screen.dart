import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Host's listings with status pills, upcoming slots and quick links.
class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});

  static Color statusColor(ExperienceStatus s) => switch (s) {
    ExperienceStatus.live => AppColors.successLight,
    ExperienceStatus.inReview => AppColors.skyLight,
    ExperienceStatus.changesRequested => AppColors.sunLight,
    ExperienceStatus.rejected => AppColors.dangerLight,
    _ => AppColors.line,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(hostListingsProvider);
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: 'Listings',
        showBack: false,
        actions: <Widget>[AppIconButton(icon: Icons.add_rounded, label: 'New listing', onPressed: () => context.push(Routes.newListing))],
      ),
      body: AsyncView<List<ListingVm>>(
        value: listings,
        onRetry: () => ref.invalidate(hostListingsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.add_business_outlined,
          title: 'No listings yet',
          message: 'Write rough notes and our AI listing writer turns them into a listing.',
          actionLabel: 'Create your first listing',
          onAction: () => context.push(Routes.newListing),
        ),
        builder: (context, list) {
          final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
          final tiles = <Widget>[
            for (final (i, l) in list.indexed)
              StaggerIn(
                index: i,
                child: _ListingCard(vm: l),
              ),
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                maxWidth: wide ? 1100 : AppSizes.maxContentWidth,
                child: wide
                    ? Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: <Widget>[for (final t in tiles) SizedBox(width: 520, child: t)],
                      )
                    : Column(
                        children: <Widget>[
                          for (final t in tiles)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.md),
                              child: t,
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.vm});

  final ListingVm vm;

  @override
  Widget build(BuildContext context) {
    final e = vm.experience;
    final canSchedule = e.status == ExperienceStatus.live || e.status == ExperienceStatus.paused;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          InkWell(
            onTap: () => context.push(Routes.editListing(e.id)),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ExperienceImage(
                    url: vm.coverImage,
                    categoryId: e.categoryId,
                    alt: e.title,
                    width: 84,
                    height: 84,
                    borderRadius: AppRadii.smR,
                    cacheWidth: 260,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        StatusPill(label: vm.statusLabel, color: ListingsScreen.statusColor(e.status)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(e.title, style: AppText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                        Text(
                          '${Money.format(e.pricePaise)} · ${e.ratingCount > 0 ? '${e.ratingAvg.toStringAsFixed(1)} ★ (${e.ratingCount})' : 'No reviews yet'}',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (e.status == ExperienceStatus.changesRequested && (vm.pendingReview?.requestedChanges.isNotEmpty ?? false))
            Container(
              margin: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.sunLight, borderRadius: AppRadii.smR),
              child: Text(
                'Our team asked: ${vm.pendingReview!.requestedChanges.map((c) => c['note'] ?? c['label'] ?? '').where((t) => '$t'.isNotEmpty).join(' · ')}',
                style: AppText.small,
              ),
            ),
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.xs),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                Text(
                  canSchedule ? '${vm.upcomingSlots} upcoming · ${vm.seatsBookedNext7Days} seats booked this week' : 'Not taking bookings',
                  style: AppText.caption,
                ),
                Wrap(
                  children: <Widget>[
                    if (canSchedule)
                      AppButton.ghost(
                        label: 'Calendar',
                        icon: Icons.calendar_month_rounded,
                        size: AppButtonSize.small,
                        onPressed: () => context.push(Routes.calendar(e.id)),
                      ),
                    AppButton.ghost(label: 'Edit', size: AppButtonSize.small, onPressed: () => context.push(Routes.editListing(e.id))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
