import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';

/// Rebuilds every second with the time left until [until], as "14:52".
class HoldClock extends ConsumerStatefulWidget {
  const HoldClock({super.key, required this.until, required this.builder});

  final DateTime until;
  final Widget Function(BuildContext context, String left) builder;

  @override
  ConsumerState<HoldClock> createState() => _HoldClockState();
}

class _HoldClockState extends ConsumerState<HoldClock> {
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, formatClock(widget.until.difference(ref.read(clockProvider).now())));
}
