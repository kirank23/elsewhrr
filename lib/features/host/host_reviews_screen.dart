import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// What guests say about the host's listings, with one public reply each.
class HostReviewsScreen extends ConsumerStatefulWidget {
  const HostReviewsScreen({super.key});

  @override
  ConsumerState<HostReviewsScreen> createState() => _HostReviewsScreenState();
}

class _HostReviewsScreenState extends ConsumerState<HostReviewsScreen> {
  static const int _pageSize = 10;
  int _shown = _pageSize;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      nav: const HostNav(),
      topBar: TopBar(kicker: ref.watch(myHostProvider).value?.displayName, title: 'What guests say', fallbackRoute: Routes.host),
      body: AsyncView<HostReviewsVm>(
        value: ref.watch(hostReviewsProvider),
        onRetry: () => ref.invalidate(hostReviewsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (v) => v.reviews.isEmpty,
        empty: const EmptyState(icon: Icons.reviews_outlined, title: 'No reviews yet', message: 'Guests can review a session once they’ve been checked in.'),
        builder: (context, v) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: <Widget>[
                  _Summary(vm: v),
                  if (v.reviews.length < v.count) Text('The bars show your latest ${v.reviews.length} reviews.', style: AppText.caption),
                  for (final r in v.reviews.take(_shown)) _ReviewCard(key: ValueKey<String>(r.vm.review.id), item: r),
                  if (v.reviews.length > _shown) AppButton.secondary(label: 'Show more reviews', onPressed: () => setState(() => _shown += _pageSize)),
                  const Text(
                    'One public reply per review, which you can change for 48 hours. Stay kind and never share a guest’s personal details. '
                    'You can’t remove reviews, but you can report ones that break our rules.',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.vm});

  final HostReviewsVm vm;

  @override
  Widget build(BuildContext context) {
    final total = vm.reviews.length;
    return AppCard(
      pop: true,
      child: LayoutBuilder(
        builder: (context, c) {
          // The bars go under the average when large text leaves no room.
          final wide = c.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 240;
          final average = MergeSemantics(
            child: Column(
              children: <Widget>[
                Text(vm.average.toStringAsFixed(1), style: AppText.display),
                Text('${vm.count} reviews', style: AppText.caption),
              ],
            ),
          );
          final bars = Column(
            spacing: AppSpacing.xs,
            children: <Widget>[
              for (final MapEntry(key: stars, value: n) in vm.distribution.entries)
                MergeSemantics(
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: MediaQuery.textScalerOf(context).scale(14),
                        child: Text('$stars', style: AppText.caption),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadii.pillR,
                          child: LinearProgressIndicator(
                            value: n / total,
                            minHeight: 8,
                            color: AppColors.ink,
                            backgroundColor: AppColors.divider,
                            semanticsLabel: '$stars stars',
                          ),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.textScalerOf(context).scale(38),
                        child: Text('${(n * 100 / total).round()}%', style: AppText.caption, textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                ),
            ],
          );
          return wide
              ? Row(
                  children: <Widget>[
                    average,
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: bars),
                  ],
                )
              : Column(
                  children: <Widget>[
                    average,
                    const SizedBox(height: AppSpacing.md),
                    bars,
                  ],
                );
        },
      ),
    );
  }
}

class _ReviewCard extends ConsumerStatefulWidget {
  const _ReviewCard({super.key, required this.item});

  final HostReviewVm item;

  @override
  ConsumerState<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<_ReviewCard> {
  late final _c = TextEditingController(text: widget.item.vm.review.hostReply);
  bool _editing = false;
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final first = widget.item.vm.review.hostReply == null;
    setState(() => _busy = true);
    final r = await ref.read(reviewRepositoryProvider).reply(widget.item.vm.review.id, _c.text);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) {
      setState(() => _editing = false);
      Toast.show(context, first ? 'Reply posted' : 'Reply updated', kind: ToastKind.success);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.item.vm;
    final r = vm.review;
    final now = ref.watch(clockProvider).now();
    final name = r.showName ? vm.authorName.split(' ').first : 'A guest';
    final reply = r.hostReply;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Avatar(name: name, url: r.showName ? vm.authorAvatar : null),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: <Widget>[
                        Text(name, style: AppText.title),
                        Text(timeAgo(r.createdAt, now), style: AppText.caption),
                      ],
                    ),
                    RatingStars(rating: r.rating.toDouble()),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (r.body != null && r.body!.isNotEmpty) Text('“${r.body}”', style: AppText.body),
          Text(widget.item.experienceTitle, style: AppText.caption),
          if (_editing) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Reply to $name',
              controller: _c,
              minLines: 2,
              maxLines: 5,
              maxLength: 1000,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              children: <Widget>[
                AppButton.ghost(label: 'Cancel', size: AppButtonSize.small, onPressed: () => setState(() => _editing = false)),
                AppButton(
                  label: reply == null ? 'Post reply' : 'Save',
                  variant: AppButtonVariant.sun,
                  size: AppButtonSize.small,
                  expand: false,
                  loading: _busy,
                  onPressed: _busy ? null : _post,
                ),
              ],
            ),
          ] else if (reply != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.bg, borderRadius: AppRadii.mdR),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('You replied · ${timeAgo(r.hostRepliedAt ?? r.updatedAt, now)}', style: AppText.caption.copyWith(fontWeight: FontWeight.w800)),
                  Text(reply, style: AppText.small),
                  if (widget.item.canEditReply)
                    AppButton.ghost(
                      label: 'Edit',
                      size: AppButtonSize.small,
                      onPressed: () => setState(() {
                        _c.text = reply;
                        _editing = true;
                      }),
                    ),
                ],
              ),
            ),
          ] else
            Wrap(
              children: <Widget>[
                AppButton.ghost(label: 'Reply', size: AppButtonSize.small, onPressed: () => setState(() => _editing = true)),
                AppButton.ghost(
                  label: 'Report this review',
                  size: AppButtonSize.small,
                  onPressed: () => context.push(Routes.report(ReportTarget.review, r.id)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
