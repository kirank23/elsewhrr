import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/currency_estimate.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';

class ExperienceDetailsScreen extends ConsumerStatefulWidget {
  const ExperienceDetailsScreen({super.key, required this.slug, this.heroScope = ''});

  final String slug;
  final String heroScope;

  @override
  ConsumerState<ExperienceDetailsScreen> createState() => _ExperienceDetailsScreenState();
}

class _ExperienceDetailsScreenState extends ConsumerState<ExperienceDetailsScreen> {
  DateTime? _day;
  String? _slotId;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(experienceDetailProvider(widget.slug));
    return AppScaffold(
      gradient: false,
      safeTop: false,
      body: AsyncView<ExperienceDetailVm?>(
        value: detail,
        onRetry: () => ref.invalidate(experienceDetailProvider(widget.slug)),
        skeleton: const _DetailSkeleton(),
        isEmpty: (d) => d == null,
        empty: const _Missing(),
        builder: (context, d) => _content(d!),
      ),
    );
  }

  Widget _content(ExperienceDetailVm d) {
    final e = d.experience;
    final open = d.slots.where((s) => s.slot.status != SlotStatus.cancelled && s.slot.status != SlotStatus.completed).toList();
    final days = <DateTime>[];
    for (final s in open) {
      final day = s.slot.startsAt.istDate;
      if (!days.contains(day)) days.add(day);
    }
    final day = _day != null && days.contains(_day) ? _day! : (days.isEmpty ? null : days.first);
    final daySlots = open.where((s) => s.slot.startsAt.istDate == day).toList();
    SlotVm? selected;
    for (final s in daySlots) {
      if (s.slot.id == _slotId) selected = s;
    }
    selected ??= daySlots.where((s) => !s.isFull).firstOrNull;
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? d.isWishlisted));

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 840;
        final gallery = _Gallery(detail: d, heroScope: widget.heroScope, wished: wished);
        final info = _InfoColumn(
          detail: d,
          days: days,
          day: day,
          daySlots: daySlots,
          selected: selected,
          onDay: (v) => setState(() {
            _day = v;
            _slotId = null;
          }),
          onSlot: (v) => setState(() => _slotId = v),
        );
        final bar = _BookBar(experience: e, slot: selected);
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SingleChildScrollView(child: gallery)),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(top: AppSpacing.xxl),
                        child: info,
                      ),
                    ),
                    bar,
                  ],
                ),
              ),
            ],
          );
        }
        return Column(
          children: <Widget>[
            Expanded(
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(child: gallery),
                  SliverToBoxAdapter(child: ContentWidth(child: info)),
                ],
              ),
            ),
            bar,
          ],
        );
      },
    );
  }
}

class _Gallery extends ConsumerStatefulWidget {
  const _Gallery({required this.detail, required this.heroScope, required this.wished});

  final ExperienceDetailVm detail;
  final String heroScope;
  final bool wished;

