import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/message_list.dart';

/// Opens Report for one message, then says what happened.
Future<void> _report(BuildContext context, ReportTarget type, String id) => context.push(Routes.report(type, id));

/// The flag in the header. A host chat reports the host's last message; in a
/// group you first pick whose.
Future<void> _flag(BuildContext context, ThreadVm t) async {
  final theirs = t.messages.where((m) => m.senderId != null && m.senderId != t.myId).toList();
  if (!t.isGroup) {
    if (theirs.isNotEmpty) return _report(context, ReportTarget.message, theirs.last.id);
    if (t.peerUserId != null) return _report(context, ReportTarget.user, t.peerUserId!);
    return;
  }
  final last = <String, Message>{for (final m in theirs) m.senderId!: m};
  if (last.isEmpty) {
    Toast.show(context, 'Nobody else has written here yet.');
    return;
  }
  final picked = await BottomSheetX.show<Message>(
    context,
    title: 'Who is this about?',
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: Text('We’ll look at their last message. To report another one, press and hold it.', style: AppText.smallMuted),
        ),
        for (final m in last.values)
          SettingsRow(title: t.names[m.senderId] ?? 'Guest', subtitle: m.body, icon: Icons.person_outline_rounded, onTap: () => Navigator.of(ctx).pop(m)),
      ],
    ),
  );
  if (picked != null && context.mounted) await _report(context, ReportTarget.message, picked.id);
}

/// A guest's chat with a host, or a trip's group chat.
class GuestChatScreen extends ConsumerWidget {
  const GuestChatScreen({super.key, required this.conversationId});

  final String conversationId;

  static String _replies(int minutes) => minutes < 60 ? '$minutes min' : '${(minutes / 60).round()} h';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(threadProvider(conversationId)).value;
    return AppScaffold(
      topBar: TopBar(
        title: t?.title ?? 'Chat',
        plain: true,
        subtitle: t == null
            ? null
            : t.isGroup
            ? '${t.going} going'
            : t.replyMinutes == null
            ? 'Host'
            : 'Host · usually replies in ${_replies(t.replyMinutes!)}',
        fallbackRoute: Routes.messages,
        actions: <Widget>[if (t != null) AppIconButton(icon: Icons.outlined_flag_rounded, label: 'Report or block', onPressed: () => _flag(context, t))],
      ),
      body: GuestChatPane(conversationId: conversationId, showHeader: false),
    );
  }
}

/// The messages and composer; full screen, or beside the inbox when wide.
class GuestChatPane extends ConsumerStatefulWidget {
  const GuestChatPane({super.key, required this.conversationId, this.showHeader = true});

  final String conversationId;
  final bool showHeader;

  @override
  ConsumerState<GuestChatPane> createState() => _GuestChatPaneState();
}

class _GuestChatPaneState extends ConsumerState<GuestChatPane> {
  int _seen = -1;

  static const List<String> _quick = <String>['Running 5 min late', 'Where exactly do we meet?', 'Can I bring a friend?'];
  static const List<String> _groupQuick = <String>['Running 5 min late', 'See you there!', 'Anyone want to share a cab?'];

  Future<bool> _send(String text) async {
    final r = await ref.read(messagingRepositoryProvider).send(widget.conversationId, text);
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
      empty: EmptyState(
        icon: Icons.forum_outlined,
        title: 'Conversation not found',
        message: 'It may have been removed.',
        actionLabel: 'Messages',
        onAction: () => context.go(Routes.messages),
      ),
      builder: (context, t) => Column(
        children: <Widget>[
          if (widget.showHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  Avatar(name: t!.title),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(t.title, style: AppText.title)),
                  AppIconButton(icon: Icons.outlined_flag_rounded, label: 'Report or block', onPressed: () => _flag(context, t)),
                ],
              ),
            ),
          if (t!.bookingCode != null) _TripStrip(t),
          Expanded(
            child: t.messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: AppSpacing.pageInsets,
                      child: Text(
                        t.blocked ? '' : 'Ask ${t.title.split(' ').first} anything about the trip.',
                        style: AppText.bodyMuted,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : MessageList(
                    thread: t,
                    now: now,
                    isMine: (m) => m.senderType == MessageSenderType.user && m.senderId == t.myId,
                    onReport: (m) => _report(context, ReportTarget.message, m.id),
                  ),
          ),
          if (t.blocked)
            _Closed(
              text: 'You and ${t.title.split(' ').first} can’t message each other because one of you is blocked. We can still help with your trip.',
              action: 'Get help',
              onAction: () => context.push(Routes.help),
            )
          else if (t.closed)
            const _Closed(text: 'This trip group has closed. You can still read it.')
          else
            ChatComposer(
              onSend: _send,
              quickReplies: t.isGroup ? _groupQuick : _quick,
              hint: t.isGroup ? 'Message the group' : 'Message ${t.title.split(' ').first}',
              note: t.isGroup
                  ? 'Everyone going can read this. Keep phone numbers private.'
                  : 'Never pay a host outside Elsewhrr. We can’t protect payments made elsewhere.',
            ),
        ],
      ),
    );
  }
}

/// Which trip this chat is about; opens the booking.
class _TripStrip extends StatelessWidget {
  const _TripStrip(this.t);

  final ThreadVm t;

  @override
  Widget build(BuildContext context) {
    final guests = t.guests ?? 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
      child: ContentWidth(
        child: AppCard(
          color: AppColors.skyLight,
          shadow: false,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          onTap: () => context.push(Routes.booking(t.bookingCode!)),
          semanticLabel: 'Open booking for ${t.experienceTitle}',
          child: Row(
            children: <Widget>[
              const AppIcon(Icons.calendar_today_rounded, size: AppSizes.iconMd),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: t.experienceTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' · ${t.startsAt!.dayTime} · $guests ${guests == 1 ? 'guest' : 'guests'}'),
                    ],
                  ),
                  style: AppText.small,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const AppIcon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

/// Takes the composer's place when nobody can write.
class _Closed extends StatelessWidget {
  const _Closed({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => StickyBar(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(text, style: AppText.smallMuted, textAlign: TextAlign.center),
        if (action != null) ...<Widget>[const SizedBox(height: AppSpacing.md), AppButton.secondary(label: action!, onPressed: onAction)],
      ],
    ),
  );
}
