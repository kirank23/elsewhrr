import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/string_x.dart';
import '../../core/money.dart';
import '../../core/responsive.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/listing_languages.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../domain/travel/stations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_widgets.dart';
import '../common/currency_estimate.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import '../common/host_providers.dart';
import '../common/travel.dart';
import 'before_you_book.dart';
import 'meeting_map.dart';

/// Sessions shown as cards under "Upcoming availability".
const int _sessionsShownHere = 8;

class ExperienceDetailsScreen extends ConsumerStatefulWidget {
  const ExperienceDetailsScreen({super.key, required this.slug, this.heroScope = '', this.fromHostLink = false});

  final String slug;
  final String heroScope;

  /// Opened from the link its host shares.
  final bool fromHostLink;

  @override
  ConsumerState<ExperienceDetailsScreen> createState() => _ExperienceDetailsScreenState();
}

class _ExperienceDetailsScreenState extends ConsumerState<ExperienceDetailsScreen> {
  final _dates = GlobalKey();

  /// Picked from the availability cards.
  String? _slotId;
  String? _remembered;

  @override
  void initState() {
    super.initState();
    if (widget.fromHostLink) unawaited(ref.read(authRepositoryProvider).openedHostLink(widget.slug));
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(experienceDetailProvider(widget.slug));
    return AppScaffold(
      gradient: false,
      backgroundColor: AppColors.surface,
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
    if (c != null) {
      Scrollable.ensureVisible(c, alignment: 0.2, duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state).ignore();
    }
  }

  Widget _content(ExperienceDetailVm d) {
    final e = d.experience;
    if (_remembered != e.id) {
      _remembered = e.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) rememberRecentlyViewed(ref, e.id);
      });
    }
    final sessions = d.slots.where((s) => s.slot.status == SlotStatus.open || s.slot.status == SlotStatus.full).toList();
    final picked = sessions.where((s) => s.slot.id == _slotId).firstOrNull;
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? d.isWishlisted));
    return Column(
      children: <Widget>[
        Expanded(
          child: CustomScrollView(
            slivers: <Widget>[
              // Pinned, not floating over the page, so anything scrolled into
              // view stops below it.
              SliverPersistentHeader(
                pinned: true,
                delegate: _PictureHeader(detail: d, heroScope: widget.heroScope, wished: wished, height: _pictureHeight(MediaQuery.sizeOf(context).width)),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: <Widget>[
                    ContentWidth(
                      child: _Info(
                        detail: d,
                        sessions: sessions,
                        datesKey: _dates,
                        picked: picked,
                        onPick: (id) => setState(() => _slotId = _slotId == id ? null : id),
                      ),
                    ),
                    _Footer(detail: d),
                  ],
                ),
              ),
            ],
          ),
        ),
        _BookBar(
          experience: e,
          sessions: sessions,
          picked: picked,
          // Too many to show here: the date picker has them all.
          onShowDates: sessions.length <= _sessionsShownHere ? _showDates : null,
        ),
      ],
    );
  }
}

/// The picture runs edge to edge, but never takes over a tablet.
double _pictureHeight(double width) => math.min(width * 0.68, AppSizes.heroImage);

/// The picture, which scrolls away, and the buttons on it, which stay.
class _PictureHeader extends SliverPersistentHeaderDelegate {
  const _PictureHeader({required this.detail, required this.heroScope, required this.wished, required this.height});

  final ExperienceDetailVm detail;
  final String heroScope;
  final bool wished;
  final double height;

  @override
  double get maxExtent => height;

  @override
  double get minExtent => AppSizes.tapTarget + AppSpacing.sm * 2;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => ClipRect(
    child: Stack(
      children: <Widget>[
        Positioned(
          left: 0,
          right: 0,
          top: -shrinkOffset,
          height: height,
          child: _Gallery(detail: detail, heroScope: heroScope),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: minExtent,
          child: _Header(detail: detail, wished: wished, solid: shrinkOffset >= maxExtent - minExtent),
        ),
      ],
    ),
  );

  @override
  bool shouldRebuild(_PictureHeader old) => old.detail != detail || old.heroScope != heroScope || old.wished != wished || old.height != height;
}

