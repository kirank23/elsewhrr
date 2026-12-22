import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import '../common/customer_providers.dart';
import '../common/travel.dart';
import 'admin_listing_reviews_screen.dart';
import 'admin_page.dart';

/// One listing review: AI pre-check flags, field-by-field diff against the
/// live version, and approve / request changes / reject.
class AdminListingReviewDetailScreen extends ConsumerWidget {
  const AdminListingReviewDetailScreen({super.key, required this.reviewId});

  final String reviewId;

  static const Map<String, String> fieldLabels = <String, String>{
    'title': 'Title',
    'summary': 'Summary',
    'description': 'Description',
    'price_paise': 'Price',
    'meeting_point_name': 'Meeting point',
    'what_to_bring': 'What to bring',
    'inclusions': 'What’s included',
    'duration_minutes': 'Duration',
    'max_group_size': 'Max group size',
    'min_age': 'Minimum age',
    'difficulty': 'Difficulty',
    'cancellation_hours': 'Cancellation window',
    'allow_cancellation': 'Guests can cancel',
    'allow_date_change': 'Guests can change the date',
    'safety_notes': 'Safety notes',
    'solo_safety_notes': 'For women and solo guests',
    'rain_plan': 'If it rains',
    'photos': 'Photos',
    'tags': 'Tags',
    'category_id': 'Category',
    'neighbourhood_id': 'Neighbourhood',
    'beginner_friendly': 'Beginner friendly',
    'good_for_solo': 'Good for solo',
    'message': 'Message to host',
  };

