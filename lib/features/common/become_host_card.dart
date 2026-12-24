import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// The invitation to host, with a moving street stall. On Welcome and Profile.
class BecomeHostCard extends StatelessWidget {
  const BecomeHostCard({super.key, required this.title, required this.onTap, this.line = 'Share your neighbourhood and earn. We help you set up.'});

  final String title;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.royal,
      pop: true,
      onTap: onTap,
      semanticLabel: '$title. $line',
      child: Row(
        children: <Widget>[
          Container(
            width: 92,
            height: 101,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(borderRadius: AppRadii.mdR),
            foregroundDecoration: BoxDecoration(
              borderRadius: AppRadii.mdR,
              border: Border.all(width: AppSizes.outline),
            ),
            child: SceneClock(builder: (_, clock) => ScenePicture(WelcomeScene.stall, clock)),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Sticker('Now open'),
                const SizedBox(height: AppSpacing.sm),
                Text(title, style: AppText.h3.copyWith(color: AppColors.onInk)),
                const SizedBox(height: AppSpacing.xxs),
                Text(line, style: AppText.small.copyWith(color: AppColors.onInk)),
              ],
            ),
          ),
          const AppIcon(Icons.chevron_right_rounded, color: AppColors.onInk),
        ],
      ),
    );
  }
}
