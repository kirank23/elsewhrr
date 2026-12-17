import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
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
      nav: const CustomerNav(CustomerTab.none),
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
        builder: (context, list) => ExperienceGrid(items: list, scope: 'wish', bottomPadding: AppSpacing.navClearance),
      ),
    );
  }
}