  @override
  ConsumerState<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends ConsumerState<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final e = d.experience;
    final photos = d.photos.isEmpty
        ? <ExperiencePhoto>[ExperiencePhoto(id: 'cover', experienceId: e.id, url: 'assets/images/experiences/${e.slug}.jpg', sortOrder: 0, alt: e.title)]
        : d.photos;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: AppSizes.heroImage + top,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: PageView.builder(
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => ExperienceImage(
                url: photos[i].url,
                categoryId: e.categoryId,
                alt: photos[i].alt ?? e.title,
                heroTag: i == 0 ? experienceHeroTag(e.id, widget.heroScope) : null,
                variant: i,
                cacheWidth: 1200,
              ),
            ),
          ),
          Positioned(
            top: top + AppSpacing.sm,
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Row(
              children: <Widget>[
                AppIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  filled: true,
                  onPressed: () => context.canPop() ? context.pop() : context.go(Routes.explore),
                ),
                const Spacer(),
                AppIconButton(
                  icon: Icons.ios_share_rounded,
                  label: 'Share',
                  filled: true,
                  onPressed: () =>
                      SharePlus.instance.share(ShareParams(text: '${e.title} on Wanderture: https://wanderture.in/experience/${e.slug}', subject: e.title)),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppIconButton(
                  icon: widget.wished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  label: widget.wished ? 'Remove from wishlist' : 'Save to wishlist',
                  filled: true,
                  color: widget.wished ? AppColors.danger : null,
                  onPressed: () => toggleWishlist(context, ref, e.id, wasWished: widget.wished),
                ),
              ],
            ),
          ),
          if (photos.length > 1)
            Positioned(
              bottom: AppSpacing.lg,
              left: 0,
              right: 0,
              child: Semantics(
                label: 'Photo ${_page + 1} of ${photos.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < photos.length; i++)
                      AnimatedContainer(
                        duration: AppDurations.state,
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                        width: i == _page ? AppSpacing.xl : AppSpacing.sm,
                        height: AppSpacing.sm,
                        decoration: BoxDecoration(color: i == _page ? AppColors.surface : AppColors.mutedOnInk, borderRadius: AppRadii.pillR),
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

class _InfoColumn extends ConsumerWidget {
  const _InfoColumn({
    required this.detail,
    required this.days,
    required this.day,
    required this.daySlots,
    required this.selected,
    required this.onDay,
    required this.onSlot,
  });

  final ExperienceDetailVm detail;
  final List<DateTime> days;
  final DateTime? day;
  final List<SlotVm> daySlots;
  final SlotVm? selected;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<String> onSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final e = d.experience;
    final where = <String>[?d.neighbourhoodName, d.city.name].join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              StatusPill(label: d.category.name, color: AppColors.skyLight, icon: AppIcons.of(d.category.icon)),
              if (d.slots.any((s) => s.hasDeal)) const StatusPill(label: 'Deal', icon: Icons.local_offer_rounded),
              if (e.beginnerFriendly) const StatusPill(label: 'Beginner friendly', color: AppColors.successLight, textColor: AppColors.success),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(header: true, child: Text(e.title, style: AppText.h1)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              const Icon(Icons.place_rounded, size: AppSizes.iconSm, color: AppColors.muted),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(where, style: AppText.smallMuted)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: () => context.push(Routes.experienceReviews(e.slug)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  RatingStars(rating: e.ratingAvg),
                  const SizedBox(width: AppSpacing.sm),
                  Text('${e.ratingAvg.toStringAsFixed(1)} · ${e.ratingCount} reviews', style: AppText.link),
                ],
              ),
            ),
          ),
          if (d.quests.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            for (final q in d.quests)
              AppCard(
                color: AppColors.sunLight,
                shadow: false,
                onTap: () => context.push(Routes.quest(q.id)),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.emoji_events_rounded, color: AppColors.ink),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text('Counts toward the ${q.name} quest', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(e.summary, style: AppText.body),
          const SizedBox(height: AppSpacing.xl),
          _QuickFacts(experience: e),
          const SizedBox(height: AppSpacing.xxl),
          Semantics(header: true, child: const Text('Pick a date', style: AppText.h3)),
          const SizedBox(height: AppSpacing.md),
          if (days.isEmpty)
            const EmptyState(
              compact: true,
              icon: Icons.event_busy_rounded,
              title: 'No dates right now',
              message: 'Save it to your wishlist and we’ll tell you when new dates open.',
            )
          else ...<Widget>[
            SizedBox(
              height: 76 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, i) => _DayChip(day: days[i], selected: days[i] == day, onTap: () => onDay(days[i])),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final s in daySlots)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _SlotRow(
                  slot: s,
                  basePrice: e.pricePaise,
                  selected: selected?.slot.id == s.slot.id,
                  waitlisted: d.waitlistedSlotIds.contains(s.slot.id),
                  onTap: () => onSlot(s.slot.id),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _HostCard(detail: d),
          const SizedBox(height: AppSpacing.xxl),
          _Section(
            title: 'What you’ll do',
            child: Text(e.description, style: AppText.body),
          ),
          if (e.inclusions.isNotEmpty)
            _Section(
              title: 'What’s included',
              child: _Bullets(items: e.inclusions, icon: Icons.check_rounded),
            ),
          if (e.whatToBring.isNotEmpty)
            _Section(
              title: 'What to bring',
              child: _Bullets(items: e.whatToBring, icon: Icons.backpack_outlined),
            ),
          _Section(
            title: 'Meeting point',
            child: AppCard(
              onTap: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${e.meetingLat},${e.meetingLng}')),
              semanticLabel: 'Meeting point ${e.meetingPointName}. Open in maps',
              child: Row(
                children: <Widget>[
                  const Icon(Icons.map_rounded, color: AppColors.link),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(e.meetingPointName, style: AppText.bodyStrong)),
                  const Text('Open maps', style: AppText.link),
                ],
              ),
            ),
          ),
          _Section(
            title: 'Cancellation policy',
            child: Text(
              'Free cancellation up to ${e.cancellationHours} hours before the start. After that, no refund. '
              'If the host cancels, you get a full refund plus ${Money.format(20000)} in credits.',
              style: AppText.body,
            ),
          ),
          _ReviewsPreview(detail: d),
        ],
      ),
    );
  }
}

