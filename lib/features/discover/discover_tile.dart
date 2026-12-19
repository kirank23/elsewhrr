import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../domain/discovery/ranking.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/experience_tile.dart';
import '../common/travel.dart';

/// "Matches your interests", with the sparkle.
class ReasonLine extends StatelessWidget {
  const ReasonLine(this.text, {super.key, this.icon = true});

  final String text;
  final bool icon;

  @override
  Widget build(BuildContext context) {
    final style = AppText.caption.copyWith(color: AppColors.royal, fontWeight: FontWeight.w700);
    if (!icon) return Text(text, style: style);
    return Row(
      children: <Widget>[
        const Icon(Icons.auto_awesome_rounded, size: AppSizes.iconSm, color: AppColors.royal),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// A listing in a list: a wide photo with a heart and why it's here, then the
/// title, when, stars and price. Set [sponsoredLabel] for a paid card.
class DiscoverTile extends ConsumerWidget {
  const DiscoverTile({super.key, required this.item, this.sponsoredLabel, this.scope = 'all'});

  final DiscoverItem item;
  final String? sponsoredLabel;

  /// Keeps photo transitions apart when a listing is on a page twice.
  final String scope;

  static const double photo = 184;

  /// Roughly one card, for loading states.
  static const double skeletonHeight = photo + 92;

  String get _meta {
    final c = item.card;
    final left = c.nextSlot?.seatsLeft ?? 0;
    return <String>[
      ?item.neighbourhood,
      // The time is on the Experience screen.
      if (c.nextSlot case final s?) s.slot.startsAt.dayMonth else 'No open dates',
      if (left > 0 && left <= 5) '$left left',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = item.card;
    final e = c.experience;
    final travel = c.travelLineFrom(ref.watch(sharedPositionProvider));
    final rain = c.rainLine(watchNow(ref));
    final scope = sponsoredLabel == null ? this.scope : 'ad';
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? c.isWishlisted));
    final photoHeight = MediaQuery.sizeOf(context).width >= Breakpoints.compact ? photo * 1.5 : photo;
    final card = AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(Routes.experience(e.slug), extra: scope),
      semanticLabel: <String>[
        ?sponsoredLabel,
        e.title,
        _meta,
        if (travel != null) spoken(travel),
        ?rain,
        '${Money.format(c.pricePaise)} $onwards',
        if (c.percentOff case final p?) '$p% off',
        if (_tagNew(item)) 'New',
        if (e.ratingCount > 0) 'Rated ${e.ratingAvg.toStringAsFixed(1)}',
        ?item.reason,
      ].join('. '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExperienceImage(
            url: c.coverImage,
            categoryId: c.category.id,
            alt: e.title,
            height: photoHeight,
            heroTag: experienceHeroTag(e.id, scope),
            cacheWidth: 900,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(e.title, style: AppText.title),
                const SizedBox(height: AppSpacing.xxs),
                Text(_meta, style: AppText.smallMuted),
                if (travel != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.travel(travel)],
                if (rain != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.rain(rain)],
                // The pill on the photo says it's an ad, so the reason goes here.
                if (item.reason case final r? when sponsoredLabel != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), ReasonLine(r)],
                const SizedBox(height: AppSpacing.sm),
                RatingPriceRow(rating: e.ratingAvg, ratingCount: e.ratingCount, paise: c.pricePaise, referencePaise: c.referencePricePaise, showCount: true),
              ],
            ),
          ),
        ],
      ),
    );
    return Stack(
      children: <Widget>[
        card,
        // Why it's here sits at the top of the photo, New and the offer at the bottom.
        Positioned(left: AppSpacing.md, top: 0, height: photoHeight - AppSpacing.md, child: _PhotoStickers(item)),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: photoHeight,
          child: HeartPop(key: ValueKey<String>('pop-${e.id}'), saved: wished),
        ),
        if (sponsoredLabel ?? item.reason case final text?)
          Positioned(
            left: AppSpacing.md,
            top: AppSpacing.md,
            right: AppSizes.tapTarget + AppSpacing.md,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _PhotoPill(text, sponsored: sponsoredLabel != null),
                ),
              ),
            ),
          ),
        Positioned(
          right: AppSpacing.xxs,
          top: AppSpacing.xxs,
          child: AppIconButton(
            icon: Icons.favorite_rounded,
            label: wished ? 'Remove from wishlist' : 'Save to wishlist',
            onPressed: () => toggleWishlist(context, ref, e.id, wasWished: wished),
            child: HeartIcon(key: ValueKey<String>(e.id), saved: wished, onPhoto: true),
          ),
        ),
      ],
    );
  }
}

/// New, unless the reason already says so.
bool _tagNew(DiscoverItem item) => item.card.isNew && item.reason != DiscoveryRanking.newReason;

/// "New" and "20% off" at the foot of a photo, as in search. The card reads
/// them out.
class _PhotoStickers extends StatelessWidget {
  const _PhotoStickers(this.item);

  final DiscoverItem item;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: <Widget>[
            if (_tagNew(item)) const Sticker('New'),
            if (item.card.percentOff case final p?) Sticker('$p% off', color: AppColors.coral),
          ],
        ),
      ),
    ),
  );
}

/// White label on a photo: "Matches your interests", or "Sponsored" outlined
/// in ink.
class _PhotoPill extends StatelessWidget {
  const _PhotoPill(this.text, {required this.sponsored});

  final String text;
  final bool sponsored;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.pillR, border: sponsored ? Border.all(width: 1.5) : null),
    child: Text(
      sponsored ? text.toUpperCase() : text,
      style: sponsored ? AppText.overline.copyWith(color: AppColors.ink) : AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// Home's "Picked for you" row: photo, title, when, why, stars and price.
class PickedStrip extends ConsumerWidget {
  const PickedStrip({super.key, required this.items});

  final List<DiscoverItem> items;

  static const double cardWidth = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.pageInsets,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (i, item) in items.indexed) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            SizedBox(width: cardWidth, child: _card(context, item, ref.watch(sharedPositionProvider))),
          ],
        ],
      ),
    );
  }

  Widget _card(BuildContext context, DiscoverItem item, (double, double)? from) {
    final c = item.card;
    final travel = c.travelLineFrom(from);
    final e = c.experience;
    final when = c.nextSlot?.slot.startsAt.dayMonth ?? 'No open dates';
    return Semantics(
      button: true,
      label: <String>[
        e.title,
        when,
        if (travel != null) spoken(travel),
        '${Money.format(c.pricePaise)} $onwards',
        if (c.percentOff case final p?) '$p% off',
        if (_tagNew(item)) 'New',
        ?item.reason,
      ].join('. '),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.cardR,
        onTap: () => context.push(Routes.experience(e.slug), extra: 'picked'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ExperienceImage(
                  url: c.coverImage,
                  categoryId: c.category.id,
                  alt: e.title,
                  width: cardWidth,
                  height: 130,
                  heroTag: experienceHeroTag(e.id, 'picked'),
                  borderRadius: AppRadii.cardR,
                  cacheWidth: 600,
                ),
                Positioned(left: AppSpacing.md, top: 0, height: 130 - AppSpacing.md, child: _PhotoStickers(item)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppSpacing.xxs),
            Text(when, style: AppText.smallMuted),
            if (travel != null) HintLine.travel(travel),
            if (item.reason case final r?) ReasonLine(r, icon: false),
            const SizedBox(height: AppSpacing.xs),
            RatingPriceRow(rating: e.ratingAvg, ratingCount: e.ratingCount, paise: c.pricePaise, referencePaise: c.referencePricePaise),
          ],
        ),
      ),
    );
  }
}
