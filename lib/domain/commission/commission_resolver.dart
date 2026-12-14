import '../../data/enums/enums.dart';
import '../../data/models/commission_rules.dart';

/// The commission rate that applies to a booking, and the rule row it came from.
class ResolvedCommission {
  const ResolvedCommission({required this.rateBps, required this.scope, required this.ruleId, required this.rule});

  final int rateBps;
  final CommissionScope scope;
  final String ruleId;
  final CommissionRule rule;
}

/// Picks the commission rule (BUILD_PROMPT §10 "Commission resolver").
/// Priority: active special host rule → star_host (if Star Host) → category
/// → default. For deal-priced slots, a deal rule (if set) replaces the result.
abstract final class CommissionResolver {
  static bool isEffective(CommissionRule r, DateTime at) =>
      !at.isBefore(r.effectiveFrom) && (r.effectiveTo == null || at.isBefore(r.effectiveTo!));

  /// Latest effective version for a scope/target at [at].
  static CommissionRule? _pick(Iterable<CommissionRule> rules, DateTime at, bool Function(CommissionRule r) where) {
    CommissionRule? best;
    for (final r in rules) {
      if (!where(r) || !isEffective(r, at)) continue;
      if (best == null ||
          r.effectiveFrom.isAfter(best.effectiveFrom) ||
          (r.effectiveFrom == best.effectiveFrom && r.version > best.version)) {
        best = r;
      }
    }
    return best;
  }

  static ResolvedCommission? resolve({
    required Iterable<CommissionRule> rules,
    required String hostId,
    required bool isStarHost,
    required String categoryId,
    required bool isDeal,
    required DateTime at,
  }) {
    final host = _pick(rules, at, (r) => r.scope == CommissionScope.host && r.hostId == hostId);
    final star = isStarHost ? _pick(rules, at, (r) => r.scope == CommissionScope.starHost) : null;
    final category = _pick(rules, at, (r) => r.scope == CommissionScope.category && r.categoryId == categoryId);
    final standard = _pick(rules, at, (r) => r.scope == CommissionScope.standard);
    var chosen = host ?? star ?? category ?? standard;
    if (isDeal) {
      final deal = _pick(rules, at, (r) => r.scope == CommissionScope.deal);
      if (deal != null) chosen = deal;
    }
    if (chosen == null) return null;
    return ResolvedCommission(rateBps: chosen.rateBps, scope: chosen.scope, ruleId: chosen.id, rule: chosen);
  }

  /// Rate increases must start no sooner than [noticeDays] from [now].
  static String? validateChange({
    required int oldRateBps,
    required int newRateBps,
    required DateTime effectiveFrom,
    required DateTime now,
    required int noticeDays,
  }) {
    if (newRateBps < 0 || newRateBps > 5000) return 'Rate must be between 0% and 50%.';
    if (effectiveFrom.isBefore(now.subtract(const Duration(minutes: 1)))) {
      return 'The start date can’t be in the past.';
    }
    if (newRateBps > oldRateBps && effectiveFrom.isBefore(now.add(Duration(days: noticeDays)))) {
      return 'Increases need $noticeDays days’ notice to hosts.';
    }
    return null;
  }
}