class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final e = experience;
    final hours = e.durationMinutes ~/ 60;
    final mins = e.durationMinutes % 60;
    final duration = hours == 0 ? '$mins min' : (mins == 0 ? '$hours h' : '$hours h $mins min');
    final facts = <(IconData, String, String)>[
      (Icons.schedule_rounded, 'Duration', duration),
      (Icons.trending_up_rounded, 'Difficulty', e.difficulty.dbValue[0].toUpperCase() + e.difficulty.dbValue.substring(1)),
      (Icons.groups_rounded, 'Group size', 'Up to ${e.maxGroupSize}'),
      (Icons.cake_rounded, 'Age', e.minAge == null || e.minAge == 0 ? 'All ages' : '${e.minAge}+'),
      if (e.goodForSolo) (Icons.person_rounded, 'Solo', 'Great alone'),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: <Widget>[
        for (final (icon, label, value) in facts)
          Container(
            constraints: const BoxConstraints(minWidth: 140),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.mdR,
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: AppSizes.iconMd, color: AppColors.ink),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: AppText.caption),
                    Text(value, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.selected, required this.onTap});

  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final instant = fromIst(day.year, day.month, day.day, 12);
    return Semantics(
      button: true,
      selected: selected,
      label: instant.dayMonth,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdR,
        child: AnimatedContainer(
          duration: AppDurations.state,
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.sun : AppColors.surface,
            borderRadius: AppRadii.mdR,
            border: Border.all(color: selected ? AppColors.sun : AppColors.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(instant.dayMonth.split(' ').first, style: AppText.caption.copyWith(color: AppColors.ink)),
              Text('${day.day}', style: AppText.h3),
              Text(instant.monthYear.split(' ').first, style: AppText.caption.copyWith(color: AppColors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotRow extends ConsumerWidget {
  const _SlotRow({required this.slot, required this.basePrice, required this.selected, required this.waitlisted, required this.onTap});

  final SlotVm slot;
  final int basePrice;
  final bool selected;
  final bool waitlisted;
  final VoidCallback onTap;

  Future<void> _waitlist(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(slotRepositoryProvider);
    final r = waitlisted ? await repo.leaveWaitlist(slot.slot.id) : await repo.joinWaitlist(slot.slot.id, 1);
    if (!context.mounted) return;
    r.fold(
      (_) =>
          Toast.show(context, waitlisted ? 'You’ve left the waitlist' : 'You’re on the waitlist. We’ll notify you if a seat opens.', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = slot.slot;
    final full = slot.isFull;
    final left = slot.seatsLeft;
    return AppCard(
      onTap: full ? null : onTap,
      border: Border.all(color: selected ? AppColors.ink : AppColors.line, width: selected ? 2 : 1),
      shadow: false,
      semanticLabel: '${s.startsAt.time} to ${s.endsAt.time}. ${full ? 'Full' : '$left seats left'}',
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${s.startsAt.time} – ${s.endsAt.time}', style: AppText.title),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  full ? 'Full' : (left <= 3 ? 'Only $left left' : '$left seats left'),
                  style: AppText.small.copyWith(color: full || left <= 3 ? AppColors.danger : AppColors.muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (full)
            AppButton.secondary(
              label: waitlisted ? 'Leave waitlist' : 'Join waitlist',
              size: AppButtonSize.small,
              expand: false,
              onPressed: () => _waitlist(context, ref),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                PriceText(paise: slot.deal?.dealPricePaise ?? basePrice, referencePaise: slot.deal?.referencePricePaise),
                if (slot.deal != null) Text('${slot.deal!.percentOff}% off', style: AppText.caption.copyWith(color: AppColors.success)),
              ],
            ),
        ],
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  const _HostCard({required this.detail});

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final h = detail.host;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Avatar(name: h.displayName, url: detail.hostProfile.avatarUrl, size: AppSizes.avatarLg, ring: h.isStarHost),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Hosted by ${h.displayName}', style: AppText.title),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${h.ratingAvg.toStringAsFixed(1)} ★ · ${Money.groupIndian(h.ratingCount)} reviews · ${Money.groupIndian(h.guestsHosted)} guests',
                      style: AppText.caption,
                    ),
                    if (h.isStarHost) ...<Widget>[const SizedBox(height: AppSpacing.xs), const StatusPill(label: 'Star Host', icon: Icons.star_rounded)],
                  ],
                ),
              ),
            ],
          ),
          if (h.bio != null && h.bio!.isNotEmpty) ...<Widget>[const SizedBox(height: AppSpacing.md), Text(h.bio!, style: AppText.small)],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.bolt_rounded, size: AppSizes.iconSm, color: AppColors.muted),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      h.responseMinutesAvg == null ? 'Replies within a day' : 'Usually replies in ${h.responseMinutesAvg} min',
                      style: AppText.caption,
                    ),
                  ),
                ],
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.verified_rounded, size: AppSizes.iconSm, color: AppColors.success),
                  SizedBox(width: AppSpacing.xs),
                  Flexible(child: Text('Verified with a trial visit', style: AppText.caption)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: AppText.h3)),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.items, required this.icon});

  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final i in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: AppSizes.iconMd, color: AppColors.success),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(i, style: AppText.body)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReviewsPreview extends StatelessWidget {
  const _ReviewsPreview({required this.detail});

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final e = detail.experience;
    final total = detail.ratingDistribution.values.fold<int>(0, (a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(header: true, child: const Text('Reviews', style: AppText.h3)),
            ),
            if (e.ratingCount > 0) AppButton.ghost(label: 'See all ${e.ratingCount}', onPressed: () => context.push(Routes.experienceReviews(e.slug))),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (e.ratingCount == 0)
          const Text('No reviews yet. Be one of the first guests.', style: AppText.bodyMuted)
        else ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Column(
                children: <Widget>[
                  Text(e.ratingAvg.toStringAsFixed(1), style: AppText.display),
                  RatingStars(rating: e.ratingAvg),
                ],
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: Column(
                  children: <Widget>[
                    for (int star = 5; star >= 1; star--)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                        child: Row(
                          children: <Widget>[
                            SizedBox(width: 16, child: Text('$star', style: AppText.caption)),
                            Expanded(
                              child: ProgressBar(
                                value: total == 0 ? 0 : (detail.ratingDistribution[star] ?? 0) / total,
                                height: 6,
                                semanticLabel: '$star stars: ${detail.ratingDistribution[star] ?? 0}',
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final r in detail.reviewsPreview.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ReviewTile(vm: r, compact: true),
            ),
        ],
      ],
    );
  }
}

/// One review with author, stars, tags, body and host reply.
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.vm, this.compact = false, this.actions});

  final ReviewVm vm;
  final bool compact;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final r = vm.review;
    final name = r.showName ? vm.authorName : 'A guest';
    return AppCard(
      shadow: !compact,
      border: compact ? Border.all(color: AppColors.line) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Avatar(name: name, url: r.showName ? vm.authorAvatar : null, size: AppSizes.avatarSm + 4),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                    Text(r.createdAt.monthYear, style: AppText.caption),
                  ],
                ),
              ),
              RatingStars(rating: r.rating.toDouble(), size: 14),
            ],
          ),
          if (r.tags.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[for (final t in r.tags) StatusPill(label: t, color: AppColors.skyLight)],
            ),
          ],
          if (r.body != null && r.body!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(r.body!, style: AppText.small, maxLines: compact ? 4 : null, overflow: compact ? TextOverflow.ellipsis : null),
          ],
          if (r.hostReply != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.background, borderRadius: AppRadii.mdR),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Host replied', style: AppText.caption.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(r.hostReply!, style: AppText.small),
                ],
              ),
            ),
          ],
          ?actions,
        ],
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar({required this.experience, required this.slot});

  final Experience experience;
  final SlotVm? slot;

  @override
  Widget build(BuildContext context) {
    final s = slot;
    return Material(
      color: AppColors.surface,
      elevation: 0,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.md),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PriceText(paise: s?.deal?.dealPricePaise ?? experience.pricePaise, referencePaise: s?.deal?.referencePricePaise, suffix: ' / person'),
                      CurrencyEstimate(paise: s?.deal?.dealPricePaise ?? experience.pricePaise, suffix: ' / person'),
                      Text(s == null ? 'Pick a date' : s.slot.startsAt.dayTime, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(label: 'Book now', onPressed: s == null ? null : () => context.push(Routes.checkout(s.slot.id))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const TopBar(fallbackRoute: Routes.explore),
        Expanded(
          child: EmptyState(
            icon: Icons.travel_explore_rounded,
            title: 'This experience isn’t available',
            message: 'It may have been paused by the host. Lots more to explore though.',
            actionLabel: 'Explore',
            onAction: () => context.go(Routes.explore),
          ),
        ),
      ],
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SkeletonBox(height: AppSizes.heroImage, radius: 0),
          Padding(
            padding: EdgeInsets.all(AppSpacing.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SkeletonBox(width: 120, height: 24, radius: AppRadii.pill),
                SizedBox(height: AppSpacing.md),
                SkeletonBox(height: 28),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 200, height: 16),
                SizedBox(height: AppSpacing.xl),
                SkeletonText(lines: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
