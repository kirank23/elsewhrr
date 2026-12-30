import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/extensions/datetime_x.dart';
import '../core/money.dart';
import '../core/responsive.dart';
import '../data/models/views/view_models.dart';
import '../theme/theme.dart';
import 'animated_icons.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'experience_card.dart';
import 'photo_reel.dart';
import 'photo_tag.dart';
import 'pressable.dart';
import 'ticket_panel.dart';

/// [lead] opens a page: one and a bit to a screen, ink outline. [quiet] is for
/// every row after it: two to a screen.
enum TicketSize {
  lead(share: 0.76, least: 236, most: 340, picture: 0.6),
  quiet(share: 0.47, least: 152, most: 240, picture: 0.72);

  const TicketSize({required this.share, required this.least, required this.most, required this.picture});

  /// Of the screen's width.
  final double share;
  final double least;
  final double most;

  /// The picture's height as a share of the ticket's width.
  final double picture;

  double widthOf(BuildContext context) => (math.min(MediaQuery.sizeOf(context).width, AppSizes.maxContentWidth) * share).clamp(least, most);
}

/// An experience as a ticket: picture with the next date, title, area and
/// duration, then price and rating on the stub.
class ExperienceTicket extends StatelessWidget {
  const ExperienceTicket({
    super.key,
    required this.vm,
    required this.onTap,
    required this.now,
    this.size = TicketSize.quiet,
    this.onWishlist,
    this.heroScope = '',
    this.travel,
    this.durationLine = false,
    this.fill = false,
  });

  final ExperienceCardVm vm;
  final VoidCallback onTap;
  final VoidCallback? onWishlist;
  final TicketSize size;
  final String heroScope;
  final DateTime now;

  /// "12 km · ~45 min".
  final String? travel;

  /// How long it takes on the stub instead of the price, as in "Recently viewed".
  final bool durationLine;

  /// As wide as its column, for a grid.
  final bool fill;

  /// When the next session with seats starts; null when none has seats.
  String? get _nextOn {
    final n = vm.nextSlot;
    return n == null || n.seatsLeft <= 0 ? null : n.slot.startsAt.nextOn(now);
  }

  /// Everything on the ticket in one sentence, for screen readers.
  String get _spoken {
    final e = vm.experience;
    final next = _nextOn;
    return '${e.title}, ${vm.city.name}. ${vm.category.name}, ${formatDurationMinutes(e.durationMinutes)}. '
        '${vm.nextSlot?.slot.startsAt.dayTime ?? 'No dates yet'}, from ${Money.format(vm.pricePaise)}'
        '${vm.percentOff == null ? '' : ', ${vm.percentOff}% off'}${vm.isNew ? ', new' : ''}${next == null ? '' : ', next on $next'}. '
        'Rated ${e.ratingAvg.toStringAsFixed(1)}${travel == null ? '' : '. ${travel!.replaceFirst('~', 'about ')}'}';
  }

  bool get _lead => size == TicketSize.lead;
  TextStyle get _priceStyle => _lead ? AppText.priceCard : AppText.ticketTitle;

