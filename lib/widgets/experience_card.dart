import 'package:flutter/material.dart';

import '../core/extensions/datetime_x.dart';
import '../data/models/views/view_models.dart';
import '../theme/theme.dart';
import 'app_button.dart';
import 'app_chip.dart';
import 'experience_image.dart';
import 'price_text.dart';
import 'rating_stars.dart';

/// Hero tag shared by the card image and the details gallery.
String experienceHeroTag(String experienceId, [String scope = '']) => 'exp-$scope-$experienceId';

/// Card for an experience: image (Hero), title, date · time · price,
/// deal badge and quest tag. [compact] renders a horizontal row.
class ExperienceCard extends StatelessWidget {
  const ExperienceCard({super.key, required this.vm, required this.onTap, this.onWishlist, this.compact = false, this.width, this.heroScope = ''});

  final ExperienceCardVm vm;
  final VoidCallback onTap;
  final VoidCallback? onWishlist;
  final bool compact;
  final double? width;
  final String heroScope;

  String get _when {
    final slot = vm.nextSlot;
    if (slot == null) return 'No dates yet';
    return slot.slot.startsAt.dayTime;
  }

  String get _semantic {
    final e = vm.experience;
    final deal = vm.percentOff == null ? '' : ', ${vm.percentOff}% off';
    final seats = vm.nextSlot == null ? '' : ', ${vm.nextSlot!.seatsLeft} seats left';
    return '${e.title}, ${vm.city.name}. $_when$deal$seats. Rated ${e.ratingAvg.toStringAsFixed(1)}';
  }

  @override
  Widget build(BuildContext context) {
    return compact ? _compact(context) : _vertical(context);
  }

  Widget _image({required double height, BorderRadius radius = BorderRadius.zero}) {
    return ExperienceImage(
      url: vm.coverImage,
      categoryId: vm.category.id,
      alt: vm.experience.title,
      heroTag: experienceHeroTag(vm.experience.id, heroScope),
      height: height,
      width: double.infinity,
      borderRadius: radius,
      cacheWidth: 700,
    );
  }

  Widget _vertical(BuildContext context) {
    final e = vm.experience;
    return SizedBox(
      width: width,
      child: Semantics(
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
              child: LayoutBuilder(
                builder: (context, c) {
                  // In a fixed-height strip or grid cell the image absorbs the
                  // spare height, so bigger text never overflows the card.
                  final bounded = c.hasBoundedHeight;
                  final image = Stack(
                    fit: bounded ? StackFit.expand : StackFit.loose,
                    children: <Widget>[
                      _image(height: bounded ? double.infinity : AppSizes.cardImage),
                      Positioned(
                        left: AppSpacing.md,
                        top: AppSpacing.md,
                        right: AppSpacing.huge + AppSpacing.sm,
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            if (vm.percentOff != null) StatusPill(label: '${vm.percentOff}% off', color: AppColors.sun, icon: Icons.bolt_rounded),
                            if (e.isMystery) const StatusPill(label: 'Mystery', color: AppColors.surface, icon: Icons.help_rounded),
                            if (vm.questName != null) StatusPill(label: vm.questName!, color: AppColors.surface, icon: Icons.flag_rounded),
                          ],
                        ),
                      ),
                      if (onWishlist != null)
                        Positioned(
                          right: AppSpacing.xs,
                          top: AppSpacing.xs,
                          child: AppIconButton(
                            icon: vm.isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: vm.isWishlisted ? AppColors.danger : AppColors.ink,
                            label: vm.isWishlisted ? 'Remove from wishlist' : 'Save to wishlist',
                            filled: true,
                            onPressed: onWishlist,
                          ),
                        ),
                    ],
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                    children: <Widget>[
                      if (bounded) Expanded(child: image) else image,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: AppSpacing.xs),
                            Text(_when, style: AppText.smallMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: PriceText(paise: vm.pricePaise, referencePaise: vm.referencePricePaise),
                                ),
                                if (e.ratingCount > 0) ...<Widget>[
                                  const Icon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.gold),
                                  const SizedBox(width: AppSpacing.xxs),
                                  Text(e.ratingAvg.toStringAsFixed(1), style: AppText.caption.copyWith(color: AppColors.ink)),
                                ],
                              ],
                            ),
                            if (vm.nextSlot != null && vm.nextSlot!.seatsLeft <= 5 && vm.nextSlot!.seatsLeft > 0) ...<Widget>[
                              const SizedBox(height: AppSpacing.xs),
                              Text('${vm.nextSlot!.seatsLeft} left', style: AppText.caption.copyWith(color: AppColors.danger)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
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
                          if (vm.percentOff != null || vm.questName != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: <Widget>[
                                  if (vm.percentOff != null) StatusPill(label: '${vm.percentOff}% off', color: AppColors.sun, icon: Icons.bolt_rounded),
                                  if (vm.questName != null) StatusPill(label: vm.questName!, color: AppColors.skyLight, icon: Icons.flag_rounded),
                                ],
                              ),
                            ),
                          Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(_when, style: AppText.smallMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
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
                  if (onWishlist != null)
                    AppIconButton(
                      icon: vm.isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: vm.isWishlisted ? AppColors.danger : AppColors.ink,
                      label: vm.isWishlisted ? 'Remove from wishlist' : 'Save to wishlist',
                      onPressed: onWishlist,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