  static String show(String key, Object? v) {
    if (v == null) return '—';
    if (key.endsWith('_paise') && v is int) return Money.format(v);
    if (v is bool) return v ? 'Yes' : 'No';
    if (v is List) return v.isEmpty ? '—' : v.join(', ');
    return '$v';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(listingReviewProvider(reviewId));
    return AdminPage(
      title: 'Listing review',
      backRoute: Routes.adminListings,
      body: AsyncView<ListingReviewVm?>(
        value: vm,
        onRetry: () =>
            ref.invalidate(listingQueueProvider(ListingQueueFilter.all)),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        isEmpty: (v) => v == null,
        empty: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Review not found',
          message: 'It may have been decided by someone else.',
        ),
        builder: (context, r) => _Detail(vm: r!),
      ),
    );
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.vm});

  final ListingReviewVm vm;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  bool _busy = false;

  Future<void> _run(Future<bool> Function() f) async {
    setState(() => _busy = true);
    final ok = await f();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.go(Routes.adminListings);
  }

  Future<void> _approve() => _run(
    () => adminAction(
      context,
      () => ref
          .read(listingReviewRepositoryProvider)
          .approve(widget.vm.review.id),
      'Approved. It’s live.',
    ),
  );

  Future<void> _changes() async {
    final changes = await BottomSheetX.show<List<Map<String, dynamic>>>(
      context,
      title: 'Request changes',
      builder: (_) => _ChangesSheet(
        fields: widget.vm.version.snapshot.keys
            .where(AdminListingReviewDetailScreen.fieldLabels.containsKey)
            .toList(),
      ),
    );
    if (changes == null || changes.isEmpty || !mounted) return;
    await _run(
      () => adminAction(
        context,
        () => ref
            .read(listingReviewRepositoryProvider)
            .requestChanges(widget.vm.review.id, changes),
        'Changes requested. The host has been told.',
      ),
    );
  }

  Future<void> _reject() async {
    final reason = await BottomSheetX.show<String>(
      context,
      title: 'Reject listing',
      builder: (_) => const _RejectSheet(),
    );
    if (reason == null || !mounted) return;
    await _run(
      () => adminAction(
        context,
        () => ref
            .read(listingReviewRepositoryProvider)
            .reject(widget.vm.review.id, reason),
        'Listing rejected',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.vm;
    final pending = r.review.status == ListingReviewStatus.pending;
    final changed = r.changedFields.toSet();
    final snap = r.version.snapshot;
    final live = r.liveVersion?.snapshot;
    final keys =
        AdminListingReviewDetailScreen.fieldLabels.keys
            .where(snap.containsKey)
            .toList()
          ..sort(
            (a, b) => (changed.contains(a) ? 0 : 1).compareTo(
              changed.contains(b) ? 0 : 1,
            ),
          );
    final status = AdminListingReviewsScreen.decision(r.review.status);
    return AdminBody(
      children: <Widget>[
        Text(r.experience.title, style: AppText.h1),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${r.hostName} · ${r.changeKind} · submitted ${r.review.submittedAt.dayTime}',
          style: AppText.bodyMuted,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            StatusPill(label: status.$1, color: status.$2),
            StatusPill(
              label: 'Level: ${r.review.level.dbValue.replaceAll('_', ' ')}',
              color: AppColors.line,
            ),
            if (pending)
              StatusPill(
                label: AdminListingReviewsScreen.waiting(r.waiting),
                color: r.waiting.inHours >= 12
                    ? AppColors.sunLight
                    : AppColors.line,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          color: r.review.aiFlags.isEmpty
              ? AppColors.greenLight
              : AppColors.dangerLight,
          shadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                r.review.aiFlags.isEmpty
                    ? 'AI pre-check: nothing flagged'
                    : 'AI pre-check flags',
                style: AppText.title,
              ),
              for (final f in r.review.aiFlags)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppIcon(
                        f['severity'] == 'warn'
                            ? Icons.warning_amber_rounded
                            : Icons.info_outline_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text('${f['label']}', style: AppText.small),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Flags are hints. You make the decision.',
                style: AppText.caption,
              ),
            ],
          ),
        ),
        if (r.review.requestedChanges.isNotEmpty ||
            r.review.rejectReason != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppCard(
            color: AppColors.sunLight,
            shadow: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Decision notes', style: AppText.title),
                if (r.review.rejectReason != null)
                  Text(r.review.rejectReason!, style: AppText.small),
                for (final c in r.review.requestedChanges)
                  Text(
                    '• ${AdminListingReviewDetailScreen.fieldLabels[c['field']] ?? c['field']}: ${c['note']}',
                    style: AppText.small,
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: live == null
              ? 'Submitted listing'
              : 'Changes (${changed.length})',
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (final (i, k) in keys.indexed) ...<Widget>[
                if (i > 0) const Divider(height: 1, color: AppColors.divider),
                _DiffRow(
                  label: AdminListingReviewDetailScreen.fieldLabels[k]!,
                  now: AdminListingReviewDetailScreen.show(k, snap[k]),
                  before: live == null || !changed.contains(k)
                      ? null
                      : AdminListingReviewDetailScreen.show(k, live[k]),
                  changed: changed.contains(k),
                ),
              ],
            ],
          ),
        ),
        if (r.experience.isMystery == false) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _SpotCheck(snapshot: snap, liveSnapshot: live),
        ],
        if (pending) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              AppButton(
                label: 'Approve',
                icon: Icons.check_rounded,
                expand: false,
                loading: _busy,
                onPressed: _busy ? null : _approve,
              ),
              AppButton.secondary(
                label: 'Request changes',
                expand: false,
                onPressed: _busy ? null : _changes,
              ),
              AppButton.danger(
                label: 'Reject',
                expand: false,
                onPressed: _busy ? null : _reject,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The exact meeting spot, to compare with the written meeting point.
class _SpotCheck extends ConsumerWidget {
  const _SpotCheck({required this.snapshot, required this.liveSnapshot});

  final Map<String, dynamic> snapshot;
  final Map<String, dynamic>? liveSnapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = Experience.fromJson(snapshot);
    final city = ref
        .watch(citiesProvider)
        .value
        ?.where((c) => c.id == e.cityId)
        .firstOrNull;
    if (city == null) return const SizedBox.shrink();
    final placed = isPlaced(e, city);
    final moved =
        liveSnapshot != null &&
        ('${liveSnapshot!['meeting_lat']}' != '${e.meetingLat}' ||
            '${liveSnapshot!['meeting_lng']}' != '${e.meetingLng}');
    return AppCard(
      color: !placed || moved ? AppColors.sunLight : AppColors.surface,
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            moved ? 'Exact spot (changed)' : 'Exact spot',
            style: AppText.title,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            placed
                ? 'Check that it matches “${e.meetingPointName}”.'
                : 'Not set. Ask the host to set it before you approve.',
            style: AppText.small,
          ),
          if (placed) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(
              label: 'Open in Google Maps',
              size: AppButtonSize.small,
              expand: false,
              onPressed: () => launchUrl(
                Uri.parse(
                  'https://www.google.com/maps/search/?api=1&query=${e.meetingLat},${e.meetingLng}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({
    required this.label,
    required this.now,
    required this.before,
    required this.changed,
  });

  final String label;
  final String now;
  final String? before;
  final bool changed;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: changed ? AppColors.sunLight.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(label, style: AppText.overline)),
              if (changed)
                const StatusPill(label: 'Changed', color: AppColors.sun),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (before != null) ...<Widget>[
            Text(
              before!,
              style: AppText.small.copyWith(
                color: AppColors.danger,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(now, style: AppText.body),
        ],
      ),
    );
  }
}

class _ChangesSheet extends StatefulWidget {
  const _ChangesSheet({required this.fields});

  final List<String> fields;

  @override
  State<_ChangesSheet> createState() => _ChangesSheetState();
}

class _ChangesSheetState extends State<_ChangesSheet> {
  final Map<String, TextEditingController> _notes =
      <String, TextEditingController>{};
  final TextEditingController _message = TextEditingController();

  @override
  void dispose() {
    for (final c in _notes.values) {
      c.dispose();
    }
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _notes.entries
        .where((e) => e.value.text.trim().isNotEmpty)
        .toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        0,
        AppSpacing.xxl,
        AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Pick the fields to fix and tell the host what to change.',
              style: AppText.smallMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final f in widget.fields)
                  AppChip(
                    label: AdminListingReviewDetailScreen.fieldLabels[f]!,
                    selected: _notes.containsKey(f),
                    onTap: () => setState(() {
                      if (_notes.containsKey(f)) {
                        _notes.remove(f)?.dispose();
                      } else {
                        _notes[f] = TextEditingController();
                      }
                    }),
                  ),
              ],
            ),
            for (final e in _notes.entries) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AdminListingReviewDetailScreen.fieldLabels[e.key]!,
                controller: e.value,
                maxLines: 3,
                minLines: 1,
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Message to host (optional)',
              hint: 'Explain the correction in your own words',
              controller: _message,
              maxLines: 4,
              minLines: 2,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Send to host',
              onPressed: ready.isEmpty && _message.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop(<Map<String, dynamic>>[
                      for (final e in ready)
                        <String, dynamic>{
                          'field': e.key,
                          'note': e.value.text.trim(),
                        },
                      if (_message.text.trim().isNotEmpty)
                        <String, dynamic>{
                          'field': 'message',
                          'note': _message.text.trim(),
                        },
                    ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _RejectSheet extends StatefulWidget {
  const _RejectSheet();

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  final _c = TextEditingController();
  static const List<String> _reasons = <String>[
    'Unsafe activity',
    'Not a local experience',
    'Misleading description',
    'Duplicate listing',
    'Breaks community rules',
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        0,
        AppSpacing.xxl,
        AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final r in _reasons)
                  AppChip(
                    label: r,
                    selected: _c.text == r,
                    onTap: () => setState(() => _c.text = r),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Reason the host will see',
              controller: _c,
              maxLines: 3,
              minLines: 2,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton.danger(
              label: 'Reject listing',
              onPressed: _c.text.trim().length < 5
                  ? null
                  : () => Navigator.of(context).pop(_c.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}
