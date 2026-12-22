import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the phone is on any network, now and each time that changes.
///
/// A network that is up but doesn't work still counts as online here; requests
/// that fail on it say so themselves (`AppFailure.offline`).
Stream<bool> deviceOnline({Connectivity? connectivity, Duration settle = const Duration(seconds: 2)}) async* {
  final c = connectivity ?? Connectivity();
  bool on(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);
  try {
    yield on(await c.checkConnectivity());
    yield* c.onConnectivityChanged.asyncMap((r) async {
      if (on(r)) return true;
      // Moving from Wi-Fi to mobile data passes through "none" for a moment.
      await Future<void>.delayed(settle);
      return on(await c.checkConnectivity());
    }).distinct();
  } on Object {
    // Can't tell on this device: never claim it's offline.
    yield true;
  }
}
