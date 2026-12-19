import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// The app's two small sounds. Silent until [output] is set in `main`, so
/// tests make no noise.
abstract final class Sounds {
  static const String bell = 'sounds/bell.wav';
  static const String heart = 'sounds/heart.wav';

  static void Function(String asset)? output;

  static void play(String asset) => output?.call(asset);
}

/// Plays through the phone's speaker. Keeps quiet when the phone is on silent,
/// and never pauses someone's music.
class DeviceSounds {
  final Map<String, AudioPlayer> _players = <String, AudioPlayer>{};

  static final AudioContext _quiet = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient, options: const <AVAudioSessionOptions>{}),
  );

  void call(String asset) => unawaited(_play(asset));

  Future<void> _play(String asset) async {
    try {
      final player = _players[asset] ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource(asset), ctx: _quiet, mode: PlayerMode.lowLatency);
    } on Object {
      // A missing sound must never get in the way of a tap.
    }
  }
}
