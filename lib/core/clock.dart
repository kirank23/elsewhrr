import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Source of "now". Always use this instead of `DateTime.now()` so demo
/// time-travel moves holds, deals and countdowns consistently.
abstract class Clock {
  /// Current time in UTC.
  DateTime now();
}

/// Real wall clock plus an adjustable offset (demo time travel).
class DemoClock implements Clock {
  DemoClock({this.offset = Duration.zero, DateTime Function()? source})
      : _source = source ?? DateTime.now;

  /// How far the demo has travelled from real time.
  Duration offset;
  final DateTime Function() _source;

  @override
  DateTime now() => _source().toUtc().add(offset);

  void travel(Duration by) => offset += by;

  /// Moves the clock so that [now] returns [target].
  void setTo(DateTime target) => offset += target.toUtc().difference(now());

  void reset() => offset = Duration.zero;
}

/// A clock frozen at a fixed instant (tests).
class FixedClock implements Clock {
  FixedClock(DateTime at) : _at = at.toUtc();

  DateTime _at;

  @override
  DateTime now() => _at;

  void advance(Duration d) => _at = _at.add(d);
}

/// The app-wide clock. Overridden in tests with [FixedClock].
final clockProvider = Provider<Clock>((ref) => DemoClock());