  @override
  Widget build(BuildContext context) {
    final e = vm.experience;
    final duration = formatDurationMinutes(e.durationMinutes);
    final place = vm.areaName ?? vm.category.name;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: AppResponsive.maxTightText);
    double lines(TextStyle s, int n) => scaler.scale(s.fontSize!) * s.height! * n;
    return AppResponsive.tight(
      child: SizedBox(
        width: fill ? null : size.widthOf(context),
        child: Stack(
          children: <Widget>[
            Semantics(
              button: true,
              label: _spoken,
              excludeSemantics: true,
              onTap: onTap,
              child: Pressable(
                onTap: onTap,
                builder: (context, pressed) => TicketPanel(
                  loud: _lead,
                  pressed: pressed,
                  padding: _lead ? AppSpacing.lg : AppSpacing.md,
                  picture: _picture(_nextOn),
                  // Room for two lines of title, so the stubs in a row line up.
                  main: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: lines(AppText.ticketTitle, 2) + AppSpacing.xxs + lines(AppText.fact, 1)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(e.title, style: AppText.ticketTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(durationLine ? place : '$place · $duration', style: AppText.fact, maxLines: 1, overflow: TextOverflow.ellipsis),
                        if (travel case final t?) Text(t, style: AppText.fact, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  // One line of its own height: a long price shrinks, never cut
                  // and never making this card taller than the next.
                  stub: SizedBox(
                    height: lines(_priceStyle, 1),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: durationLine
                                ? Text(
                                    duration,
                                    style: AppText.fact.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
                                  )
                                : _price(),
                          ),
                        ),
                        if (_lead && e.ratingCount > 0) _Rating(e.ratingAvg),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Beside the ticket, not inside it, so screen readers can reach it.
            if (onWishlist != null)
              Positioned(
                right: AppSpacing.xs,
                top: AppSpacing.xs,
                child: AppIconButton(
                  icon: Icons.favorite_rounded,
                  label: '${vm.isWishlisted ? 'Remove from wishlist' : 'Save to wishlist'}, ${e.title}',
                  onPressed: onWishlist,
                  child: HeartIcon(key: ValueKey<String>(e.id), saved: vm.isWishlisted, onPhoto: true),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _picture(String? next) {
    final e = vm.experience;
    final deal = vm.percentOff;
    return AspectRatio(
      aspectRatio: 1 / size.picture,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PhotoReel(urls: vm.photoUrls, categoryId: vm.category.id, alt: e.title, heroTag: experienceHeroTag(e.id, heroScope), cacheWidth: _lead ? 800 : 600),
          if (next != null)
            Positioned(
              left: AppSpacing.sm,
              top: AppSpacing.sm,
              right: AppSizes.tapTarget + AppSpacing.xs,
              child: Align(alignment: Alignment.centerLeft, child: _lead ? DateSticker(next) : PhotoTag(next)),
            ),
          Positioned(
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            // Clear of the bars.
            bottom: AppSpacing.lg,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: <Widget>[
                  if (deal != null) OfferTag(deal),
                  if (!_lead && e.ratingCount > 0) ...<Widget>[if (deal != null) const SizedBox(width: AppSpacing.xs), _Rating(e.ratingAvg, onPhoto: true)],
                ],
              ),
            ),
          ),
          if (onWishlist != null) HeartPop(key: ValueKey<String>('pop-${e.id}'), saved: vm.isWishlisted),
        ],
      ),
    );
  }

  Widget _price() => Text.rich(
    TextSpan(
      style: AppText.fact,
      children: <InlineSpan>[
        const TextSpan(text: 'From '),
        TextSpan(text: Money.format(vm.pricePaise), style: _priceStyle),
      ],
    ),
  );
}

/// The next date on a tilted marigold label. Shrinks before it cuts the time.
class DateSticker extends StatelessWidget {
  const DateSticker(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: AppTilt.radians(AppTilt.sticker),
    child: Container(
      margin: const EdgeInsets.only(top: AppSpacing.xxs, bottom: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpacing.xs),
      decoration: const BoxDecoration(color: AppColors.sun, borderRadius: AppRadii.stickerR, boxShadow: AppShadows.popSmall),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: AppText.fact.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
          maxLines: 1,
        ),
      ),
    ),
  );
}

class _Rating extends StatelessWidget {
  const _Rating(this.average, {this.onPhoto = false});

  final double average;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const AppIcon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.sun),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          average.toStringAsFixed(2),
          style: (onPhoto ? AppText.caption : AppText.fact).copyWith(color: AppColors.ink, height: 1.2, fontWeight: FontWeight.w700),
        ),
      ],
    );
    if (!onPhoto) return row;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.pillR),
      child: row,
    );
  }
}
