import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme.dart';
import 'app_button.dart';

/// Back button, title and actions. Back falls back to [fallbackRoute] when
/// there is nothing to pop (deep links), so there are no dead ends.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({
    super.key,
    this.title,
    this.actions = const <Widget>[],
    this.showBack = true,
    this.fallbackRoute = '/',
    this.onBack,
    this.subtitle,
    this.transparent = true,
  });

  final String? title;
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
    return Material(
      color: transparent ? Colors.transparent : AppColors.background,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                if (showBack)
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back',
                    filled: true,
                    onPressed: onBack ??
                        () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(fallbackRoute);
                          }
                        },
                  )
                else
                  const SizedBox(width: AppSpacing.md),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(title!, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            if (subtitle != null)
                              Text(subtitle!, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
