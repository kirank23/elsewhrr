import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'chat.dart';
import 'floating_pill_nav.dart';
import 'pay_bars.dart';
import 'toast_space.dart';
import 'top_bar.dart';

/// Sky-blue header gradient with a soft sun glow at the bottom.
class HeaderGradient extends StatelessWidget {
  const HeaderGradient({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: <Color>[AppColors.sky, AppColors.skyLight]),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(center: Alignment(0, 1), radius: 0.9, colors: <Color>[AppColors.sunGlow, Color(0x00FFDF8A)], stops: <double>[0, 0.6]),
            ),
            // Fades the last stretch into the page, so there is no hard edge.
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0x00F3F6FB), AppColors.bg],
                  stops: <double>[0.6, 1],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells the [TopBar] above a scrolled page to shrink to its compact form.
class HeaderCollapse extends InheritedWidget {
  const HeaderCollapse({super.key, required this.collapsed, required super.child});

  final bool collapsed;

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<HeaderCollapse>()?.collapsed ?? false;

  @override
  bool updateShouldNotify(HeaderCollapse oldWidget) => oldWidget.collapsed != collapsed;
}

/// Tells a page's content whether the floating nav covers its last stretch.
class FloatingNavBelow extends InheritedWidget {
  const FloatingNavBelow({super.key, required this.below, required super.child});

  final bool below;

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<FloatingNavBelow>()?.below ?? false;

  @override
  bool updateShouldNotify(FloatingNavBelow oldWidget) => oldWidget.below != below;
}

/// Page scaffold: header gradient, safe areas, and bottom padding so the
/// floating nav never covers content.
class AppScaffold extends StatefulWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.gradient = true,
    this.gradientHeight = 220,
    this.bottomBar,
    this.floatingAction,
    this.hasFloatingNav = false,
    this.nav,
    this.backgroundColor = AppColors.bg,
    this.safeTop = true,
  });

  final Widget body;
  final PreferredSizeWidget? topBar;
  final bool gradient;
  final double gradientHeight;

  /// Sticky bar at the bottom (e.g. book bar, pay button).
  final Widget? bottomBar;
  final Widget? floatingAction;

  /// True when shown inside a shell with the floating pill nav.
  final bool hasFloatingNav;

  /// Floating nav for a pushed page that still shows the tabs.
  final Widget? nav;
  final Color backgroundColor;
  final bool safeTop;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  bool _collapsed = false;
  final NavScroll _navScroll = NavScroll();

  @override
  void dispose() {
    _navScroll.dispose();
    super.dispose();
  }

  /// Collapses the large title once the page scrolls; it comes back at the
  /// top. Short pages never collapse, so the layout can't oscillate.
  bool _onScroll(ScrollUpdateNotification n) {
    if (widget.topBar == null || n.metrics.axis != Axis.vertical) return false;
    final next = _collapsed ? n.metrics.pixels > 4 : n.metrics.pixels > 32 && n.metrics.maxScrollExtent > 240;
    if (next != _collapsed) setState(() => _collapsed = next);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppScaffold(:topBar, :gradient, :gradientHeight, :bottomBar, :floatingAction, :hasFloatingNav, :nav, :backgroundColor, :safeTop, :body) = widget;
    final bar = bottomBar == null
        ? (nav == null ? null : HideOnScroll(scroll: _navScroll, child: nav))
        : (bottomBar is StickyBar || bottomBar is BookBar || bottomBar is ChatComposer ? bottomBar : StickyBar(child: bottomBar));
    return Scaffold(
      backgroundColor: backgroundColor,
      extendBody: hasFloatingNav || nav != null,
      floatingActionButton: floatingAction,
      // A page in a shell isn't the scaffold that shows toasts.
      bottomNavigationBar: bar == null || Scaffold.maybeOf(context) != null ? bar : ToastLifted(child: bar),
      body: Stack(
        children: <Widget>[
          if (gradient) HeaderGradient(height: gradientHeight),
          Column(
            children: <Widget>[
              if (topBar != null) HeaderCollapse(collapsed: _collapsed, child: topBar) else if (safeTop) SizedBox(height: MediaQuery.paddingOf(context).top),
              Expanded(
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: _onScroll,
                  child: NotificationListener<Notification>(
                    onNotification: _navScroll.onNotification,
                    child: FloatingNavBelow(
                      below: hasFloatingNav || nav != null,
                      child: _SafeBody(floatingNav: hasFloatingNav || nav != null, topDone: topBar != null || safeTop, child: body),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Keeps the page clear of the phone's own navigation bar and of a camera
/// cut-out at the side, so the last button can always be scrolled into view.
/// The floating nav already leaves [AppSpacing.navClearance] for itself.
class _SafeBody extends StatelessWidget {
  const _SafeBody({required this.floatingNav, required this.topDone, required this.child});

  final bool floatingNav;

  /// False when the page draws behind the status bar and must clear it itself.
  final bool topDone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = MediaQuery.paddingOf(context);
    final bottom = floatingNav ? p.bottom - AppSizes.navHeight - AppSizes.navGap : p.bottom;
    return Padding(
      padding: EdgeInsets.only(left: p.left, right: p.right, bottom: bottom > 0 ? bottom : 0),
      child: MediaQuery.removePadding(context: context, removeTop: topDone, removeLeft: true, removeRight: true, removeBottom: true, child: child),
    );
  }
}

/// Constrains content width on tablets/desktop and centres it.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = AppSizes.maxContentWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Bottom space to clear the floating nav + system inset.
class NavClearance extends StatelessWidget {
  const NavClearance({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: AppSpacing.navClearance + MediaQuery.paddingOf(context).bottom);
}
