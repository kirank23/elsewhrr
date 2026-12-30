import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/shells.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../core/responsive.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../passport_providers.dart';
import 'prize_badge.dart';
import 'tier_up.dart';

/// The three prizes and every gold stamp, opened from the profile.
class StampsScreen extends ConsumerWidget {
  const StampsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passport = ref.watch(cityPassportProvider(ref.watch(passportCityProvider))).value;
    final quests = passport?.rules.goldAt ?? 10;
    int areasAt(Tier t) => passport?.areas.values.where((a) => a.tier == t).length ?? 0;
    final any = areasAt(Tier.bronze) + areasAt(Tier.silver) > 0;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.none),
      topBar: const TopBar(title: 'Stamps', fallbackRoute: Routes.profile),
      body: AsyncView<List<AreaStamp>>(
        value: ref.watch(stampsProvider),
        onRetry: () => ref.invalidate(stampsProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (l) => l.isEmpty && !any,
        empty: EmptyState(
          icon: Icons.approval_rounded,
          title: 'No gold stamps yet',
          message: 'Do $quests quests in one area to earn its stamp.',
          actionLabel: 'Open the map',
          onAction: () => context.go(Routes.passport),
        ),
        builder: (context, stamps) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
          children: <Widget>[
            ContentWidth(
              child: AppCard(
                pop: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final t in const <Tier>[Tier.bronze, Tier.silver, Tier.gold])
                      Expanded(
                        child: MergeSemantics(
                          child: Column(
                            children: <Widget>[
                              PrizeBadge(t, earned: areasAt(t) > 0, size: 84),
                              const SizedBox(height: AppSpacing.xs),
                              AppResponsive.tight(child: Text(t.label, style: AppText.title)),
                              Text('${areasAt(t)} ${areasAt(t) == 1 ? 'area' : 'areas'}', style: AppText.caption),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (stamps.isEmpty) Text('Do $quests quests in one area to earn its gold stamp.', style: AppText.bodyMuted, textAlign: TextAlign.center),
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
