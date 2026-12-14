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

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static IconData iconFor(NotificationType t) => switch (t) {
    NotificationType.trip => Icons.luggage_rounded,
    NotificationType.friend => Icons.people_rounded,
    NotificationType.deal => Icons.local_offer_rounded,
    NotificationType.quest => Icons.emoji_events_rounded,
    NotificationType.payment => Icons.account_balance_wallet_rounded,
    NotificationType.host => Icons.storefront_rounded,
    NotificationType.system => Icons.campaign_rounded,
  };

  static String _group(DateTime at, DateTime now) {
    final days = now.istDate.difference(at.istDate).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return 'This week';
    return 'Earlier';
  }

  Future<void> _open(BuildContext context, WidgetRef ref, AppNotification n) async {
    if (n.readAt == null) await ref.read(notificationRepositoryProvider).markRead(n.id);
    if (!context.mounted) return;
    if (n.deepLink.isNotEmpty) await context.push(Routes.fromDeepLink(n.deepLink));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(notificationsProvider);
    final now = ref.watch(clockProvider).now();
    final unread = (list.value ?? const <AppNotification>[]).where((n) => n.readAt == null).length;
    return AppScaffold(
      topBar: TopBar(
        title: 'Notifications',
        fallbackRoute: Routes.explore,
        actions: <Widget>[
          if (unread > 0)
            AppButton.ghost(label: 'Mark all read', size: AppButtonSize.small, onPressed: () => ref.read(notificationRepositoryProvider).markAllRead()),
        ],
      ),
      body: AsyncView<List<AppNotification>>(
        value: list,
        onRetry: () => ref.invalidate(notificationsProvider),
        skeleton: const SkeletonList(count: 6),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.notifications_none_rounded,
          title: 'You’re all caught up',
          message: 'Trip reminders, friend requests and deals will show up here.',
          actionLabel: 'Notification settings',
          onAction: () => context.push(Routes.accountSettings),
        ),
        builder: (context, items) {
          final rows = <Widget>[];
          String? group;
          for (var i = 0; i < items.length; i++) {
            final n = items[i];
            final g = _group(n.createdAt, now);
            if (g != group) {
              group = g;
              rows.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.lg, 0, AppSpacing.sm),
                  child: Text(g, style: AppText.overline),
                ),
              );
            }
            rows.add(
              StaggerIn(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    color: n.readAt == null ? AppColors.surface : AppColors.background,
                    shadow: n.readAt == null,
                    border: n.readAt == null ? null : Border.all(color: AppColors.line),
                    semanticLabel: '${n.readAt == null ? 'Unread. ' : ''}${n.title}. ${n.body}',
                    onTap: () => _open(context, ref, n),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: n.readAt == null ? AppColors.sunLight : AppColors.line, shape: BoxShape.circle),
                          child: Icon(iconFor(n.type), size: AppSizes.iconMd),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(n.title, style: AppText.bodyStrong),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(n.body, style: AppText.smallMuted),
                              const SizedBox(height: AppSpacing.xs),
                              Text(timeAgo(n.createdAt, now), style: AppText.caption),
                            ],
                          ),
                        ),
                        if (n.readAt == null)
                          Container(
                            margin: const EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.sm),
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(color: AppColors.link, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
              ),
            ],
          );
        },
      ),
    );
  }
}
