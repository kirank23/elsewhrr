import '../models/models.dart';

class CreditSummary {
  const CreditSummary({required this.balancePaise, required this.expiringSoonPaise, this.nextExpiry, required this.ledger});

  final int balancePaise;
  final int expiringSoonPaise;
  final DateTime? nextExpiry;

  /// Newest first.
  final List<CreditLedger> ledger;
}

abstract interface class CreditRepository {
  Stream<CreditSummary> watchSummary();
}