/// Back, share and save on the picture; "Mumbai · Food" joins them on white
/// once the picture has scrolled away.
class _Header extends ConsumerWidget {
  const _Header({required this.detail, required this.wished, required this.solid});

  final ExperienceDetailVm detail;
  final bool wished;
  final bool solid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = detail.experience;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.tap;
    return AnimatedContainer(
      duration: duration,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: solid ? 1 : 0),
        border: Border(
          bottom: BorderSide(color: AppColors.line.withValues(alpha: solid ? 1 : 0)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: <Widget>[
            AppIconButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              filled: true,
              onPressed: () => context.canPop() ? context.pop() : context.go(Routes.explore),
            ),
            Expanded(
              child: AnimatedOpacity(
                opacity: solid ? 1 : 0,
                duration: duration,
                child: Text(
                  '${detail.city.name} · ${detail.category.name}',
                  style: AppText.fact,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            AppIconButton(
              icon: Icons.ios_share_rounded,
              label: 'Share',
              filled: true,
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  // A host sharing their own page shares their own link.
                  text:
                      '${e.title} on Elsewhrr: ${ref.read(myHostProvider).value?.id == e.hostId ? Routes.hostLink(e.slug) : 'https://elsewhrr.com/experience/${e.slug}'}',
                  subject: e.title,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: Icons.favorite_rounded,
              filled: true,
              label: wished ? 'Remove from wishlist' : 'Save to wishlist',
              onPressed: () => toggleWishlist(context, ref, e.id, wasWished: wished),
              child: HeartIcon(saved: wished),
            ),
          ],
        ),
      ),
    );
  }
}

