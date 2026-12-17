import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/conversation_row.dart';
import 'host_chat_screen.dart';

/// The host's conversations with guests and trip groups. On expanded
/// widths the thread opens beside the list.
class HostMessagesScreen extends ConsumerStatefulWidget {
  const HostMessagesScreen({super.key});

  @override
  ConsumerState<HostMessagesScreen> createState() => _HostMessagesScreenState();
}

class _HostMessagesScreenState extends ConsumerState<HostMessagesScreen> {
  String? _selected;
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final convos = ref.watch(conversationsProvider(true));
    final now = ref.watch(clockProvider).now();
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final list = AsyncView<List<ConversationVm>>(
      value: convos,
      onRetry: () => ref.invalidate(conversationsProvider(true)),
      skeleton: const SkeletonList(count: 5),
      isEmpty: (l) => l.isEmpty,
      empty: const EmptyState(icon: Icons.chat_bubble_outline_rounded, title: 'No messages yet', message: 'Guests can message you once they book.'),
      builder: (context, all) {
        final items = _unreadOnly ? all.where((c) => c.unread > 0).toList() : all;
        if (items.isEmpty) {
          return const Padding(
            padding: AppSpacing.pageInsets,
            child: Align(
              alignment: Alignment.topCenter,
              child: EmptyState(compact: true, icon: Icons.mark_chat_read_rounded, title: 'All read', message: 'New messages will show up here.'),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, i) {
            final c = items[i];
            final selected = wide && _selected == c.conversation.id;
            return StaggerIn(
              index: i,
              child: AppCard(
                pop: c.unread > 0,
                color: selected ? AppColors.sunLight : AppColors.surface,
                semanticLabel: ConversationRow.label(c),
                onTap: () {
                  if (wide) {
                    setState(() => _selected = c.conversation.id);
                  } else {
                    context.push(Routes.hostThread(c.conversation.id));
                  }
                },
                child: ConversationRow(vm: c, now: now),
              ),
            );
          },
        );
      },
    );
    final items = convos.value ?? const <ConversationVm>[];
    final selected = _selected ?? (items.isEmpty ? null : items.first.conversation.id);
    final panel = items.isEmpty
        ? list
        : Column(
            children: <Widget>[
              ChipRow(
                children: <Widget>[
                  AppChip(label: 'All', selected: !_unreadOnly, onTap: () => setState(() => _unreadOnly = false)),
                  AppChip(label: 'Unread', selected: _unreadOnly, onTap: () => setState(() => _unreadOnly = true)),
                ],
              ),
              Expanded(child: list),
            ],
          );
    return AppScaffold(
      hasFloatingNav: true,
      topBar: const TopBar(title: 'Inbox', showBack: false),
      body: wide && selected != null
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(width: 380, child: panel),
                const VerticalDivider(width: 1, color: AppColors.divider),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
                    child: HostChatPane(key: ValueKey<String>(selected), conversationId: selected),
                  ),
                ),
              ],
            )
          : panel,
    );
  }
}
