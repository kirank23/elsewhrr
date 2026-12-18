import '../../core/result.dart';

enum LatencyMode { off, normal, slow }

/// Demo fault settings (Demo controls → fault injector).
class FaultSettings {
  const FaultSettings({this.latency = LatencyMode.normal, this.failNext = false, this.offline = false, this.forceUpdate = false, this.maintenance = false});

  final LatencyMode latency;
  final bool failNext;
  final bool offline;
  final bool forceUpdate;
  final bool maintenance;

  FaultSettings copyWith({LatencyMode? latency, bool? failNext, bool? offline, bool? forceUpdate, bool? maintenance}) => FaultSettings(
    latency: latency ?? this.latency,
    failNext: failNext ?? this.failNext,
    offline: offline ?? this.offline,
    forceUpdate: forceUpdate ?? this.forceUpdate,
    maintenance: maintenance ?? this.maintenance,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'latency': latency.name,
    'fail_next': failNext,
    'offline': offline,
    'force_update': forceUpdate,
    'maintenance': maintenance,
  };

  factory FaultSettings.fromJson(Map<String, dynamic> j) => FaultSettings(
    latency: LatencyMode.values.firstWhere((l) => l.name == j['latency'], orElse: () => LatencyMode.normal),
    failNext: j['fail_next'] == true,
    offline: j['offline'] == true,
    forceUpdate: j['force_update'] == true,
    maintenance: j['maintenance'] == true,
  );
}

/// A demo account shown in "Switch user".
class DemoAccount {
  const DemoAccount({required this.userId, required this.name, required this.role, required this.phone});

  final String userId;
  final String name;
  final String role;
  final String phone;
}

/// Events the demo can trigger (BUILD_PROMPT §6 Demo controls).
enum DemoEvent { friendPays, allFriendsPay, splitHoldExpires, hostChecksInRohan, hostCancelsSession, newDealOnWishlist, listingApproved, supportReply }

/// Demo-only controls. In production this binding is removed.
abstract interface class DemoRepository {
  Stream<FaultSettings> watchFaults();
  FaultSettings get faults;
  Future<void> setFaults(FaultSettings settings);

  List<DemoAccount> get accounts;

  /// How far the demo clock has travelled.
  Duration get clockOffset;
  Future<void> travel(Duration by);

  /// Moves the clock to 5:45 am IST on the day of the user's next booking.
  Future<AppResult<DateTime>> travelToNextExperienceMorning();
  Future<void> resetClock();

  /// Turns a feature flag on or off (an admin control in the real app).
  Future<void> setFlag(String key, bool on);

  /// Fires a scripted event; returns a short human summary.
  Future<AppResult<String>> trigger(DemoEvent event);

  /// Wipes the mock DB file and re-seeds.
  Future<void> resetData();
}
