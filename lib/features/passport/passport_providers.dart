import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/result.dart';
import '../../data/providers.dart' hide CheckInResult;
import '../common/fetch.dart';
import '../common/gamification_providers.dart' show flagsProvider;
import 'data/device_check_in.dart';
import 'domain/area_progress.dart';
import 'domain/area_quest.dart';
import 'domain/check_in.dart';
import 'domain/city_map.dart';

/// The city whose map Passport opens on. Adding a city needs its map file and
/// its areas, not new code.
/// The city shown on the Passport dashboard. It is a state provider so new
/// live cities can be selected without changing the map screen.
final passportCityProvider = NotifierProvider<PassportCity, String>(
  PassportCity.new,
);

class PassportCity extends Notifier<String> {
  @override
  String build() => 'mumbai';

  void set(String cityId) => state = cityId;
}

/// Goes up whenever progress, areas or the signed-in person change.
final _revisionProvider = StreamProvider<int>((ref) {
  var n = 0;
  return ref.watch(passportRepositoryProvider).changes.map((_) => ++n);
});

Future<T> _cached<T>(Ref ref, String key, Future<T> Function() call) {
  ref.watch(_revisionProvider);
  return fetchCached<T>(ref, 'passport:$key', () async {
    try {
      return AppResult<T>.ok(await call());
    } on AppFailure catch (f) {
      return AppResult<T>.err(f);
    }
  });
}

final cityMapProvider = FutureProvider.family<CityMap, String>((ref, cityId) {
  // An admin can add areas.
  ref.watch(_revisionProvider);
  return ref.watch(passportRepositoryProvider).cityMap(cityId);
});

final cityPassportProvider = FutureProvider.autoDispose
    .family<CityPassport, String>(
      (ref, cityId) => _cached(
        ref,
        'city:$cityId',
        () => ref.read(passportRepositoryProvider).cityPassport(cityId),
      ),
    );

final areaDetailProvider = FutureProvider.autoDispose
    .family<AreaDetail, String>(
      (ref, areaId) => _cached(
        ref,
        'area:$areaId',
        () => ref.read(passportRepositoryProvider).area(areaId),
      ),
    );

final stampsProvider = FutureProvider<List<AreaStamp>>(
  (ref) => _cached(
    ref,
    'stamps',
    () => ref.read(passportRepositoryProvider).stamps(),
  ),
);

final passportRemindersProvider = FutureProvider.autoDispose<Set<String>>(
  (ref) => _cached(
    ref,
    'reminders',
    () => ref.read(passportRepositoryProvider).reminders(),
  ),
);

final cityVoteProvider = FutureProvider.autoDispose<String?>(
  (ref) => _cached(
    ref,
    'vote',
    () => ref.read(passportRepositoryProvider).cityVote(),
  ),
);

/// The `Mumbai | India` switch. Off until a second city opens.
final indiaViewProvider = Provider<bool>(
  (ref) => ref.watch(flagsProvider).value?['passport_india_view'] ?? false,
);

/// Demo controls: act as if the phone is at the quest, with a sample photo.
final demoAtSpotProvider = NotifierProvider<DemoAtSpot, bool>(DemoAtSpot.new);

class DemoAtSpot extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool on) => state = on;
}

/// The phone's location and camera, as check-in uses them.
final checkInDeviceProvider = Provider<CheckInDevice>(
  (ref) => ref.watch(demoAtSpotProvider)
      ? const DemoCheckInDevice()
      : const PhoneCheckInDevice(),
);

/// Check-ins made offline. They are kept in memory only, because each one
/// holds a position and that is never written to the phone.
final checkInQueueProvider =
    NotifierProvider<CheckInQueue, List<(AreaQuest, CheckInRequest)>>(
      CheckInQueue.new,
    );

class CheckInQueue extends Notifier<List<(AreaQuest, CheckInRequest)>> {
  Timer? _timer;
  bool _sending = false;

  @override
  List<(AreaQuest, CheckInRequest)> build() {
    // A queued check-in belongs to the person who made it.
    ref.watch(sessionProvider.select((s) => s.value?.userId));
    ref
      ..onDispose(() => _timer?.cancel())
      ..listen(isOfflineProvider, (_, offline) {
        if (!offline) unawaited(retry());
      });
    return const <(AreaQuest, CheckInRequest)>[];
  }

  void add(AreaQuest quest, CheckInRequest request) {
    state = <(AreaQuest, CheckInRequest)>[
      ...state.where((x) => x.$1.id != quest.id),
      (quest, request),
    ];
    _timer ??= Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(retry()),
    );
  }

  /// Sends what is waiting. Still offline: try again later.
  Future<void> retry() async {
    if (_sending) return;
    _sending = true;
    try {
      for (final item in state.toList()) {
        try {
          final r = await ref.read(passportRepositoryProvider).checkIn(item.$2);
          if (!ref.mounted) return;
          ref.read(checkInNewsProvider.notifier).tell(item.$1, r);
        } on AppFailure catch (f) {
          if (!ref.mounted || f.isOffline || f.kind == FailureKind.network)
            return;
          ref.read(checkInNewsProvider.notifier).failed(item.$1, f.message);
        }
        state = state.where((x) => x.$1.id != item.$1.id).toList();
      }
    } finally {
      _sending = false;
      if (ref.mounted && state.isEmpty) {
        _timer?.cancel();
        _timer = null;
      }
    }
  }
}

/// What to say after a check-in. A gold stamp has its own screen instead.
final checkInNewsProvider = NotifierProvider<CheckInNews, CheckInNote?>(
  CheckInNews.new,
);

class CheckInNote {
  const CheckInNote(this.quest, {this.result, this.error});

  final AreaQuest quest;
  final CheckInResult? result;
  final String? error;
}

class CheckInNews extends Notifier<CheckInNote?> {
  @override
  CheckInNote? build() => null;

  void tell(AreaQuest quest, CheckInResult result) =>
      state = CheckInNote(quest, result: result);
  void failed(AreaQuest quest, String message) =>
      state = CheckInNote(quest, error: message);
}

/// What is chosen on the map. Other screens set it before opening Passport.
final passportPickProvider =
    NotifierProvider<PassportPick, ({String? areaId, String? questId})>(
      PassportPick.new,
    );

class PassportPick extends Notifier<({String? areaId, String? questId})> {
  @override
  ({String? areaId, String? questId}) build() => (areaId: null, questId: null);

  void area(String id) => state = (areaId: id, questId: null);
  void quest(AreaQuest q) => state = (areaId: q.areaId, questId: q.id);
  void clear() => state = (areaId: null, questId: null);
}
