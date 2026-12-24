import 'package:flutter/material.dart';

import '../core/paging.dart';
import '../theme/theme.dart';
import 'app_button.dart';

/// Builds a long list a page at a time, with a "Show more" button under it.
/// Changing [resetKey] (a filter or a search) goes back to the first page.
class ShowMore<T> extends StatefulWidget {
  const ShowMore({super.key, required this.items, required this.builder, this.pageSize = Paged.defaultPageSize, this.resetKey});

  final List<T> items;
  final int pageSize;
  final Object? resetKey;

  /// Lays out the items shown so far.
  final Widget Function(BuildContext context, List<T> shown) builder;

  @override
  State<ShowMore<T>> createState() => _ShowMoreState<T>();
}

class _ShowMoreState<T> extends State<ShowMore<T>> {
  late int _shown = widget.pageSize;

  @override
  void didUpdateWidget(ShowMore<T> old) {
    super.didUpdateWidget(old);
    if (old.resetKey != widget.resetKey) _shown = widget.pageSize;
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.items.length - _shown;
    final list = widget.builder(context, left > 0 ? widget.items.take(_shown).toList() : widget.items);
    if (left <= 0) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        list,
        const SizedBox(height: AppSpacing.md),
        AppButton.secondary(
          label: 'Show more',
          semanticLabel: 'Show more, $left left',
          onPressed: () => setState(() => _shown += widget.pageSize),
        ),
      ],
    );
  }
}

/// "21–40 of 312" with previous and next, under a list the repository pages.
/// Shows nothing while everything fits on one page.
class Pager extends StatelessWidget {
  const Pager({super.key, required this.page, required this.onPage});

  final Paged<Object?> page;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    if (page.pages <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AppIconButton(
            icon: Icons.chevron_left_rounded,
            label: 'Previous page',
            filled: true,
            onPressed: page.page == 0 ? null : () => onPage(page.page - 1),
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text('${page.first}–${page.last} of ${page.total}', style: AppText.small, textAlign: TextAlign.center),
            ),
          ),
          AppIconButton(
            icon: Icons.chevron_right_rounded,
            label: 'Next page',
            filled: true,
            onPressed: page.page >= page.pages - 1 ? null : () => onPage(page.page + 1),
          ),
        ],
      ),
    );
  }
}
