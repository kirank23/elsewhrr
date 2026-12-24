import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/paging.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_date_filter.dart';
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
  Timer? _debounce;
  DateFilter _dates = DateFilter.any;
  bool _byBookedDay = false;
  BookingStatus? _status;
  String _text = '';
  int _page = 0;
  int _tab = 0;

  /// Stays up while the next page loads.
  Paged<AdminBookingVm>? _last;

  /// A changed filter starts again from the first page.
  void _set(VoidCallback change) => setState(() {
        change();
        _page = 0;
      });

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => mounted ? _set(() => _text = v.trim()) : null);
  }

  void _clear() {
    _debounce?.cancel();
    _q.clear();
    _set(() {
      _text = '';
      _dates = DateFilter.any;
      _status = null;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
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
    final query = BookingQuery(text: _text, from: _dates.from, to: _dates.to, byBookedDay: _byBookedDay, status: _status, page: _page);
    final results = ref.watch(adminBookingSearchProvider(query));
    final page = _last = results.value ?? _last;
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
              onChanged: _onSearch,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AdminDateChips(value: _dates, onChanged: (d) => _set(() => _dates = d)),
        ChipRow(
          children: <Widget>[
            if (_dates.span != DateSpan.any) ...<Widget>[
              AppChip(label: 'Session day', selected: !_byBookedDay, onTap: () => _set(() => _byBookedDay = false)),
              AppChip(label: 'Booked day', selected: _byBookedDay, onTap: () => _set(() => _byBookedDay = true)),
              const SizedBox(width: AppSpacing.sm),
            ],
            AppChip(label: 'Any status', selected: _status == null, onTap: () => _set(() => _status = null)),
            for (final s in BookingStatus.values)
              AppChip(label: AdminBookingsScreen.status(s).$1, selected: _status == s, onTap: () => _set(() => _status = s)),
          ],
        ),
        Expanded(
          child: AsyncView<Paged<AdminBookingVm>>(
            value: results.isLoading && page != null ? AsyncValue<Paged<AdminBookingVm>>.data(page) : results,
            onRetry: () => ref.invalidate(adminBookingSearchProvider(query)),
            skeleton: const SkeletonList(count: 6),
            isEmpty: (l) => l.total == 0,
            empty: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matches',
              message: 'No bookings fit this search and these filters.',
              actionLabel: query.isEmpty ? null : 'Clear filters',
              onAction: _clear,
            ),
            builder: (context, list) => AdminBody(
              // A new page starts at the top.
              key: ValueKey<BookingQuery>(query),
              children: <Widget>[
                Text(
                    '${Money.groupIndian(list.total)} ${list.total == 1 ? 'booking' : 'bookings'}${_dates.span == DateSpan.any ? '' : ', by ${_byBookedDay ? 'booked' : 'session'} day'}',
                    style: AppText.caption),
                const SizedBox(height: AppSpacing.sm),
                for (final b in list.items)
                  AdminRow(
                    leading: Avatar(name: b.customer.fullName, size: AppSizes.avatarMd),
                    title: '${b.booking.code} · ${b.customer.fullName}',
                    subtitle:
                        '${b.experienceTitle} · ${b.slotStart.dayTime} · ${b.booking.guests} ${b.booking.guests == 1 ? 'guest' : 'guests'} · ${Money.format(b.booking.totalPaise)}',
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
                Pager(
                  page: list,
                  onPage: (p) => setState(() => _page = p),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// For things that can only have happened already.
const List<DateSpan> _pastSpans = <DateSpan>[DateSpan.any, DateSpan.today, DateSpan.last30, DateSpan.month, DateSpan.year, DateSpan.custom];

class _Reports extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Reports> createState() => _ReportsState();
}

class _ReportsState extends ConsumerState<_Reports> {
  DateFilter _dates = DateFilter.any;

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsProvider);
    return AsyncView<List<Report>>(
      value: reports,
      onRetry: () => ref.invalidate(reportsProvider),
      skeleton: const SkeletonList(count: 4),
      isEmpty: (l) => l.isEmpty,
      empty: const EmptyState(icon: Icons.flag_outlined, title: 'No reports', message: 'Reports from users about reviews, messages and people appear here.'),
      builder: (context, list) => AdminBody(
        children: <Widget>[
          AdminDateChips(value: _dates, spans: _pastSpans, wrap: true, future: false, onChanged: (d) => setState(() => _dates = d)),
          const SizedBox(height: AppSpacing.md),
          if (!list.any((x) => _dates.has(x.createdAt)))
            const EmptyState(compact: true, icon: Icons.search_off_rounded, title: 'No matches', message: 'No reports in these dates.'),
          ShowMore<Report>(
              items: list.where((x) => _dates.has(x.createdAt)).toList(),
              resetKey: _dates,
              builder: (context, shown) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                    for (final r in shown)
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
                                expand: false,
                                onPressed: () => adminAction(context, () => ref.read(adminRepositoryProvider).resolveReport(r.id), 'Report resolved'),
                              )
                            : null,
                      )
                  ])),
        ],
      ),
    );
  }
}

class _Deletions extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Deletions> createState() => _DeletionsState();
}

class _DeletionsState extends ConsumerState<_Deletions> {
  DateFilter _dates = DateFilter.any;

  @override
  Widget build(BuildContext context) {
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
          AdminDateChips(value: _dates, spans: _pastSpans, wrap: true, future: false, onChanged: (d) => setState(() => _dates = d)),
          const SizedBox(height: AppSpacing.md),
          if (!list.any((x) => _dates.has(x.createdAt)))
            const EmptyState(compact: true, icon: Icons.search_off_rounded, title: 'No matches', message: 'No requests in these dates.'),
          ShowMore<DeletionRequest>(
              items: list.where((x) => _dates.has(x.createdAt)).toList(),
              resetKey: _dates,
              builder: (context, shown) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                    for (final d in shown)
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
                      )
                  ])),
        ],
      ),
    );
  }
}
