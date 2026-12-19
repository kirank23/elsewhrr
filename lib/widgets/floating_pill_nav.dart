import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';
import 'animated_icons.dart';

class PillNavItem {
  const PillNavItem({required this.label, required this.icon, required this.activeIcon, this.motion = TabMotion.pop});

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final TabMotion motion;
}

/// Customer mode is white; host mode is ink, so hosts can tell at a glance.
enum NavMode { customer, host }

/// Floating pill with 4 items; the active one is a filled pill with icon and
/// label, animated between positions.
class FloatingPillNav extends StatelessWidget {
  const FloatingPillNav({super.key, required this.items, required this.index, required this.onTap, this.mode = NavMode.customer});

  final NavMode mode;
  final List<PillNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final host = mode == NavMode.host;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, bottom > AppSizes.navGap ? bottom : AppSizes.navGap),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            height: AppSizes.navHeight,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: host ? AppColors.ink : AppColors.surface.withValues(alpha: 0.95),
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
                      flex: i == index ? 5 : 2,
                      child: _NavButton(
                        item: items[i],
                        active: i == index,
                        host: host,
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
  const _NavButton({required this.item, required this.active, required this.host, required this.onTap});

  final PillNavItem item;
  final bool active;
  final bool host;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeFg = host ? AppColors.ink : AppColors.onInk;
    final fg = active ? activeFg : (host ? AppColors.mutedOnInk : AppColors.muted);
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
            color: active ? (host ? AppColors.sun : AppColors.ink) : Colors.transparent,
            borderRadius: AppRadii.pillR,
            border: active && host ? Border.all(color: AppColors.onInk, width: AppSizes.outline) : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TabIcon(active ? item.activeIcon : item.icon, motion: item.motion, active: active, color: fg),
              if (active) ...<Widget>[
                const SizedBox(width: AppSpacing.xs + 2),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(item.label, style: AppText.navLabel.copyWith(color: fg), maxLines: 1),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
