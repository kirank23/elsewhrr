import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_icon.dart';
import 'moving_icon.dart';

/// An emoji in a round white bubble, like a map pin; or, for icons with no
/// emoji, a tinted square with an ink outline. The icon moves now and then.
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
    if (AppIcon.emojiFor(icon) != null) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: <BoxShadow>[BoxShadow(color: AppColors.shadowStrong, blurRadius: 10, offset: Offset(0, 3))],
        ),
        alignment: Alignment.center,
        child: MovingIcon(icon, size: size * 0.62),
      );
    }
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
