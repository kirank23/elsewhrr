import 'package:flutter/material.dart';

import '../../core/extensions/datetime_x.dart';
import '../../core/responsive.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Who, which trip, the last message and how many are unread. Shared by the
/// guest and host inboxes.
class ConversationRow extends StatelessWidget {
  const ConversationRow({super.key, required this.vm, required this.now});

  final ConversationVm vm;
  final DateTime now;

  static String label(ConversationVm vm) => '${vm.title}. ${vm.unread > 0 ? '${vm.unread} unread. ' : ''}${preview(vm)}';

  static String preview(ConversationVm vm) {
    final m = vm.lastMessage;
    if (m == null) return 'Say hello';
    final body = m.body.isEmpty ? 'Photo' : m.body;
    return vm.lastSender == null ? body : '${vm.lastSender}: $body';
  }

  @override
  Widget build(BuildContext context) {
    final last = vm.lastMessage;
    return Row(
      children: <Widget>[
        Avatar(name: vm.avatarName ?? vm.title),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(vm.title, style: AppText.bodyStrong, maxLines: AppResponsive.lines(context, 1), overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  if (last != null) Text(timeAgo(last.createdAt, now), style: AppText.caption),
                ],
              ),
              if (vm.subtitle.isNotEmpty) Text(vm.subtitle, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.xxs),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      preview(vm),
                      style: vm.unread > 0 ? AppText.small.copyWith(fontWeight: FontWeight.w700) : AppText.smallMuted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (vm.unread > 0) CountBadge(count: vm.unread),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
