import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_chart.dart';
import 'admin_date_filter.dart';
import 'admin_page.dart';

/// What needs doing now, then sales for any month, year or dates, for
/// everyone or for the hosts and experiences searched for.
class AdminOverviewScreen extends ConsumerWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(adminOverviewProvider);
    final now = ref.watch(clockProvider).now();
    return AdminPage(
      title: 'Overview',
      actions: <Widget>[
        AppIconButton(
          icon: Icons.refresh_rounded,
          label: 'Refresh',
          onPressed: () {
            ref
              ..invalidate(adminOverviewProvider)
              ..invalidate(salesProvider);
          },
        ),
      ],
      body: AsyncView<AdminOverviewVm>(
        value: vm,
        onRetry: () => ref.invalidate(adminOverviewProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, o) => AdminBody(
          children: <Widget>[
            const AdminSection(title: 'Needs attention', note: 'Payments confirm themselves through Razorpay. Only exceptions land here.'),
            AdminGrid(
              gap: AppSpacing.lg,
              children: <Widget>[
                StatTile(
                  label: 'Payment issues',
                  value: '${o.attention.paymentIssues}',
                  caption: _disputeLine(o.attention),
                  color: o.attention.paymentIssues > 0 ? AppColors.dangerLight : AppColors.surface,
                  onTap: () => context.go(Routes.adminPayments),
                ),
                StatTile(
                  label: 'Host applications',
                  value: '${o.pendingApplications}',
                  caption: o.attention.oldestApplication == null ? 'None waiting' : 'oldest ${_days(o.attention.oldestApplication!, now)}',
                  color: o.pendingApplications > 0 ? AppColors.sunLight : AppColors.surface,
                  onTap: () => context.go(Routes.adminApplications),
                ),
                StatTile(
                  label: 'Listings to review',
                  value: '${o.pendingReviews}',
                  caption: o.attention.editsToLive == 0
                      ? 'All new listings'
                      : '${o.attention.editsToLive} ${o.attention.editsToLive == 1 ? 'is an edit to a live listing' : 'are edits to live listings'}',
                  color: AppColors.skyLight,
                  onTap: () => context.go(Routes.adminListings),
                ),
                StatTile(
                  label: 'Friday payouts',
                  value: Money.format(o.attention.fridayPayoutPaise),
                  caption: '${o.attention.payoutsReady} ready · ${o.attention.payoutsWaiting} waiting',
                  color: AppColors.greenLight,
                  onTap: () => context.go(Routes.adminPayouts),
                ),
                if (o.openSafetyTickets > 0)
                  StatTile(
                    label: 'Safety tickets',
                    value: '${o.openSafetyTickets}',
                    caption: 'Answer these first',
                    color: AppColors.dangerLight,
                    onTap: () => context.go(Routes.adminSupport),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            const AdminSection(title: 'Sales'),
            _Sales(activeHosts: o.activeHosts),
          ],
        ),
      ),
    );
  }
}

class _Sales extends ConsumerStatefulWidget {
  const _Sales({required this.activeHosts});

  final int activeHosts;

  @override
  ConsumerState<_Sales> createState() => _SalesState();
}

class _SalesState extends ConsumerState<_Sales> {
  final _search = TextEditingController();
  Timer? _debounce;
  late DateFilter _dates = DateFilter.of(DateSpan.last30, ref.read(clockProvider).now());
  String _text = '';

  /// Stays up while the next figures load.
  SalesVm? _last;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => mounted ? setState(() => _text = v.trim()) : null);
  }

  @override
  Widget build(BuildContext context) {
    final query = SalesQuery(from: _dates.from!, to: _dates.to!, text: _text);
    final async = ref.watch(salesProvider(query));
    final s = _last = async.value ?? _last;
    final per = (s?.byMonth ?? false) ? 'month' : 'day';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SearchField(controller: _search, hint: 'Host or experience', onChanged: _onSearch),
        const SizedBox(height: AppSpacing.md),
        AdminDateChips(
          value: _dates,
          spans: const <DateSpan>[DateSpan.today, DateSpan.last30, DateSpan.month, DateSpan.year, DateSpan.custom],
          wrap: true,
          future: false,
          onChanged: (d) => setState(() => _dates = d),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (async.hasError && !async.isLoading)
          ErrorState(error: async.error, compact: true, onRetry: () => ref.invalidate(salesProvider(query)))
        else if (s == null)
          const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
        else ...<Widget>[
          AdminGrid(
            gap: AppSpacing.lg,
            children: <Widget>[
              StatTile(label: 'GMV', value: Money.compact(s.gmvPaise), icon: Icons.currency_rupee_rounded),
              StatTile(label: 'Bookings', value: Money.groupIndian(s.bookings), icon: Icons.confirmation_number_outlined),
              StatTile(
                label: 'Commission',
                value: Money.compact(s.commissionPaise),
                caption: '${Money.formatBps(s.takeRateBps)} take rate',
                icon: Icons.percent_rounded,
              ),
              StatTile(label: 'Active hosts', value: '${widget.activeHosts}', caption: 'right now', icon: Icons.storefront_outlined),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminGrid(
            gap: AppSpacing.lg,
            minTileWidth: 420,
            children: <Widget>[
              AdminChartCard(title: 'GMV per $per', points: s.gmvPoints, byMonth: s.byMonth, format: (v) => Money.compact(v), color: AppColors.royal),
              AdminChartCard(title: 'Bookings per $per', points: s.bookingPoints, byMonth: s.byMonth, format: Money.groupIndian, color: AppColors.green),
            ],
          ),
        ],
      ],
    );
  }
}

String _disputeLine(AttentionVm a) {
  if (a.disputes == 0) return a.paymentIssues == 0 ? 'Nothing to do' : 'No disputes';
  final due = a.nextRespondBy == null ? '' : ' due ${DateFormat('d MMM', 'en_US').format(a.nextRespondBy!.ist)}';
  return '${a.disputes} ${a.disputes == 1 ? 'dispute' : 'disputes'}$due';
}

String _days(DateTime since, DateTime now) {
  final d = now.difference(since).inDays;
  return d <= 0 ? 'today' : (d == 1 ? '1 day' : '$d days');
}
