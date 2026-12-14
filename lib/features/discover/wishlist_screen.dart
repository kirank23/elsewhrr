import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(wishlistCardsProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Wishlist', subtitle: 'We’ll tell you when these drop in price'),
      body: AsyncView<List<ExperienceCardVm>>(
        value: cards,
        onRetry: () => ref.invalidate(wishlistCardsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.favorite_border_rounded,
          title: 'Nothing saved yet',
          message: 'Tap the heart on any experience to save it here.',
          actionLabel: 'Explore',
          onAction: () => context.go(Routes.explore),
        ),
        builder: (context, list) => LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 840 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
            if (cols == 1) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) => StaggerIn(
                  index: i,
                  child: ExperienceTile(vm: list[i], compact: true, heroScope: 'wish'),
                ),
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: AppSpacing.lg,
                crossAxisSpacing: AppSpacing.lg,
                mainAxisExtent: 300 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
              ),
              itemCount: list.length,
              itemBuilder: (context, i) => StaggerIn(
                index: i,
                child: ExperienceTile(vm: list[i], heroScope: 'wish'),
              ),
            );
          },
        ),
      ),
    );
  }
}
