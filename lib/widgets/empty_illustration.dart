import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'sticker.dart';

/// Stack of tilted cards with an icon on top and an optional sticker.
/// Original art drawn with shapes; no copyrighted images.
class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({super.key, this.icon = Icons.explore_rounded, this.size = 168, this.sticker});

  final IconData icon;
  final double size;
  final String? sticker;

  Widget _card(double angle, Color color, [Widget? child]) => Transform.rotate(
    angle: AppTilt.radians(angle),
    child: Container(
      width: size * 0.62,
      height: size * 0.78,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.cardR,
        border: Border.all(width: AppSizes.outline),
        boxShadow: AppShadows.popLarge,
      ),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 1.2,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            Transform.translate(offset: Offset(-size * 0.2, 0), child: _card(-6, AppColors.sky)),
            Transform.translate(offset: Offset(size * 0.2, 0), child: _card(6, AppColors.coral)),
            _card(-2, AppColors.sun, Icon(icon, size: size * 0.32, color: AppColors.ink)),
            if (sticker != null) Positioned(top: 0, right: 0, child: Sticker(sticker!, color: AppColors.surface, angle: 4)),
          ],
        ),
      ),
    );
  }
}
