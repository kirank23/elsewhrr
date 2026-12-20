import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/iterable_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../domain/discovery/mood.dart';
import '../../domain/discovery/ranking.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/experience_tile.dart';
import '../common/fetch.dart';
import '../common/travel.dart';

/// Listings this person skipped, so they stay away after the app restarts.
final swipeSkipsProvider = AsyncNotifierProvider<SwipeSkips, Set<String>>(SwipeSkips.new);

class SwipeSkips extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    ref.watch(sessionProvider.select((s) => s.value?.userId));
    // Never worth an error: without them the cards just come back.
    return (await ref.read(experienceRepositoryProvider).skips()).fold((ids) => ids, (_) => const <String>{});
  }

  Future<void> mark(Set<String> ids, {required bool skipped}) async {
    if (ids.isEmpty) return;
    final now = state.value ?? const <String>{};
    state = AsyncData<Set<String>>(skipped ? now.union(ids) : now.difference(ids));
    await ref.read(experienceRepositoryProvider).setSkipped(ids, skipped: skipped);
  }
}

/// The swipe cards for a day or price.
final swipeCardsProvider = FutureProvider.autoDispose.family<List<WeekendCardVm>, DiscoverRequest>(
  (ref, r) => fetchCached(ref, 'swipe:${r.hashCode}', () => ref.read(experienceRepositoryProvider).swipeCards(r)),
);

/// Mood chips and a stack of cards to throw: right saves, left skips. Undo
/// brings the last card back, and takes back its save.
class WeekendDeck extends ConsumerStatefulWidget {
  const WeekendDeck({super.key, required this.cards, this.filters = const <Widget>[], this.filterKey, this.when = 'this weekend', this.onClear, this.onRetry});

  final AsyncValue<List<WeekendCardVm>> cards;

  /// Day and price, before the moods.
  final List<Widget> filters;

  /// The deck starts over when this changes.
  final Object? filterKey;

  /// "this weekend", "tomorrow", "on Sat 26 Dec".
  final String when;

  /// Takes the day and price off. Null when there are none.
  final VoidCallback? onClear;
  final VoidCallback? onRetry;

  static const int maxCards = 10;

  @override
  ConsumerState<WeekendDeck> createState() => _WeekendDeckState();
}

class _WeekendDeckState extends ConsumerState<WeekendDeck> with SingleTickerProviderStateMixin {
  /// Null until the cards are in: then the first mood that has some.
  Mood? _picked;
  Mood get _mood => _picked ?? Mood.touchGrass;

  /// The skipped cards left out of this deck. Cards skipped since stay in
  /// until it starts over, so the count and Undo keep working.
  Set<String>? _hidden;

  /// How far the top card has been dragged sideways, in pixels.
  late final AnimationController _x = AnimationController.unbounded(vsync: this, value: 0);

  /// The cards already thrown. [save] is set when the throw saved the card.
  final List<({bool right, String id, Future<bool?>? save})> _thrown = <({bool right, String id, Future<bool?>? save})>[];
  int _index = 0;
  bool _flying = false;

  /// Held by its lower half, a card tilts the other way.
  double _grip = 1;
  double _width = 350;

  static const double _flick = 700;

  double get _threshold => math.min(_width * 0.3, 130);

  /// Far enough for a tilted card to be off the screen.
  double get _away => (MediaQuery.sizeOf(context).width + _width) / 2 + 120;
  bool get _still => MediaQuery.disableAnimationsOf(context);

  Iterable<WeekendCardVm> _allFor(Mood mood) => (widget.cards.value ?? const <WeekendCardVm>[]).where((c) {
    final e = c.card.experience;
    return mood.matches(categoryId: e.categoryId, tags: e.tags, goodForSolo: e.goodForSolo, pricePaise: c.card.pricePaise);
  });

  List<WeekendCardVm> _cardsFor(Mood mood) =>
      _allFor(mood).where((c) => !(_hidden?.contains(c.card.experience.id) ?? false)).take(WeekendDeck.maxCards).toList();

