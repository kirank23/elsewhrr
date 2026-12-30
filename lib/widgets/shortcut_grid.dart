import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../theme/theme.dart';
import 'icon_tile.dart';
import 'pressable.dart';

/// One shortcut: a coloured tile with an icon and a short label.
class Shortcut {
  const Shortcut({required this.label, required this.icon, required this.onTap, this.color = AppColors.sky});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
}

/// Four shortcuts in a row, or two by two when the labels need the room.
class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key, required this.items});

  final List<Shortcut> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final minTile = MediaQuery.textScalerOf(context).scale(76);
        final columns = (c.maxWidth - AppSpacing.sm * (items.length - 1)) / items.length >= minTile ? items.length : 2;
        return Column(
          children: <Widget>[
            for (int r = 0; r < items.length; r += columns)
              Padding(
                padding: EdgeInsets.only(top: r == 0 ? 0 : AppSpacing.sm),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int i = r; i < r + columns; i++) ...<Widget>[
                        if (i > r) const SizedBox(width: AppSpacing.sm),
                        Expanded(child: i < items.length ? _Tile(items[i]) : const SizedBox.shrink()),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.item);

  final Shortcut item;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: item.onTap != null,
      label: item.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: item.onTap == null ? 0.5 : 1,
        child: Pressable(
          onTap: item.onTap,
          builder: (context, pressed) => Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.md),
            decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.groupR, boxShadow: AppShadows.card),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconTile(item.icon, size: 44, color: item.color),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item.label,
                  style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                  maxLines: AppResponsive.lines(context, 2),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
