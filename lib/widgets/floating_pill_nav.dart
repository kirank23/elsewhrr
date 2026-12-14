import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

class PillNavItem {
  const PillNavItem({required this.label, required this.icon, required this.activeIcon});

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating white pill with 4 items; the active one is an ink pill with
/// icon + label, animated between positions.
class FloatingPillNav extends StatelessWidget {
  const FloatingPillNav({super.key, required this.items, required this.index, required this.onTap});

  final List<PillNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, bottom > 0 ? bottom : AppSpacing.lg),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xs + 2),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.pillR,
              boxShadow: AppShadows.raised,
            ),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < items.length; i++)
                    Expanded(
                      flex: i == index ? 3 : 2,
                      child: _NavButton(
                        item: items[i],
                        active: i == index,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(i);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.active, required this.onTap});

  final PillNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: '${item.label} tab',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.state,
          curve: AppDurations.enter,
          height: 52,
          decoration: BoxDecoration(
            color: active ? AppColors.ink : Colors.transparent,
            borderRadius: AppRadii.pillR,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(active ? item.activeIcon : item.icon,
                  color: active ? AppColors.onInk : AppColors.ink, size: AppSizes.iconMd + 2),
              if (active) ...<Widget>[
                const SizedBox(width: AppSpacing.xs + 2),
                Flexible(
                  child: Text(item.label, style: AppText.navLabel, maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
