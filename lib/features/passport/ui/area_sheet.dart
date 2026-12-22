import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../domain/city_map.dart';
import '../passport_providers.dart';
import 'prize_badge.dart';
import 'quest_actions.dart';

class TierChip extends StatelessWidget {
  const TierChip(this.progress, {super.key});

  final AreaProgress progress;

  @override
  Widget build(BuildContext context) {
    final color = !progress.isLive
        ? AppColors.mapSoon
        : switch (progress.tier) {
            Tier.none => AppColors.surface,
            Tier.bronze => AppColors.bronzeLight,
            Tier.silver => AppColors.track,
            Tier.gold => AppColors.sun,
          };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.pillR,
        border: Border.all(width: AppSizes.outline),
      ),
      child: Text(
        progress.isLive ? progress.tier.label : 'Coming soon',
        style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// One part per quest up to gold, filling one after another.
class AreaProgressBar extends StatelessWidget {
  const AreaProgressBar(this.progress, {super.key});

  final AreaProgress progress;

  @override
  Widget build(BuildContext context) {
    final total = progress.rules.goldAt;
    final done = progress.shown.toDouble();
    return Semantics(
      label: '${progress.shown} of $total done',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: done),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.progress,
        curve: AppDurations.enter,
        builder: (context, v, _) => Row(
          children: <Widget>[
            for (int i = 0; i < total; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpacing.xxs + 1),
              Expanded(
                child: Container(
                  height: AppSizes.progressHeight,
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.pillR),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: AppRadii.pillR,
                    border: Border.all(width: AppSizes.outline),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (v - i).clamp(0.0, 1.0),
                    heightFactor: 1,
                    child: const ColoredBox(color: AppColors.sun),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "4 of 10 done · 2 more to Silver"
String progressLine(AreaProgress p) =>
    p.next == null ? '${p.shown} of ${p.rules.goldAt} done' : '${p.completed} of ${p.rules.goldAt} done · ${p.toNext} more to ${p.next!.label}';

/// The panel under (or beside) the map: nothing chosen, an area, or a quest.
class AreaSheet extends ConsumerWidget {
  const AreaSheet({super.key, required this.map, required this.passport, this.areaId, this.questId});

  final CityMap map;
  final CityPassport passport;
  final String? areaId;
  final String? questId;

  /// The areas to carry on with: the last ones touched, else the fullest.
  static List<String> carryOn(CityPassport p) {
    if (p.recentAreaIds.isNotEmpty) return p.recentAreaIds.take(3).toList();
    final open = p.areas.values.where((a) => a.isLive && !a.isGold).toList()..sort((a, b) => b.completed.compareTo(a.completed));
    return <String>[for (final a in open.take(3)) a.areaId];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final area = areaId == null ? null : map.area(areaId!);
    final progress = areaId == null ? null : passport.areas[areaId!];
    final detail = area == null ? null : ref.watch(areaDetailProvider(area.id)).value;
    final quest = detail?.quests.where((q) => q.id == questId).firstOrNull;
    final pick = ref.read(passportPickProvider.notifier);
    final Widget body = area == null || progress == null
        ? _nothing(context, pick)
        : quest == null
        ? _area(context, area, progress, detail)
        : _quest(area, quest, detail!, pick);
    return Semantics(
      container: true,
      liveRegion: area != null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.panelR,
          border: Border.all(width: AppSizes.outline),
          boxShadow: AppShadows.popLarge,
        ),
        child: body,
      ),
    );
  }

  Widget _nothing(BuildContext context, PassportPick pick) {
    final ids = carryOn(passport);
    final started = ids.any((id) => passport.areas[id]!.completed > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Text('Pick an area to explore', style: AppText.h3),
        if (ids.isNotEmpty) ...<Widget>[
          Text(started ? 'Or carry on where you left off:' : 'Or start with one of these:', style: AppText.smallMuted),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final id in ids)
                AppChip(label: '${map.area(id)?.shortName ?? id} ${passport.areas[id]!.shown}/${passport.goldAtFor(id)}', onTap: () => pick.area(id)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _area(BuildContext context, MapArea area, AreaProgress p, AreaDetail? detail) {
    final hasPins = detail?.quests.any((q) => q.place != null) ?? false;
    final line = !p.isLive
        ? 'Hosts are being added here. We will tell you when it opens.'
        : p.isGold
        ? 'Area complete. Your gold stamp is in your profile.'
        : hasPins
        ? 'Tap a pin on the map, or see the full list.'
        : progressLine(p);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Semantics(header: true, child: Text(area.name, style: AppText.h3)),
            if (p.isLive && p.tier != Tier.none) PrizeBadge(p.tier, size: 40),
            TierChip(p),
            if (p.isLive) Text('${p.shown} of ${p.rules.goldAt}', style: AppText.caption),
          ],
        ),
        if (p.isLive) ...<Widget>[const SizedBox(height: AppSpacing.sm), AreaProgressBar(p)],
        const SizedBox(height: AppSpacing.sm),
        Text(line, style: AppText.smallMuted),
        const SizedBox(height: AppSpacing.md),
        if (!p.isLive)
          NotifyAreaButton(areaId: area.id, areaName: area.name)
        else if (p.isGold)
          AppButton(label: 'See stamp', size: AppButtonSize.small, variant: AppButtonVariant.sun, onPressed: () => context.push(Routes.goldStamp(area.id)))
        else
          AppButton(label: 'See quests', size: AppButtonSize.small, onPressed: () => context.push(Routes.area(area.id))),
      ],
    );
  }

  Widget _quest(MapArea area, AreaQuest q, AreaDetail detail, PassportPick pick) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Semantics(
        button: true,
        label: 'Back to ${area.name}. Quest ${q.sort} of ${detail.quests.length}',
        excludeSemantics: true,
        child: InkWell(
          onTap: () => pick.area(area.id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: '‹ ${area.name}', style: AppText.link),
                    TextSpan(text: ' · Quest ${q.sort} of ${detail.quests.length}', style: AppText.caption),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      Text(q.title, style: AppText.h3),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          QuestKindTag(q.kind),
          Text(q.meta, style: AppText.caption),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      QuestAction(quest: q),
    ],
  );
}
