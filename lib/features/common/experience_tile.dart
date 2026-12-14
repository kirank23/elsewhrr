import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/models/views/views.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// [ExperienceCard] wired to navigation and the live wishlist.
class ExperienceTile extends ConsumerWidget {
  const ExperienceTile({super.key, required this.vm, this.compact = false, this.width, this.heroScope = ''});

  final ExperienceCardVm vm;
  final bool compact;
  final double? width;
  final String heroScope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = vm.experience.id;
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(id) ?? vm.isWishlisted));
    final card = ExperienceCardVm(
      experience: vm.experience,
      category: vm.category,
      city: vm.city,
      hostName: vm.hostName,
      coverImage: vm.coverImage,
      nextSlot: vm.nextSlot,
      questName: vm.questName,
      isWishlisted: wished,
      friendsGoing: vm.friendsGoing,
    );
    return ExperienceCard(
      vm: card,
      compact: compact,
      width: width,
      heroScope: heroScope,
      onTap: () => context.push(Routes.experience(vm.experience.slug), extra: heroScope),
      onWishlist: () => toggleWishlist(context, ref, id, wasWished: wished),
    );
  }
}

Future<void> toggleWishlist(BuildContext context, WidgetRef ref, String experienceId, {required bool wasWished}) async {
  final r = await ref.read(wishlistRepositoryProvider).toggle(experienceId);
  if (!context.mounted) return;
  r.fold(
    (saved) => Toast.show(
      context,
      saved ? 'Saved to your wishlist. We’ll tell you about deals.' : 'Removed from your wishlist',
      kind: saved ? ToastKind.success : ToastKind.info,
      actionLabel: saved ? 'View' : null,
      onAction: saved ? () => context.push(Routes.wishlist) : null,
    ),
    (f) => Toast.show(context, f.message, kind: ToastKind.error),
  );
}

/// Horizontal strip of experience cards.
class ExperienceStrip extends StatelessWidget {
  const ExperienceStrip({super.key, required this.items, required this.scope, this.cardWidth = 260});

  final List<ExperienceCardVm> items;
  final String scope;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 280 + (scale - 1) * 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.pageInsets,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) => StaggerIn(
          index: i,
          child: ExperienceTile(vm: items[i], width: cardWidth, heroScope: scope),
        ),
      ),
    );
  }
}

/// Skeleton matching [ExperienceStrip].
class ExperienceStripSkeleton extends StatelessWidget {
  const ExperienceStripSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: AppSpacing.pageInsets,
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, _) => const SkeletonCard(width: 260),
      ),
    );
  }
}
