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
import '../common/admin_providers.dart';
import 'admin_page.dart';
import 'admin_support_inbox_screen.dart';

/// One support ticket full-screen (narrow layouts).
class AdminTicketScreen extends ConsumerWidget {
  const AdminTicketScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = (ref.watch(supportInboxProvider).value ?? const <TicketVm>[]).where((t) => t.ticket.id == ticketId).firstOrNull;
    return AdminPage(
      title: t?.userName ?? 'Ticket',
      subtitle: t?.ticket.topic,
      backRoute: Routes.adminSupport,
      body: TicketPane(ticketId: ticketId, showHeader: false),
    );
  }
}

/// Conversation, agent reply box and resolve button for a ticket.
class TicketPane extends ConsumerWidget {
  const TicketPane({super.key, required this.ticketId, this.showHeader = true});

  final String ticketId;
  final bool showHeader;

  static const List<String> _canned = <String>[
    'Thanks for waiting, I’m looking into this now.',
    'I’ve refunded the full amount. It reaches your account in 5–7 working days.',
    'I’ve spoken to the host and they’ll call you shortly.',
    'Is there anything else I can help with?',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(supportChatProvider(ticketId));
    final info = (ref.watch(supportInboxProvider).value ?? const <TicketVm>[]).where((t) => t.ticket.id == ticketId).firstOrNull;
    final now = ref.watch(clockProvider).now();
    Future<bool> send(String text) async {
      final r = await ref.read(supportRepositoryProvider).replyAsAgent(ticketId, text);
      final f = r.failureOrNull;
      if (f != null && context.mounted) Toast.show(context, f.message, kind: ToastKind.error);
      return f == null;
    }

    return AsyncView<SupportChatVm?>(
      value: chat,
      onRetry: () => ref.invalidate(supportChatProvider(ticketId)),
      skeleton: const SkeletonList(count: 5),
      isEmpty: (v) => v == null,
      empty: const EmptyState(icon: Icons.search_off_rounded, title: 'Ticket not found', message: 'It may have been removed.'),
      builder: (context, v) {
        final vm = v!;
        final resolved = vm.ticket.status == TicketStatus.resolved;
        final msgs = vm.messages.reversed.toList();
        final st = AdminSupportInboxScreen.status(vm.ticket.status);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  if (showHeader && info != null) Text('${info.userName} · ${vm.ticket.topic}', style: AppText.title),
                  StatusPill(label: st.$1, color: st.$2),
                  if (vm.ticket.priority == TicketPriority.safety) const StatusPill(label: 'Safety', color: AppColors.dangerLight),
                  if (info?.bookingCode != null) StatusPill(label: info!.bookingCode!, color: AppColors.line),
                  if (vm.ticket.bookingId != null)
                    AppButton.ghost(label: 'Open booking', size: AppButtonSize.small, onPressed: () => context.push(Routes.adminBooking(vm.ticket.bookingId!))),
                  if (!resolved)
                    AppButton.secondary(
                      label: 'Resolve',
                      icon: Icons.check_rounded,
                      size: AppButtonSize.small,
                      expand: false,
                      onPressed: () => adminAction(context, () => ref.read(supportRepositoryProvider).resolve(ticketId), 'Ticket resolved'),
                    ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
                itemCount: msgs.length,
                itemBuilder: (context, i) {
                  final m = msgs[i];
                  final prev = i + 1 < msgs.length ? msgs[i + 1] : null;
                  final day = chatDayLabel(prev?.createdAt, m.createdAt, now);
                  return Column(
                    children: <Widget>[
                      if (day != null)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Text(day, style: AppText.caption),
                        ),
                      ChatBubble(
                        body: m.body,
                        at: m.createdAt,
                        mine: m.senderType == MessageSenderType.agent,
                        system: m.senderType == MessageSenderType.system,
                        senderName: switch (m.senderType) {
                          MessageSenderType.user => info?.userName,
                          MessageSenderType.assistant => 'Elsewhrr assistant',
                          _ => null,
                        },
                        attachmentUrl: m.attachmentUrl,
                        flagReason: m.flagReason,
                      ),
                    ],
                  );
                },
              ),
            ),
            if (!resolved) ...<Widget>[
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  children: <Widget>[
                    for (final c in _canned)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: Center(
                          child: AppChip(label: c, onTap: () => send(c)),
                        ),
                      ),
                  ],
                ),
              ),
              ChatComposer(onSend: send, hint: 'Reply as support'),
            ],
          ],
        );
      },
    );
  }
}
