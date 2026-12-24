import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

enum DateSpan {
  any('Any date'),
  today('Today'),
  next7('Next 7 days'),
  last30('Last 30 days'),
  month('Month'),
  year('Year'),
  custom('Pick dates');

  const DateSpan(this.label);

  final String label;
}

/// A span of whole days in India, both ends included. Only the calendar date
/// of [from] and [to] counts.
class DateFilter {
  const DateFilter._(this.span, this.from, this.to);

  static const DateFilter any = DateFilter._(DateSpan.any, null, null);

  factory DateFilter.of(DateSpan span, DateTime now) {
    final t = now.istDate;
    return switch (span) {
      DateSpan.any || DateSpan.custom => any,
      DateSpan.today => DateFilter._(span, t, t),
      DateSpan.next7 => DateFilter._(span, t, DateTime.utc(t.year, t.month, t.day + 6)),
      DateSpan.last30 => DateFilter._(span, DateTime.utc(t.year, t.month, t.day - 29), t),
      DateSpan.month => DateFilter._month(t.year, t.month),
      DateSpan.year => DateFilter._year(t.year),
    };
  }

  factory DateFilter._month(int y, int m) => DateFilter._(DateSpan.month, DateTime.utc(y, m), DateTime.utc(y, m + 1, 0));
  factory DateFilter._year(int y) => DateFilter._(DateSpan.year, DateTime.utc(y), DateTime.utc(y, 12, 31));

  final DateSpan span;
  final DateTime? from;
  final DateTime? to;

  /// The month or year before (-1) or after (1).
  DateFilter step(int by) => span == DateSpan.year ? DateFilter._year(from!.year + by) : DateFilter._month(from!.year, from!.month + by);

  /// Whether an instant falls inside, by its day in India.
  bool has(DateTime at) => from == null || (!at.istDate.isBefore(from!) && !at.istDate.isAfter(to!));

  /// "Dec 2025", "2025", "3 Dec – 9 Dec 2025", or the quick filter's name.
  String get label {
    String f(String pattern, DateTime d) => DateFormat(pattern, 'en_US').format(d);
    return switch (span) {
      DateSpan.month => f('MMM y', from!),
      DateSpan.year => f('y', from!),
      DateSpan.custom => '${f(from!.year == to!.year ? 'd MMM' : 'd MMM y', from!)} – ${f('d MMM y', to!)}',
      _ => span.label,
    };
  }

  @override
  bool operator ==(Object other) => other is DateFilter && other.span == span && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(span, from, to);
}

/// The date chips every admin list shares. Month and Year get arrows once
/// chosen, for stepping back and forward.
class AdminDateChips extends ConsumerWidget {
  const AdminDateChips({super.key, required this.value, required this.onChanged, this.spans = DateSpan.values, this.wrap = false, this.future = true});

  final DateFilter value;
  final ValueChanged<DateFilter> onChanged;
  final List<DateSpan> spans;

  /// Breaks onto more lines inside a padded page, instead of scrolling.
  final bool wrap;

  /// Off where nothing can be dated later than today.
  final bool future;

  Future<void> _pick(BuildContext context, DateTime now, DateSpan span) async {
    if (span != DateSpan.custom) return onChanged(DateFilter.of(span, now));
    final t = now.istDate;
    final today = DateTime(t.year, t.month, t.day);
    final last = future ? DateTime(t.year + 2, 12, 31) : today;
    DateTime local(DateTime d) => DateTime(d.year, d.month, d.day);
    final from = value.from, to = value.to;
    final fits = from != null && to != null && !local(from).isAfter(last);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: last,
      currentDate: today,
      initialDateRange: fits ? DateTimeRange(start: local(from), end: local(to).isAfter(last) ? last : local(to)) : null,
    );
    if (range == null) return;
    DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    onChanged(DateFilter._(DateSpan.custom, utc(range.start), utc(range.end)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider).now();
    final steps = value.span == DateSpan.month || value.span == DateSpan.year;
    final what = value.span == DateSpan.year ? 'year' : 'month';
    final canGoOn = steps && (future || !value.step(1).from!.isAfter(now.istDate));
    final chips = <Widget>[
      for (final s in spans) ...<Widget>[
        if (steps && value.span == s) AppIconButton(icon: Icons.chevron_left_rounded, label: 'Earlier $what', onPressed: () => onChanged(value.step(-1))),
        AppChip(
          label: value.span == s ? value.label : s.label,
          icon: s == DateSpan.custom ? Icons.event_rounded : null,
          selected: value.span == s,
          onTap: () => _pick(context, now, s),
        ),
        if (steps && value.span == s)
          AppIconButton(icon: Icons.chevron_right_rounded, label: 'Later $what', onPressed: canGoOn ? () => onChanged(value.step(1)) : null),
      ],
    ];
    return wrap
        ? Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, crossAxisAlignment: WrapCrossAlignment.center, children: chips)
        : ChipRow(children: chips);
  }
}
