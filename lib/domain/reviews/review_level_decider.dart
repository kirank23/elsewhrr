import '../../core/money.dart';
import '../../data/enums/enums.dart';

/// Kind of listing change.
enum ChangeKind {
  isNew('new'),
  bigEdit('big_edit'),
  smallEdit('small_edit');

  const ChangeKind(this.dbValue);
  final String dbValue;

  static ChangeKind fromDb(String v) => ChangeKind.values.firstWhere((k) => k.dbValue == v, orElse: () => ChangeKind.smallEdit);
}

class ReviewDecision {
  const ReviewDecision({required this.level, required this.liveImmediately, required this.keepsOldVersionLive, required this.etaLabel});

  final ReviewLevel level;

  /// `auto` (and spot_check) changes go live instantly.
  final bool liveImmediately;

  /// Big edits keep the old version live until approved.
  final bool keepsOldVersionLive;

  /// "In review · usually under 12 hours"
  final String etaLabel;
}

/// A rule-based AI pre-check flag. AI only flags; it never approves.
class AiFlag {
  const AiFlag(this.code, this.label, this.severity);

  final String code;
  final String label;

  /// `warn` or `info`.
  final String severity;

  Map<String, dynamic> toJson() => <String, dynamic>{'code': code, 'label': label, 'severity': severity};
}

/// Listing review levels (BUILD_PROMPT §10 "Listing review levels").
abstract final class ReviewLevelDecider {
  /// Snapshot keys whose change makes a big edit.
  static const Set<String> bigEditFields = <String>{
    'meeting_point_name',
    'meeting_lat',
    'meeting_lng',
    'neighbourhood_id',
    'city_id',
    'category_id',
    'duration_minutes',
    'difficulty',
    'min_age',
    'safety_notes',
    'solo_safety_notes',
    'rain_plan',
  };

  static const List<String> safetyWords = <String>['river crossing', 'cliff', 'night trek', 'alcohol', 'swimming'];

  /// Classifies an edit by comparing snapshots (snake_case keys).
  static ChangeKind classify(Map<String, dynamic>? before, Map<String, dynamic> after) {
    if (before == null) return ChangeKind.isNew;
    for (final f in bigEditFields) {
      if ('${before[f]}' != '${after[f]}') return ChangeKind.bigEdit;
    }
    // Safety text changes: safety words added or removed in the description.
    final b = '${before['description']}'.toLowerCase();
    final a = '${after['description']}'.toLowerCase();
    for (final w in safetyWords) {
      if (b.contains(w) != a.contains(w)) return ChangeKind.bigEdit;
    }
    return ChangeKind.smallEdit;
  }

  /// [sampleCounter] is the Star Host's running count of auto-reviewed
  /// changes; every 5th is sampled to spot_check.
  static ReviewDecision decide({required ChangeKind kind, required bool hostHasApprovedListing, required bool isStarHost, required int sampleCounter}) {
    if (!hostHasApprovedListing) {
      return const ReviewDecision(
        level: ReviewLevel.full,
        liveImmediately: false,
        keepsOldVersionLive: false,
        etaLabel: 'In review · 2–5 days, includes a trial visit',
      );
    }
    if (isStarHost) {
      final sampled = sampleCounter % 5 == 4;
      return ReviewDecision(
        level: sampled ? ReviewLevel.spotCheck : ReviewLevel.auto,
        liveImmediately: true,
        keepsOldVersionLive: false,
        etaLabel: sampled ? 'Live · picked for a quick spot check' : 'Live · Star Host changes go live instantly',
      );
    }
    switch (kind) {
      case ChangeKind.isNew:
        return const ReviewDecision(
          level: ReviewLevel.quick,
          liveImmediately: false,
          keepsOldVersionLive: false,
          etaLabel: 'In review · usually under 12 hours',
        );
      case ChangeKind.bigEdit:
        return const ReviewDecision(
          level: ReviewLevel.quick,
          liveImmediately: false,
          keepsOldVersionLive: true,
          etaLabel: 'In review · usually under 12 hours. Your current version stays live.',
        );
      case ChangeKind.smallEdit:
        return const ReviewDecision(
          level: ReviewLevel.auto,
          liveImmediately: true,
          keepsOldVersionLive: false,
          etaLabel: 'Live · small edits go live instantly',
        );
    }
  }

  /// Mock AI pre-check: flags only.
  static List<AiFlag> preCheck({
    required List<String> whatToBring,
    required int? cancellationHours,
    required String meetingPointName,
    required Paise pricePaise,
    required Paise? medianPricePaise,
    required String text,
  }) {
    final flags = <AiFlag>[];
    if (whatToBring.where((w) => w.trim().isNotEmpty).isEmpty) {
      flags.add(const AiFlag('missing_what_to_bring', 'Add what guests should bring', 'warn'));
    }
    if (cancellationHours == null || cancellationHours <= 0) {
      flags.add(const AiFlag('missing_cancellation_policy', 'Add a cancellation policy', 'warn'));
    }
    if (meetingPointName.trim().isEmpty) {
      flags.add(const AiFlag('missing_meeting_point', 'Add a clear meeting point', 'warn'));
    }
    if (medianPricePaise != null && medianPricePaise > 0) {
      final diffPct = ((pricePaise - medianPricePaise) * 100) / medianPricePaise;
      if (diffPct > 35) {
        flags.add(AiFlag('price_high', 'Price is ${diffPct.round()}% above similar experiences in this city', 'warn'));
      } else if (diffPct < -35) {
        flags.add(AiFlag('price_low', 'Price is ${(-diffPct).round()}% below similar experiences in this city', 'info'));
      }
    }
    final lower = text.toLowerCase();
    for (final w in safetyWords) {
      if (lower.contains(w)) {
        flags.add(AiFlag('safety_${w.replaceAll(' ', '_')}', 'Mentions "$w": check safety briefing and gear', 'warn'));
      }
    }
    return flags;
  }
}
