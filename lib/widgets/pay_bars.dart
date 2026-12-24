import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'toast_space.dart';

/// Sticky bar frame: white with an ink top edge.
class StickyBar extends StatelessWidget {
  const StickyBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ToastSpace(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(width: AppSizes.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, AppSpacing.lg),
            // Hugs its content: a Scaffold offers the bar the whole screen.
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[child]),
          ),
        ),
      ),
    );
  }
}

/// Price on the left, call to action on the right.
class BookBar extends StatelessWidget {
  const BookBar({super.key, required this.price, required this.cta});

  final Widget price;
  final Widget cta;

  @override
  Widget build(BuildContext context) {
    return StickyBar(
      child: Row(
        children: <Widget>[
          Expanded(child: price),
          const SizedBox(width: AppSpacing.md),
          cta,
        ],
      ),
    );
  }
}