/// Photos, edge to edge, that move on by themselves and can be swiped.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.detail, required this.heroScope});

  final ExperienceDetailVm detail;
  final String heroScope;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> with SingleTickerProviderStateMixin, ReelAutoplay {
  /// Far from either end, so it goes round and round both ways.
  static const int _laps = 1000;

  late List<ReelPicture> _pictures = _picturesOf(widget.detail);
  late int _page = _pictures.length * _laps;
  late final PageController _pages = PageController(initialPage: _page);

  int get _index => _page % _pictures.length;

  /// Every photo the host added, not only the three on its card.
  static List<ReelPicture> _picturesOf(ExperienceDetailVm d) => reelPictures(d.photos.map((p) => p.url), most: d.photos.length);

  @override
  bool get reelHasMore => _pictures.length > 1;

  @override
  void nextPicture() => unawaited(_pages.nextPage(duration: AppDurations.camera, curve: Curves.easeInOutCubic));

  @override
  void didUpdateWidget(_Gallery old) {
    super.didUpdateWidget(old);
    _pictures = _picturesOf(widget.detail);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.detail.experience;
    final n = _pictures.length;
    return ClipRect(
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            // A finger on the picture holds it; letting go starts it again.
            child: Listener(
              onPointerDown: (_) => holdReel(),
              onPointerUp: (_) => playReel(),
              onPointerCancel: (_) => playReel(),
              child: PageView.builder(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => ExperienceImage(
                  url: _pictures[i % n].url,
                  categoryId: e.categoryId,
                  alt: i % n == 0 ? e.title : '${e.title}, picture ${i % n + 1}',
                  heroTag: i == _page ? experienceHeroTag(e.id, widget.heroScope) : null,
                  variant: _pictures[i % n].variant,
                  cacheWidth: 1200,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: AppSpacing.md,
            left: 0,
            right: 0,
            child: Semantics(
              container: true,
              label: 'Photo ${_index + 1} of $n',
              child: Center(
                child: ReelBars(count: n, index: _index, progress: dwell, thick: 6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends ConsumerWidget {
  const _Info({required this.detail, required this.sessions, required this.datesKey, required this.picked, required this.onPick});

  final ExperienceDetailVm detail;
  final List<SlotVm> sessions;
  final Key datesKey;
  final SlotVm? picked;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final e = d.experience;
    final now = ref.read(clockProvider).now();
    final next = sessions.where((s) => !s.isFull).firstOrNull ?? sessions.firstOrNull;
    final from = ref.watch(sharedPositionProvider);
    final travel = travelLine(e, d.city, from: from, startsAt: (picked ?? next)?.slot.startsAt);
    final review = d.reviewsPreview.where((r) => (r.review.body ?? '').trim().isNotEmpty).firstOrNull;
    final years = _yearsHosting(d.host, now);
    final hostLine = <String>[if (d.host.isStarHost) 'Star Host', '${years < 1 ? 1 : years} ${years <= 1 ? 'year' : 'years'} hosting'].join(' · ');
    final cancel = _cancelPill(e, sessions, now);
    final pills = <String>[
      'Private groups welcome',
      if (d.isPopular) 'Community favourite',
      if (d.slots.any((s) => s.hasDeal)) 'Deal on some dates',
      if (e.beginnerFriendly) 'Beginner friendly',
    ];
    const divider = Divider(height: AppSpacing.xxxl * 2, color: AppColors.line);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HighlightText(e.title, style: AppText.pageTitle),
          const SizedBox(height: AppSpacing.xs),
          _RatingLine(detail: d),
          const SizedBox(height: AppSpacing.sm),
          Text(e.summary.sentence, style: AppText.lead.copyWith(color: AppColors.inkSoft)),
          const SizedBox(height: AppSpacing.xl),
          _FactsTicket(detail: d, next: next, cancel: cancel, travel: travel),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[for (final p in pills) StatusPill(label: p, color: AppColors.bg)],
          ),
          const SizedBox(height: AppSpacing.md),
          _Fact(
            leading: Avatar(name: d.host.displayName, url: d.hostProfile.avatarUrl, size: AppSizes.factTile, ring: d.host.isStarHost),
            title: 'Hosted by ${d.host.displayName}',
            line: hostLine,
          ),
          if (review case final r?)
            _Fact(
              icon: Icons.rate_review_rounded,
              tint: AppColors.violetLight,
              title: 'Recent guest review',
              line: '“${r.review.body!.trim()}”\n${r.review.createdAt.monthYear}',
              maxLines: 4,
            ),
          if (from == null && !e.isMystery && hasMeetingPosition(e, d.city) && ref.watch(distancesEnabledProvider))
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.ghost(label: 'See how far it is from you', expand: false, onPressed: () => shareLocation(context, ref)),
            ),
          if (d.area case final a?) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              color: AppColors.sunLight,
              pop: true,
              onTap: () => context.push(Routes.area(a.slug)),
              child: Row(
                children: <Widget>[
                  const AppIcon(Icons.approval_rounded, size: AppSizes.iconXl),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Counts toward your ${a.shortName} stamp',
                      style: AppText.bodyStrong.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const AppIcon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          divider,
          const _Heading('What you’ll do'),
          _WhatYoullDo(detail: d),
          if (e.inclusions.isNotEmpty) ...<Widget>[const SizedBox(height: AppSpacing.md), const _Heading('What’s included'), _Included(e.inclusions)],
          divider,
          KeyedSubtree(
            key: datesKey,
            child: _Availability(experience: e, sessions: sessions, picked: picked, onPick: onPick),
          ),
          divider,
          _Ratings(detail: d),
          divider,
          const _Heading('Where we’ll meet'),
          _WhereWeMeet(detail: d),
          _MoreNearby(detail: d),
          divider,
          const _Heading('About me'),
          _AboutHost(detail: d, now: now),
          const SizedBox(height: AppSpacing.lg),
          SafetyCard(experience: e, host: d.host),
          divider,
          ThingsToKnow(experience: e, picked: picked?.slot, now: now, onAccessibility: () => context.push(Routes.help)),
        ],
      ),
    );
  }
}

int _yearsHosting(Host h, DateTime now) =>
    now.year - h.createdAt.year - (now.month < h.createdAt.month || (now.month == h.createdAt.month && now.day < h.createdAt.day) ? 1 : 0);

/// "2 hrs 45 mins", "90 mins", "3 hrs".
String _longDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m mins';
  final hours = '$h ${h == 1 ? 'hr' : 'hrs'}';
  return m == 0 ? hours : '$hours $m mins';
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Semantics(header: true, child: Text(text, style: AppText.section)),
  );
}

/// "★ 4.90 · 212 ratings · Worli · Walks".
class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.detail});

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final n = d.experience.ratingCount;
    final style = AppText.fact.copyWith(fontWeight: FontWeight.w600);
    return Text.rich(
      TextSpan(
        style: style,
        children: <InlineSpan>[
          // The average waits for three ratings, as it does further down.
          if (n >= 3) ...<InlineSpan>[
            starRatingSpan(d.experience.ratingAvg.toStringAsFixed(2), style.copyWith(color: AppColors.ink)),
            const TextSpan(text: ' · '),
          ],
          TextSpan(text: <String>[if (n > 0) '$n ${n == 1 ? 'rating' : 'ratings'}', d.neighbourhoodName ?? d.city.name, d.category.name].join(' · ')),
        ],
      ),
    );
  }
}

