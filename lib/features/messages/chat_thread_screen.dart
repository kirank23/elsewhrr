import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

class ChatThreadScreen extends ConsumerWidget {
  const ChatThreadScreen({super.key, required this.conversationId, this.asHost = false});

  final String conversationId;
  final bool asHost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(threadProvider(conversationId)).value;
    return AppScaffold(
      topBar: TopBar(
        title: t?.title ?? 'Chat',
        subtitle: t?.experienceTitle == null ? null : '${t!.experienceTitle} · ${t.bookingCode}',
        fallbackRoute: asHost ? Routes.hostMessages : Routes.messages,
        actions: <Widget>[
          if (t?.bookingCode != null && !asHost)
            AppIconButton(icon: Icons.confirmation_number_outlined, label: 'Open booking', onPressed: () => context.push(Routes.booking(t!.bookingCode!))),
        ],
      ),
      body: ThreadView(conversationId: conversationId, asHost: asHost, showHeader: false),
    );
  }
}

/// The message list + composer; used full-screen and in the two-pane layout.
class ThreadView extends ConsumerStatefulWidget {
  const ThreadView({super.key, required this.conversationId, this.asHost = false, this.showHeader = true});

  final String conversationId;
  final bool asHost;
  final bool showHeader;

  @override
  ConsumerState<ThreadView> createState() => _ThreadViewState();
}

class _ThreadViewState extends ConsumerState<ThreadView> {
  int _seen = -1;

  static const List<String> _hostQuick = <String>[
    'See you at the meeting point!',
    'Running 10 minutes late, sorry!',
    'Bring water and comfortable shoes.',
    'Thanks for coming! Hope you enjoyed it.',
  ];
  static const List<String> _guestQuick = <String>['Is it on if it rains?', 'Where exactly do we meet?', 'Can I bring a friend?'];

  Future<bool> _send(String text) async {
    final r = await ref.read(messagingRepositoryProvider).send(widget.conversationId, text, asHost: widget.asHost);
    if (!mounted) return false;
    return r.fold(
      (m) {
        if (m.isFlagged) {
          Toast.show(context, '${m.flagReason}. For your safety, keep chats and payments on Wanderture.', kind: ToastKind.error);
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
        final msgs = t!.messages.reversed.toList();
        final quick = widget.asHost ? _hostQuick : _guestQuick;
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
                          if (t.experienceTitle != null) Text('${t.experienceTitle} · ${t.bookingCode}', style: AppText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
                itemCount: msgs.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Row(
                          children: <Widget>[
                            for (final q in quick)
                              Padding(
                                padding: const EdgeInsets.only(left: AppSpacing.sm),
                                child: AppChip(label: q, onTap: () => _send(q)),
                              ),
                          ],
                        ),
                      ),
                    );
                  }
                  final m = msgs[i - 1];
                  final prev = i < msgs.length ? msgs[i] : null;
                  final day = chatDayLabel(prev?.createdAt, m.createdAt, now);
                  final mine = m.senderId == t.myId && (widget.asHost ? m.senderType == MessageSenderType.host : m.senderType == MessageSenderType.user);
                  return ContentWidth(
                    child: Column(
                      children: <Widget>[
                        if (day != null)
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Text(day, style: AppText.caption),
                          ),
                        ChatBubble(
                          body: m.body,
                          at: m.createdAt,
                          mine: mine,
                          system: m.senderType == MessageSenderType.system,
                          flagReason: m.isFlagged ? (m.flagReason ?? 'Flagged') : null,
                          attachmentUrl: m.attachmentUrl,
                          read: m.readAt != null,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            ChatComposer(onSend: _send, hint: 'Message ${t.title.split(' ').first}'),
          ],
        );
      },
    );
  }
}
