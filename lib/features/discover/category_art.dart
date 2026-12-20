import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// A still picture for a category: one object, two or three flat colours, on a
/// plain tint. Categories added later, without a picture, get their plain icon.
class CategoryArt extends StatelessWidget {
  const CategoryArt(this.icon, {super.key, this.size = 64});

  /// The category's icon key.
  final String icon;
  final double size;

  static const Map<String, Color> _tints = <String, Color>{
    'walks': AppColors.greenLight,
    'treks': AppColors.skyLight,
    'food': AppColors.sunLight,
    'workshops': AppColors.dangerLight,
    'camping': AppColors.greenLight,
    'water': AppColors.skyLight,
    'nightlife': AppColors.violetLight,
    'wellness': AppColors.dangerLight,
  };

  static Set<String> get drawn => _tints.keys.toSet();

  @override
  Widget build(BuildContext context) {
    final tint = _tints[icon];
    if (tint == null) return IconTile(AppIcons.of(icon), size: size);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(color: tint, borderRadius: AppRadii.mdR),
        child: CustomPaint(size: Size.square(size), painter: PicturePainter(icon)),
      ),
    );
  }
}
