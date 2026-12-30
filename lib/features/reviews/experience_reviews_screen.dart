import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import '../discover/experience_details_screen.dart' show ReviewTile;

class ExperienceReviewsScreen extends ConsumerStatefulWidget {
  const ExperienceReviewsScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ExperienceReviewsScreen> createState() => _ExperienceReviewsScreenState();
}

class _ExperienceReviewsScreenState extends ConsumerState<ExperienceReviewsScreen> {
  ReviewFilter _filter = ReviewFilter.all;

  static const Map<ReviewFilter, String> _labels = <ReviewFilter, String>{
    ReviewFilter.all: 'All',
    ReviewFilter.withPhotos: 'With photos',
    ReviewFilter.fiveStar: '5 stars',
    ReviewFilter.critical: 'Critical',
    ReviewFilter.hostReplied: 'Host replied',
  };

  Future<void> _helpful(String id, (String, ReviewFilter) key) async {
    if (!await requireSignIn(context, ref, SignInReason.account)) return;
    final r = await ref.read(reviewRepositoryProvider).toggleHelpful(id);
    if (!mounted) return;
    r.fold((_) => ref.invalidate(experienceReviewsProvider(key)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _report(String id) async {
    if (!await requireSignIn(context, ref, SignInReason.account) || !mounted) return;
    await context.push(Routes.report(ReportTarget.review, id));
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(experienceDetailProvider(widget.slug));
    final myId = ref.watch(sessionProvider).value?.userId;
    final id = detail.value?.experience.id;
    final bookable = detail.value?.slots.any((s) => s.slot.status == SlotStatus.open || s.slot.status == SlotStatus.full) ?? false;
    final key = (id ?? '', _filter);
    final reviews = id == null ? null : ref.watch(experienceReviewsProvider(key));
    return AppScaffold(
      topBar: TopBar(title: 'Reviews', subtitle: detail.value?.experience.title, fallbackRoute: Routes.experience(widget.slug)),
      bottomBar: !bookable
          ? null
          : StickyBar(
              child: ContentWidth(
                child: AppButton(label: 'Check dates', variant: AppButtonVariant.sun, tall: true, onPressed: () => context.push(Routes.pickDate(widget.slug))),
              ),
            ),
      body: id == null
          ? AsyncView<ExperienceDetailVm?>(
              value: detail,
              onRetry: () => ref.invalidate(experienceDetailProvider(widget.slug)),
              skeleton: const SkeletonList(count: 4),
              isEmpty: (v) => v == null,
              empty: const EmptyState(icon: Icons.search_off_rounded, title: 'Experience not found', message: 'It may have been removed.'),
              builder: (_, _) => const SizedBox.shrink(),
            )
          : AsyncView<ExperienceReviewsVm>(
              value: reviews!,
              onRetry: () => ref.invalidate(experienceReviewsProvider(key)),
              skeleton: const SkeletonList(count: 4),
              builder: (context, vm) {
                // Bars that don't add up to the total would contradict it.
                final counted = vm.distribution.values.fold<int>(0, (a, b) => a + b);
                final showBars = counted > 0 && counted == vm.totalCount;
                final maxCount = vm.distribution.values.fold<int>(0, (a, b) => a > b ? a : b);
                final tags = vm.tagCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                return ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
                  children: <Widget>[
                    ContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AppCard(
                            pop: true,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Column(
                                  children: <Widget>[
                                    Text(vm.average.toStringAsFixed(1), style: AppText.display),
                                    RatingStars(rating: vm.average, size: 14),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text('${vm.totalCount} reviews', style: AppText.caption),
                                  ],
                                ),
                                const SizedBox(width: AppSpacing.xl),
                                if (!showBars)
                                  Expanded(
                                    child: Text(
                                      counted == 0
                                          ? 'No written reviews yet.'
                                          : 'This covers every guest who rated. The latest ${counted == 1 ? 'review is' : '$counted reviews are'} below.',
                                      style: AppText.smallMuted,
                                    ),
                                  )
                                else
                                  Expanded(
                                    child: Column(
                                      children: <Widget>[
                                        for (var s = 5; s >= 1; s--)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 3),
                                            child: Row(
                                              children: <Widget>[
                                                SizedBox(width: 14, child: Text('$s', style: AppText.caption)),
                                                const SizedBox(width: AppSpacing.xs),
                                                Expanded(
                                                  child: ProgressBar(
                                                    value: maxCount == 0 ? 0 : (vm.distribution[s] ?? 0) / maxCount,
                                                    semanticLabel: '$s stars: ${vm.distribution[s] ?? 0} reviews',
                                                  ),
                                                ),
                                                const SizedBox(width: AppSpacing.sm),
                                                SizedBox(
                                                  width: 28,
                                                  child: Text('${vm.distribution[s] ?? 0}', style: AppText.caption, textAlign: TextAlign.end),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (tags.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.lg),
                            const Text('Guests mention', style: AppText.title),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: <Widget>[for (final t in tags.take(8)) StatusPill(label: '${t.key} · ${t.value}', color: AppColors.sky)],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          const InfoNote('Only guests who checked in can leave a review.', icon: Icons.verified_rounded),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ),
                    ),
                    ChipRow(
                      padding: EdgeInsets.zero,
                      children: <Widget>[
                        for (final f in ReviewFilter.values) AppChip(label: _labels[f]!, selected: _filter == f, onTap: () => setState(() => _filter = f)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (vm.reviews.isEmpty)
                      EmptyState(
                        compact: true,
                        icon: Icons.reviews_outlined,
                        title: 'No reviews match',
                        message: 'Try another filter.',
                        actionLabel: 'Show all',
                        onAction: () => setState(() => _filter = ReviewFilter.all),
                      ),
                    ShowMore<ReviewVm>(
                      items: vm.reviews,
                      resetKey: _filter,
                      builder: (context, shown) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final (i, r) in shown.indexed)
                            StaggerIn(
                              index: i,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                child: ContentWidth(
                                  child: ReviewTile(
                                    vm: r,
                                    actions: r.review.userId == myId
                                        ? null
                                        : Padding(
                                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                                            child: Wrap(
                                              alignment: WrapAlignment.spaceBetween,
                                              children: <Widget>[
                                                AppButton.ghost(
                                                  label: r.review.helpfulCount > 0 ? 'Helpful · ${r.review.helpfulCount}' : 'Helpful',
                                                  icon: r.votedHelpful ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                                                  onPressed: () => _helpful(r.review.id, key),
                                                ),
                                                AppButton.ghost(label: 'Report', onPressed: () => _report(r.review.id)),
                                              ],
                                            ),
                                          ),
                                  ),
                                ),
                              ),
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
