import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/money.dart';
import '../../core/responsive.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_chart.dart';
import 'admin_date_filter.dart';
import 'admin_page.dart';

/// How the business is doing over any dates, city, host or experience, next
/// to the same number of days before.
class AdminAnalyticsScreen extends ConsumerStatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  ConsumerState<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

/// What the ranking is ordered by.
enum _Sort {
  gmv('GMV'),
  bookings('Bookings'),
  guests('Guests'),
  commission('Commission');

  const _Sort(this.label);
  final String label;

  int of(AnalyticsRow r) => switch (this) {
    gmv => r.gmvPaise,
    bookings => r.bookings,
    guests => r.guests,
    commission => r.commissionPaise,
  };

  String text(AnalyticsRow r) => this == gmv || this == commission ? Money.compact(of(r)) : Money.groupIndian(of(r));
}

class _AdminAnalyticsScreenState extends ConsumerState<AdminAnalyticsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  late DateFilter _dates = DateFilter.of(DateSpan.last30, ref.read(clockProvider).now());
  String _text = '';
  String? _city;
  AnalyticsMetric _metric = AnalyticsMetric.gmv;
  AnalyticsGroup _group = AnalyticsGroup.experience;
  _Sort _sort = _Sort.gmv;

  /// Stays up while the next figures load.
  AnalyticsVm? _last;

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

  static Widget _chips<T>(List<(T, String)> all, T selected, ValueChanged<T> onTap) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    children: <Widget>[for (final (v, label) in all) AppChip(label: label, selected: v == selected, onTap: () => onTap(v))],
  );

  @override
  Widget build(BuildContext context) {
    final query = AnalyticsQuery(from: _dates.from!, to: _dates.to!, cityId: _city, text: _text);
    final async = ref.watch(analyticsProvider(query));
    final a = _last = async.value ?? _last;
    final cities = a?.cities ?? const <City>[];
    return AdminPage(
      title: 'Analytics',
      actions: <Widget>[AppIconButton(icon: Icons.refresh_rounded, label: 'Refresh', onPressed: () => ref.invalidate(analyticsProvider))],
      body: AdminBody(
        children: <Widget>[
          SearchField(controller: _search, hint: 'Host or experience', onChanged: _onSearch),
          const SizedBox(height: AppSpacing.sm),
          AdminDateChips(
            value: _dates,
            spans: const <DateSpan>[DateSpan.today, DateSpan.last30, DateSpan.month, DateSpan.year, DateSpan.custom],
            wrap: true,
            future: false,
            onChanged: (d) => setState(() => _dates = d),
          ),
          if (cities.length > 1) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            _chips<String?>(<(String?, String)>[(null, 'All cities'), for (final c in cities) (c.id, c.name)], _city, (v) => setState(() => _city = v)),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (async.hasError && !async.isLoading)
            ErrorState(error: async.error, compact: true, onRetry: () => ref.invalidate(analyticsProvider(query)))
          else if (a == null)
            const SkeletonList(count: 5, withAvatar: false)
          else
            ..._figures(a, query),
        ],
      ),
    );
  }

  List<Widget> _figures(AnalyticsVm a, AnalyticsQuery query) {
    final n = a.now, b = a.before;
    final per = a.byMonth ? 'month' : 'day';
    return <Widget>[
      Text('Compared with the ${a.days == 1 ? 'day' : '${a.days} days'} before', style: AppText.caption),
      const SizedBox(height: AppSpacing.sm),
      AdminGrid(
        minTileWidth: 160,
        children: <Widget>[
          StatTile(label: 'GMV', value: Money.compact(n.gmvPaise), caption: _change(n.gmvPaise, b.gmvPaise)),
          StatTile(label: 'Bookings', value: Money.groupIndian(n.bookings), caption: _change(n.bookings, b.bookings)),
          StatTile(label: 'Average booking', value: '₹${Money.groupIndian(n.averagePaise ~/ 100)}', caption: _change(n.averagePaise, b.averagePaise)),
          StatTile(label: 'Guests', value: Money.groupIndian(n.guests), caption: _change(n.guests, b.guests)),
          StatTile(label: 'Commission', value: Money.compact(n.commissionPaise), caption: _change(n.commissionPaise, b.commissionPaise)),
          StatTile(
            label: 'Left after promos and credits',
            value: Money.compact(n.keptPaise),
            caption: '${Money.compact(n.promoPaise)} promos · ${Money.compact(n.creditsPaise)} credits',
          ),
          StatTile(label: 'Customers', value: Money.groupIndian(n.customers), caption: '${n.newCustomers} new · ${n.customers - n.newCustomers} returning'),
          StatTile(
            label: 'Cancelled',
            value: '${n.cancelledPct}%',
            caption: '${n.cancelled} ${n.cancelled == 1 ? 'booking' : 'bookings'} · ${Money.compact(n.refundedPaise)} refunded',
          ),
          StatTile(label: 'From hosts’ links', value: Money.groupIndian(n.linkBookings), caption: '${Money.compact(n.linkGivenUpPaise)} commission given up'),
          StatTile(label: 'Seats filled', value: '${n.filledPct}%', caption: '${n.seatsBooked} of ${n.seats} in past sessions'),
          StatTile(label: 'Booked on a deal', value: '${n.dealPct}%', caption: '${n.dealBookings} of ${n.bookings} bookings'),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      const AdminSection(title: 'Over time'),
      _chips<AnalyticsMetric>(<(AnalyticsMetric, String)>[for (final m in AnalyticsMetric.values) (m, m.label)], _metric, (v) => setState(() => _metric = v)),
      const SizedBox(height: AppSpacing.sm),
      AdminChartCard(
        title: '${_metric.label} per $per',
        points: a.points[_metric]!,
        byMonth: a.byMonth,
        format: _metric.isMoney ? (v) => Money.compact(v) : Money.groupIndian,
        color: AppColors.royal,
      ),
      const SizedBox(height: AppSpacing.xl),
      const AdminSection(title: 'Ranking'),
      _chips<AnalyticsGroup>(<(AnalyticsGroup, String)>[for (final g in AnalyticsGroup.values) (g, g.label)], _group, (v) => setState(() => _group = v)),
      const SizedBox(height: AppSpacing.md),
      const Text('Sort by', style: AppText.caption),
      _chips<_Sort>(<(_Sort, String)>[for (final s in _Sort.values) (s, s.label)], _sort, (v) => setState(() => _sort = v)),
      const SizedBox(height: AppSpacing.sm),
      _ranking(a, query),
      const SizedBox(height: AppSpacing.xl),
      const AdminSection(title: 'Busiest days', note: 'Guests by the day of their session.'),
      _weekdays(a.weekdays),
      const SizedBox(height: AppSpacing.xl),
      const AdminSection(title: 'Loss-making bookings', note: 'Promos and credits cost more than the commission earned.'),
      if (a.lossMaking.isEmpty)
        const Text('None in these dates.', style: AppText.bodyMuted)
      else ...<Widget>[
        Text(
          '${a.lossMaking.length} ${a.lossMaking.length == 1 ? 'booking' : 'bookings'} · ${Money.format(a.lossMaking.fold<int>(0, (s, b) => s + b.platformNetPaise).abs())} net loss',
          style: AppText.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.sm),
        ShowMore<AdminBookingVm>(
          items: a.lossMaking,
          pageSize: 10,
          resetKey: query,
          builder: (context, shown) => Column(
            children: <Widget>[
              for (final b in shown)
                AdminRow(
                  title: '${b.booking.code} · ${b.experienceTitle}',
                  subtitle:
                      'Commission ${Money.format(b.booking.commissionPaise)} · promo ${Money.format(b.booking.promoDiscountPaise)} · credits ${Money.format(b.booking.creditsUsedPaise)}',
                  pills: <Widget>[StatusPill(label: 'Net ${Money.format(b.platformNetPaise)}', color: AppColors.dangerLight)],
                  onTap: () => context.push(Routes.adminBooking(b.booking.id)),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      const AdminSection(title: 'Leaning on deals', note: 'Listings with more than half of this month’s sessions on a deal.'),
      if (a.overusingDeals.isEmpty)
        const Text('None right now.', style: AppText.bodyMuted)
      else
        ShowMore<Experience>(
          items: a.overusingDeals,
          pageSize: 10,
          resetKey: query,
          builder: (context, shown) => Column(
            children: <Widget>[
              for (final e in shown)
                AdminRow(title: e.title, subtitle: '${Money.format(e.pricePaise)} list price', onTap: () => context.push(Routes.experience(e.id))),
            ],
          ),
        ),
    ];
  }

  /// "Up 12%", "Down 5%", or words where a percentage means nothing.
  static String _change(int now, int before) {
    if (before == 0) return now == 0 ? 'No change' : 'None before';
    final pct = ((now - before) * 100 / before).round();
    return pct == 0 ? 'No change' : '${pct > 0 ? 'Up' : 'Down'} ${pct.abs()}%';
  }

  Widget _ranking(AnalyticsVm a, AnalyticsQuery query) {
    final rows = a.groups[_group]!.toList()..sort((x, y) => _sort.of(y).compareTo(_sort.of(x)));
    if (rows.isEmpty) return const Text('No bookings in these dates.', style: AppText.bodyMuted);
    final top = math.max(1, _sort.of(rows.first));
    return ShowMore<AnalyticsRow>(
      items: rows,
      pageSize: 10,
      resetKey: (query, _group, _sort),
      builder: (context, shown) => AppCard(
        child: Column(
          children: <Widget>[
            for (final r in shown)
              _Bar(
                label: r.label,
                value: _sort.text(r),
                note:
                    '${r.bookings} ${r.bookings == 1 ? 'booking' : 'bookings'} · ${r.guests} ${r.guests == 1 ? 'guest' : 'guests'} · ${Money.compact(r.commissionPaise)} commission',
                part: _sort.of(r) / top,
              ),
          ],
        ),
      ),
    );
  }

  static Widget _weekdays(List<int> guests) {
    const names = <String>['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final top = guests.fold<int>(1, math.max);
    return AppCard(
      child: Column(
        children: <Widget>[for (final (i, n) in guests.indexed) _Bar(label: names[i], value: Money.groupIndian(n), part: n / top)],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value, required this.part, this.note});

  final String label;
  final String value;
  final String? note;
  final double part;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Semantics(
      label: '$label: $value${note == null ? '' : ', $note'}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(label, style: AppText.small, maxLines: AppResponsive.lines(context, 1), overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(value, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 4),
          ProgressBar(value: part, color: AppColors.royal),
          if (note != null) Text(note!, style: AppText.caption),
        ],
      ),
    ),
  );
}
