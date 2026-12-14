import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'review_form.dart';

class WriteReviewScreen extends ConsumerWidget {
  const WriteReviewScreen({super.key, required this.code});

  final String code;

  Future<void> _submit(BuildContext context, WidgetRef ref, BookingDetailVm vm, ReviewDraft d) async {
    final r = await ref
        .read(reviewRepositoryProvider)
        .submit(bookingId: vm.booking.id, rating: d.rating, tags: d.tags, body: d.body, photoUrls: d.photos, showName: d.showName);
    if (!context.mounted) return;
    r.fold((xp) {
      Toast.show(context, xp > 0 ? 'Thanks for reviewing! +$xp XP' : 'Thanks for reviewing!', kind: ToastKind.success);
      context.go(Routes.myReviews);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(code));
    return AppScaffold(
      topBar: const TopBar(title: 'Write a review', fallbackRoute: Routes.trips),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(code)),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (v) => v == null,
        empty: const EmptyState(icon: Icons.search_off_rounded, title: 'Booking not found', message: 'Check the code and try again.'),
        builder: (context, vm) {
          final v = vm!;
          if (v.hasReview) {
            return EmptyState(
              icon: Icons.rate_review_rounded,
              title: 'You’ve reviewed this one',
              message: 'You can edit it for 30 days from My reviews.',
              actionLabel: 'My reviews',
              onAction: () => context.go(Routes.myReviews),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      child: Row(
                        children: <Widget>[
                          ExperienceImage(
                            url: v.coverImage,
                            categoryId: v.experience.categoryId,
                            alt: v.experience.title,
                            width: 64,
                            height: 64,
                            borderRadius: AppRadii.smR,
                            cacheWidth: 200,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(v.experience.title, style: AppText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                                Text('${v.slot.startsAt.dayTime} · hosted by ${v.host.displayName}', style: AppText.caption),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const AppCard(
                      color: AppColors.sunLight,
                      shadow: false,
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.bolt_rounded),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text('Earn +30 XP for your review. Your words help hosts and future guests.', style: AppText.small)),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ReviewForm(submitLabel: 'Post review', onSubmit: (d) => _submit(context, ref, v, d)),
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
