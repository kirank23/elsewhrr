import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/datetime_x.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_quest.dart';
import '../passport_providers.dart';
import 'quest_actions.dart';

/// One quest, opened from the area's list.
class QuestDetailSheet extends ConsumerWidget {
  const QuestDetailSheet({super.key, required this.quest, required this.total});

  final AreaQuest quest;
  final int total;

  static Future<void> show(BuildContext context, AreaQuest quest, int total) => BottomSheetX.show<void>(
    context,
    overNav: true,
    builder: (_) => SheetBody(
      child: QuestDetailSheet(quest: quest, total: total),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Follows the quest while the sheet is open, so a check-in shows at once.
    final q = ref.watch(areaDetailProvider(quest.areaId)).value?.quests.where((x) => x.id == quest.id).firstOrNull ?? quest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text('Quest ${q.sort} of $total', style: AppText.caption),
        const SizedBox(height: AppSpacing.xs),
        Semantics(header: true, child: Text(q.title, style: AppText.h2)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            QuestKindTag(q.kind),
            Text(q.meta, style: AppText.smallMuted),
          ],
        ),
        if (q.completedAt case final at?) ...<Widget>[const SizedBox(height: AppSpacing.sm), Text('Done ${at.longDate}', style: AppText.small)],
        const SizedBox(height: AppSpacing.lg),
        QuestAction(quest: q),
      ],
    );
  }
}
