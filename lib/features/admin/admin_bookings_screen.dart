import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Search bookings and users; open reports and deletion requests.
class AdminBookingsScreen extends ConsumerStatefulWidget {
  const AdminBookingsScreen({super.key});

  static (String, Color) status(BookingStatus s) => switch (s) {
    BookingStatus.pendingPayment => ('Awaiting payment', AppColors.line),
    BookingStatus.awaitingFriends => ('Waiting on friends', AppColors.skyLight),
    BookingStatus.confirmed => ('Confirmed', AppColors.greenLight),
    BookingStatus.completed => ('Completed', AppColors.skyLight),
    BookingStatus.cancelledByUser => ('Cancelled by guest', AppColors.dangerLight),
    BookingStatus.cancelledByHost => ('Cancelled by host', AppColors.dangerLight),
    BookingStatus.expired => ('Expired', AppColors.line),
  };

  @override
  ConsumerState<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends ConsumerState<AdminBookingsScreen> {
  final _q = TextEditingController();
  String _query = '';
  int _tab = 0;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsProvider).value ?? const <Report>[];
    final openReports = reports.where((r) => r.status == 'open').length;
    return AdminPage(
      title: 'Bookings and users',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChipRow(
            children: <Widget>[
              AppChip(label: 'Bookings', selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
              AppChip(label: openReports == 0 ? 'Reports' : 'Reports ($openReports)', selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
              AppChip(label: 'Deletion requests', selected: _tab == 2, onTap: () => setState(() => _tab = 2)),
            ],
          ),
          Expanded(
            child: switch (_tab) {
              0 => _bookings(),
              1 => _Reports(),
              _ => _Deletions(),
            },
          ),
        ],
      ),
    );
  }

  Widget _bookings() {
    final results = ref.watch(adminBookingSearchProvider(_query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: AppSpacing.pageInsets,
          child: ContentWidth(
            maxWidth: 1200,
            child: SearchField(
              controller: _q,
              hint: 'Booking code, name, username or phone',
              onSubmitted: (v) => setState(() => _query = v.trim()),
              onChanged: (v) {
                if (v.isEmpty && _query.isNotEmpty) setState(() => _query = '');
              },
            ),
          ),
        ),
        Expanded(
          child: AsyncView<List<AdminBookingVm>>(
            value: results,
            onRetry: () => ref.invalidate(adminBookingSearchProvider(_query)),
            skeleton: const SkeletonList(count: 6),
            isEmpty: (l) => l.isEmpty,
            empty: EmptyState(icon: Icons.search_off_rounded, title: 'No matches', message: 'Nothing found for “$_query”.'),
            builder: (context, list) => AdminBody(
              children: <Widget>[
                for (final b in list)
                  AdminRow(
                    leading: Avatar(name: b.customer.fullName, size: AppSizes.avatarMd),
                    title: '${b.booking.code} · ${b.customer.fullName}',
                    subtitle: '${b.experienceTitle} · ${b.slotStart.dayTime} · ${b.booking.guests} guests · ${Money.format(b.booking.totalPaise)}',
                    pills: <Widget>[
                      StatusPill(
                        label: b.platformNetPaise < 0
                            ? 'Loss-making'
                            : b.refunds.isNotEmpty
                            ? 'Refunded'
                            : AdminBookingsScreen.status(b.booking.status).$1,
                        color: b.platformNetPaise < 0
                            ? AppColors.dangerLight
                            : b.refunds.isNotEmpty
                            ? AppColors.sunLight
                            : AdminBookingsScreen.status(b.booking.status).$2,
                      ),
                    ],
                    onTap: () => context.push(Routes.adminBooking(b.booking.id)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Reports extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider);
    return AsyncView<List<Report>>(
      value: reports,
      onRetry: () => ref.invalidate(reportsProvider),
      skeleton: const SkeletonList(count: 4),
      isEmpty: (l) => l.isEmpty,
      empty: const EmptyState(icon: Icons.flag_outlined, title: 'No reports', message: 'Reports from users about reviews, messages and people appear here.'),
      builder: (context, list) => AdminBody(
        children: <Widget>[
          for (final r in list)
            AdminRow(
              leading: const AppIcon(Icons.flag_outlined),
              title: '${r.targetType.dbValue[0].toUpperCase()}${r.targetType.dbValue.substring(1)} · ${r.reason}',
              subtitle: '${r.details ?? 'No details'} · ${r.createdAt.dayTime}',
              pills: <Widget>[
                StatusPill(label: r.status == 'open' ? 'Open' : 'Resolved', color: r.status == 'open' ? AppColors.sunLight : AppColors.greenLight),
              ],
              trailing: r.status == 'open'
                  ? AppButton.secondary(
                      label: 'Resolve',
                      size: AppButtonSize.small,
                      expand: false,
                      onPressed: () => adminAction(context, () => ref.read(adminRepositoryProvider).resolveReport(r.id), 'Report resolved'),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

class _Deletions extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reqs = ref.watch(deletionRequestsProvider);
    return AsyncView<List<DeletionRequest>>(
      value: reqs,
      onRetry: () => ref.invalidate(deletionRequestsProvider),
      skeleton: const SkeletonList(count: 3),
      isEmpty: (l) => l.isEmpty,
      empty: const EmptyState(icon: Icons.person_off_outlined, title: 'No deletion requests', message: 'Accounts scheduled for deletion appear here.'),
      builder: (context, list) => AdminBody(
        children: <Widget>[
          const Text('Accounts are deleted automatically after the 30-day grace period unless the user cancels.', style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.md),
          for (final d in list)
            AdminRow(
              leading: const AppIcon(Icons.person_off_outlined),
              title: 'User ${d.userId.substring(0, 8)}',
              subtitle: 'Requested ${d.createdAt.longDate} · deletes ${d.scheduledFor.longDate}${d.reason == null ? '' : ' · ${d.reason}'}',
              pills: <Widget>[
                StatusPill(
                  label: d.status.dbValue[0].toUpperCase() + d.status.dbValue.substring(1),
                  color: d.status == DeletionStatus.scheduled ? AppColors.sunLight : AppColors.line,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
