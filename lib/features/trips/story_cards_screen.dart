import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';

/// Local stories and a phrase in the local language, unlocked at check-in.
class StoryCardsScreen extends ConsumerWidget {
  const StoryCardsScreen({super.key});

  static Future<void> open(BuildContext context, StoryCardVm vm) {
    final c = vm.card;
    final p = vm.phrase;
    return BottomSheetX.show<void>(
      context,
      title: c.title,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xxl),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (c.imageUrl != null) ...<Widget>[
                ExperienceImage(url: c.imageUrl!, categoryId: '', alt: c.title, height: 180, borderRadius: AppRadii.mdR),
                const SizedBox(height: AppSpacing.lg),
              ],
              Text(vm.experienceTitle, style: AppText.overline),
              const SizedBox(height: AppSpacing.sm),
              Text(c.body, style: AppText.body),
              if (p != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                AppCard(
                  color: AppColors.sunLight,
                  shadow: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Say it in ${p.language}', style: AppText.overline),
                      const SizedBox(height: AppSpacing.xs),
                      Text(p.phrase, style: AppText.h2),
                      const SizedBox(height: AppSpacing.xs),
                      Text(p.meaning, style: AppText.body),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: <Widget>[
                  const BrandLogo(BrandMark.wordmark, height: 22),
                  const Spacer(),
                  if (vm.unlockedAt != null) Text('Unlocked ${vm.unlockedAt!.longDate}', style: AppText.caption),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(storyCardsProvider);
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.passport),
      topBar: const TopBar(title: 'Story cards', fallbackRoute: Routes.passport),
      body: AsyncView<List<StoryCardVm>>(
        value: cards,
        onRetry: () => ref.invalidate(storyCardsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.auto_stories_outlined,
          title: 'No stories yet',
          message: 'Check in on a trip to unlock local stories and phrases.',
          actionLabel: 'Find an experience',
          onAction: () => context.go(Routes.explore),
        ),
        builder: (context, list) {
          final unlocked = list.where((c) => c.unlocked).length;
          final wide = MediaQuery.sizeOf(context).width >= Breakpoints.compact;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text('$unlocked of ${list.length} collected', style: AppText.h3),
                    const SizedBox(height: AppSpacing.xs),
                    ProgressBar(value: list.isEmpty ? 0 : unlocked / list.length),
                    const SizedBox(height: AppSpacing.lg),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: wide ? 3 : 2,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: list.length,
                      itemBuilder: (context, i) => StaggerIn(
                        index: i,
                        child: Transform.rotate(
                          angle: AppTilt.radians(i.isEven ? -1.5 : 1.5),
                          child: _StoryTile(vm: list[i]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.vm});

  final StoryCardVm vm;

  @override
  Widget build(BuildContext context) {
    final c = vm.card;
    if (!vm.unlocked) {
      return AppCard(
        color: AppColors.bg,
        shadow: false,
        border: Border.all(color: AppColors.line),
        semanticLabel: 'Locked story. Check in at ${vm.experienceTitle} to unlock',
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.lock_outline_rounded, size: 36, color: AppColors.locked),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: Text(
                'Check in at ${vm.experienceTitle} to unlock',
                style: AppText.caption,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
    return AppCard(
      pop: true,
      padding: EdgeInsets.zero,
      onTap: () => StoryCardsScreen.open(context, vm),
      semanticLabel: '${c.title}. ${vm.experienceTitle}. Open story',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ExperienceImage(
              url: c.imageUrl ?? '',
              categoryId: '',
              alt: c.title,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
              cacheWidth: 400,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  c.title,
                  style: AppText.small.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (vm.phrase != null) Text('“${vm.phrase!.phrase}”', style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
