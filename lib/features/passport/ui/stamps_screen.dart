import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/shells.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../passport_providers.dart';
import 'tier_up.dart';

/// Every gold stamp, opened from the profile.
class StampsScreen extends ConsumerWidget {
  const StampsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(cityPassportProvider(ref.watch(passportCityProvider))).value?.rules.goldAt ?? 10;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.none),
      topBar: const TopBar(title: 'Stamps', fallbackRoute: Routes.profile),
      body: AsyncView<List<AreaStamp>>(
        value: ref.watch(stampsProvider),
        onRetry: () => ref.invalidate(stampsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.verified_outlined,
          title: 'No gold stamps yet',
          message: 'Do $quests quests in one area to earn its stamp.',
          actionLabel: 'Open the map',
          onAction: () => context.go(Routes.passport),
        ),
        builder: (context, stamps) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
          children: <Widget>[
            ContentWidth(
              child: LayoutBuilder(
                builder: (context, c) {
                  final across = (c.maxWidth / 180).floor().clamp(2, 4);
                  final width = (c.maxWidth - AppSpacing.md * (across - 1)) / across;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xl,
                    children: <Widget>[
                      for (final s in stamps)
                        SizedBox(
                          width: width,
                          child: Semantics(
                            button: true,
                            label: '${s.areaName} gold stamp, ${s.goldAt.monthYear}',
                            excludeSemantics: true,
                            child: Pressable(
                              onTap: () => context.push(Routes.goldStamp(s.areaId)),
                              builder: (_, _) => Column(
                                children: <Widget>[
                                  GoldStamp(area: s.areaName, city: s.cityName, year: s.goldAt.ist.year, quests: quests, size: width * 0.9),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(s.areaName, style: AppText.title, textAlign: TextAlign.center),
                                  Text(s.goldAt.monthYear, style: AppText.caption),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
