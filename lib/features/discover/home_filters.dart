import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Lowest and highest price in paise. Null at either end means no limit.
typedef PriceRange = ({int? min, int? max});

const PriceRange anyPrice = (min: null, max: null);

/// "₹500 to ₹2,000", "Under ₹1,000", "₹500 and up" or "Any price".
String priceRangeText(PriceRange r) => switch (r) {
  (min: null, max: null) => 'Any price',
  (min: null, :final max?) => 'Under ${Money.format(max)}',
  (:final min?, max: null) => '${Money.format(min)} and up',
  (:final min?, :final max?) => '${Money.format(min)} to ${Money.format(max)}',
};

/// Two handles for the lowest and highest price. Null when closed.
Future<PriceRange?> showPriceSheet(BuildContext context, PriceRange initial) => BottomSheetX.show<PriceRange>(
  context,
  title: 'Price per person',
  overNav: true,
  builder: (_) => _PriceSheet(initial: initial),
);

class _PriceSheet extends StatefulWidget {
  const _PriceSheet({required this.initial});

  final PriceRange initial;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  /// In rupees. The far right means no upper limit.
  static const double _top = 5000;
  static const double _step = 100;

  late RangeValues _v = RangeValues(
    ((widget.initial.min ?? 0) / Money.paisePerRupee).clamp(0, _top),
    widget.initial.max == null ? _top : (widget.initial.max! / Money.paisePerRupee).clamp(0, _top),
  );

  PriceRange get _range => (min: _v.start <= 0 ? null : Money.rupees(_v.start.round()), max: _v.end >= _top ? null : Money.rupees(_v.end.round()));

  static String _say(double v) => v >= _top ? '${Money.format(Money.rupees(_top.round()))} or more' : Money.format(Money.rupees(v.round()));

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(priceRangeText(_range), style: AppText.h2, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        RangeSlider(
          values: _v,
          max: _top,
          divisions: _top ~/ _step,
          semanticFormatterCallback: _say,
          // The handles never meet, so the range is never empty.
          onChanged: (v) => v.end - v.start < _step ? null : setState(() => _v = v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(Money.format(0), style: AppText.smallMuted),
            Text('${Money.format(Money.rupees(_top.round()))}+', style: AppText.smallMuted),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton.secondary(label: 'Clear', onPressed: () => Navigator.of(context).pop(anyPrice)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(label: 'Show results', onPressed: () => Navigator.of(context).pop(_range)),
            ),
          ],
        ),
      ],
    ),
  );
}

/// A calendar of the days that can be booked. Tapping a day picks it; `date`
/// is null for "Any date". Null when closed.
Future<({DateTime? date})?> showDateSheet(BuildContext context, {required DateTime today, DateTime? selected}) {
  final first = DateUtils.dateOnly(today);
  final last = DateUtils.addDaysToDate(first, bookingWindowDays - 1);
  final initial = selected == null || selected.isBefore(first) || selected.isAfter(last) ? null : selected;
  return BottomSheetX.show<({DateTime? date})>(
    context,
    title: 'Pick a date',
    overNav: true,
    builder: (ctx) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CalendarDatePicker(
            initialDate: initial,
            currentDate: first,
            firstDate: first,
            lastDate: last,
            onDateChanged: (d) => Navigator.of(ctx).pop((date: d)),
          ),
          if (selected != null) AppButton.secondary(label: 'Any date', expand: false, onPressed: () => Navigator.of(ctx).pop((date: null))),
        ],
      ),
    ),
  );
}

/// How far ahead listings show their sessions.
const int bookingWindowDays = 60;
