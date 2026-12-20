import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes.dart';
import '../../../app/shells.dart';
import '../../../core/money.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../passport_providers.dart';
import 'area_sheet.dart';
import 'city_map_view.dart' show questColor;
import 'quest_actions.dart';
import 'quest_detail_sheet.dart';

/// All quests of one area, with the stamps they lead to.
class AreaQuestsScreen extends ConsumerStatefulWidget {
  const AreaQuestsScreen({super.key, required this.areaId});

  final String areaId;

  @override
  ConsumerState<AreaQuestsScreen> createState() => _AreaQuestsScreenState();
}

class _AreaQuestsScreenState extends ConsumerState<AreaQuestsScreen> {
  QuestKind? _kind;

  void _toMap() {
    ref.read(passportPickProvider.notifier).area(widget.areaId);
    context.canPop() ? context.pop() : context.go(Routes.passport);
  }

  Future<void> _share(AreaDetail d) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: 'I’m on ${d.progress.shown} of ${d.progress.rules.goldAt} quests in ${d.name} on Elsewhrr. https://elsewhrr.com', subject: d.name),
      );
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t open sharing on this device.', kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      gradientHeight: 280,
      nav: const CustomerNav(CustomerTab.passport),
      body: AsyncView<AreaDetail>(
        value: ref.watch(areaDetailProvider(widget.areaId)),
        onRetry: () => ref.invalidate(areaDetailProvider(widget.areaId)),
        skeleton: const SkeletonList(count: 6),
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
          children: <Widget>[
            ContentWidth(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _body(d)),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body(AreaDetail d) {
    final p = d.progress;
    final kinds = <QuestKind>[QuestKind.booked, QuestKind.selfGuided, QuestKind.seasonal].where((k) => d.quests.any((q) => q.kind == k));
    final shown = d.quests.where((q) => _kind == null || q.kind == _kind).toList();
    return <Widget>[
      Row(
        children: <Widget>[
          AppButton.secondary(label: 'Map', icon: Icons.arrow_back_rounded, size: AppButtonSize.small, expand: false, onPressed: _toMap),
          const Spacer(),
          AppIconButton(icon: Icons.ios_share_rounded, label: 'Share', filled: true, onPressed: () => _share(d)),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      if (d.regionLabel case final r?)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Sticker(r, color: AppColors.surface, angle: AppTilt.highlight),
          ),
        ),
      // A long name in big type shrinks to fit instead of breaking mid-word.
      Semantics(
        header: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(d.name, style: AppText.display),
        ),
      ),
      if (d.description case final t?) ...<Widget>[const SizedBox(height: AppSpacing.xs), Text(t, style: AppText.body)],
      const SizedBox(height: AppSpacing.lg),
      if (!p.isLive)
        AppCard(
          pop: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text('Coming soon', style: AppText.h3),
              const SizedBox(height: AppSpacing.xs),
              const Text('Hosts are being added here. We will tell you when it opens.', style: AppText.smallMuted),
              const SizedBox(height: AppSpacing.md),
              NotifyAreaButton(areaId: d.id, areaName: d.name),
            ],
          ),
        )
      else ...<Widget>[
        StampLadder(progress: p, questCount: d.quests.length),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            AppChip(label: 'All ${d.quests.length}', selected: _kind == null, onTap: () => setState(() => _kind = null)),
            for (final k in kinds) AppChip(label: k.label, selected: _kind == k, onTap: () => setState(() => _kind = k)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final q in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _QuestRow(quest: q, onTap: () => QuestDetailSheet.show(context, q, d.quests.length)),
          ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Booked quests count when the host checks you in. Self-guided quests need a photo taken at the spot. '
          'Seasonal quests are extras: you never need them for gold.',
          style: AppText.caption,
        ),
      ],
    ];
  }
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({required this.quest, required this.onTap});

  final AreaQuest quest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = quest;
    return AppCard(
      color: q.done ? AppColors.mintLight : AppColors.surface,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      semanticLabel: 'Quest ${q.sort}: ${q.title}, ${q.kind.label}, ${q.meta}, ${q.done ? 'done' : 'not done'}',
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: q.done ? AppColors.mint : questColor(q.kind),
              shape: BoxShape.circle,
              border: Border.all(width: AppSizes.outline),
            ),
            child: q.done
                ? const Icon(Icons.check_rounded, size: AppSizes.iconMd)
                : Text(
                    '${q.sort}',
                    style: AppText.chip.copyWith(fontWeight: FontWeight.w800, height: 1),
                    textScaler: TextScaler.noScaling,
                  ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(q.title, style: AppText.title),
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
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

/// Bronze, Silver and Gold, with what is left for each.
class StampLadder extends StatelessWidget {
  const StampLadder({super.key, required this.progress, required this.questCount});

  final AreaProgress progress;
  final int questCount;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    return AppCard(
      pop: true,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('${p.shown} of ${p.rules.goldAt} quests', style: AppText.h3),
          Text('Any ${p.rules.goldAt} of $questCount earns gold', style: AppText.smallMuted),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final t in <Tier>[Tier.bronze, Tier.silver, Tier.gold])
                Expanded(
                  child: _Step(tier: t, progress: p),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AreaProgressBar(p),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.tier, required this.progress});

  final Tier tier;
  final AreaProgress progress;

  static const double _size = 64;

  @override
  Widget build(BuildContext context) {
    final rules = progress.rules;
    final at = rules.thresholdOf(tier);
    final earned = progress.tier.index >= tier.index;
    final color = switch (tier) {
      Tier.bronze => AppColors.bronzeLight,
      Tier.silver => AppColors.track,
      _ => AppColors.sun,
    };
    final under = earned
        ? 'Earned'
        : tier == Tier.gold
        ? '${Money.format(rules.rewardPaise)} off + stamp'
        : '${at - progress.completed} to go';
    return MergeSemantics(
      child: Column(
        children: <Widget>[
          if (earned)
            Transform.rotate(
              angle: AppTilt.radians(AppTilt.tile * -1),
              child: Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(width: AppSizes.outline),
                  boxShadow: AppShadows.popSmall,
                ),
                child: const Icon(Icons.check_rounded, size: AppSizes.iconXl),
              ),
            )
          else
            SizedBox.square(
              dimension: _size,
              child: DashedBox(
                radius: _size / 2,
                padding: EdgeInsets.zero,
                child: Center(
                  child: Text('$at', style: AppText.h3, textScaler: TextScaler.noScaling),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(tier.label, style: AppText.small.copyWith(fontWeight: FontWeight.w800)),
          Text(under, style: AppText.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
