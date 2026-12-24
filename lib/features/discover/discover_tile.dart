import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/experience_tile.dart';
import '../common/travel.dart';

/// A listing in a list: a wide photo with a heart and when it's next on, then
/// the title, price and stars.
class DiscoverTile extends ConsumerWidget {
  const DiscoverTile({super.key, required this.item, this.scope = 'all'});

  final DiscoverItem item;

  /// Keeps photo transitions apart when a listing is on a page twice.
  final String scope;

  static const double photo = 168;

  static double photoOf(BuildContext context) => MediaQuery.orientationOf(context) == Orientation.portrait ? photo * 1.5 : photo;

  /// Roughly one card, for loading states.
  static const double skeletonHeight = photo + 86;

  String get _meta {
    final c = item.card;
    return <String>[c.category.name, formatDurationMinutes(c.experience.durationMinutes)].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = item.card;
    final e = c.experience;
    final travel = c.travelLineFrom(ref.watch(sharedPositionProvider));
    final rain = c.rainLine(watchNow(ref));
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(e.id) ?? c.isWishlisted));
    final photoHeight = photoOf(context);
    final slot = c.nextSlot;
    final next = slot == null || slot.seatsLeft <= 0 ? null : slot.slot.startsAt.nextOn(watchNow(ref));
    final card = AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(Routes.experience(e.slug), extra: scope),
      semanticLabel: <String>[
        e.title,
        _meta,
        if (travel != null) spoken(travel),
        ?rain,
        'From ${Money.format(c.pricePaise)}',
        if (c.percentOff case final p?) '$p% off',
        if (c.isNew) 'New',
        if (e.ratingCount > 0) 'Rated ${e.ratingAvg.toStringAsFixed(1)}',
        ?next,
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
                Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xxs),
                Text(_meta, style: AppText.smallMuted),
                if (item.neighbourhood case final neighbourhood?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(neighbourhood, style: AppText.smallMuted),
                  ),
                if (travel != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.travel(travel)],
                if (rain != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.rain(rain)],
                const SizedBox(height: AppSpacing.sm),
                ActivityPrice(c),
                if (c.percentOff case final p?) ...<Widget>[const SizedBox(height: AppSpacing.xs), OfferTag(p)],
              ],
            ),
          ),
        ],
      ),
    );
    return Stack(
      children: <Widget>[
        card,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: photoHeight,
          child: HeartPop(key: ValueKey<String>('pop-${e.id}'), saved: wished),
        ),
        if (next != null)
          Positioned(
            left: AppSpacing.md,
            top: AppSpacing.md,
            right: AppSizes.tapTarget,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Align(alignment: Alignment.centerLeft, child: PhotoTag(next)),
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