/// When, how long, where to meet and whether it can be cancelled: what people
/// need before they decide, on one ticket.
class _FactsTicket extends StatelessWidget {
  const _FactsTicket({required this.detail, required this.next, required this.cancel, required this.travel});

  final ExperienceDetailVm detail;

  /// The next session with seats, else the next one; null with no dates.
  final SlotVm? next;

  /// Null when none of the dates can be cancelled for a refund.
  final String? cancel;
  final String? travel;

  @override
  Widget build(BuildContext context) {
    final e = detail.experience;
    final when = _TicketFact(
      icon: Icons.event_rounded,
      label: 'Next date',
      value: switch (next) {
        null => 'No dates yet',
        SlotVm(isFull: true, :final slot) => '${slot.startsAt.dayTime} · Full',
        SlotVm(:final slot) => slot.startsAt.dayTime,
      },
    );
    final takes = _TicketFact(
      icon: Icons.schedule_rounded,
      label: 'Takes around',
      value: _longDuration(e.durationMinutes),
      line: 'In ${ListingLanguages.say(ListingLanguages.of(e.tags))}',
    );
    return TicketPanel(
      loud: true,
      pageColor: AppColors.surface,
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LayoutBuilder(
            builder: (context, c) => c.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 330
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      when,
                      const SizedBox(height: AppSpacing.md),
                      takes,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 4, child: when),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(flex: 3, child: takes),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          _TicketFact(
            icon: Icons.place_rounded,
            label: 'Meet at',
            value: e.isMystery ? 'Meeting point revealed 24 hours before' : e.meetingPointName,
            line: <String>[?detail.neighbourhoodName, detail.city.name].join(', '),
            extra: travel == null ? null : Semantics(label: spoken(travel!), excludeSemantics: true, child: HintLine.travel(travel!)),
          ),
        ],
      ),
      stub: Row(
        children: <Widget>[
          AppIcon(cancel == null ? Icons.event_busy_outlined : Icons.event_available_rounded, size: AppSizes.emoji, color: AppColors.ink),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(cancel ?? (next == null ? 'Dates open soon' : 'No refund on these dates'), style: AppText.leadStrong)),
        ],
      ),
    );
  }
}

/// A small label over the answer.
class _TicketFact extends StatelessWidget {
  const _TicketFact({required this.icon, required this.label, required this.value, this.line, this.extra});

  final IconData icon;
  final String label;
  final String value;
  final String? line;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppIcon(icon, size: AppSizes.emoji, color: AppColors.ink),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: AppText.fact),
              Text(value, style: AppText.bodyStrong),
              if (line case final l?) Text(l, style: AppText.fact),
              ?extra,
            ],
          ),
        ),
      ],
    ),
  );
}

/// A tick for each thing in the price.
class _Included extends StatelessWidget {
  const _Included(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final i in items)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.check_rounded, size: AppSizes.emoji, color: AppColors.green),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(i.sentence, style: AppText.lead)),
            ],
          ),
        ),
    ],
  );
}

/// An icon tile (or a photo), a heading and a line under it.
class _Fact extends StatelessWidget {
  const _Fact({required this.title, required this.line, this.icon, this.tint = AppColors.bg, this.leading, this.maxLines = 2});

