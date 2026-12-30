import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/responsive.dart';
import '../theme/theme.dart';
import 'app_button.dart';
import 'app_scaffold.dart';

/// Page header on the sky gradient: back button and actions, then the screen
/// title with one highlighted word. Shrinks to a single row while the page is
/// scrolled. Back falls back to [fallbackRoute] when there is nothing to pop
/// (deep links), so there are no dead ends.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({
    super.key,
    this.title,
    this.highlight,
    this.plain = false,
    this.kicker,
    this.actions = const <Widget>[],
    this.showBack = true,
    this.fallbackRoute = '/',
    this.onBack,
    this.subtitle,
    this.transparent = true,
  });

  final String? title;

  /// Retained for API compatibility. Everyday page titles are unhighlighted.
  final String? highlight;

  /// One compact row with no highlight: chats and titles that are names.
  final bool plain;
  final String? kicker;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final String fallbackRoute;
  final VoidCallback? onBack;
  final bool transparent;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final compact = plain || HeaderCollapse.of(context);
    final t = title;
    // Without a back button the large title shares the row with the actions.
    final inline = t == null
        ? const SizedBox.shrink()
        : compact
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(t, style: AppText.h3, maxLines: AppResponsive.lines(context, 1), overflow: TextOverflow.ellipsis),
              ),
              if (plain && subtitle != null)
                Text(subtitle!, style: AppText.caption, maxLines: AppResponsive.lines(context, 1), overflow: TextOverflow.ellipsis),
            ],
          )
        : showBack
        ? const SizedBox.shrink()
        : AppResponsive.tight(
            child: Text(t, style: AppText.h1, maxLines: AppResponsive.lines(context, 2), overflow: TextOverflow.ellipsis),
          );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: preferredSize.height),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Row(
              children: <Widget>[
                if (showBack)
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back',
                    filled: true,
                    onPressed:
                        onBack ??
                        () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(fallbackRoute);
                          }
                        },
                  )
                else
                  const SizedBox(width: AppSpacing.xs),
                // Clear of the back button; without one, in line with the page.
                SizedBox(width: showBack ? AppSpacing.md : AppSpacing.xs),
                Expanded(child: inline),
                if (t != null && actions.isNotEmpty) const SizedBox(width: AppSpacing.sm),
                ...actions,
              ],
            ),
          ),
        ),
        // The same for a heading below the button, the bar's or the page's own.
        if (!compact && showBack) const SizedBox(height: AppSpacing.sm),
        if (!compact && t != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (kicker != null) Text(kicker!.toUpperCase(), style: AppText.overline),
                if (showBack)
                  AppResponsive.tight(
                    child: Text(t, style: AppText.h1, maxLines: AppResponsive.lines(context, 2), overflow: TextOverflow.ellipsis),
                  ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle!, style: AppText.small.copyWith(color: AppColors.inkSoft)),
                ],
              ],
            ),
          ),
      ],
    );
    return Material(
      color: transparent ? Colors.transparent : AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: MediaQuery.disableAnimationsOf(context)
            ? header
            : AnimatedSize(duration: AppDurations.state, curve: AppDurations.enter, alignment: Alignment.topLeft, child: header),
      ),
    );
  }
}