  @override
  void didUpdateWidget(WeekendDeck old) {
    super.didUpdateWidget(old);
    if (old.filterKey != widget.filterKey) _restart();
  }

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _restart([Mood? mood]) {
    _x.value = 0;
    setState(() {
      _picked = mood ?? _picked;
      _hidden = ref.read(swipeSkipsProvider).value;
      _index = 0;
      _flying = false;
      _thrown.clear();
    });
  }

  /// Brings back the cards skipped in this mood.
  void _again() {
    unawaited(ref.read(swipeSkipsProvider.notifier).mark(<String>{for (final c in _allFor(_mood)) c.card.experience.id}, skipped: false));
    _restart();
  }

  void _dragStart(DragStartDetails d, double height) {
    if (_flying) return;
    _x.stop();
    _grip = d.localPosition.dy > height / 2 ? -1 : 1;
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (_flying) return;
    final before = _x.value.abs() > _threshold;
    _x.value += d.delta.dx;
    // A tick when letting go would throw it.
    if (!before && _x.value.abs() > _threshold) unawaited(HapticFeedback.selectionClick());
  }

  void _dragEnd(double velocity) {
    if (_flying) return;
    final x = _x.value;
    // Speed in the direction it has been dragged; negative when pulled back.
    final speed = velocity * x.sign;
    if (x != 0 && (speed > _flick || (x.abs() > _threshold && speed > -_flick / 2))) {
      unawaited(_throw(right: x > 0, speed: speed));
    } else if (_still) {
      _x.value = 0;
    } else {
      unawaited(_x.animateWith(SpringSimulation(SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 0.65), x, 0, velocity)));
    }
  }

  /// Sends the top card off. Never finishes if the deck restarts meanwhile.
  Future<void> _throw({required bool right, double speed = 0}) async {
    final cards = _cardsFor(_mood);
    if (_flying || _index >= cards.length) return;
    final card = cards[_index].card;
    final id = card.experience.id;
    _flying = true;
    if (!_still) {
      final end = right ? _away : -_away;
      final ms = speed > _flick ? ((end - _x.value).abs() / speed * 1000).clamp(160, 320).round() : 320;
      await _x.animateTo(
        end,
        duration: Duration(milliseconds: ms),
        curve: speed > _flick ? Curves.linear : Curves.easeInOut,
      );
      if (!mounted) return;
    }
    final saved = ref.read(wishlistIdsProvider).value?.contains(id) ?? card.isWishlisted;
    final save = right && !saved ? toggleWishlist(context, ref, id, wasWished: false, quiet: true) : null;
    if (!right) unawaited(ref.read(swipeSkipsProvider.notifier).mark(<String>{id}, skipped: true));
    _x.value = 0;
    setState(() {
      _thrown.add((right: right, id: id, save: save));
      _index++;
      _flying = false;
      _grip = 1;
    });
  }

  Future<void> _undo() async {
    if (_flying || _thrown.isEmpty) return;
    final last = _thrown.removeLast();
    setState(() => _index--);
    if (!last.right) unawaited(ref.read(swipeSkipsProvider.notifier).mark(<String>{last.id}, skipped: false));
    if (_still) {
      _x.value = 0;
    } else {
      _x.value = last.right ? _away : -_away;
      unawaited(_x.animateTo(0, duration: AppDurations.page, curve: AppDurations.enter));
    }
    final saved = await last.save;
    if (saved != true || !mounted) return;
    // It may have been taken off the wishlist elsewhere since.
    if (ref.read(wishlistIdsProvider).value?.contains(last.id) ?? true) await toggleWishlist(context, ref, last.id, wasWished: true, quiet: true);
  }

  /// One card of the stack. The one underneath grows into place as the top one
  /// leaves, so it is already there when its turn comes.
  Widget _layer({required Key key, required bool top, required Widget child}) => AnimatedBuilder(
    key: key,
    animation: _x,
    child: RepaintBoundary(child: child),
    builder: (context, child) {
      final x = _x.value;
      final pull = (x.abs() / _threshold).clamp(0.0, 1.0);
      final settle = top ? 1.0 : pull;
      return IgnorePointer(
        ignoring: !top,
        child: ExcludeSemantics(
          excluding: !top,
          child: Transform.translate(
            offset: top ? Offset(x, x.abs() * 0.06) : Offset(0, 16 * (1 - settle)),
            child: Transform.rotate(
              angle: top && !_still ? (x / _width).clamp(-1.5, 1.5) * 0.28 * _grip : 0,
              child: Transform.scale(
                scale: 0.94 + 0.06 * settle,
                alignment: Alignment.bottomCenter,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    child!,
                    Positioned(
                      top: 72,
                      left: AppSpacing.xl,
                      child: _Stamp.save(opacity: top && x > 0 ? pull : 0),
                    ),
                    Positioned(
                      top: 72,
                      right: AppSpacing.xl,
                      child: _Stamp.skip(opacity: top && x < 0 ? pull : 0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _empty() {
    final when = widget.when;
    if (_allFor(_mood).isNotEmpty) {
      return EmptyState(
        compact: true,
        icon: Icons.style_rounded,
        title: 'You’ve seen them all',
        message: 'You skipped every “${_mood.label}” card $when. Skipped cards stay away for two weeks.',
        actionLabel: 'Show them again',
        onAction: _again,
      );
    }
    final none = widget.cards.requireValue.isEmpty;
    final clear = widget.onClear;
    return EmptyState(
      compact: true,
      icon: Icons.event_busy_rounded,
      title: 'Nothing here $when',
      message: clear != null
          ? (none ? 'Try another day or price.' : 'Try another mood, day or price.')
          : (none ? 'Seats go fast. See what’s on next instead.' : 'Try another mood, or see everything that’s open.'),
      actionLabel: clear != null ? 'Clear day and price' : (none ? 'Browse all' : 'See the whole weekend'),
      onAction: clear ?? () => context.push(none ? Routes.search() : Routes.seeAll(DiscoverRail.nearWeekend.name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skips = ref.watch(swipeSkipsProvider);
    _hidden ??= skips.value;
    final ready = widget.cards.hasValue && _hidden != null;
    if (ready) _picked ??= Mood.values.where((m) => _cardsFor(m).isNotEmpty).firstOrNull;
    final cards = ready ? _cardsFor(_mood) : const <WeekendCardVm>[];
    final index = math.min(_index, cards.length);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final height = 432 + (scale > 1 ? (scale - 1) * 184 : 0.0);
    final current = index < cards.length ? cards[index] : null;
    Widget layer(int i) => i == cards.length
        ? _layer(
            key: const ValueKey<String>('end'),
            top: i == index,
            child: _EndCard(mood: _mood, onAgain: _again, onClear: widget.onClear),
          )
        : _layer(
            key: ValueKey<String>(cards[i].card.experience.id),
            top: i == index,
            child: _DeckCard(vm: cards[i], position: '${i + 1} of ${cards.length}'),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ChipRow(
          children: <Widget>[
            ...widget.filters,
            if (widget.filters.isNotEmpty) const SizedBox(height: 20, child: VerticalDivider(width: 1, thickness: 1, color: AppColors.line)),
            for (final m in Mood.values) AppChip(label: m.label, selected: _picked == m, onTap: () => _restart(m)),
          ],
        ),
        if (cards.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: AppSpacing.pageInsets,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _thrown.isEmpty
                        ? const Text('Swipe right to save, left to skip', style: AppText.smallMuted)
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _undo,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                foregroundColor: AppColors.ink,
                                textStyle: AppText.small.copyWith(fontWeight: FontWeight.w700),
                              ),
                              icon: const Icon(Icons.undo_rounded, size: 18),
                              label: const Text('Undo'),
                            ),
                          ),
                  ),
                  if (current != null) Text('${index + 1} of ${cards.length}', style: AppText.smallMuted),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        if (!ready)
          Padding(
            padding: AppSpacing.pageInsets,
            child: AsyncView<List<WeekendCardVm>>(
              value: widget.cards.hasValue ? const AsyncLoading<List<WeekendCardVm>>() : widget.cards,
              showOfflineBanner: false,
              onRetry: widget.onRetry ?? () {},
              skeleton: Skeleton(
                child: SkeletonBox(height: height, radius: AppRadii.sheet),
              ),
              builder: (_, _) => const SizedBox.shrink(),
            ),
          )
        else if (cards.isEmpty)
          Padding(padding: AppSpacing.pageInsets, child: _empty())
        else ...<Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SizedBox(
                  height: height,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      _width = c.maxWidth;
                      final live = current != null;
                      return GestureDetector(
                        // The buttons below do the same for screen readers.
                        excludeFromSemantics: true,
                        onHorizontalDragStart: live ? (d) => _dragStart(d, height) : null,
                        onHorizontalDragUpdate: live ? _dragUpdate : null,
                        onHorizontalDragEnd: live ? (d) => _dragEnd(d.primaryVelocity ?? 0) : null,
                        onHorizontalDragCancel: live ? () => _dragEnd(0) : null,
                        child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: <Widget>[if (live) layer(index + 1), layer(index)]),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          // Keeps its space on the last card, so the page doesn't jump.
          Visibility(
            visible: current != null,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _Actions(vm: current ?? cards.last, onSkip: () => _throw(right: false), onSave: () => _throw(right: true)),
          ),
        ],
      ],
    );
  }
}

/// What letting go will do, stamped on the card as it's dragged.
class _Stamp extends StatelessWidget {
  const _Stamp.save({required this.opacity}) : text = 'SAVE', icon = Icons.favorite_rounded, color = AppColors.coral, angle = -0.2;
  const _Stamp.skip({required this.opacity}) : text = 'SKIP', icon = Icons.close_rounded, color = AppColors.surface, angle = 0.2;

  final String text;
  final IconData icon;
  final Color color;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadii.mdR,
            border: Border.all(width: AppSizes.outline),
            boxShadow: AppShadows.popSmall,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, color: AppColors.ink),
              const SizedBox(width: AppSpacing.sm),
              Text(text, style: AppText.h2, textScaler: TextScaler.noScaling),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DeckCard extends ConsumerWidget {
  const _DeckCard({required this.vm, required this.position});

  final WeekendCardVm vm;
  final String position;

  static String _goingLine(GoingVm g) {
    final others = g.total - g.friends.length;
    final who = g.total == 0
        ? 'Be the first to join'
        : g.friends.isEmpty
        ? '${g.total} going'
        : others <= 0
        ? '${g.friends.map((n) => n.firstName).join(' and ')} going'
        : '${g.friends.first.firstName} + ${g.total - 1} going';
    return g.solo > 0 ? '$who · ${g.solo} solo' : who;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = vm.card;
    final e = c.experience;
    final slot = c.nextSlot!;
    final g = vm.going;
    final left = slot.seatsLeft;
    final when = slot.slot.startsAt.dayMonth;
    final price = '${Money.format(c.pricePaise)} $onwards';
    final going = _goingLine(g);
    final travel = c.travelLineFrom(ref.watch(sharedPositionProvider));
    final others = g.total - g.friends.length;
    final stickers = <Widget>[if (c.isNew) const PhotoTag('New'), if (c.percentOff case final p?) OfferTag(p), if (left <= 5) PhotoTag('$left left')];
    void open() => context.push(Routes.experience(e.slug), extra: 'deck');
    return Semantics(
      button: true,
      onTap: open,
      label: <String>[
        e.title,
        position,
        when,
        price,
        ?travel,
        e.summary,
        going,
        if (c.percentOff case final p?) '$p% off',
        if (c.isNew) 'New',
        if (left <= 5) '$left seats left',
        if (e.goodForSolo) 'Solo-friendly',
      ].join('. '),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(AppRadii.sheet)), boxShadow: AppShadows.raised),
        child: Material(
          color: AppColors.ink,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadii.sheet)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ExperienceImage(url: c.coverImage, categoryId: c.category.id, alt: e.title, heroTag: experienceHeroTag(e.id, 'deck')),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0x000E1726), Color(0xE60E1726)],
                      stops: <double>[0.4, 0.75],
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.lg,
                  right: AppSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (final s in stickers) ...<Widget>[s, const SizedBox(height: AppSpacing.md)],
                      if (e.goodForSolo) const PhotoTag('Solo-friendly'),
                    ],
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${when.toUpperCase()} · $price',
                        style: AppText.small.copyWith(color: AppColors.sunLight, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        e.title,
                        style: AppText.h1.copyWith(color: AppColors.onInk, fontSize: 26),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        e.summary,
                        style: AppText.small.copyWith(color: AppColors.onInk),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (travel != null) ...<Widget>[const SizedBox(height: AppSpacing.sm), HintLine.travel(travel, color: AppColors.onInk)],
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: <Widget>[
                          if (g.friends.isNotEmpty) ...<Widget>[
                            AvatarStack(names: g.friends.take(2).toList()),
                            if (others > 0)
                              Transform.translate(
                                offset: const Offset(-8, 0),
                                child: Container(
                                  width: AppSizes.avatarSm,
                                  height: AppSizes.avatarSm,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(width: AppSizes.outline),
                                  ),
                                  child: Text(
                                    '+${g.total - g.friends.take(2).length}',
                                    style: AppText.caption.copyWith(color: AppColors.ink, fontSize: 10, height: 1, fontWeight: FontWeight.w700),
                                    textScaler: TextScaler.noScaling,
                                  ),
                                ),
                              )
                            else
                              const SizedBox(width: AppSpacing.sm),
                          ],
                          Expanded(
                            child: Text(going, style: AppText.small.copyWith(color: AppColors.onInk)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cross, "You in?" and heart, for the card on show.
class _Actions extends ConsumerWidget {
  const _Actions({required this.vm, required this.onSkip, required this.onSave});

  final WeekendCardVm vm;
  final VoidCallback onSkip;

  /// Throws the card right. Removing a save leaves it where it is.
  final VoidCallback onSave;

  static Widget _round({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.surface,
    Color iconColor = AppColors.muted,
    Widget? child,
  }) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: DecoratedBox(
      decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.card),
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 52,
            child: Center(child: child ?? Icon(icon, color: iconColor)),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = vm.card.experience;
    final saved = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? vm.card.isWishlisted));
    return Padding(
      padding: AppSpacing.pageInsets,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _round(icon: Icons.close_rounded, label: 'Skip', onTap: onSkip),
          const SizedBox(width: AppSpacing.lg),
          Flexible(
            child: AppButton(
              label: 'You in? · ${Money.format(vm.card.pricePaise)}',
              expand: false,
              onPressed: () => context.push(Routes.experience(e.slug), extra: 'deck'),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          _round(
            icon: Icons.favorite_rounded,
            label: saved ? 'Remove from wishlist' : 'Save to wishlist',
            color: saved ? AppColors.coral : AppColors.surface,
            child: HeartIcon(key: ValueKey<String>(e.id), saved: saved, size: AppSizes.iconLg, idleColor: AppColors.coral, savedColor: AppColors.surface),
            onTap: saved ? () => toggleWishlist(context, ref, e.id, wasWished: true) : onSave,
          ),
        ],
      ),
    );
  }
}

class _EndCard extends StatelessWidget {
  const _EndCard({required this.mood, required this.onAgain, this.onClear});

  final Mood mood;
  final VoidCallback onAgain;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: const BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.all(Radius.circular(AppRadii.sheet))),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            'That’s “${mood.label}” done',
            style: AppText.h2.copyWith(color: AppColors.onInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            onClear == null ? 'Try another mood, or see everything that’s open.' : 'Try another mood, day or price.',
            style: AppText.small.copyWith(color: AppColors.mutedOnInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppButton.secondary(
            label: onClear == null ? 'See the whole weekend' : 'Clear day and price',
            expand: false,
            onPressed: onClear ?? () => context.push(Routes.seeAll(DiscoverRail.nearWeekend.name)),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton.secondary(label: 'Start again', expand: false, onPressed: onAgain),
        ],
      ),
    );
  }
}
