import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/message_list.dart';

/// The host's side of a chat with a guest, or of a trip's group chat.
class HostChatScreen extends ConsumerWidget {
  const HostChatScreen({super.key, required this.conversationId});

  final String conversationId;

  static String? subtitle(ThreadVm t) => t.isGroup ? '${t.going} going' : (t.experienceTitle == null ? null : '${t.experienceTitle} · ${t.bookingCode}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(threadProvider(conversationId)).value;
    return AppScaffold(
      topBar: TopBar(title: t?.title ?? 'Chat', plain: true, subtitle: t == null ? null : subtitle(t), fallbackRoute: Routes.hostMessages),
      body: HostChatPane(conversationId: conversationId, showHeader: false),
    );
  }
}

/// The messages and composer; full screen, or beside the inbox when wide.
class HostChatPane extends ConsumerStatefulWidget {
  const HostChatPane({super.key, required this.conversationId, this.showHeader = true});

  final String conversationId;
  final bool showHeader;

  @override
  ConsumerState<HostChatPane> createState() => _HostChatPaneState();
}

class _HostChatPaneState extends ConsumerState<HostChatPane> {
  int _seen = -1;

  static const List<String> _quick = <String>[
    'See you at the meeting point!',
    'Running 10 minutes late, sorry!',
    'Bring water and comfortable shoes.',
    'Thanks for coming! Hope you enjoyed it.',
  ];

  Future<bool> _send(String text) async {
    final r = await ref.read(messagingRepositoryProvider).send(widget.conversationId, text, asHost: true);
    if (!mounted) return false;
    return r.fold(
      (m) {
        if (m.isFlagged) {
          Toast.show(context, '${m.flagReason}. For your safety, keep chats and payments on Elsewhrr.', kind: ToastKind.error);
        }
        return true;
      },
      (f) {
        Toast.show(context, f.message, kind: ToastKind.error);
        return false;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final thread = ref.watch(threadProvider(widget.conversationId));
    final now = ref.watch(clockProvider).now();
    final count = thread.value?.messages.length ?? -1;
    if (count != _seen && count >= 0) {
      _seen = count;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(messagingRepositoryProvider).markRead(widget.conversationId);
      });
    }
    return AsyncView<ThreadVm?>(
      value: thread,
      onRetry: () => ref.invalidate(threadProvider(widget.conversationId)),
      skeleton: const SkeletonList(count: 4),
      isEmpty: (t) => t == null,
      empty: const EmptyState(icon: Icons.forum_outlined, title: 'Conversation not found', message: 'It may have been removed.'),
      builder: (context, t) {
        final sub = HostChatScreen.subtitle(t!);
        return Column(
          children: <Widget>[
            if (widget.showHeader)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.line)),
                ),
                child: Row(
                  children: <Widget>[
                    Avatar(name: t.title),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(t.title, style: AppText.title),
                          if (sub != null) Text(sub, style: AppText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: MessageList(thread: t, now: now, isMine: (m) => m.senderType == MessageSenderType.host && m.senderId == t.myId),
            ),
            if (t.blocked || t.closed)
              StickyBar(
                child: Text(
                  t.closed ? 'This trip group has closed. You can still read it.' : 'You and this guest can’t message each other.',
                  style: AppText.smallMuted,
                  textAlign: TextAlign.center,
                ),
              )
            else
              ChatComposer(onSend: _send, quickReplies: _quick, hint: t.isGroup ? 'Message the group' : 'Message ${t.title.split(' ').first}'),
          ],
        );
      },
    );
  }
}
