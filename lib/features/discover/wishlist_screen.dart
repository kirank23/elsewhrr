import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import 'explore_state.dart';

/// "recent", "all", or a category id.
const String _recent = 'recent';
const String _all = 'all';

/// One wishlist tile: a key, a name and the listings in it.
typedef _List = ({String key, String title, String line, List<ExperienceCardVm> items});

/// Saved listings, grouped by kind, with what you looked at first.
class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  bool _editing = false;

  Future<void> _remove(_List list) async {
    final ok = await ConfirmDialog.show(
      context,
      title: list.key == _recent ? 'Clear recently viewed?' : 'Remove “${list.title}”?',
      message: list.key == _recent
          ? 'Your browsing history on this phone is cleared.'
          : 'The ${list.items.length == 1 ? 'experience' : '${list.items.length} experiences'} in it leave your wishlist.',
      confirmLabel: list.key == _recent ? 'Clear' : 'Remove',
      destructive: true,
    );
    if (!ok || !mounted) return;
    if (list.key == _recent) return ref.read(recentlyViewedIdsProvider.notifier).clear();
    final repo = ref.read(wishlistRepositoryProvider);
    for (final c in list.items) {
      await repo.toggle(c.experience.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final browsing = ref.watch(browsingOnlyProvider);
    // Saved lists and Recently viewed arrive together.
    final saved = together(ref.watch(wishlistCardsProvider), <AsyncValue<Object?>>[browsing]);
    final recent = browsing.value ?? const <ExperienceCardVm>[];
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.none),
      topBar: TopBar(
        title: 'Wishlists',
        fallbackRoute: Routes.explore,
        actions: <Widget>[
          AppButton.secondary(
            label: _editing ? 'Done' : 'Edit',
            size: AppButtonSize.small,
            expand: false,
            onPressed: () => setState(() => _editing = !_editing),
          ),
        ],
      ),
      body: AsyncView<List<ExperienceCardVm>>(
        value: saved,
        onRetry: () => ref.invalidate(wishlistCardsProvider),
        skeleton: SkeletonGrid(columnsFor: _columns, gap: AppSpacing.lg),
        builder: (context, list) {
          final lists = <_List>[
            if (recent.isNotEmpty)
              (key: _recent, title: 'Recently viewed', line: '${recent.length} looked at', items: recent),
            ..._grouped(list),
          ];
          if (lists.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved yet',
              message: 'Tap the heart on any experience to save it here.',
              actionLabel: 'Explore',
              onAction: () => context.go(Routes.explore),
            );
          }
          return LayoutBuilder(
            builder: (context, c) {
              const gap = AppSpacing.lg;
              final columns = _columns(c.maxWidth);
              final width = (c.maxWidth - AppSpacing.page * 2 - gap * (columns - 1)) / columns;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.navClearance),
                child: Wrap(
                  spacing: gap,
                  runSpacing: AppSpacing.xl,
                  children: <Widget>[
                    for (final l in lists)
                      SizedBox(
                        width: width,
                        child: _ListTile(
                          list: l,
                          editing: _editing,
                          onTap: () => context.push(Routes.wishlistGroup(l.key)),
                          onRemove: () => _remove(l),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

int _columns(double width) => width >= Breakpoints.compact ? 3 : 2;

/// Everything saved, then one list per kind of experience.
List<_List> _grouped(List<ExperienceCardVm> saved) {
  if (saved.isEmpty) return const <_List>[];
  String count(int n) => '$n saved';
  final byKind = <String, List<ExperienceCardVm>>{};
  for (final c in saved) {
    (byKind[c.category.id] ??= <ExperienceCardVm>[]).add(c);
  }
  return <_List>[
    (key: _all, title: 'All saved', line: count(saved.length), items: saved),
    if (byKind.length > 1)
      for (final MapEntry(:key, :value) in byKind.entries)
        (key: key, title: value.first.category.name, line: count(value.length), items: value),
  ];
}

class _ListTile extends StatelessWidget {
  const _ListTile({required this.list, required this.editing, required this.onTap, required this.onRemove});

  final _List list;
  final bool editing;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final items = list.items;
    Widget photo(ExperienceCardVm c, BorderRadius r) => ExperienceImage(
          url: c.coverImage,
          categoryId: c.category.id,
          alt: c.experience.title,
          borderRadius: r,
          cacheWidth: 360,
        );
    const g = AppSpacing.xxs;
    return Semantics(
      button: true,
      label: '${list.title}, ${list.line}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.cardR,
        onTap: editing ? onRemove : onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  DecoratedBox(
                    decoration: const BoxDecoration(borderRadius: AppRadii.cardR, boxShadow: AppShadows.card),
                    child: items.length >= 4
                        ? Column(
                            children: <Widget>[
                              for (final row in <int>[0, 2]) ...<Widget>[
                                if (row > 0) const SizedBox(height: g),
                                Expanded(
                                  child: Row(
                                    children: <Widget>[
                                      for (final col in <int>[0, 1]) ...<Widget>[
                                        if (col > 0) const SizedBox(width: g),
                                        Expanded(
                                          child: photo(
                                            items[row + col],
                                            BorderRadius.only(
                                              topLeft: Radius.circular(row == 0 && col == 0 ? AppRadii.card : AppRadii.xs),
                                              topRight: Radius.circular(row == 0 && col == 1 ? AppRadii.card : AppRadii.xs),
                                              bottomLeft: Radius.circular(row == 2 && col == 0 ? AppRadii.card : AppRadii.xs),
                                              bottomRight: Radius.circular(row == 2 && col == 1 ? AppRadii.card : AppRadii.xs),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          )
                        : photo(items.first, AppRadii.cardR),
                  ),
                  if (editing)
                    Positioned(
                      left: AppSpacing.sm,
                      top: AppSpacing.sm,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.ink, width: AppSizes.outline),
                        ),
                        child: const AppIcon(Icons.close_rounded, size: AppSizes.iconMd),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(list.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(list.line, style: AppText.smallMuted),
          ],
        ),
      ),
    );
  }
}

/// The listings in one wishlist.
class WishlistGroupScreen extends ConsumerWidget {
  const WishlistGroupScreen({super.key, required this.group});

  final String group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ExperienceCardVm>> cards = group == _recent
        ? ref.watch(browsingOnlyProvider)
        : ref.watch(wishlistCardsProvider).whenData(
              (l) => group == _all ? l : l.where((c) => c.category.id == group).toList(),
            );
    final title = switch (group) {
      _recent => 'Recently viewed',
      _all => 'All saved',
      _ => cards.value?.firstOrNull?.category.name ?? 'Wishlist',
    };
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.none),
      topBar: TopBar(title: title, fallbackRoute: Routes.wishlist),
      body: AsyncView<List<ExperienceCardVm>>(
        value: cards,
        onRetry: () => ref.invalidate(wishlistCardsProvider),
        skeleton: ExperienceGrid.skeleton(context),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.favorite_border_rounded,
          title: 'Nothing here now',
          message: 'Tap the heart on any experience to save it.',
          actionLabel: 'Explore',
          onAction: () => context.go(Routes.explore),
        ),
        builder: (context, list) => ExperienceGrid(
          items: list,
          scope: 'wish-$group',
          bottomPadding: AppSpacing.navClearance,
        ),
      ),
    );
  }
}
