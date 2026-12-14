import 'package:flutter/material.dart';

import '../../app/shells.dart';
import '../../core/result.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Frame for every admin screen: title row with the drawer button on narrow
/// layouts, optional back link for detail pages, wide content area.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key, required this.title, required this.body, this.subtitle, this.actions = const <Widget>[], this.backRoute});

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;

  /// Set on detail pages: shows a back button that falls back to this route.
  final String? backRoute;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: backRoute != null
          ? TopBar(title: title, subtitle: subtitle, fallbackRoute: backRoute!, actions: actions)
          : TopBar(title: title, subtitle: subtitle, showBack: false, actions: <Widget>[...actions, const AdminMenuButton()]),
      body: body,
    );
  }
}

/// Scrollable padded admin content, max 1200 wide.
class AdminBody extends StatelessWidget {
  const AdminBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          maxWidth: 1200,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ],
    );
  }
}

/// Lays out tiles in 1–4 columns by width.
class AdminGrid extends StatelessWidget {
  const AdminGrid({super.key, required this.children, this.minTileWidth = 220});

  final List<Widget> children;
  final double minTileWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = (c.maxWidth / minTileWidth).floor().clamp(1, 4);
        final w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[for (final child in children) SizedBox(width: w, child: child)],
        );
      },
    );
  }
}

/// A list row card used across admin lists.
class AdminRow extends StatelessWidget {
  const AdminRow({super.key, required this.title, this.subtitle, this.leading, this.trailing, this.onTap, this.pills = const <Widget>[]});

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final List<Widget> pills;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[leading!, const SizedBox(width: AppSpacing.md)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (subtitle != null) Text(subtitle!, style: AppText.caption, maxLines: 3, overflow: TextOverflow.ellipsis),
                  if (pills.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: pills),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[const SizedBox(width: AppSpacing.sm), trailing!],
            if (onTap != null && trailing == null) const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

/// Shows a toast for an admin action's result and returns whether it worked.
Future<bool> adminAction<T>(BuildContext context, Future<AppResult<T>> Function() call, String success) async {
  final r = await call();
  if (!context.mounted) return false;
  var ok = false;
  r.fold((_) {
    ok = true;
    Toast.show(context, success, kind: ToastKind.success);
  }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  return ok;
}