  final IconData? icon;
  final Color tint;
  final Widget? leading;
  final String title;
  final String line;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          leading ??
              Container(
                width: AppSizes.factTile,
                height: AppSizes.factTile,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: AppRadii.smR,
                  border: Border.all(color: AppColors.line),
                ),
                child: AppIcon(icon, color: AppColors.ink, size: AppSizes.iconMd),
              ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppText.bodyStrong),
                const SizedBox(height: AppSpacing.xxs),
                Text(line, style: AppText.bodyMuted, maxLines: maxLines, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The meeting point, then the description a sentence at a time, each with a
/// photo, on a line.
class _WhatYoullDo extends StatelessWidget {
  const _WhatYoullDo({required this.detail});

  static const double _dot = 32;

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final e = detail.experience;
    final sentences = e.description.split(RegExp(r'(?<=[.!?])\s+')).map((s) => s.trim()).where((s) => s.isNotEmpty).take(5).toList();
    final steps = <(String, String?)>[
      if (e.isMystery)
        ('Meet your host', 'The meeting point is revealed 24 hours before.')
      else
        ('Meet at ${e.meetingPointName}', 'Your host will be waiting here, and you’ll get started together.'),
      for (final s in sentences) (s.sentence, null),
    ];
    return Column(
      children: <Widget>[
        for (final (i, (title, body)) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Numbers, not pictures: no photo says which step it shows.
                SizedBox(
                  width: _dot,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: _dot,
                        height: _dot,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == 0 ? AppColors.sun : AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(width: AppSizes.outline),
                        ),
                        child: Text(
                          '${i + 1}',
                          textScaler: TextScaler.noScaling,
                          style: AppText.small.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (i < steps.length - 1) Expanded(child: Container(width: 2, color: AppColors.line)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xl, top: AppSpacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: body == null ? AppText.lead : AppText.leadStrong),
                        if (body != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), Text(body, style: AppText.bodyMuted)],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// How many ratings, the average once there are three, and the first few.
class _Ratings extends StatelessWidget {
  const _Ratings({required this.detail});

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final e = detail.experience;
    final n = e.ratingCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Row(
            children: <Widget>[
              if (n >= 3) ...<Widget>[
                const AppIcon(Icons.star_rounded, color: AppColors.sun, size: AppSizes.iconLg),
                const SizedBox(width: AppSpacing.xs),
                Text('${e.ratingAvg.toStringAsFixed(2)} · ', style: AppText.section),
              ],
              Flexible(child: Text(n == 0 ? 'No ratings yet' : '$n ${n == 1 ? 'rating' : 'ratings'}', style: AppText.section)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (n < 3) Text(n == 0 ? 'Be one of the first guests to rate it.' : 'Average rating will appear after 3 ratings.', style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.lg),
        for (final r in detail.reviewsPreview.take(2))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ReviewTile(vm: r, compact: true),
          ),
        if (n > 0) AppButton.secondary(label: 'Show all ratings', onPressed: () => context.push(Routes.experienceReviews(e.slug))),
        Center(
          child: AppButton.ghost(
            label: 'Learn how ratings and reviews work',
            expand: false,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('How reviews work'),
                content: const Text(
                  'Only guests who checked in can rate an experience, after it ends. The average shows once there are three ratings, and hosts can reply to add context.',
                ),
                actions: <Widget>[AppButton.ghost(label: 'Got it', onPressed: () => Navigator.of(context).pop())],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Upcoming sessions as cards. Tap one to book it.
class _Availability extends StatelessWidget {
  const _Availability({required this.experience, required this.sessions, required this.picked, required this.onPick});

  final Experience experience;
  final List<SlotVm> sessions;
  final SlotVm? picked;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final e = experience;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _Heading('Upcoming availability'),
        if (sessions.isEmpty)
          const EmptyState(
            compact: true,
            icon: Icons.event_busy_rounded,
            title: 'No dates right now',
            message: 'Save it to your wishlist and we’ll tell you when new dates open.',
          )
        else ...<Widget>[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final (i, s) in sessions.take(_sessionsShownHere).indexed) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  _SessionCard(
                    key: ValueKey<String>('session-${s.slot.id}'),
                    slot: s,
                    basePaise: e.pricePaise,
                    selected: s.slot.id == picked?.slot.id,
                    onTap: s.isFull ? null : () => onPick(s.slot.id),
                  ),
                ],
              ],
            ),
          ),
          if (sessions.length > _sessionsShownHere) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton.secondary(label: 'See all dates', onPressed: () => context.push(Routes.pickDate(e.slug))),
          ],
        ],
      ],
    );
  }
}

class _SessionCard extends ConsumerWidget {
  const _SessionCard({super.key, required this.slot, required this.basePaise, required this.selected, required this.onTap});

  final SlotVm slot;
  final int basePaise;
  final bool selected;

  /// Null when it's full.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(clockProvider).now();
    final start = slot.slot.startsAt;
    final today = now.istDate;
    final day = start.istDate;
    final name = day == today
        ? 'Today, ${start.dayMonth.split(' ').skip(1).join(' ')}'
        : day == today.add(const Duration(days: 1))
        ? 'Tomorrow, ${start.dayMonth.split(' ').skip(1).join(' ')}'
        : start.dayMonth;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label:
          '$name, ${start.time} to ${slot.slot.endsAt.time}'
          ', ${Money.format(slot.deal?.dealPricePaise ?? basePaise)}, ${SessionPrice.tagFor(slot)}',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        builder: (context, pressed) => AnimatedContainer(
          duration: AppDurations.tap,
          width: 200,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: selected ? AppColors.sunLight : AppColors.surface,
            borderRadius: AppRadii.cardR,
            border: Border.all(color: selected ? AppColors.ink : AppColors.outlineQuiet, width: AppSizes.outline),
            boxShadow: selected ? AppShadows.popSmall : AppShadows.none,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(name, style: AppText.bodyStrong, maxLines: AppResponsive.lines(context, 1), overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.xxs),
              Text('${start.time} – ${slot.slot.endsAt.time}', style: AppText.bodyMuted),
              const SizedBox(height: AppSpacing.sm),
              SessionPrice(slot: slot, basePaise: basePaise, alignStart: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhereWeMeet extends StatelessWidget {
  const _WhereWeMeet({required this.detail});

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final e = detail.experience;
    if (e.isMystery) {
      return const Text('Revealed 24 hours before', style: AppText.bodyStrong);
    }
    final station = _nearestStation(e.meetingLat, e.meetingLng, detail.city.slug);
    final placed = hasMeetingPosition(e, detail.city);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(e.meetingPointName, style: AppText.bodyStrong),
        Text(<String>[?detail.neighbourhoodName, detail.city.name].join(', '), style: AppText.bodyMuted),
        if (station != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          MeetingMap(lat: e.meetingLat, lng: e.meetingLng, station: station, stationKm: _distanceKm(e.meetingLat, e.meetingLng, station.lat, station.lng)),
        ],
        if (placed)
          AppButton.ghost(
            label: 'Open maps',
            icon: Icons.open_in_new_rounded,
            expand: false,
            onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${e.meetingLat},${e.meetingLng}')),
          ),
      ],
    );
  }
}

Station? _nearestStation(double lat, double lng, String citySlug) {
  final stations = MumbaiTrains.of(citySlug);
  if (stations.isEmpty) return null;
  return stations.reduce((a, b) => _distanceKm(lat, lng, a.lat, a.lng) < _distanceKm(lat, lng, b.lat, b.lng) ? a : b);
}

double _distanceKm(double latA, double lngA, double latB, double lngB) {
  final lat = (latA - latB) * 111.2;
  final lng = (lngA - lngB) * 111.2 * math.cos(latA * math.pi / 180);
  return math.sqrt(lat * lat + lng * lng);
}

/// More from this host, then more in the city: the same kind first.
class _MoreNearby extends ConsumerWidget {
  const _MoreNearby({required this.detail});

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final city = ref.watch(cityExperiencesProvider(d.city.id)).value ?? const <ExperienceCardVm>[];
    final byHost = <String>{for (final c in d.hostActivities) c.experience.id};
    final more = <ExperienceCardVm>[
      for (final c in city)
        if (c.experience.id != d.experience.id && !byHost.contains(c.experience.id) && c.category.id == d.category.id) c,
      for (final c in city)
        if (c.experience.id != d.experience.id && !byHost.contains(c.experience.id) && c.category.id != d.category.id) c,
    ].take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (d.hostActivities.isNotEmpty) _rail(context, 'More from ${d.host.displayName}', d.hostActivities, 'host-${d.host.id}'),
        if (more.isNotEmpty) _rail(context, 'More experiences', more, 'more-${d.experience.id}'),
      ],
    );
  }

  Widget _rail(BuildContext context, String title, List<ExperienceCardVm> items, String scope) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Divider(height: AppSpacing.xxxl * 2, color: AppColors.line),
        Semantics(header: true, child: Text(title, style: AppText.section)),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (i, item) in items.indexed) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                ExperienceTile(vm: item, heroScope: scope, ticket: TicketSize.quiet),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The host: photo, name, what they do and their story. Guests can write to
