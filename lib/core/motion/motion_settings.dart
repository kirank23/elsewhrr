import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MotionSettings extends ChangeNotifier {
  MotionSettings._();
  static final MotionSettings instance = MotionSettings._();

  bool hapticsEnabled = true;
  bool reduceMotion = false;

  void setHaptics(bool value) {
    if (hapticsEnabled == value) return;
    hapticsEnabled = value;
    notifyListeners();
  }

  void setReduceMotion(bool value) {
    if (reduceMotion == value) return;
    reduceMotion = value;
    notifyListeners();
  }
}

class MotionSettingsState {
  const MotionSettingsState(
      {required this.hapticsEnabled, required this.reduceMotion});

  final bool hapticsEnabled;
  final bool reduceMotion;
}

class MotionSettingsNotifier extends Notifier<MotionSettingsState> {
  @override
  MotionSettingsState build() => MotionSettingsState(
        hapticsEnabled: MotionSettings.instance.hapticsEnabled,
        reduceMotion: MotionSettings.instance.reduceMotion,
      );

  void setHaptics(bool value) {
    MotionSettings.instance.setHaptics(value);
    state = MotionSettingsState(
        hapticsEnabled: value, reduceMotion: state.reduceMotion);
  }

  void setReduceMotion(bool value) {
    MotionSettings.instance.setReduceMotion(value);
    state = MotionSettingsState(
        hapticsEnabled: state.hapticsEnabled, reduceMotion: value);
  }
}

final motionSettingsProvider =
    NotifierProvider<MotionSettingsNotifier, MotionSettingsState>(
        MotionSettingsNotifier.new);
