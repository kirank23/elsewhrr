import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'area_progress.dart';
import 'area_quest.dart';

/// One check-in at a self-guided quest. The position is sent once and is never
/// saved, on the phone or on the server.
@immutable
class CheckInRequest {
  const CheckInRequest({
    required this.questId,
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.isMocked,
    this.photoPath,
    this.photoPublic = false,
    this.peopleConsent = false,
  });

  final String questId;
  final double lat;
  final double lng;
  final double accuracyM;
  final bool isMocked;
  final String? photoPath;
  final bool photoPublic;
  final bool peopleConsent;
}

enum CheckInOutcome { ok, tooFar, lowAccuracy, mocked, outOfSeason, alreadyDone }

@immutable
class CheckInResult {
  const CheckInResult(this.outcome, {this.distanceM, this.completed, this.tier, this.tierUp = false});

  final CheckInOutcome outcome;
  final double? distanceM;
  final int? completed;
  final Tier? tier;

  /// This check-in earned a new stamp.
  final bool tierUp;

  bool get ok => outcome == CheckInOutcome.ok;
}

/// The rules the server applies. The app runs the same ones first, so nobody
/// takes a photo that can't count.
abstract final class CheckInRules {
  static const double maxAccuracyM = 100;

  static CheckInResult evaluate(AreaQuest quest, CheckInRequest r, DateTime istNow) {
    if (quest.done) return const CheckInResult(CheckInOutcome.alreadyDone);
    if (!quest.inSeason(istNow)) return const CheckInResult(CheckInOutcome.outOfSeason);
    if (r.isMocked) return const CheckInResult(CheckInOutcome.mocked);
    if (!r.accuracyM.isFinite || r.accuracyM < 0 || r.accuracyM > maxAccuracyM) return const CheckInResult(CheckInOutcome.lowAccuracy);
    final place = quest.place;
    if (place == null) return const CheckInResult(CheckInOutcome.tooFar);
    final d = distanceM(place.lat, place.lng, r.lat, r.lng);
    return CheckInResult(d <= place.radiusM ? CheckInOutcome.ok : CheckInOutcome.tooFar, distanceM: d);
  }

  static double distanceM(double lat1, double lng1, double lat2, double lng2) {
    double rad(double d) => d * math.pi / 180;
    final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
    return 2 * 6371000 * math.asin(math.sqrt(a.toDouble().clamp(0, 1)));
  }
}
