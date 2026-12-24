import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

enum _Filter {
  all('All', <NotificationType>{}),
  trips('Trips', <NotificationType>{NotificationType.trip, NotificationType.payment}),
  friends('Friends', <NotificationType>{NotificationType.friend}),
  deals('Deals', <NotificationType>{NotificationType.deal});

  const _Filter(this.label, this.types);

  final String label;

  /// Empty means every type.
  final Set<NotificationType> types;
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  static const int _pageSize = 20;
  _Filter _filter = _Filter.all;
  int _shown = _pageSize;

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
    return days <= 0 ? 'Today' : 'Earlier';
  }

  Future<void> _open(AppNotification n) async {
    if (n.readAt == null) await ref.read(notificationRepositoryProvider).markRead(n.id);
    if (!mounted) return;
    if (n.deepLink.isNotEmpty) await context.push(Routes.fromDeepLink(n.deepLink));
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(notificationsProvider);
    final now = ref.watch(clockProvider).now();
    final unread = (list.value ?? const <AppNotification>[]).where((n) => n.readAt == null).length;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.none),
      topBar: TopBar(
        title: 'Notifications',
        fallbackRoute: Routes.explore,
        actions: <Widget>[
          if (unread > 0)
            // Wraps rather than running off a narrow phone.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - AppSizes.tapTarget * 2),
              child: AppButton.secondary(
                label: 'Mark as read',
                semanticLabel: 'Mark all as read',
                expand: false,
                onPressed: () => ref.read(notificationRepositoryProvider).markAllRead(),
              ),
            ),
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
        builder: (context, all) {
          final items = all.where((n) => _filter.types.isEmpty || _filter.types.contains(n.type)).toList();
          final rows = <Widget>[];
          String? group;
          for (var i = 0; i < math.min(items.length, _shown); i++) {
            final n = items[i];
            final g = _group(n.createdAt, now);
            if (g != group) {
              group = g;
              rows.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.lg, 0, AppSpacing.sm),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Sticker(g, color: rows.isEmpty ? AppColors.sun : AppColors.sky),
                  ),
                ),
              );
            }
            rows.add(
              StaggerIn(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    color: n.readAt == null ? AppColors.surface : AppColors.bg,
                    shadow: n.readAt == null,
                    border: n.readAt == null ? null : Border.all(color: AppColors.line),
                    semanticLabel: '${n.readAt == null ? 'Unread. ' : ''}${n.title}. ${n.body}',
                    onTap: () => _open(n),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: n.readAt == null ? AppColors.sunLight : AppColors.line, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: MovingIcon(iconFor(n.type)),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(n.title, style: n.readAt == null ? AppText.bodyStrong : AppText.body),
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
                            decoration: const BoxDecoration(color: AppColors.coral, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ChipRow(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  for (final f in _Filter.values)
                    AppChip(
                        label: f.label,
                        selected: _filter == f,
                        onTap: () => setState(() {
                              _filter = f;
                              _shown = _pageSize;
                            }))
                ],
              ),
              if (rows.isEmpty)
                EmptyState(
                  compact: true,
                  icon: Icons.notifications_none_rounded,
                  title: 'Nothing here yet',
                  message: 'No ${_filter.label.toLowerCase()} notifications right now.',
                  actionLabel: 'Show all',
                  onAction: () => setState(() => _filter = _Filter.all),
                ),
              ContentWidth(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
              ),
              if (items.length > _shown)
                ContentWidth(
                  child: AppButton.secondary(
                    label: 'Show more',
                    onPressed: () => setState(() => _shown += _pageSize),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
