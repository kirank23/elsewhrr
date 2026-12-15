import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// KPIs for the last 30 days, work queues and daily charts.
class AdminOverviewScreen extends ConsumerWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(adminOverviewProvider);
    return AdminPage(
      title: 'Overview',
      subtitle: 'Last 30 days',
      actions: <Widget>[AppIconButton(icon: Icons.refresh_rounded, label: 'Refresh', onPressed: () => ref.invalidate(adminOverviewProvider))],
      body: AsyncView<AdminOverviewVm>(
        value: vm,
        onRetry: () => ref.invalidate(adminOverviewProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, o) => AdminBody(
          children: <Widget>[
            AdminGrid(
              children: <Widget>[
                StatTile(label: 'GMV', value: Money.compact(o.gmv30dPaise), icon: Icons.currency_rupee_rounded),
                StatTile(label: 'Bookings', value: Money.groupIndian(o.bookings30d), icon: Icons.confirmation_number_outlined),
                StatTile(
                  label: 'Commission',
                  value: Money.compact(o.commission30dPaise),
                  caption: '${Money.formatBps(o.takeRateBps)} take rate',
                  icon: Icons.percent_rounded,
                ),
                StatTile(label: 'Active hosts', value: '${o.activeHosts}', icon: Icons.storefront_outlined),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(
              title: 'Needs attention',
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
            ),
            AdminGrid(
              children: <Widget>[
                _QueueTile(
                  label: 'Listings to review',
                  count: o.pendingReviews,
                  icon: Icons.fact_check_outlined,
                  onTap: () => context.go(Routes.adminListings),
                ),
                _QueueTile(
                  label: 'Host applications',
                  count: o.pendingApplications,
                  icon: Icons.how_to_reg_outlined,
                  onTap: () => context.go(Routes.adminApplications),
                ),
                _QueueTile(
                  label: 'Safety tickets',
                  count: o.openSafetyTickets,
                  icon: Icons.health_and_safety_outlined,
                  urgent: true,
                  onTap: () => context.go(Routes.adminSupport),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AdminGrid(
              minTileWidth: 420,
              children: <Widget>[
                _ChartCard(title: 'GMV per day', points: o.gmvDaily, format: (v) => Money.compact(v), color: AppColors.link),
                _ChartCard(title: 'Bookings per day', points: o.bookingsDaily, format: Money.groupIndian, color: AppColors.success),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.label, required this.count, required this.icon, required this.onTap, this.urgent = false});

  final String label;
  final int count;
  final IconData icon;
  final VoidCallback onTap;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      color: urgent && count > 0 ? AppColors.dangerLight : AppColors.surface,
      semanticLabel: '$label: $count',
      child: Row(
        children: <Widget>[
          Icon(icon),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: AppText.bodyStrong)),
          Text('$count', style: AppText.h2),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.points, required this.format, required this.color});

  final String title;
  final List<KpiPoint> points;
  final String Function(int) format;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxY = points.fold<int>(0, (m, p) => p.value > m ? p.value : m);
    final total = points.fold<int>(0, (s, p) => s + p.value);
    return AppCard(
      semanticLabel: '$title chart, ${points.length} days, total ${format(total)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppText.title),
          Text('Total ${format(total)}', style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 180,
            child: points.isEmpty
                ? const Center(child: Text('No data yet', style: AppText.smallMuted))
                : ExcludeSemantics(
                    child: BarChart(
                      BarChartData(
                        maxY: maxY == 0 ? 1 : maxY * 1.15,
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          horizontalInterval: maxY == 0 ? 1 : maxY / 3,
                          getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.line, strokeWidth: 1),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 52,
                              interval: maxY == 0 ? 1 : maxY / 3,
                              getTitlesWidget: (v, meta) => Text(format(v.round()), style: AppText.caption),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 24,
                              getTitlesWidget: (v, meta) {
                                final i = v.toInt();
                                if (i < 0 || i >= points.length || i % 7 != 0) return const SizedBox.shrink();
                                return Text(DateFormat('d MMM', 'en_US').format(points[i].day.ist), style: AppText.caption);
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => AppColors.ink,
                            getTooltipItem: (g, _, r, _) => BarTooltipItem(
                              '${DateFormat('d MMM', 'en_US').format(points[g.x].day.ist)}\n${format(r.toY.round())}',
                              AppText.caption.copyWith(color: AppColors.onInk),
                            ),
                          ),
                        ),
                        barGroups: <BarChartGroupData>[
                          for (final (i, p) in points.indexed)
                            BarChartGroupData(
                              x: i,
                              barRods: <BarChartRodData>[
                                BarChartRodData(
                                  toY: p.value.toDouble(),
                                  color: color,
                                  width: 6,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
