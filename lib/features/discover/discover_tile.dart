import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/repositories/experience_repository.dart';
import '../../domain/travel/stations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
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

/// A listing in a "See all" list. Set [sponsoredLabel] for a paid card.
class DiscoverTile extends ConsumerWidget {
  const DiscoverTile({super.key, required this.item, this.sponsoredLabel, this.scope = 'all'});

  final DiscoverItem item;
  final String? sponsoredLabel;

  /// Keeps photo transitions apart when a listing is on a page twice.
  final String scope;

  static const double photo = 96;

  String get _meta {
    final c = item.card;
    final km = item.distanceKm;
    final left = c.nextSlot?.seatsLeft ?? 0;
    return <String>[
      ?item.neighbourhood,
      if (c.nextSlot case final s?) s.slot.startsAt.dayTime else 'No open dates',
      if (km != null && km < 1) 'Under 1 km' else if (km != null && km < 100) '${km.toStringAsFixed(km < 10 ? 1 : 0)} km',
      if (left > 0 && left <= 5) '$left left',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = item.card;
    final e = c.experience;
    final travel = c.travelLineFrom(ref.watch(travelFromProvider));
    final rain = c.rainLine(watchNow(ref));
    final scope = sponsoredLabel == null ? this.scope : 'ad';
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => context.push(Routes.experience(e.slug), extra: scope),
      semanticLabel: <String>[
        ?sponsoredLabel,
        e.title,
        _meta,
        ?travel,
        ?rain,
        Money.format(c.pricePaise),
        if (e.ratingCount > 0) 'Rated ${e.ratingAvg.toStringAsFixed(1)}',
        ?item.reason,
      ].join('. '),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              ExperienceImage(
                url: c.coverImage,
                categoryId: c.category.id,
                alt: e.title,
                width: photo,
                height: photo,
                heroTag: experienceHeroTag(e.id, scope),
                borderRadius: AppRadii.mdR,
                cacheWidth: 320,
              ),
              if (sponsoredLabel case final label?)
                Positioned(
                  left: AppSpacing.xs,
                  right: AppSpacing.xs,
                  top: AppSpacing.xs,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.pillR,
                      border: Border.all(color: AppColors.ink, width: 1.5),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label.toUpperCase(), style: AppText.overline.copyWith(color: AppColors.ink)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(e.title, style: AppText.title),
                const SizedBox(height: AppSpacing.xxs),
                Text(_meta, style: AppText.smallMuted),
                if (travel != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.travel(compactTravel(travel))],
                if (rain != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), HintLine.rain(rain)],
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: PriceText(paise: c.pricePaise, referencePaise: c.referencePricePaise),
                    ),
                    if (e.ratingCount > 0) ...<Widget>[
                      const Icon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.sun),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(e.ratingAvg.toStringAsFixed(1), style: AppText.caption),
                    ],
                  ],
                ),
                if (item.reason case final r?) ...<Widget>[const SizedBox(height: AppSpacing.xs), ReasonLine(r)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Home's "Picked for you" row: photo, title, when and price, and why.
class PickedStrip extends ConsumerWidget {
  const PickedStrip({super.key, required this.items});

  final List<DiscoverItem> items;

  static const double cardWidth = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider).now();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.pageInsets,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (i, item) in items.indexed) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            SizedBox(width: cardWidth, child: _card(context, item, now, ref.watch(travelFromProvider))),
          ],
        ],
      ),
    );
  }

  Widget _card(BuildContext context, DiscoverItem item, DateTime now, Station? from) {
    final c = item.card;
    final travel = c.travelLineFrom(from);
    final e = c.experience;
    final when = c.nextSlot?.slot.startsAt.shortTime(now) ?? 'No open dates';
    return Semantics(
      button: true,
      label: <String>[e.title, when, ?travel, Money.format(c.pricePaise), ?item.reason].join('. '),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.cardR,
        onTap: () => context.push(Routes.experience(e.slug), extra: 'picked'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: AppSpacing.sm),
            Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppSpacing.xxs),
            Text.rich(
              TextSpan(
                text: '$when · ',
                style: AppText.smallMuted,
                children: <InlineSpan>[
                  TextSpan(
                    text: Money.format(c.pricePaise),
                    style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' $inclTaxes'),
                ],
              ),
            ),
            if (travel != null) HintLine.travel(compactTravel(travel)),
            if (item.reason case final r?) ReasonLine(r, icon: false),
          ],
        ),
      ),
    );
  }
}
