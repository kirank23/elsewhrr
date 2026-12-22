import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/extensions/datetime_x.dart';
import '../core/money.dart';
import '../core/responsive.dart';
import '../data/models/views/view_models.dart';
import '../theme/theme.dart';
import 'animated_icons.dart';
import 'app_button.dart';
import 'experience_image.dart';
import 'photo_tag.dart';
import 'pressable.dart';
import 'app_icon.dart';

/// Hero tag shared by the card image and the details gallery.
String experienceHeroTag(String experienceId, [String scope = '']) =>
    'exp-$scope-$experienceId';

/// How wide a photo card is in a row that scrolls sideways: two and a bit to a
/// screen, or three with [small].
double activityCardWidth(BuildContext context, {bool small = false}) {
  final screen =
      math.min(MediaQuery.sizeOf(context).width, AppSizes.maxContentWidth);
  return ((screen - AppSpacing.page) / (small ? 2.6 : 2.15))
      .clamp(small ? 120.0 : 150.0, small ? 200.0 : 260.0);
}

/// Tall photo card for an experience: image (Hero), when it's next on, title,
/// price and rating. [compact] renders a horizontal row.
class ExperienceCard extends StatelessWidget {
  const ExperienceCard({
    super.key,
    required this.vm,
    required this.onTap,
    this.onWishlist,
    this.compact = false,
    this.width,
    this.heroScope = '',
    this.travel,
    this.durationLine = false,
    this.now,
  });

  final ExperienceCardVm vm;
  final VoidCallback onTap;
  final VoidCallback? onWishlist;
  final bool compact;
  final double? width;
  final String heroScope;

  /// "12 km · ~45 min".
  final String? travel;

  /// Leads with how long it takes instead of the price, as in "Recently viewed".
  final bool durationLine;

  /// For "Fri · 10 am", or "Today · 10 am". The device clock when left out.
  final DateTime? now;

  /// When the next session with seats starts; null when none has seats.
  String? get _next {
    final n = vm.nextSlot;
    if (n == null || n.seatsLeft <= 0) return null;
    return n.slot.startsAt.nextOn(now ?? DateTime.now());
  }

  String get _when {
    final slot = vm.nextSlot;
    if (slot == null) return 'No dates yet';
    return slot.slot.startsAt.dayTime;
  }

  String get _semantic {
    final e = vm.experience;
    final price = ', from ${Money.format(vm.pricePaise)} per guest';
    final deal = vm.percentOff == null ? '' : ', ${vm.percentOff}% off';
    final fresh = vm.isNew ? ', new' : '';
    final seats = _next == null ? '' : ', next on $_next';
    final meta =
        '${vm.category.name}, ${formatDurationMinutes(e.durationMinutes)}';
    return '${e.title}, ${vm.city.name}. $meta. $_when$price$deal$fresh$seats. Rated ${e.ratingAvg.toStringAsFixed(1)}${travel == null ? '' : '. ${travel!.replaceFirst('~', 'about ')}'}';
  }

  @override
  Widget build(BuildContext context) {
    return compact ? _compact(context) : _vertical(context);
  }

  Widget _heart() => AppIconButton(
        icon: Icons.favorite_rounded,
        label: vm.isWishlisted ? 'Remove from wishlist' : 'Save to wishlist',
        onPressed: onWishlist,
        child: HeartIcon(
          key: ValueKey<String>(vm.experience.id),
          saved: vm.isWishlisted,
          onPhoto: !compact,
        ),
      );

