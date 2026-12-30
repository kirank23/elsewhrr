import 'package:flutter/material.dart';

import '../core/extensions/datetime_x.dart';
import '../core/money.dart';
import '../core/responsive.dart';
import '../data/models/views/view_models.dart';
import '../theme/theme.dart';
import 'app_icon.dart';

/// Hero tag shared by the card image and the details gallery.
String experienceHeroTag(String experienceId, [String scope = '']) => 'exp-$scope-$experienceId';

/// The price line of an experience in a list: "From ₹1,200 / guest · ★ 4.96", with
/// the old price struck through on a deal, or "3 hours · ★ 4.96" with
/// [durationLine].
class ActivityPrice extends StatelessWidget {
  const ActivityPrice(this.vm, {super.key, this.durationLine = false, this.showRating = true, this.showWas = true});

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
            if (showWas && was != null && was > vm.pricePaise) TextSpan(text: '${Money.format(was)} ', style: AppText.priceStrike),
            TextSpan(text: Money.format(vm.pricePaise), style: AppText.ticketTitle),
            const TextSpan(text: ' / guest'),
          ],
          // The star is an icon: not every font has one.
          if (showRating && e.ratingCount > 0) ...<InlineSpan>[const TextSpan(text: ' · '), starRatingSpan(e.ratingAvg.toStringAsFixed(2), AppText.fact)],
        ],
      ),
      style: AppText.fact,
      maxLines: AppResponsive.lines(context, 2),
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
      AppIcon(Icons.star_rounded, size: (style.fontSize ?? 13) + 1, color: AppColors.sun),
      const SizedBox(width: 2),
      // The line already scales this whole piece with the text size.
      Text(text, style: style, textScaler: TextScaler.noScaling),
    ],
  ),
);
