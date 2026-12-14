import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import 'chat_thread_screen.dart';

/// Conversations with hosts (customer) or guests (host mode). On expanded
/// widths the thread opens beside the list.
class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key, this.asHost = false});

  final bool asHost;

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final convos = ref.watch(conversationsProvider(widget.asHost));
    final now = ref.watch(clockProvider).now();
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final list = AsyncView<List<ConversationVm>>(
      value: convos,
      onRetry: () => ref.invalidate(conversationsProvider(widget.asHost)),
      skeleton: const SkeletonList(count: 5),
      isEmpty: (l) => l.isEmpty,
      empty: EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No messages yet',
        message: widget.asHost ? 'Guests can message you once they book.' : 'Message a host from any booking.',
        actionLabel: widget.asHost ? null : 'See my trips',
        onAction: widget.asHost ? null : () => context.go(Routes.trips),
      ),
      builder: (context, items) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) {
          final c = items[i];
          final last = c.lastMessage;
          final selected = wide && _selected == c.conversation.id;
          return StaggerIn(
            index: i,
            child: AppCard(
              color: selected ? AppColors.sunLight : AppColors.surface,
              semanticLabel: '${c.title}. ${c.unread > 0 ? '${c.unread} unread. ' : ''}${last?.body ?? ''}',
              onTap: () {
                if (wide) {
                  setState(() => _selected = c.conversation.id);
                } else {
                  context.push(widget.asHost ? Routes.hostThread(c.conversation.id) : Routes.thread(c.conversation.id));
                }
              },
              child: Row(
                children: <Widget>[
                  Avatar(name: c.avatarName ?? c.title),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(c.title, style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            if (last != null) Text(timeAgo(last.createdAt, now), style: AppText.caption),
                          ],
                        ),
                        if (c.subtitle.isNotEmpty) Text(c.subtitle, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                last == null ? 'Say hello 👋' : (last.body.isEmpty ? 'Photo' : last.body),
                                style: c.unread > 0 ? AppText.small.copyWith(fontWeight: FontWeight.w700) : AppText.smallMuted,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (c.unread > 0) CountBadge(count: c.unread),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    final items = convos.value ?? const <ConversationVm>[];
    final selected = _selected ?? (items.isEmpty ? null : items.first.conversation.id);
    return AppScaffold(
      hasFloatingNav: false,
      topBar: TopBar(title: 'Messages', fallbackRoute: widget.asHost ? Routes.hostProfile : Routes.profile),
      body: wide && selected != null
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(width: 380, child: list),
                const VerticalDivider(width: 1, color: AppColors.line),
                Expanded(
                  child: ThreadView(key: ValueKey<String>(selected), conversationId: selected, asHost: widget.asHost),
                ),
              ],
            )
          : list,
    );
  }
}
