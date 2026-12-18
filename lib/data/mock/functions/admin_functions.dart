import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../../domain/broadcast/weekend_drop_rules.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'function_base.dart';

/// `send-weekend-drop`: deal alerts for people who asked for them.
class WeekendDropFn extends MockFunction {
  WeekendDropFn(super.backend);

  @override
  String get name => 'send-weekend-drop';

  /// Who a drop goes to right now: people in the city who turned deal alerts
  /// on, match the interests (if any), haven't booked lately (if asked) and
  /// haven't had a deal alert today.
  List<String> audience({required String cityId, List<String> categoryIds = const <String>[], bool skipRecentBookers = false}) {
    final today = now.ist;
    final dayStart = fromIst(today.year, today.month, today.day);
    final perDay = backend.configInt('deal_alerts_per_day', 1);
    final recent = now.subtract(WeekendDropRules.recentBooking);
    return <String>[
      for (final p in db.profiles.all)
        if (p.homeCityId == cityId &&
            !p.isDeleted &&
            p.fullName.isNotEmpty &&
            db.notificationPreferences.get(p.id)?.deals == true &&
            (categoryIds.isEmpty || p.interests.any(categoryIds.contains)) &&
            (!skipRecentBookers || !db.bookings.where((b) => b.userId == p.id).any((b) => b.createdAt.isAfter(recent))) &&
            db.notifications.where((n) => n.userId == p.id && n.type == NotificationType.deal && !n.createdAt.isBefore(dayStart)).length < perDay)
          p.id,
    ];
  }

  /// Sends one drop now. Returns how many people got it.
  int send(WeekendDrop d) {
    if (WeekendDropRules.isQuiet(now)) throw const AppFailure.validation('Marketing messages can’t go out between 9 pm and 9 am.');
    final to = audience(cityId: d.cityId, categoryIds: d.categoryIds, skipRecentBookers: d.skipRecentBookers);
    for (final id in to) {
      notify(id, NotificationType.deal, d.title, d.body, d.deepLink);
    }
    db.weekendDrops.put(d.copyWith(sentAt: now, recipients: to.length));
    return to.length;
  }

  /// Background job: sends drops that are due. A drop that falls due in
  /// quiet hours waits for 9 am.
  void tick() {
    if (WeekendDropRules.isQuiet(now)) return;
    for (final d in db.weekendDrops.where((d) => d.sentAt == null && !d.sendAt.isAfter(now))) {
      send(d);
    }
  }
}

/// `resolve-payment-issue`: what finance does about an exception Razorpay
/// couldn't settle by itself. Every action is audited.
class PaymentIssueFn extends MockFunction {
  PaymentIssueFn(super.backend);

  @override
  String get name => 'resolve-payment-issue';

  /// Logged by the webhook when money arrives after the seat hold ended
  /// and was returned.
  void latePayment(Booking b, Payment p) {
    final e = db.experiences.get(b.experienceId);
    db.paymentIssues.put(
      PaymentIssue(
        id: Ids.uuid(),
        kind: PaymentIssueKind.latePayment,
        bookingId: b.id,
        title: b.code,
        amountPaise: p.amountPaise,
        detail: 'Paid after the seat hold ended${e == null ? '' : ' for ${e.title}'}. Refunded automatically.',
        createdAt: now,
      ),
    );
  }

  void _close(PaymentIssue i, String resolution, {PaymentIssueStatus status = PaymentIssueStatus.resolved}) {
    db.paymentIssues.put(
      i.copyWith(
        status: status,
        resolution: resolution,
        resolvedBy: status == PaymentIssueStatus.resolved ? backend.meId : i.resolvedBy,
        resolvedAt: status == PaymentIssueStatus.resolved ? now : null,
      ),
    );
    audit(
      'payment_issue.${status.dbValue}',
      'payment_issues',
      i.id,
      before: <String, dynamic>{'status': i.status.dbValue},
      after: <String, dynamic>{'resolution': resolution},
    );
  }

  /// Retry: Razorpay accepts the refund this time.
  void retryRefund(PaymentIssue i) {
    final r = i.refundId == null ? null : db.refunds.get(i.refundId!);
    if (r == null) throw const AppFailure.notFound('There’s no refund to retry.');
    db.refunds.put(r.copyWith(status: RefundStatus.processed, processedAt: now, gatewayRefundId: Ids.gateway('rfnd')));
    final b = db.bookings.require(i.bookingId!);
    notify(
      b.userId,
      NotificationType.payment,
      'Refund on its way',
      '${Money.format(r.amountPaise)} for ${b.code} is on its way to your bank.',
      '/account/payments',
    );
    _close(i, 'Refund retried and accepted');
  }

  /// The guest takes Elsewhrr credits instead of the failed bank refund.
  void giveCredits(PaymentIssue i) {
    final b = db.bookings.require(i.bookingId!);
    final r = i.refundId == null ? null : db.refunds.get(i.refundId!);
    db.creditLedger.put(
      CreditLedger(
        id: Ids.uuid(),
        userId: b.userId,
        amountPaise: i.amountPaise,
        reason: CreditReason.refundReturn,
        bookingId: b.id,
        note: 'Refund for ${b.code} as credits',
        createdAt: now,
      ),
    );
    if (r != null) db.refunds.put(r.copyWith(creditsReturnedPaise: i.amountPaise));
    notify(b.userId, NotificationType.payment, 'Credits added', '${Money.format(i.amountPaise)} in credits for ${b.code}, as you asked.', '/account/credits');
    _close(i, 'Given as ${Money.format(i.amountPaise)} credits');
  }

  /// Check-in proof goes to the bank; the host's payout stays held.
  void sendProof(PaymentIssue i) => _close(i, 'Check-in proof sent. Waiting for the bank.', status: PaymentIssueStatus.waiting);

  /// Accept the chargeback: the guest is refunded and the host's payout for
  /// the booking is reversed.
  void acceptAndRefund(PaymentIssue i) {
    final b = db.bookings.require(i.bookingId!);
    final p = db.payments.firstWhere((p) => p.bookingId == b.id && p.status == PaymentStatus.captured);
    db.refunds.put(
      Refund(
        id: Ids.uuid(),
        bookingId: b.id,
        paymentId: p?.id,
        amountPaise: i.amountPaise,
        reason: 'Chargeback accepted',
        status: RefundStatus.processed,
        gatewayRefundId: Ids.gateway('rfnd'),
        createdAt: now,
        processedAt: now,
      ),
    );
    if (p != null) db.payments.put(p.copyWith(status: PaymentStatus.refunded));
    for (final o in db.payouts.where((o) => o.bookingId == b.id && o.status != PayoutStatus.paid)) {
      db.payouts.put(o.copyWith(status: PayoutStatus.reversed));
    }
    _close(i, 'Chargeback accepted and refunded');
  }

  /// The late payer is invited to pick another date.
  void offerAnotherDate(PaymentIssue i) {
    final b = db.bookings.require(i.bookingId!);
    final e = db.experiences.require(b.experienceId);
    notify(
      b.userId,
      NotificationType.payment,
      'Pick another date for ${e.title}',
      'Your payment came in after the seats were gone, so we refunded it. Other dates are open.',
      'elsewhrr://experience/${e.slug}',
    );
    _close(i, 'Offered another date');
  }

  /// Pulls the missing refunds from Razorpay and records them.
  void fetchFromGateway(PaymentIssue i) => _close(i, 'Fetched from Razorpay. Ledger matches.');

  void markDone(PaymentIssue i) => _close(i, 'Marked done');
}
