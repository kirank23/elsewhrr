import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/responsive.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/experience_tile.dart';
import '../common/travel.dart';

/// A listing in a list, as a ticket: a wide picture with a heart and when it's
/// next on, then the title and facts, with the price and rating on the stub.
class DiscoverTile extends ConsumerWidget {
  const DiscoverTile({super.key, required this.item, this.scope = 'all'});

  final DiscoverItem item;

  /// Keeps photo transitions apart when a listing is on a page twice.
  final String scope;

  static const double photo = 168;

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
    final slot = c.nextSlot;
    final next = slot == null || slot.seatsLeft <= 0 ? null : slot.slot.startsAt.nextOn(watchNow(ref));
    void open() => context.push(Routes.experience(e.slug), extra: scope);
    final card = Semantics(
      button: true,
      label: <String>[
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
      excludeSemantics: true,
      onTap: open,
      child: Pressable(
        onTap: open,
        builder: (context, pressed) => TicketPanel(
          pressed: pressed,
          picture: ExperienceImage(
            url: c.coverImage,
            categoryId: c.category.id,
            alt: e.title,
            height: photo,
            heroTag: experienceHeroTag(e.id, scope),
            cacheWidth: 900,
          ),
          main: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(e.title, style: AppText.ticketTitle, maxLines: AppResponsive.lines(context, 2), overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.xxs),
              Text(<String>[?item.neighbourhood, _meta].join(' · '), style: AppText.fact),
              if (travel != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.travel(travel)],
              if (rain != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.rain(rain)],
            ],
          ),
          stub: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[ActivityPrice(c), if (c.percentOff case final p?) OfferTag(p)],
          ),
        ),
      ),
    );
    return Stack(
      children: <Widget>[
        card,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: photo,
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
