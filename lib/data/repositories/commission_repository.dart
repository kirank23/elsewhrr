import '../../core/result.dart';
import '../../domain/commission/commission_resolver.dart';
import '../enums/enums.dart';
import '../models/models.dart';

/// Host-facing commission view.
class HostCommissionVm {
  const HostCommissionVm({
    required this.current,
    required this.scheduled,
    required this.gatewayFeesPaidBy,
    required this.history,
    required this.exampleBasePaise,
    required this.exampleCommissionPaise,
    this.exampleScheduledCommissionPaise,
    required this.isStarHost,
    required this.starRateBps,
    this.notice,
  });

  final ResolvedCommission current;

  /// The rule that will apply after a scheduled change (if any).
  final ResolvedCommission? scheduled;
  final String gatewayFeesPaidBy;
  final List<CommissionRule> history;
  final int exampleBasePaise;

  /// Commission on [exampleBasePaise] at the current rate (and at the
  /// scheduled rate), computed server-side so widgets never run pricing rules.
  final int exampleCommissionPaise;
  final int? exampleScheduledCommissionPaise;
  final bool isStarHost;
  final int starRateBps;
  final CommissionNotice? notice;
}

/// "Check a booking" calculator result.
class BookingCommissionCheck {
  const BookingCommissionCheck({required this.booking, required this.rule, required this.experienceTitle, required this.hostName});

  final Booking booking;
  final CommissionRule rule;
  final String experienceTitle;
  final String hostName;
}

abstract interface class CommissionRepository {
  Stream<List<CommissionRule>> watchRules();
  Future<AppResult<HostCommissionVm>> forMyHost();

  /// Creates a new version row (never edits old rows). Enforces notice period.
  Future<AppResult<CommissionRule>> scheduleChange({
    required CommissionScope scope,
    String? categoryId,
    String? hostId,
    required int rateBps,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
    required String reason,
  });
  Future<AppResult<void>> cancelScheduled(String ruleId);
  Future<AppResult<BookingCommissionCheck>> checkBooking(String code);
  Stream<List<CommissionNotice>> watchNotices();
}