/// them once they've booked, from the booking.
class _AboutHost extends StatelessWidget {
  const _AboutHost({required this.detail, required this.now});

  final ExperienceDetailVm detail;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final h = detail.host;
    final years = _yearsHosting(h, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Avatar(name: h.displayName, url: detail.hostProfile.avatarUrl, size: AppSizes.avatarLg, ring: h.isStarHost),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(child: Text(h.displayName, style: AppText.h3)),
                            if (h.onboardingSteps[OnboardingSteps.id] ?? false) ...<Widget>[
                              const SizedBox(width: AppSpacing.xs),
                              const AppIcon(Icons.verified_rounded, size: AppSizes.iconMd, semanticLabel: 'Verified'),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(h.isStarHost ? 'Star Host in ${detail.city.name}' : 'Host in ${detail.city.name}', style: AppText.smallMuted),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppResponsive.tight(
                child: IntrinsicHeight(
                  child: Row(
                    children: <Widget>[
                      _HostStat(
                        value: h.ratingCount == 0 ? 'New' : h.ratingAvg.toStringAsFixed(1),
                        label: h.ratingCount == 0 ? 'Rating' : '${Money.groupIndian(h.ratingCount)} reviews',
                      ),
                      const VerticalDivider(width: AppSpacing.lg, thickness: 1, color: AppColors.line),
                      _HostStat(value: Money.groupIndian(h.guestsHosted), label: 'Guests hosted'),
                      const VerticalDivider(width: AppSpacing.lg, thickness: 1, color: AppColors.line),
                      _HostStat(value: '${years < 1 ? 1 : years}', label: years <= 1 ? 'Year hosting' : 'Years hosting'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (h.bio case final bio? when bio.trim().isNotEmpty) ...<Widget>[const SizedBox(height: AppSpacing.lg), Text(bio.sentence, style: AppText.body)],
        if (h.responseMinutesAvg case final m?) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text('Usually replies in $m min.', style: AppText.smallMuted),
        ],
        const SizedBox(height: AppSpacing.lg),
        const Text('To keep your payment safe, always pay and message hosts through Elsewhrr.', style: AppText.caption, textAlign: TextAlign.center),
      ],
    );
  }
}

class _HostStat extends StatelessWidget {
  const _HostStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: <Widget>[
        Text(value, style: AppText.h3),
        Text(label, style: AppText.caption, textAlign: TextAlign.center),
      ],
    ),
  );
}

/// Our seal, a word on this kind of host, and a way to report the listing.
class _Footer extends StatelessWidget {
  const _Footer({required this.detail});

