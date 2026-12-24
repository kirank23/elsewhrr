import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';
import 'admin_ticket_screen.dart';

/// Support tickets: safety first, then waiting on an agent, then oldest.
/// Two panes at ≥ 840 dp.
class AdminSupportInboxScreen extends ConsumerStatefulWidget {
  const AdminSupportInboxScreen({super.key});

  static (String, Color) status(TicketStatus s) => switch (s) {
        TicketStatus.open => ('Open', AppColors.skyLight),
        TicketStatus.waitingOnAgent => ('Needs reply', AppColors.sunLight),
        TicketStatus.waitingOnUser => ('Waiting on user', AppColors.line),
        TicketStatus.resolved => ('Resolved', AppColors.greenLight),
      };

  @override
  ConsumerState<AdminSupportInboxScreen> createState() => _AdminSupportInboxScreenState();
}

class _AdminSupportInboxScreenState extends ConsumerState<AdminSupportInboxScreen> {
  bool _resolved = false;
  String? _selected;

  int _rank(TicketVm t) => switch ((t.ticket.priority, t.ticket.status)) {
        (TicketPriority.safety, _) => 0,
        (_, TicketStatus.waitingOnAgent) => 1,
        (TicketPriority.high, _) => 2,
        _ => 3,
      };

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(supportInboxProvider);
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded + 264;
    return AdminPage(
      title: 'Support inbox',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChipRow(
            children: <Widget>[
              AppChip(label: 'Open', selected: !_resolved, onTap: () => setState(() => _resolved = false)),
              AppChip(label: 'Resolved', selected: _resolved, onTap: () => setState(() => _resolved = true)),
            ],
          ),
          Expanded(
            child: AsyncView<List<TicketVm>>(
              value: inbox,
              onRetry: () => ref.invalidate(supportInboxProvider),
              skeleton: const SkeletonList(count: 6),
              builder: (context, all) {
                final list = all.where((t) => (t.ticket.status == TicketStatus.resolved) == _resolved).toList()
                  ..sort((a, b) {
                    final r = _rank(a).compareTo(_rank(b));
                    return r != 0 ? r : a.ticket.createdAt.compareTo(b.ticket.createdAt);
                  });
                final listView = list.isEmpty
                    ? EmptyState(
                        icon: Icons.inbox_outlined,
                        title: _resolved ? 'Nothing resolved yet' : 'Inbox zero',
                        message: 'Tickets from the help chat appear here.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
                        children: <Widget>[
                          ShowMore<TicketVm>(
                              items: list,
                              resetKey: _resolved,
                              builder: (context, shown) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                                    for (final t in shown)
                                      AdminRow(
                                        leading: AppIcon(
                                          t.ticket.priority == TicketPriority.safety ? Icons.health_and_safety_rounded : Icons.support_agent_rounded,
                                          color: t.ticket.priority == TicketPriority.safety ? AppColors.danger : AppColors.ink,
                                        ),
                                        title: '${t.userName} · ${t.ticket.topic}',
                                        subtitle:
                                            '${t.lastMessage?.body ?? 'No messages'}\n${t.ticket.createdAt.dayTime}${t.bookingCode == null ? '' : ' · ${t.bookingCode}'}',
                                        pills: <Widget>[
                                          if (t.ticket.priority != TicketPriority.normal)
                                            StatusPill(
                                              label: t.ticket.priority == TicketPriority.safety ? 'Safety' : 'High',
                                              color: t.ticket.priority == TicketPriority.safety ? AppColors.dangerLight : AppColors.sunLight,
                                            ),
                                          StatusPill(
                                            label: AdminSupportInboxScreen.status(t.ticket.status).$1,
                                            color: AdminSupportInboxScreen.status(t.ticket.status).$2,
                                          ),
                                        ],
                                        onTap: () => wide ? setState(() => _selected = t.ticket.id) : context.push(Routes.adminTicket(t.ticket.id)),
                                      )
                                  ])),
                        ],
                      );
                if (!wide) return listView;
                final sel = _selected ?? (list.isEmpty ? null : list.first.ticket.id);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(width: 400, child: listView),
                    const VerticalDivider(width: 1, color: AppColors.divider),
                    Expanded(
                      child: sel == null
                          ? const EmptyState(icon: Icons.forum_outlined, title: 'Pick a ticket', message: 'Its conversation shows here.')
                          : TicketPane(key: ValueKey<String>(sel), ticketId: sel),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
