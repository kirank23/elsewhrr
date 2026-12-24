import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Source of "now". Always use this instead of `DateTime.now()` so demo
/// time-travel moves holds, deals and countdowns consistently.
abstract class Clock {
  /// Current time in UTC.
  DateTime now();
}

/// A clock the demo can move (Demo controls → Time travel).
abstract interface class TimeTravel {
  /// How far the clock has travelled from its base time.
  Duration get offset;
  void travel(Duration by);

  /// Moves the clock so that `now()` returns [target].
  void setTo(DateTime target);
  void reset();
}

/// Real wall clock plus an adjustable offset (demo time travel).
class DemoClock implements Clock, TimeTravel {
  DemoClock({this.offset = Duration.zero, DateTime Function()? source}) : _source = source ?? DateTime.now;

  @override
  Duration offset;
  final DateTime Function() _source;

  @override
  DateTime now() => _source().toUtc().add(offset);

  @override
  void travel(Duration by) => offset += by;

  @override
  void setTo(DateTime target) => offset += target.toUtc().difference(now());

  @override
  void reset() => offset = Duration.zero;
}

/// A clock frozen at a fixed instant (tests). Time travel moves it too.
class FixedClock implements Clock, TimeTravel {
  FixedClock(DateTime at) : _base = at.toUtc();

  final DateTime _base;

  @override
  Duration offset = Duration.zero;

  @override
  DateTime now() => _base.add(offset);

  void advance(Duration d) => offset += d;

  @override
  void travel(Duration by) => offset += by;

  @override
  void setTo(DateTime target) => offset = target.toUtc().difference(_base);

  @override
  void reset() => offset = Duration.zero;
}

/// The app-wide clock. Overridden in tests with [FixedClock].
final clockProvider = Provider<Clock>((ref) => DemoClock());
