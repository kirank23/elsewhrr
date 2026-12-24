import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_icon.dart';
import 'moving_icon.dart';

/// An icon in a round bubble, like a map pin: white behind an emoji, tinted
/// behind the few icons with no emoji. The icon moves now and then.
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
    final emoji = AppIcon.emojiFor(icon) != null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: emoji ? AppColors.surface : color ?? _tints[icon.codePoint % _tints.length],
        shape: BoxShape.circle,
        boxShadow: const <BoxShadow>[BoxShadow(color: AppColors.shadowStrong, blurRadius: 10, offset: Offset(0, 3))],
      ),
      alignment: Alignment.center,
      child: MovingIcon(icon, color: iconColor, size: size * (emoji ? 0.62 : 0.5)),
    );
  }
}
