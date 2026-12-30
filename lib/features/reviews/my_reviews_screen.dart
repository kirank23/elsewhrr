import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/responsive.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import '../discover/experience_details_screen.dart' show ReviewTile;
import 'review_form.dart';

/// To write (completed trips without a review) and Written (editable 30 days).
class MyReviewsScreen extends ConsumerStatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  ConsumerState<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends ConsumerState<MyReviewsScreen> {
  bool _written = false;

  Future<void> _edit(MyReviewVm vm) async {
    final r = vm.review;
    await BottomSheetX.show<void>(
      context,
      title: 'Edit review',
      builder: (ctx) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
        child: SafeArea(
          top: false,
          child: ReviewForm(
            allowPhotos: false,
            initial: ReviewDraft(rating: r.rating, tags: r.tags, body: r.body ?? '', photos: r.photoUrls, showName: r.showName),
            submitLabel: 'Save changes',
            onSubmit: (d) async {
              final res = await ref.read(reviewRepositoryProvider).edit(r.id, rating: d.rating, tags: d.tags, body: d.body, showName: d.showName);
              if (!ctx.mounted) return;
              res.fold((_) {
                Navigator.of(ctx).pop();
                Toast.show(context, 'Review updated', kind: ToastKind.success);
              }, (f) => Toast.show(ctx, f.message, kind: ToastKind.error));
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final toWrite = ref.watch(reviewsToWriteProvider);
    final written = ref.watch(myWrittenReviewsProvider);
    final me = ref.watch(meProvider).value?.profile;
    final now = ref.watch(clockProvider).now();
    final pending = toWrite.value?.length ?? 0;
    return AppScaffold(
      topBar: const TopBar(title: 'My reviews', fallbackRoute: Routes.profile),
      body: Column(
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: ContentWidth(
              child: SegmentedTabs<bool>(
                selected: _written,
                onChanged: (v) => setState(() => _written = v),
                tabs: <(bool, String)>[(false, pending > 0 ? 'To write · $pending' : 'To write'), (true, 'Written')],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: _written
                ? AsyncView<List<MyReviewVm>>(
                    value: written,
                    onRetry: () => ref.invalidate(myWrittenReviewsProvider),
                    skeleton: const SkeletonList(count: 3),
                    isEmpty: (l) => l.isEmpty,
                    empty: const EmptyState(icon: Icons.rate_review_outlined, title: 'No reviews yet', message: 'Reviews you write show up here.'),
                    builder: (context, list) => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) {
                        final vm = list[i];
                        final editable = now.isBefore(vm.editableUntil);
                        return ContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              InkWell(
                                onTap: () => context.push(Routes.experience(vm.experience.slug)),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.xs, left: AppSpacing.xs),
                                  child: Text(vm.experience.title, style: AppText.title),
                                ),
                              ),
                              ReviewTile(
                                vm: ReviewVm(review: vm.review, authorName: me?.fullName ?? 'You', authorAvatar: me?.avatarUrl),
                                actions: Padding(
                                  padding: const EdgeInsets.only(top: AppSpacing.md),
                                  child: Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          editable ? 'Editable until ${vm.editableUntil.longDate}' : '${vm.review.helpfulCount} found this helpful',
                                          style: AppText.caption,
                                        ),
                                      ),
                                      if (editable) AppButton.secondary(label: 'Edit', expand: false, onPressed: () => _edit(vm)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                : AsyncView<List<ReviewToWriteVm>>(
                    value: toWrite,
                    onRetry: () => ref.invalidate(reviewsToWriteProvider),
                    skeleton: const SkeletonList(count: 3),
                    isEmpty: (l) => l.isEmpty,
                    empty: EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: 'All caught up',
                      message: 'After your next trip you can rate it here.',
                      actionLabel: 'Find an experience',
                      onAction: () => context.go(Routes.explore),
                    ),
                    builder: (context, list) => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) {
                        final vm = list[i];
                        return StaggerIn(
                          index: i,
                          child: ContentWidth(
                            child: AppCard(
                              pop: true,
                              onTap: () => context.push(Routes.writeReview(vm.booking.code)),
                              child: Row(
                                children: <Widget>[
                                  ExperienceImage(
                                    url: vm.coverImage,
                                    categoryId: vm.experience.categoryId,
                                    alt: vm.experience.title,
                                    width: 66,
                                    height: 66,
                                    borderRadius: AppRadii.smR,
                                    cacheWidth: 220,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          vm.experience.title,
                                          style: AppText.bodyStrong,
                                          maxLines: AppResponsive.lines(context, 2),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(vm.endedAt.dayMonth, style: AppText.caption),
                                        const SizedBox(height: AppSpacing.xs),
                                        StatusPill(label: 'Rate it${xpNote(ref, 30)}', icon: Icons.star_rounded, color: AppColors.sunLight),
                                      ],
                                    ),
                                  ),
                                  const AppIcon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
