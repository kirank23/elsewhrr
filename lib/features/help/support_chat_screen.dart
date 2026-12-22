import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/booking_labels.dart';
import '../common/customer_providers.dart';

/// Support chat: the assistant answers first; "Talk to a person" hands
/// over to an agent (Priya in the demo).
class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  String? _bookingId;
  bool _handingOff = false;
  int _seen = -1;

  static const List<String> _quick = <String>['Cancel a booking', 'Refund status', 'Split payment help', 'Change date'];

  Future<bool> _send(String text) async {
    final r = await ref.read(supportRepositoryProvider).sendChat(widget.ticketId, text, bookingId: _bookingId);
    if (!mounted) return false;
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
    return f == null;
  }

  Future<void> _talkToPerson() async {
    setState(() => _handingOff = true);
    final r = await ref.read(supportRepositoryProvider).talkToPerson(widget.ticketId);
    if (!mounted) return;
    setState(() => _handingOff = false);
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  Future<void> _attachBooking() async {
    final trips = ref.read(myTripsProvider).value;
    final list = <Booking>[...?trips?.map((t) => t.booking)];
    if (list.isEmpty) {
      Toast.show(context, 'You don’t have any bookings yet.');
      return;
    }
    final picked = await BottomSheetX.show<Booking>(
      context,
      title: 'Which booking is this about?',
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        children: <Widget>[
          for (final b in list)
            SettingsRow(title: 'Booking ${b.code}', subtitle: b.status.label, icon: Icons.confirmation_number_outlined, onTap: () => Navigator.of(ctx).pop(b)),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _bookingId = picked.id);
    await _send('This is about booking ${picked.code}');
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(supportChatProvider(widget.ticketId));
    final now = ref.watch(clockProvider).now();
    final vm = chat.value;
    final count = vm?.messages.length ?? -1;
    if (count != _seen && count >= 0) {
      _seen = count;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(messagingRepositoryProvider).markRead(vm!.conversationId);
      });
    }
    final resolved = vm?.ticket.status == TicketStatus.resolved;
    return AppScaffold(
      topBar: TopBar(
        plain: true,
        title: vm?.withHuman ?? false ? 'Priya · Support' : 'Elsewhrr assistant',
        subtitle: vm?.ticket.topic,
        fallbackRoute: Routes.help,
      ),
      bottomBar: vm == null
          ? null
          : resolved
          ? AppButton.secondary(label: 'This chat is resolved · Back to help', onPressed: () => context.go(Routes.help))
          : ChatComposer(
              onSend: _send,
              hint: vm.withHuman ? 'Message Priya' : 'Ask the assistant',
              leading: AppIconButton(icon: Icons.confirmation_number_outlined, label: 'Attach a booking', onPressed: _attachBooking),
            ),
      body: AsyncView<SupportChatVm?>(
        value: chat,
        onRetry: () => ref.invalidate(supportChatProvider(widget.ticketId)),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (v) => v == null,
        empty: EmptyState(
          icon: Icons.forum_outlined,
          title: 'Chat not found',
          message: 'Start a new conversation from the help center.',
          actionLabel: 'Help center',
          onAction: () => context.go(Routes.help),
        ),
        builder: (context, v) {
          final msgs = v!.messages.reversed.toList();
          final showQuick = !v.withHuman && v.messages.where((m) => m.senderType == MessageSenderType.user).isEmpty;
          return Column(
            children: <Widget>[
              if (!v.withHuman && !resolved)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                  child: ContentWidth(
                    child: AppCard(
                      shadow: false,
                      color: AppColors.skyLight,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      child: Row(
                        children: <Widget>[
                          const AppIcon(Icons.support_agent_rounded),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(child: Text('Want a human? We reply in about 5 minutes.', style: AppText.small)),
                          AppButton.ghost(
                            label: 'Talk to a person',
                            size: AppButtonSize.small,
                            loading: _handingOff,
                            onPressed: _handingOff ? null : _talkToPerson,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
                  itemCount: msgs.length + 2,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      if (v.agentTyping) return TypingIndicator(name: v.withHuman ? 'Priya' : 'Elsewhrr assistant');
                      if (showQuick) {
                        return Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          alignment: WrapAlignment.end,
                          children: <Widget>[for (final q in _quick) AppChip(label: q, onTap: () => _send(q))],
                        );
                      }
                      return const SizedBox.shrink();
                    }
                    if (i == msgs.length + 1) return const SizedBox(height: AppSpacing.sm);
                    final m = msgs[i - 1];
                    final prev = i < msgs.length ? msgs[i] : null;
                    final day = chatDayLabel(prev?.createdAt, m.createdAt, now);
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
                            mine: m.senderType == MessageSenderType.user,
                            system: m.senderType == MessageSenderType.system,
                            senderName: switch (m.senderType) {
                              MessageSenderType.agent => 'Priya',
                              MessageSenderType.assistant => 'Elsewhrr assistant',
                              _ => null,
                            },
                            attachmentUrl: m.attachmentUrl,
                            read: m.readAt != null,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