  /// A photo with its tags and heart, and the title and price under it.
  Widget _vertical(BuildContext context) {
    final e = vm.experience;
    final scaleFactor = AppResponsive.scale(context);
    final card = Pressable(
      onTap: onTap,
      builder: (context, pressed) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardR,
                boxShadow: pressed ? AppShadows.none : AppShadows.card,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ExperienceImage(
                    url: vm.coverImage,
                    categoryId: vm.category.id,
                    alt: e.title,
                    heroTag: experienceHeroTag(e.id, heroScope),
                    cacheWidth: 600,
                    borderRadius: AppRadii.cardR,
                  ),
                  if (_next case final next?)
                    Positioned(
                      left: AppSpacing.md,
                      top: AppSpacing.md,
                      right: AppSizes.tapTarget,
                      child: IgnorePointer(
                        child: Align(
                            alignment: Alignment.centerLeft,
                            child: PhotoTag(next)),
                      ),
                    ),
                  if (onWishlist != null)
                    Positioned.fill(
                      child: HeartPop(
                        key: ValueKey<String>('pop-${e.id}'),
                        saved: vm.isWishlisted,
                      ),
                    ),
                  if (onWishlist != null)
                    Positioned(
                      right: AppSpacing.xxs,
                      top: AppSpacing.xxs,
                      child: _heart(),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppSpacing.sm * scaleFactor),
          Text(e.title,
              style: AppText.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          SizedBox(height: AppSpacing.xxs * scaleFactor),
          ActivityPrice(vm, durationLine: durationLine, showWas: false),
          if (travel case final t?)
            Text(t,
                style: AppText.smallMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          if (vm.percentOff case final p?) ...<Widget>[
            SizedBox(height: AppSpacing.xs * scaleFactor),
            Align(alignment: Alignment.centerLeft, child: OfferTag(p)),
          ],
        ],
      ),
    );
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: _semantic,
        excludeSemantics: true,
        child: card,
      ),
    );
  }

  Widget _compact(BuildContext context) {
    final e = vm.experience;
    final scaleFactor = AppResponsive.scale(context);
    return Semantics(
      button: true,
      label: _semantic,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppResponsive.radius(context, AppRadii.cardR),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: AppColors.surface,
          borderRadius: AppResponsive.radius(context, AppRadii.cardR),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.sm * scaleFactor),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 96 * scaleFactor,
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
                  SizedBox(width: AppSpacing.md * scaleFactor),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (_next case final next?)
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: PhotoTag(next),
                            ),
                          Text(
                            e.title,
                            style: AppText.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: AppSpacing.xxs * scaleFactor),
                          Text(
                            '${vm.category.name} · ${formatDurationMinutes(e.durationMinutes)}',
                            style: AppText.smallMuted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: AppSpacing.xxs * scaleFactor),
                          Text(
                            _when,
                            style: AppText.smallMuted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (travel case final t?)
                            Text(t, style: AppText.smallMuted),
                          SizedBox(height: AppSpacing.xs * scaleFactor),
                          ActivityPrice(vm),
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

/// The last line of every activity card: "From ₹1,200 / guest · ★ 4.96", with
/// the old price struck through on a deal, or "3 hours · ★ 4.96" with
/// [durationLine].
class ActivityPrice extends StatelessWidget {
  const ActivityPrice(this.vm,
      {super.key,
      this.durationLine = false,
      this.showRating = true,
      this.showWas = true});

  final ExperienceCardVm vm;
  final bool durationLine;

  /// Off where the rating has a line of its own.
  final bool showRating;

  /// Off on narrow cards, where the old price would push the rating down.
  final bool showWas;

  @override
  Widget build(BuildContext context) {
    final e = vm.experience;
    final was = vm.referencePricePaise;
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (durationLine)
            TextSpan(text: formatDurationMinutes(e.durationMinutes))
          else ...<InlineSpan>[
            const TextSpan(text: 'From '),
            if (showWas && was != null && was > vm.pricePaise)
              TextSpan(
                  text: '${Money.format(was)} ', style: AppText.priceStrike),
            TextSpan(
              text: Money.format(vm.pricePaise),
              style: AppText.small.copyWith(fontWeight: FontWeight.w800),
            ),
            const TextSpan(text: ' / guest'),
          ],
          // The star is an icon: not every font has one.
          if (showRating && e.ratingCount > 0) ...<InlineSpan>[
            const TextSpan(text: ' · '),
            starRatingSpan(e.ratingAvg.toStringAsFixed(2), AppText.smallMuted),
          ],
        ],
      ),
      style: AppText.smallMuted,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// "★ 4.96" that wraps as one piece: the star never ends a line without its
/// number.
WidgetSpan starRatingSpan(String text, TextStyle style) => WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(Icons.star_rounded,
              size: (style.fontSize ?? 13) + 1, color: AppColors.sun),
          const SizedBox(width: 2),
          // The line already scales this whole piece with the text size.
          Text(text, style: style, textScaler: TextScaler.noScaling),
        ],
      ),
    );
