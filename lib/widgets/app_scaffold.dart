import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Sky-blue header gradient with a soft sun glow at the bottom.
class HeaderGradient extends StatelessWidget {
  const HeaderGradient({super.key, this.height = 280});

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[AppColors.headerTop, AppColors.headerBottom, AppColors.background],
              stops: <double>[0, 0.7, 1],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(center: Alignment(0.6, 1.1), radius: 0.9, colors: <Color>[AppColors.glow, Color(0x00FFC83D)]),
            ),
            // Fades the glow into the page, so the header has no hard edge.
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0x00F6F8FB), AppColors.background],
                  stops: <double>[0.55, 1],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page scaffold: header gradient, safe areas, and bottom padding so the
/// floating nav never covers content.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.gradient = true,
    this.gradientHeight = 280,
    this.bottomBar,
    this.floatingAction,
    this.hasFloatingNav = false,
    this.backgroundColor = AppColors.background,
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
  final Color backgroundColor;
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      extendBody: hasFloatingNav,
      floatingActionButton: floatingAction,
      bottomNavigationBar: bottomBar == null
          ? null
          : Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                boxShadow: AppShadows.raised,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.md), child: bottomBar),
              ),
            ),
      body: Stack(
        children: <Widget>[
          if (gradient) HeaderGradient(height: gradientHeight),
          Column(
            children: <Widget>[
              if (topBar != null) topBar! else if (safeTop) SizedBox(height: MediaQuery.paddingOf(context).top),
              Expanded(
                child: MediaQuery.removePadding(context: context, removeTop: true, child: body),
              ),
            ],
          ),
        ],
      ),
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
