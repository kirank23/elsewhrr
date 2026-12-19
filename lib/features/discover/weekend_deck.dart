import 'package:flutter/material.dart';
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
import '../common/travel.dart';

/// Mood chips and the cards to swipe. Left (or the cross) moves on, right goes
/// back. Saving is only ever the heart, so a swipe can't do it by accident.
class WeekendDeck extends ConsumerStatefulWidget {
  const WeekendDeck({super.key, required this.cards});

  final List<WeekendCardVm> cards;

  static const int maxCards = 10;

  @override
  ConsumerState<WeekendDeck> createState() => _WeekendDeckState();
}

class _WeekendDeckState extends ConsumerState<WeekendDeck> {
  late Mood _mood = Mood.values.firstWhere((m) => _cardsFor(m).isNotEmpty, orElse: () => Mood.touchGrass);
  final PageController _pages = PageController();
  int _index = 0;

  List<WeekendCardVm> _cardsFor(Mood mood) => widget.cards
      .where((c) {
        final e = c.card.experience;
        return mood.matches(categoryId: e.categoryId, tags: e.tags, goodForSolo: e.goodForSolo, pricePaise: c.card.pricePaise);
      })
      .take(WeekendDeck.maxCards)
      .toList();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _pick(Mood m) {
    setState(() {
      _mood = m;
      _index = 0;
    });
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  void _goTo(int page) {
    if (MediaQuery.disableAnimationsOf(context)) return _pages.jumpToPage(page);
    _pages.animateToPage(page, duration: AppDurations.page, curve: AppDurations.enter);
  }

  @override
  Widget build(BuildContext context) {
    final cards = _cardsFor(_mood);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final height = 470 + (scale > 1 ? (scale - 1) * 200 : 0.0);
    final current = _index < cards.length ? cards[_index] : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ChipRow(
          children: <Widget>[for (final m in Mood.values) AppChip(label: m.label, selected: _mood == m, onTap: () => _pick(m))],
        ),
        if (current != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: AppSpacing.pageInsets,
            child: Text('${_index + 1} of ${cards.length}', style: AppText.smallMuted, textAlign: TextAlign.end),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (cards.isEmpty)
          Padding(
            padding: AppSpacing.pageInsets,
            child: EmptyState(
              compact: true,
              icon: Icons.event_busy_rounded,
              title: 'Nothing here this weekend',
              message: widget.cards.isEmpty ? 'Seats go fast. See what’s on next instead.' : 'Try another mood, or see everything that’s open.',
              actionLabel: widget.cards.isEmpty ? 'Browse all' : 'See the whole weekend',
              onAction: () => context.push(widget.cards.isEmpty ? Routes.search() : Routes.seeAll(DiscoverRail.nearWeekend.name)),
            ),
          )
        else ...<Widget>[
          SizedBox(
            height: height,
            child: PageView.builder(
              controller: _pages,
              clipBehavior: Clip.none,
              itemCount: cards.length + 1,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => Padding(
                padding: AppSpacing.pageInsets,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: i == cards.length
                        ? _EndCard(mood: _mood, onAgain: () => _goTo(0))
                        : _DeckCard(vm: cards[i], position: '${i + 1} of ${cards.length}'),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          // Keeps its space on the last card, so the page doesn't jump.
          Visibility(
            visible: current != null,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _Actions(vm: current ?? cards.last, onSkip: () => _goTo(_index + 1)),
          ),
        ],
      ],
    );
  }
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
    final when = '${slot.slot.startsAt.weekdayName} · ${slot.slot.startsAt.time}';
    final price = Money.format(c.pricePaise);
    final going = _goingLine(g);
    final travel = c.travelLineFrom(ref.watch(sharedPositionProvider));
    final others = g.total - g.friends.length;
    final first = left <= 5
        ? Sticker('$left left', color: AppColors.coral, angle: 4)
        : c.percentOff != null
        ? Sticker('${c.percentOff}% off', color: AppColors.coral, angle: 4)
        : vm.isNew
        ? const Sticker('New', color: AppColors.surface, angle: 4)
        : null;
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
        if (left <= 5) '$left seats left',
        if (e.goodForSolo) 'Solo-friendly',
      ].join('. '),
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            left: 14,
            right: 14,
            top: 14,
            bottom: -10,
            child: Transform.rotate(
              angle: AppTilt.radians(3),
              child: const DecoratedBox(
                decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.all(Radius.circular(AppRadii.sheet))),
              ),
            ),
          ),
          DecoratedBox(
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
                          if (first != null) ...<Widget>[first, const SizedBox(height: AppSpacing.md)],
                          if (e.goodForSolo)
                            const Padding(
                              padding: EdgeInsets.only(right: AppSpacing.sm),
                              child: Sticker('Solo-friendly', angle: -4),
                            ),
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
                            style: AppText.h1.copyWith(color: AppColors.onInk, fontSize: 28),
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
        ],
      ),
    );
  }
}

/// Cross, "You in?" and heart, for the card on show.
class _Actions extends ConsumerWidget {
  const _Actions({required this.vm, required this.onSkip});

  final WeekendCardVm vm;
  final VoidCallback onSkip;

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
            dimension: 56,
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
            onTap: () => toggleWishlist(context, ref, e.id, wasWished: saved),
          ),
        ],
      ),
    );
  }
}

class _EndCard extends StatelessWidget {
  const _EndCard({required this.mood, required this.onAgain});

  final Mood mood;
  final VoidCallback onAgain;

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
            'Try another mood, or see everything that’s open.',
            style: AppText.small.copyWith(color: AppColors.mutedOnInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppButton.secondary(label: 'See the whole weekend', expand: false, onPressed: () => context.push(Routes.seeAll(DiscoverRail.nearWeekend.name))),
          const SizedBox(height: AppSpacing.md),
          AppButton.secondary(label: 'Start again', expand: false, onPressed: onAgain),
        ],
      ),
    );
  }
}
