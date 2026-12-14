import 'package:flutter/material.dart';

import '../../core/extensions/datetime_x.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Badge details: how to earn it, progress, when it was earned.
abstract final class BadgeSheet {
  static Future<void> show(BuildContext context, BadgeVm vm) {
    final b = vm.badge;
    final hidden = b.isHidden && !vm.earned;
    return BottomSheetX.show<void>(
      context,
      title: hidden ? 'Hidden badge' : b.name,
      builder: (_) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              BadgeMedal(
                category: b.category,
                tier: b.tier,
                label: hidden ? '?' : b.name,
                city: vm.cityName,
                size: 120,
                state: vm.earned ? BadgeMedalState.earned : (vm.progress > 0 ? BadgeMedalState.progress : BadgeMedalState.locked),
                progress: vm.progress,
                shine: vm.earned,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(hidden ? 'Keep exploring to discover this one.' : b.description, style: AppText.body, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              if (vm.earned)
                StatusPill(label: 'Earned ${vm.earnedAt!.longDate}', icon: Icons.check_rounded, color: AppColors.successLight)
              else if (vm.progress > 0) ...<Widget>[
                ProgressBar(value: vm.progress, semanticLabel: '${(vm.progress * 100).round()}% of the way'),
                const SizedBox(height: AppSpacing.xs),
                Text('${(vm.progress * 100).round()}% of the way there', style: AppText.caption),
              ] else
                const Text('Not started yet', style: AppText.caption),
              if (b.availableTo != null && !vm.earned) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text('Seasonal: available until ${b.availableTo!.longDate}', style: AppText.caption),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
