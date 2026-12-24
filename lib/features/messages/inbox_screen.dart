import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/clock.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/conversation_row.dart';
import 'guest_chat_screen.dart';

/// The guest's chats: hosts, trip groups and support. On expanded widths the
/// chat opens beside the list.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  String? _selected;

  void _open(ConversationVm c, bool wide) {
    final ticket = c.conversation.ticketId;
    if (ticket != null) {
      context.push(Routes.supportChat(ticket));
    } else if (wide) {
      setState(() => _selected = c.conversation.id);
    } else {
      context.push(Routes.thread(c.conversation.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final convos = ref.watch(conversationsProvider(false));
    final now = ref.watch(clockProvider).now();
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final chats = (convos.value ?? const <ConversationVm>[]).where((c) => c.conversation.ticketId == null);
    final selected = _selected ?? chats.firstOrNull?.conversation.id;
    final list = AsyncView<List<ConversationVm>>(
      value: convos,
      onRetry: () => ref.invalidate(conversationsProvider(false)),
      skeleton: const SkeletonList(count: 4),
      isEmpty: (l) => l.isEmpty,
      empty: EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No messages yet',
        message: 'Message a host from any booking.',
        actionLabel: 'See my bookings',
        onAction: () => context.go(Routes.trips),
      ),
      builder: (context, items) => ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, wide ? AppSpacing.huge : AppSpacing.navClearance),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SettingsGroup(
                  children: <Widget>[
                    for (final c in items)
                      Semantics(
                        button: true,
                        selected: wide && c.conversation.id == selected,
                        label: ConversationRow.label(c),
                        excludeSemantics: true,
                        onTap: () => _open(c, wide),
                        child: Ink(
                          color: wide && c.conversation.id == selected ? AppColors.sunLight : null,
                          child: InkWell(
                            onTap: () => _open(c, wide),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: ConversationRow(vm: c, now: now),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Trip groups open at 6 pm the evening before and close a day after. Keep chats and payments on Elsewhrr so we can help if something goes wrong.',
                  style: AppText.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return AppScaffold(
      nav: wide ? null : const CustomerNav(CustomerTab.none),
      topBar: const TopBar(title: 'Messages', subtitle: 'Hosts, your trip groups and our support team.', fallbackRoute: Routes.profile),
      body: wide && selected != null
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(width: 380, child: list),
                const VerticalDivider(width: 1, color: AppColors.divider),
                Expanded(
                  child: GuestChatPane(key: ValueKey<String>(selected), conversationId: selected),
                ),
              ],
            )
          : list,
    );
  }
}
