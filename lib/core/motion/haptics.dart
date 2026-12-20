import 'dart:async';

import 'package:flutter/services.dart';

import 'motion_settings.dart';

typedef HapticCall = Future<void> Function();

class Haptics {
  Haptics(
      {this.enabledOverride,
      DateTime Function()? now,
      HapticCall? selection,
      HapticCall? light,
      HapticCall? medium,
      HapticCall? heavy})
      : _now = now ?? DateTime.now,
        _selection = selection ?? HapticFeedback.selectionClick,
        _light = light ?? HapticFeedback.lightImpact,
        _medium = medium ?? HapticFeedback.mediumImpact,
        _heavy = heavy ?? HapticFeedback.heavyImpact;

  static final Haptics instance = Haptics();

  bool? enabledOverride;
  final DateTime Function() _now;
  final HapticCall _selection;
  final HapticCall _light;
  final HapticCall _medium;
  final HapticCall _heavy;
  DateTime? _last;

  bool get enabled => enabledOverride ?? MotionSettings.instance.hapticsEnabled;
  set enabled(bool value) => enabledOverride = value;

  Future<void> _fire(HapticCall call) async {
    if (!enabled) return;
    final now = _now();
    if (_last != null && now.difference(_last!).inMilliseconds < 80) return;
    _last = now;
    await call();
  }

  Future<void> selectionClick() => _fire(_selection);
  Future<void> lightImpact() => _fire(_light);
  Future<void> mediumImpact() => _fire(_medium);
  Future<void> heavyImpact() => _fire(_heavy);

  Future<void> goldStamp() async {
    await heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await lightImpact();
  }

  Future<void> error() async {
    await lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await lightImpact();
  }
}
