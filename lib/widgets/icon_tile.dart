import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Tinted square icon tile with an ink outline.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color, this.size = 40, this.iconColor = AppColors.ink});

  final IconData icon;

  /// Defaults to a stable tint picked from the icon.
  final Color? color;
  final double size;
  final Color iconColor;

  static const List<Color> _tints = <Color>[AppColors.sunLight, AppColors.sky, AppColors.greenLight, AppColors.violetLight, AppColors.dangerLight];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? _tints[icon.codePoint % _tints.length],
        borderRadius: BorderRadius.circular(size >= 56 ? 20 : 14),
        border: Border.all(width: AppSizes.outline),
      ),
      child: Icon(icon, color: iconColor, size: size * 0.5),
    );
  }
}
