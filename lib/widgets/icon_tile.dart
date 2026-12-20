import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'moving_icon.dart';

/// Tinted square icon tile with an ink outline. Its icon moves now and then.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color, this.size = 36, this.iconColor = AppColors.ink});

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
        borderRadius: BorderRadius.circular(size >= 52 ? 18 : 12),
        border: Border.all(width: AppSizes.outline),
      ),
      alignment: Alignment.center,
      child: MovingIcon(icon, color: iconColor, size: size * 0.5),
    );
  }
}
