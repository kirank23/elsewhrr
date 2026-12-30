import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';
import 'animated_icons.dart';

/// Hides the floating nav while someone scrolls down, and brings it back when
/// they scroll up or reach either end. True means hidden.
class NavScroll extends ValueNotifier<bool> {
  NavScroll() : super(false);

  void show() => value = false;

  bool onNotification(Notification n) {
    if (n is ScrollMetricsNotification) {
      if (n.metrics.axis == Axis.vertical && n.metrics.maxScrollExtent <= 0) _later();
    } else if (n is UserScrollNotification && n.metrics.axis == Axis.vertical) {
      if (n.direction == ScrollDirection.reverse && n.metrics.extentAfter > AppSpacing.navClearance) value = true;
      if (n.direction == ScrollDirection.forward) show();
    } else if (n is ScrollUpdateNotification && n.metrics.axis == Axis.vertical) {
      if (n.metrics.extentBefore <= 0 || n.metrics.extentAfter <= 0) _later();
    }
    return false;
  }

  bool _gone = false;

  /// These can arrive during layout, when nothing may rebuild.
  void _later() {
    if (!value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_gone) show();
    });
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

/// Slides [child] off the bottom while [scroll] says so. It stays put for
/// screen readers and switch control.
class HideOnScroll extends StatelessWidget {
  const HideOnScroll({super.key, required this.scroll, required this.child});

  final NavScroll scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final stay = MediaQuery.accessibleNavigationOf(context);
    return ValueListenableBuilder<bool>(
      valueListenable: scroll,
      child: child,
      builder: (context, hidden, child) => IgnorePointer(
        ignoring: hidden && !stay,
        child: AnimatedSlide(
          offset: Offset(0, hidden && !stay ? 1.2 : 0),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state,
          curve: AppDurations.enter,
          child: child,
        ),
      ),
    );
  }
}

class PillNavItem {
  const PillNavItem({required this.label, required this.icon, required this.activeIcon, this.motion = TabMotion.pop});

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final TabMotion motion;
}

/// Floating pill with 4 items; the active one is a filled pill. Guest tabs all
/// show their label under the icon; host tabs label only the active one.
class FloatingPillNav extends StatelessWidget {
  const FloatingPillNav({super.key, required this.items, required this.index, required this.onTap, this.host = false, this.itemKeys});

  final List<PillNavItem> items;

  /// One per item, for finding where each sits on screen.
  final List<GlobalKey>? itemKeys;
  final int index;
  final ValueChanged<int> onTap;

  /// Host mode: an ink bar with a marigold tab, so it's never mistaken for
  /// guest mode.
  final bool host;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, bottom > AppSizes.navGap ? bottom : AppSizes.navGap),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            height: AppSizes.navHeight,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(color: host ? AppColors.ink : AppColors.surface, borderRadius: AppRadii.pillR, boxShadow: AppShadows.raised),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < items.length; i++)
                    Expanded(
                      flex: host && i == index ? 5 : 2,
                      child: _NavButton(
                        key: itemKeys?[i],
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
    return Stack(
      children: <Widget>[
        // The page fades out behind the bar, so nothing is cut off under it.
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0x00F3F6FB), AppColors.bg],
                  stops: <double>[0, 0.7],
                ),
              ),
            ),
          ),
        ),
        bar,
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({super.key, required this.item, required this.active, required this.host, required this.onTap});

  final PillNavItem item;
  final bool active;
  final bool host;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = switch ((host, active)) {
      (false, true) => AppColors.onInk,
      (false, false) => AppColors.inkSoft,
      (true, true) => AppColors.ink,
      (true, false) => AppColors.mutedOnInk,
    };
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
          height: 48,
          decoration: BoxDecoration(
            color: active ? (host ? AppColors.sun : AppColors.ink) : Colors.transparent,
            borderRadius: AppRadii.pillR,
            border: host && active ? Border.all(color: AppColors.onInk, width: AppSizes.outline) : null,
          ),
          padding: EdgeInsets.symmetric(horizontal: host ? AppSpacing.sm : AppSpacing.xs),
          child: !host
              ? _stacked(fg)
              : Row(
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

  /// Icon over label. The icons keep one size; large text shrinks to fit, as
  /// the bar has one height.
  Widget _stacked(Color fg) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      TabIcon(active ? item.activeIcon : item.icon, motion: item.motion, active: active, color: active ? AppColors.sun : fg),
      SizedBox(
        height: 18,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            item.label,
            style: AppText.caption.copyWith(color: fg, height: 1.2, fontWeight: FontWeight.w800),
            maxLines: 1,
          ),
        ),
      ),
    ],
  );
}