  /// The size of the question before it.
  static final TextStyle _reportLink = AppText.small.copyWith(color: AppColors.royal, fontWeight: FontWeight.w700);

  final ExperienceDetailVm detail;

  @override
  Widget build(BuildContext context) {
    final kind = detail.category.name;
    return Container(
      width: double.infinity,
      color: AppColors.bg,
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.huge, AppSpacing.page, AppSpacing.xxl),
      child: ContentWidth(
        child: Column(
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.sun,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: AppSizes.outline),
                boxShadow: AppShadows.pop,
              ),
              child: const BrandLogo(BrandMark.icon, height: 56),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Broken by hand so no word is left alone on the second line.
            Text('$kind with hosts\nwho know their city', style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'The Elsewhrr promise: hosts we’ve checked ourselves,\nrated only by guests who were really there.',
              style: AppText.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const Divider(height: AppSpacing.huge * 1.5, color: AppColors.line),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                const Text('See an issue? ', style: AppText.small),
                InkWell(
                  onTap: () => context.push(Routes.report(ReportTarget.experience, detail.experience.id)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text('Report this listing', style: _reportLink),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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

/// "From ₹1,800" and the button. Names a date only once one is picked.
/// Whether [s] can still be cancelled for a full refund.
bool _refundable(Experience e, SlotVm s, DateTime now) =>
    CancellationPolicy.isOpen(allowed: e.allowCancellation, startsAt: s.slot.startsAt, hours: e.cancellationHours, now: now);

/// Promises free cancellation only for the sessions that have it. The ones
/// without it are always the soonest.
String? _cancelPill(Experience e, List<SlotVm> sessions, DateTime now) {
  final open = sessions.where((s) => !s.isFull);
  final refundable = open.where((s) => _refundable(e, s, now)).length;
  if (refundable == 0) return null;
  return refundable == open.length ? 'Free cancellation' : 'Free cancellation on later dates';
}

class _BookBar extends ConsumerWidget {
  const _BookBar({required this.experience, required this.sessions, required this.picked, required this.onShowDates});

  final Experience experience;
  final List<SlotVm> sessions;
  final SlotVm? picked;

  /// Scrolls to "Upcoming availability"; null opens the date picker.
  final VoidCallback? onShowDates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    int priceOf(SlotVm s) => s.deal?.dealPricePaise ?? experience.pricePaise;
    final open = sessions.where((s) => !s.isFull);
    final s = picked;
    final price = s != null ? priceOf(s) : open.fold<int>(experience.pricePaise, (a, x) => priceOf(x) < a ? priceOf(x) : a);
    // The rule for the price shown, not for the listing as a whole.
    final now = watchNow(ref);
    final refundable = s != null ? _refundable(experience, s, now) : open.any((x) => priceOf(x) == price && _refundable(experience, x, now));
    final (label, onTap) = switch (s) {
      _ when sessions.isEmpty => ('No dates', null),
      SlotVm(isFull: true) => ('Full', null),
      // One guest, so the price on the button is the price at checkout.
      SlotVm() => ('Book · ${Money.format(price)}', () => openCheckout(context, ref, s.slot.id, guests: 1)),
      null => (
        // The price is beside the button, so it isn't said twice.
        open.isEmpty ? 'Check dates · all full' : 'Check dates',
        onShowDates ?? () => context.push(Routes.pickDate(experience.slug)),
      ),
    };
    final terms = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text.rich(
          TextSpan(
            style: AppText.fact,
            children: <InlineSpan>[
              if (s == null) const TextSpan(text: 'From '),
              TextSpan(text: Money.format(price), style: AppText.priceTotal),
            ],
          ),
        ),
        if (s != null) Text(s.slot.startsAt.dayTime, style: AppText.fact),
        if (refundable)
          Text(
            'Free cancellation',
            style: AppText.fact.copyWith(color: AppColors.green, fontWeight: FontWeight.w700),
          )
        else if (open.isNotEmpty)
          Text(s != null ? 'No refund on this date' : 'No refund at this price', style: AppText.fact.copyWith(fontWeight: FontWeight.w700)),
        CurrencyEstimate(paise: price),
      ],
    );
    // Large text needs the whole width for each.
    final stacked = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) < 280;
    final button = AppButton(label: label, variant: AppButtonVariant.sun, tall: true, expand: stacked, onPressed: onTap);
    return StickyBar(
      child: ContentWidth(
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  terms,
                  const SizedBox(height: AppSpacing.sm),
                  button,
                ],
              )
            : Row(
                children: <Widget>[
                  Expanded(child: terms),
                  const SizedBox(width: AppSpacing.md),
                  button,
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
            AspectRatio(aspectRatio: 1 / 0.68, child: SkeletonBox(radius: 0)),
            Padding(
              padding: EdgeInsets.all(AppSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SkeletonBox(width: 260, height: 28),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(width: 200, height: 16),
                  SizedBox(height: AppSpacing.xl),
                  SkeletonBox(height: 190, radius: AppRadii.group),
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
