import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/rain_plan.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_widgets.dart';
import '../common/currency_estimate.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import '../common/travel.dart';

/// Up to this many sessions are picked on the page itself.
const int _sessionsShownHere = 2;

class ExperienceDetailsScreen extends ConsumerStatefulWidget {
  const ExperienceDetailsScreen({super.key, required this.slug, this.heroScope = ''});

  final String slug;
  final String heroScope;

  @override
  ConsumerState<ExperienceDetailsScreen> createState() => _ExperienceDetailsScreenState();
}

class _ExperienceDetailsScreenState extends ConsumerState<ExperienceDetailsScreen> {
  final _dates = GlobalKey();

  /// Picked on this page, when there are only one or two sessions.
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

  void _showDates() {
    final c = _dates.currentContext;
    if (c != null) Scrollable.ensureVisible(c, alignment: 0.3, duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state).ignore();
  }

  Widget _content(ExperienceDetailVm d) {
    final e = d.experience;
    final sessions = d.slots.where((s) => s.slot.status == SlotStatus.open || s.slot.status == SlotStatus.full).toList();
    final here = sessions.length <= _sessionsShownHere;
    final picked = here ? sessions.where((s) => s.slot.id == _slotId).firstOrNull : null;
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? d.isWishlisted));

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 840;
        final gallery = _Gallery(detail: d, heroScope: widget.heroScope, wished: wished);
        final info = _InfoColumn(detail: d, sessions: sessions, datesKey: _dates, pickHere: here, picked: picked, onPick: (id) => setState(() => _slotId = id));
        final bar = _BookBar(experience: e, sessions: sessions, picked: picked, onShowDates: here ? _showDates : null);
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
                      SharePlus.instance.share(ShareParams(text: '${e.title} on Elsewhrr: https://elsewhrr.com/experience/${e.slug}', subject: e.title)),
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
  const _InfoColumn({required this.detail, required this.sessions, required this.datesKey, required this.pickHere, required this.picked, required this.onPick});

  final ExperienceDetailVm detail;
  final List<SlotVm> sessions;
  final Key datesKey;
  final bool pickHere;
  final SlotVm? picked;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final e = d.experience;
    final next = sessions.where((s) => !s.isFull).firstOrNull ?? sessions.firstOrNull;
    final where = <String>[?d.neighbourhoodName, d.city.name].join(', ');
    final from = ref.watch(travelFromProvider);
    final travel = travelLine(e, d.city, from: from, startsAt: (picked ?? next)?.slot.startsAt);
    final rain = e.rainPlan == null ? null : RainPlan.explain(e.rainPlan!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              Sticker(d.category.name, color: AppColors.sky, icon: AppIcons.of(d.category.icon)),
              if (d.slots.any((s) => s.hasDeal)) const Sticker('Deal', color: AppColors.coral, angle: AppTilt.stickerAlt),
              if (e.beginnerFriendly) const Sticker('Beginner friendly', color: AppColors.greenLight, angle: -2),
              if (rain != null) const Sticker('Monsoon plan', color: AppColors.sky, icon: Icons.umbrella_rounded),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          HighlightText(e.title),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              const Icon(Icons.place_rounded, size: AppSizes.iconSm, color: AppColors.muted),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(where, style: AppText.smallMuted)),
            ],
          ),
          if (travel != null)
            Semantics(
              button: true,
              label: '$travel. Change station',
              excludeSemantics: true,
              child: InkWell(
                onTap: () => showStationPicker(context, ref),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                  child: Row(
                    children: <Widget>[
                      Expanded(child: HintLine.travel(travel)),
                      const SizedBox(width: AppSpacing.sm),
                      Text(from == null ? 'Set your station' : 'Change', style: AppText.link),
                    ],
                  ),
                ),
              ),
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
                pop: true,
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
          if (rain case (final plan, final meaning)) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              color: AppColors.sky,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.umbrella_rounded, color: AppColors.ink),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('If it rains', style: AppText.caption),
                        Text(plan, style: AppText.bodyStrong),
                        if (meaning != null) Text(meaning, style: AppText.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
          if (pickHere && sessions.isNotEmpty)
            Column(
              key: datesKey,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(header: true, child: const Text('Pick a date', style: AppText.h3)),
                const Text('Price per person, includes all taxes', style: AppText.caption),
                const SizedBox(height: AppSpacing.sm),
                for (final x in sessions)
                  SessionOption(
                    title: x.slot.startsAt.dayMonth,
                    subtitle: '${x.slot.startsAt.time} to ${x.slot.endsAt.time}',
                    selected: x.slot.id == picked?.slot.id,
                    onTap: () => onPick(x.slot.id),
                    trailing: SessionPrice(slot: x, basePaise: e.pricePaise),
                  ),
              ],
            )
          else if (next case final n?)
            SettingsGroup(
              title: 'Dates',
              children: <Widget>[
                SettingsRow(
                  title: 'Next: ${n.slot.startsAt.dayTime}',
                  subtitle: n.isFull ? 'Full. Join the waitlist or pick another date' : '${n.seatsLeft} ${n.seatsLeft == 1 ? 'seat' : 'seats'} left',
                  icon: Icons.event_rounded,
                  onTap: () => context.push(Routes.pickDate(e.slug)),
                ),
              ],
            )
          else
            const EmptyState(
              compact: true,
              icon: Icons.event_busy_rounded,
              title: 'No dates right now',
              message: 'Save it to your wishlist and we’ll tell you when new dates open.',
            ),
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
                  const Icon(Icons.map_rounded, color: AppColors.royal),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(e.meetingPointName, style: AppText.bodyStrong)),
                  const Text('Open maps', style: AppText.link),
                ],
              ),
            ),
          ),
          if (e.safetyNotes != null && e.safetyNotes!.isNotEmpty)
            _Section(
              title: 'Safety',
              child: Text(e.safetyNotes!, style: AppText.body),
            ),
          _Section(
            title: 'Cancellation policy',
            child: Text(
              '${picked == null ? CancellationPolicy.sentence(e.cancellationHours, e.lateRefundPercent) : CancellationPolicy.forSession(picked!.slot.startsAt, e.cancellationHours, e.lateRefundPercent, ref.read(clockProvider).now())} '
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
              border: Border.all(color: AppColors.line, width: AppSizes.outline),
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
                      '${h.ratingAvg.toStringAsFixed(1)} stars · ${Money.groupIndian(h.ratingCount)} reviews · ${Money.groupIndian(h.guestsHosted)} guests',
                      style: AppText.caption,
                    ),
                    if (h.isStarHost) ...<Widget>[const SizedBox(height: AppSpacing.xs), const Sticker('Star Host', icon: Icons.star_rounded)],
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
                  Icon(Icons.verified_rounded, size: AppSizes.iconSm, color: AppColors.green),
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
                Icon(icon, size: AppSizes.iconMd, color: AppColors.green),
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
      border: compact ? Border.all(color: AppColors.line, width: AppSizes.outline) : null,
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
              decoration: const BoxDecoration(color: AppColors.bg, borderRadius: AppRadii.mdR),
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

/// Names a date only once the guest has picked one.
class _BookBar extends ConsumerWidget {
  const _BookBar({required this.experience, required this.sessions, required this.picked, required this.onShowDates});

  final Experience experience;
  final List<SlotVm> sessions;
  final SlotVm? picked;

  /// Scrolls to the dates on this page. Null opens Pick a date.
  final VoidCallback? onShowDates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    int priceOf(SlotVm s) => s.deal?.dealPricePaise ?? experience.pricePaise;
    final open = sessions.where((s) => !s.isFull);
    final s = picked;
    final price = s != null ? priceOf(s) : open.fold<int>(experience.pricePaise, (a, x) => priceOf(x) < a ? priceOf(x) : a);
    final (label, onTap) = switch (s) {
      _ when sessions.isEmpty => ('No dates right now', null),
      SlotVm(isFull: true) => ('Join the waitlist', () => context.push(Routes.pickDate(experience.slug, slotId: s.slot.id))),
      // One guest, so the price on the button is the price at checkout.
      SlotVm() => ('Book · ${Money.format(price)}', () => openCheckout(context, ref, s.slot.id, guests: 1)),
      null => (
        open.isEmpty ? 'Check dates · all full' : 'Check dates · from ${Money.format(price)}',
        onShowDates ?? () => context.push(Routes.pickDate(experience.slug)),
      ),
    };
    return StickyBar(
      child: ContentWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppButton(label: label, variant: AppButtonVariant.sun, onPressed: onTap),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s == null ? 'Per person, includes all taxes' : '${s.slot.startsAt.dayTime} · per person, includes all taxes',
              style: AppText.caption,
              textAlign: TextAlign.center,
            ),
            Center(
              child: CurrencyEstimate(paise: price, suffix: ' / person'),
            ),
          ],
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
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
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
      ),
    );
  }
}
