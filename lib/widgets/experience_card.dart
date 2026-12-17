import 'package:flutter/material.dart';

import '../core/extensions/datetime_x.dart';
import '../data/models/views/view_models.dart';
import '../theme/theme.dart';
import 'app_button.dart';
import 'experience_image.dart';
import 'price_text.dart';
import 'rating_stars.dart';
import 'sticker.dart';

/// Hero tag shared by the card image and the details gallery.
String experienceHeroTag(String experienceId, [String scope = '']) => 'exp-$scope-$experienceId';

/// Tall photo card for an experience: image (Hero), stickers, title, date,
/// price and rating. [compact] renders a horizontal row.
class ExperienceCard extends StatelessWidget {
  const ExperienceCard({super.key, required this.vm, required this.onTap, this.onWishlist, this.compact = false, this.width, this.heroScope = '', this.travel});

  final ExperienceCardVm vm;
  final VoidCallback onTap;
  final VoidCallback? onWishlist;
  final bool compact;
  final double? width;
  final String heroScope;

  /// "About 45 min from Andheri".
  final String? travel;

  String get _when {
    final slot = vm.nextSlot;
    if (slot == null) return 'No dates yet';
    return slot.slot.startsAt.dayTime;
  }

  String get _semantic {
    final e = vm.experience;
    final deal = vm.percentOff == null ? '' : ', ${vm.percentOff}% off';
    final seats = vm.nextSlot == null ? '' : ', ${vm.nextSlot!.seatsLeft} seats left';
    return '${e.title}, ${vm.city.name}. $_when$deal$seats. Rated ${e.ratingAvg.toStringAsFixed(1)}${travel == null ? '' : '. $travel'}';
  }

  @override
  Widget build(BuildContext context) {
    return compact ? _compact(context) : _vertical(context);
  }

  /// At most two stickers: the deal first, then why it stands out.
  List<Widget> _stickers() {
    final left = vm.nextSlot?.seatsLeft ?? 0;
    return <Widget>[
      if (vm.percentOff != null) Sticker('${vm.percentOff}% off', color: AppColors.coral),
      if (vm.experience.isMystery) const Sticker('Mystery', color: AppColors.violet, angle: AppTilt.stickerAlt),
      if (left > 0 && left <= 5) Sticker('$left left', color: AppColors.surface, angle: AppTilt.stickerAlt),
      if (vm.questName != null) Sticker(vm.questName!, angle: -2),
    ].take(2).toList();
  }

  Widget _heart() => AppIconButton(
    icon: vm.isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
    color: vm.isWishlisted ? AppColors.danger : AppColors.ink,
    label: vm.isWishlisted ? 'Remove from wishlist' : 'Save to wishlist',
    filled: !compact,
    onPressed: onWishlist,
  );

  /// Tall photo card. Fills a bounded height, else keeps 3:4.
  Widget _vertical(BuildContext context) {
    final e = vm.experience;
    final card = Material(
      color: AppColors.ink,
      borderRadius: AppRadii.groupR,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ExperienceImage(url: vm.coverImage, categoryId: vm.category.id, alt: e.title, heroTag: experienceHeroTag(e.id, heroScope), cacheWidth: 700),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0x000E1726), Color(0xD90E1726)],
                stops: <double>[0.35, 0.8],
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap),
          ),
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    e.title,
                    style: AppText.cardTitle.copyWith(color: AppColors.onInk),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _when,
                    style: AppText.caption.copyWith(color: AppColors.onInk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (travel case final t?)
                    Text(
                      t.replaceFirst('About ', '~'),
                      style: AppText.caption.copyWith(color: AppColors.onInk),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: PriceText(paise: vm.pricePaise, referencePaise: vm.referencePricePaise, onDark: true),
                      ),
                      if (e.ratingCount > 0) ...<Widget>[
                        const Icon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.sun),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(e.ratingAvg.toStringAsFixed(1), style: AppText.caption.copyWith(color: AppColors.onInk)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.md,
            top: AppSpacing.md,
            right: AppSpacing.huge + AppSpacing.md,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final s in _stickers())
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: s,
                    ),
                ],
              ),
            ),
          ),
          if (onWishlist != null) Positioned(right: AppSpacing.sm, top: AppSpacing.sm, child: _heart()),
        ],
      ),
    );
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: _semantic,
        child: LayoutBuilder(
          builder: (context, c) => c.hasBoundedHeight ? card : AspectRatio(aspectRatio: 3 / 4, child: card),
        ),
      ),
    );
  }

  Widget _compact(BuildContext context) {
    final e = vm.experience;
    return Semantics(
      button: true,
      label: _semantic,
      child: DecoratedBox(
        decoration: const BoxDecoration(borderRadius: AppRadii.cardR, boxShadow: AppShadows.card),
        child: Material(
          color: AppColors.surface,
          borderRadius: AppRadii.cardR,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 104,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ExperienceImage(
                        url: vm.coverImage,
                        categoryId: vm.category.id,
                        alt: e.title,
                        heroTag: experienceHeroTag(e.id, heroScope),
                        borderRadius: AppRadii.mdR,
                        cacheWidth: 320,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (_stickers().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: _stickers()),
                            ),
                          Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(_when, style: AppText.smallMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                          if (travel case final t?) Text(t, style: AppText.smallMuted),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: PriceText(paise: vm.pricePaise, referencePaise: vm.referencePricePaise),
                              ),
                              if (e.ratingCount > 0) RatingStars(rating: e.ratingAvg, size: 12),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (onWishlist != null) _heart(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
