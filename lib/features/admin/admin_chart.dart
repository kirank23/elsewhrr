import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// One figure over time, a bar a day or a month. Hold a bar for its number.
class AdminChartCard extends StatelessWidget {
  const AdminChartCard({super.key, required this.title, required this.points, required this.byMonth, required this.format, required this.color});

  final String title;
  final List<KpiPoint> points;
  final bool byMonth;

  /// Points hold calendar days, so no time zone comes into it.
  String _date(DateTime d) => DateFormat(byMonth ? 'MMM y' : 'd MMM', 'en_US').format(d);
  final String Function(int) format;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxY = points.fold<int>(0, (m, p) => p.value > m ? p.value : m);
    final total = points.fold<int>(0, (s, p) => s + p.value);
    // About five labels, whatever the span.
    final every = byMonth ? (points.length / 12).ceil() : math.max(1, (points.length / (MediaQuery.textScalerOf(context).scale(1) > 1.15 ? 4 : 5)).ceil());
    return AppCard(
      semanticLabel: '$title chart, ${points.length} ${byMonth ? 'months' : 'days'}, total ${format(total)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppText.title),
          Text('Total ${format(total)}', style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 180,
            child: total == 0
                ? const Center(child: Text('Nothing in these dates', style: AppText.smallMuted))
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
                              // The very top would sit on the line below it.
                              maxIncluded: false,
                              getTitlesWidget: (v, meta) => FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(format(v.round()), style: AppText.caption),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 24,
                              getTitlesWidget: (v, meta) {
                                final i = v.toInt();
                                if (i < 0 || i >= points.length || i % every != 0) return const SizedBox.shrink();
                                return Text(byMonth ? DateFormat('MMM', 'en_US').format(points[i].day) : _date(points[i].day), style: AppText.caption);
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => AppColors.ink,
                            getTooltipItem: (g, _, r, _) =>
                                BarTooltipItem('${_date(points[g.x].day)}\n${format(r.toY.round())}', AppText.caption.copyWith(color: AppColors.onInk)),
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
                                  width: points.length > 31 ? 3 : (byMonth ? 14 : 6),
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
