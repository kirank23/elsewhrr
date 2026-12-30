import 'package:flutter/material.dart';

import '../../app/shells.dart';
import '../../core/responsive.dart';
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
          ? TopBar(title: title, highlight: title, subtitle: subtitle, fallbackRoute: backRoute!, actions: actions)
          : TopBar(title: title, highlight: title, subtitle: subtitle, showBack: false, actions: <Widget>[...actions, const AdminMenuButton()]),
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
  const AdminGrid({super.key, required this.children, this.minTileWidth = 220, this.gap = AppSpacing.sm});

  final List<Widget> children;
  final double minTileWidth;

  /// Between tiles, both ways.
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = (c.maxWidth / minTileWidth).floor().clamp(1, 4);
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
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
                  Text(title, style: AppText.bodyStrong, maxLines: AppResponsive.lines(context, 2), overflow: TextOverflow.ellipsis),
                  if (subtitle != null) Text(subtitle!, style: AppText.caption, maxLines: AppResponsive.lines(context, 3), overflow: TextOverflow.ellipsis),
                  if (pills.isNotEmpty) ...<Widget>[const SizedBox(height: AppSpacing.xs), pills.first],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[const SizedBox(width: AppSpacing.sm), trailing!],
            if (onTap != null && trailing == null) const AppIcon(Icons.chevron_right_rounded, color: AppColors.muted),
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

/// Section title with an optional note on the right (below it when narrow).
class AdminSection extends StatelessWidget {
  const AdminSection({super.key, required this.title, this.note, this.action});

  final String title;
  final String? note;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xxs,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: AppText.h2)),
          if (note != null) Text(note!, style: AppText.caption),
          ?action,
        ],
      ),
    );
  }
}

/// A column in an [AdminTable].
class AdminColumn {
  const AdminColumn(this.label, {this.flex = 2, this.numeric = false});
  final String label;
  final int flex;

  /// Right-aligned (money).
  final bool numeric;
}

/// A table on wide screens; each row becomes a labelled card below
/// [minWidth], so nothing is squeezed at phone widths.
class AdminTable extends StatelessWidget {
  const AdminTable({super.key, required this.columns, required this.rows, this.footer, this.minWidth = 760});

  final List<AdminColumn> columns;
  final List<List<Widget>> rows;

  /// A totals row, styled bold.
  final List<Widget>? footer;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= minWidth) return _table();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[for (final r in rows) _card(r), if (footer != null) _card(footer!, total: true)],
        );
      },
    );
  }

  Widget _cell(AdminColumn col, Widget child) => Expanded(
    flex: col.flex,
    child: Align(alignment: col.numeric ? Alignment.topRight : Alignment.topLeft, child: child),
  );

  Widget _line(List<Widget> cells, {Color? color}) => Container(
    color: color,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < columns.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.md),
          _cell(columns[i], i < cells.length ? cells[i] : const SizedBox.shrink()),
        ],
      ],
    ),
  );

  Widget _table() {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadii.cardR,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _line(<Widget>[
              for (final col in columns)
                Text(
                  col.label,
                  style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                ),
            ], color: AppColors.bg),
            for (final r in rows) ...<Widget>[const Divider(height: 1, color: AppColors.divider), _line(r)],
            if (footer != null) ...<Widget>[
              const Divider(height: 1, color: AppColors.line),
              DefaultTextStyle.merge(
                style: const TextStyle(fontWeight: FontWeight.w700),
                child: _line(footer!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card(List<Widget> cells, {bool total = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: DefaultTextStyle.merge(
          style: total ? const TextStyle(fontWeight: FontWeight.w700) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < columns.length && i < cells.length; i++)
                if (i == 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: cells[i],
                  )
                else if (columns[i].label.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: cells[i],
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(width: 120, child: Text(columns[i].label, style: AppText.caption)),
                        Expanded(child: cells[i]),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plain table text with an optional muted second line.
class AdminCell extends StatelessWidget {
  const AdminCell(this.text, {super.key, this.sub, this.strong = false, this.color});

  final String text;
  final String? sub;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(text, style: (strong ? AppText.bodyStrong : AppText.body).copyWith(color: color)),
        if (sub != null) Text(sub!, style: AppText.caption),
      ],
    );
  }
}
