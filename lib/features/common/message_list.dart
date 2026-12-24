import 'package:flutter/material.dart';

import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// The bubbles of one chat, newest at the bottom, with day labels. Shared by
/// the guest and host chats.
class MessageList extends StatelessWidget {
  const MessageList({super.key, required this.thread, required this.now, required this.isMine, this.onReport});

  final ThreadVm thread;
  final DateTime now;
  final bool Function(Message m) isMine;

  /// Long-press on someone else's message.
  final void Function(Message m)? onReport;

  @override
  Widget build(BuildContext context) {
    final msgs = thread.messages.reversed.toList();
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
      itemCount: msgs.length,
      itemBuilder: (context, i) {
        final m = msgs[i];
        final day = chatDayLabel(i + 1 < msgs.length ? msgs[i + 1].createdAt : null, m.createdAt, now);
        final mine = isMine(m);
        final system = m.senderType == MessageSenderType.system;
        final bubble = ChatBubble(
          body: m.body,
          at: m.createdAt,
          mine: mine,
          senderName: thread.isGroup && !mine && !system
              ? '${thread.names[m.senderId] ?? 'Guest'}${m.senderType == MessageSenderType.host ? ' · host' : ''}'
              : null,
          system: system,
          flagReason: m.isFlagged ? (m.flagReason ?? 'Flagged') : null,
          attachmentUrl: m.attachmentUrl,
          // A group can't say who has read what.
          read: !thread.isGroup && m.readAt != null,
        );
        return ContentWidth(
          child: Column(
            children: <Widget>[
              if (day != null)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Text(day, style: AppText.caption),
                ),
              if (onReport == null || mine || system)
                bubble
              else
                Semantics(
                  onLongPressHint: 'Report this message',
                  child: GestureDetector(onLongPress: () => onReport!(m), child: bubble),
                ),
            ],
          ),
        );
      },
    );
  }
}
