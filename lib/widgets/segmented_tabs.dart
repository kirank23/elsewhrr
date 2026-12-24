import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Segmented control: white track with an ink outline, active tab is an ink
/// pill. [tabs] pairs each value with its label.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({super.key, required this.tabs, required this.selected, required this.onChanged});

  final List<(T, String)> tabs;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardR,
        border: Border.all(width: AppSizes.outline),
        boxShadow: AppShadows.pop,
      ),
      child: Row(
        children: <Widget>[
          for (final (value, label) in tabs)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                label: label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(value);
                  },
                  // The gap around the pill can be tapped too.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: AnimatedContainer(
                      duration: AppDurations.tap,
                      constraints: const BoxConstraints(minHeight: AppSizes.tapTarget - 4),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      decoration: BoxDecoration(color: value == selected ? AppColors.ink : AppColors.ink.withValues(alpha: 0), borderRadius: AppRadii.pillR),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: AppText.chip.copyWith(
                            color: value == selected ? AppColors.onInk : AppColors.muted,
                            fontWeight: value == selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
