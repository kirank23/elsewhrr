import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/result.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/commission/host_link.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';
import 'host_help.dart';

/// My listings: live, changes asked, in review, draft and paused, each with
/// what the host can do next.
class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});

  static (String, Color) status(Experience e) => switch (e.status) {
    ExperienceStatus.live => ('Live', AppColors.greenLight),
    ExperienceStatus.inReview => ('In review', AppColors.sunLight),
    ExperienceStatus.changesRequested => ('Changes asked', AppColors.dangerLight),
    ExperienceStatus.rejected => ('Not approved', AppColors.dangerLight),
    ExperienceStatus.draft => ('Draft', AppColors.divider),
    ExperienceStatus.paused => ('Paused', AppColors.divider),
    ExperienceStatus.archived => ('Archived', AppColors.divider),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(hostListingsProvider);
    return AppScaffold(
      nav: const HostNav(),
      topBar: TopBar(
        kicker: ref.watch(myHostProvider).value?.displayName,
        title: 'Your listings',
        fallbackRoute: Routes.host,
        actions: <Widget>[
          AppButton(label: 'New', icon: Icons.add_rounded, expand: false, onPressed: () => context.push(Routes.newListing)),
        ],
      ),
      body: AsyncView<List<ListingVm>>(
        value: listings,
        onRetry: () => ref.invalidate(hostListingsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.add_business_outlined,
          title: 'No listings yet',
          message: 'Four short steps. Our AI writer helps with the words.',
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
              if (list.any((l) => l.experience.status == ExperienceStatus.live)) const _LinkCard(),
              ContentWidth(
                maxWidth: wide ? 1100 : AppSizes.maxContentWidth,
                child: wide
                    ? Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: <Widget>[for (final t in tiles) SizedBox(width: 520, child: t)],
                      )
                    : Column(spacing: AppSpacing.md, children: tiles),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// What sharing your own link does, and what it has brought in.
class _LinkCard extends ConsumerWidget {
  const _LinkCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(hostLinkProvider).value;
    if (v == null || !v.on) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ContentWidth(
        child: AppCard(
          color: AppColors.sunLight,
          shadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text('Bring new guests, pay no commission', style: AppText.title),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'When someone new to Elsewhrr joins from your link and books with you within ${HostLink.lasts.inDays} days, you pay only the payment fee. It counts once per person.',
                style: AppText.small,
              ),
              if (v.bookings > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${v.bookings} ${v.bookings == 1 ? 'booking' : 'bookings'} so far · you saved ${Money.format(v.savedPaise)}',
                  style: AppText.bodyStrong,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingCard extends ConsumerStatefulWidget {
  const _ListingCard({required this.vm});

  final ListingVm vm;

  @override
  ConsumerState<_ListingCard> createState() => _ListingCardState();
}

class _ListingCardState extends ConsumerState<_ListingCard> {
  bool _busy = false;

  static const List<String> _steps = <String>['the basics', 'describe it', 'photos and details', 'price and rules'];

  Experience get e => widget.vm.experience;

  Future<void> _run(Future<AppResult<void>> Function(HostRepository) f, String done) async {
    setState(() => _busy = true);
    final r = await f(ref.read(hostRepositoryProvider));
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) => Toast.show(context, done, kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _share() async {
    try {
      await SharePlus.instance.share(ShareParams(text: 'Join me for ${e.title}: ${Routes.hostLink(e.slug)}', subject: e.title));
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t open sharing on this device.', kind: ToastKind.error);
    }
  }

  Future<void> _delete() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Delete this draft?',
      message: '“${e.title}” and its photos will be gone. You can’t undo this.',
      confirmLabel: 'Delete draft',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (ok && mounted) await _run((r) => r.deleteDraft(e.id), 'Draft deleted');
  }

  Future<void> _pause() async {
    final booked = widget.vm.upcomingSlots;
    final ok = await ConfirmDialog.show(
      context,
      title: 'Pause this listing?',
      message: booked == 0
          ? 'Guests won’t find it until you resume.'
          : 'Guests won’t find it or book it until you resume. Sessions guests have already booked still go ahead.',
      confirmLabel: 'Pause',
    );
    if (ok && mounted) await _run((r) => r.setPaused(e.id, paused: true), 'Paused');
  }

  String _line() {
    final vm = widget.vm;
    return switch (e.status) {
      ExperienceStatus.live => <String>[
        if (e.ratingCount > 0) '${e.ratingAvg.toStringAsFixed(1)} stars · ${e.ratingCount} reviews' else 'No reviews yet',
        vm.nextSlotAt == null ? 'no dates yet' : 'next ${vm.nextSlotAt!.dayMonth}',
      ].join(' · '),
      ExperienceStatus.inReview => vm.submittedAt == null ? 'Usually 1 to 2 days' : 'Submitted ${vm.submittedAt!.dayMonth} · usually 1 to 2 days',
      ExperienceStatus.changesRequested => vm.reviewedAt == null ? 'Reviewed by the Elsewhrr team' : 'Reviewed ${vm.reviewedAt!.dayMonth} by the Elsewhrr team',
      ExperienceStatus.draft => 'Step ${e.draftStep} of ${ListingDraft.steps} · ${_steps[e.draftStep - 1]}',
      ExperienceStatus.paused => 'Paused ${e.updatedAt.dayMonth} · hidden from search, no new bookings',
      ExperienceStatus.rejected => 'See our community rules, or ask us why',
      ExperienceStatus.archived => 'No longer bookable',
    };
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final (label, color) = ListingsScreen.status(e);
    final asked = vm.pendingReview?.status == ListingReviewStatus.changesRequested
        ? vm.pendingReview!.requestedChanges.map((c) => '${c['note'] ?? c['label'] ?? ''}').where((t) => t.isNotEmpty).join(' ')
        : '';
    Widget main(String label, VoidCallback onTap) => AppButton(label: label, expand: false, onPressed: _busy ? null : onTap);
    Widget other(String label, VoidCallback onTap) =>
        AppButton.secondary(label: label, expand: false, onPressed: _busy ? null : onTap);
    void edit([int? step]) => context.push(Routes.editListing(e.id, step: step));
    void ask() => chatWithHostTeam(context, ref, 'Listing: ${e.title}');
    final note = e.status == ExperienceStatus.live && asked.isEmpty
        ? 'Bigger edits are checked first. The current version stays live until they’re approved.'
        : e.status == ExperienceStatus.inReview && e.liveVersionId != null
        ? 'Guests still see and book the current version.'
        : null;
    return AppCard(
      border: asked.isEmpty ? null : Border.all(width: AppSizes.outline),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExperienceImage(url: vm.coverImage, categoryId: e.categoryId, alt: e.title, width: 56, height: 56, borderRadius: AppRadii.mdR, cacheWidth: 200),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(e.title, style: AppText.cardTitle),
                        StatusPill(label: label, color: color),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(_line(), style: AppText.caption),
                  ],
                ),
              ),
            ],
          ),
          if (note != null) ...<Widget>[const SizedBox(height: AppSpacing.sm), Text(note, style: AppText.caption)],
          if (asked.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.sunLight, borderRadius: AppRadii.smR),
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    const TextSpan(
                      text: 'From our team: ',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: asked),
                  ],
                ),
                style: AppText.small,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: switch (e.status) {
              _ when asked.isNotEmpty => <Widget>[main('Fix it now', edit), other('Ask a question', ask)],
              ExperienceStatus.live => <Widget>[
                if (ref.watch(hostLinkProvider).value?.on ?? false) main('Share my link', _share),
                other('Edit', () => edit(1)),
                other('Dates', () => context.push(Routes.calendar(e.id))),
                other('Pause', _pause),
              ],
              ExperienceStatus.inReview => <Widget>[
                if (e.liveVersionId != null) other('Dates', () => context.push(Routes.calendar(e.id))),
                other('See what you sent', () => edit(1)),
              ],
              ExperienceStatus.draft || ExperienceStatus.changesRequested => <Widget>[main('Continue', edit), other('Delete draft', _delete)],
              ExperienceStatus.paused => <Widget>[
                main('Resume', () => _run((r) => r.setPaused(e.id, paused: false), 'Live again')),
                other('Dates', () => context.push(Routes.calendar(e.id))),
              ],
              ExperienceStatus.rejected || ExperienceStatus.archived => <Widget>[other('Ask a question', ask)],
            },
          ),
        ],
      ),
    );
  }
}
