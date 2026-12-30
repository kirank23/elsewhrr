import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/responsive.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/hold_clock.dart';
import '../common/payment_flow.dart';

/// Follows one payment. The backend confirms the booking; this screen only
/// shows what it says and moves on when the money has arrived.
class PaymentStatusScreen extends ConsumerStatefulWidget {
  const PaymentStatusScreen({super.key, required this.orderId, this.hint = const PaymentHint()});

  final String orderId;
  final PaymentHint hint;

  @override
  ConsumerState<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends ConsumerState<PaymentStatusScreen> {
  bool _approved = false;
  bool _retrying = false;
  bool _moved = false;

  void _moveOn(PaymentStatusVm vm) {
    if (_moved || vm.stage != PaymentStage.done) return;
    // "Pay for friends" settles right after the money arrives.
    if (vm.purpose == PaymentPurpose.booking && vm.booking.status == BookingStatus.pendingPayment) return;
    _moved = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (vm.purpose) {
        case PaymentPurpose.friendShare:
          context.go(Routes.pay(vm.shareToken!));
        case PaymentPurpose.dateChange:
          context.go(Routes.booking(vm.booking.code));
          Toast.show(context, 'Moved to ${vm.slot.startsAt.dayTime}', kind: ToastKind.success);
        case PaymentPurpose.booking || PaymentPurpose.friendsShares:
          context.go(PaymentFlow.afterPayment(vm.booking));
      }
    });
  }

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final r = await ref.read(paymentRepositoryProvider).retryPayment(widget.orderId);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      Toast.show(context, f.message, kind: ToastKind.error);
    } else {
      await PaymentFlow.pay(context, ref, r.valueOrNull!, replace: true);
    }
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(paymentStatusProvider(widget.orderId));
    final vm = status.value;
    if (vm != null) _moveOn(vm);
    return AppScaffold(
      gradientHeight: 340,
      topBar: TopBar(
        fallbackRoute: vm?.shareToken == null ? Routes.trips : Routes.pay(vm!.shareToken!),
        actions: <Widget>[
          if (vm != null)
            Flexible(
              flex: 100,
              child: Text(
                '${vm.experience.title} · ${vm.slot.startsAt.dayMonth}'.toUpperCase(),
                style: AppText.overline,
                maxLines: AppResponsive.lines(context, 1),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: AsyncView<PaymentStatusVm>(
        value: status,
        onRetry: () => ref.invalidate(paymentStatusProvider(widget.orderId)),
        skeleton: const SkeletonList(count: 3, withAvatar: false),
        builder: (context, vm) => _body(vm),
      ),
    );
  }

  Widget _body(PaymentStatusVm vm) {
    final amount = Money.format(vm.payment.amountPaise);
    final upi = vm.payment.method == PaymentMethodType.upiApp || vm.payment.method == PaymentMethodType.upiId;
    final approve = vm.stage == PaymentStage.processing && widget.hint.needsApproval && !_approved;
    final friend = vm.purpose == PaymentPurpose.friendShare;
    final (IconData icon, String title, String text) = switch (vm.stage) {
      PaymentStage.processing when approve && upi => (
        Icons.phone_android_rounded,
        'Approve it in your UPI app',
        'We sent a $amount request to ${widget.hint.payTo ?? 'your UPI app'}. Open it and enter your PIN.',
      ),
      PaymentStage.processing when approve => (
        Icons.account_balance_rounded,
        'Approve it with your bank',
        'Your bank is checking a $amount payment. Finish any step it asks for.',
      ),
      PaymentStage.processing ||
      PaymentStage.done => (Icons.sync_rounded, 'Confirming your payment', 'Please keep the app open. This usually takes under 30 seconds.'),
      PaymentStage.failed => (
        Icons.warning_amber_rounded,
        'Payment didn’t go through',
        'Your bank declined it. No money was taken${vm.purpose == PaymentPurpose.dateChange ? ', and your booking hasn’t moved' : ' for this booking'}.',
      ),
      PaymentStage.refunded => (
        Icons.undo_rounded,
        'Your money is on its way back',
        'This $amount came after the seats were released, or was paid twice. We’ve refunded all of it.',
      ),
      PaymentStage.ended => (
        Icons.timer_off_rounded,
        friend ? 'This seat was released' : 'Your seats were released',
        vm.purpose == PaymentPurpose.dateChange
            ? 'The payment didn’t arrive in time. Your booking is still on its old date.'
            : 'The payment didn’t arrive in time. If you did pay, we’ll refund it as soon as it reaches us.',
      ),
    };
    final (String? bold, String note) = switch (vm.stage) {
      PaymentStage.processing when approve => ('Already approved?', 'You can close this screen. We confirm it automatically and send you a notification.'),
      PaymentStage.processing || PaymentStage.done => ('If the app closes,', 'your payment still goes through. We confirm it as soon as the bank tells us.'),
      PaymentStage.failed => (
        'Bank shows a debit?',
        'It is reversed automatically, usually within 5 to 7 working days. If you are charged twice, we refund the extra payment.',
      ),
      _ => (null, 'UPI refunds are usually instant. Cards take 5 to 7 working days.'),
    };
    final hold = vm.holdExpiresAt;
    final bad = vm.stage == PaymentStage.failed || vm.stage == PaymentStage.ended;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 78,
                  height: 78,
                  margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: bad ? AppColors.dangerLight : AppColors.sun,
                    borderRadius: AppRadii.cardR,
                    border: Border.all(width: 3),
                    boxShadow: AppShadows.popLarge,
                  ),
                  child: AppIcon(icon, size: AppSizes.iconXl, color: bad ? AppColors.danger : AppColors.ink),
                ),
              ),
              Semantics(liveRegion: true, child: HighlightText(title, highlight: title.endsWith('UPI app') ? 'UPI app' : null)),
              const SizedBox(height: AppSpacing.sm),
              Text(text, style: AppText.body.copyWith(color: AppColors.inkSoft)),
              const SizedBox(height: AppSpacing.xxl),
              if ((vm.stage == PaymentStage.processing || vm.stage == PaymentStage.failed) && hold != null) ...<Widget>[
                HoldClock(
                  until: hold,
                  builder: (context, left) => AppCard(
                    color: AppColors.ink,
                    child: Row(
                      children: <Widget>[
                        const AppIcon(Icons.schedule_rounded, color: AppColors.sun, size: 28),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                vm.seats == 1 ? 'YOUR SEAT IS HELD FOR' : 'YOUR ${vm.seats} SEATS ARE HELD FOR',
                                style: AppText.overline.copyWith(color: AppColors.sky),
                              ),
                              Text(left, style: AppText.h1.copyWith(color: AppColors.sun)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppCard(
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      if (bold != null)
                        TextSpan(
                          text: '$bold ',
                          style: AppText.small.copyWith(fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                      TextSpan(text: note),
                    ],
                  ),
                  style: AppText.small.copyWith(color: AppColors.inkSoft),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ..._actions(vm, approve),
              const SizedBox(height: AppSpacing.sm),
              AppButton.ghost(label: 'Something wrong? Chat with us', expand: true, onPressed: () => context.push(Routes.help)),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _actions(PaymentStatusVm vm, bool approve) {
    const gap = SizedBox(height: AppSpacing.md);
    final friend = vm.shareToken != null;
    final signedIn = ref.watch(sessionProvider).value != null;
    return switch (vm.stage) {
      PaymentStage.processing when approve => <Widget>[
        AppButton(label: 'I’ve approved it', variant: AppButtonVariant.sun, onPressed: () => setState(() => _approved = true)),
        gap,
        AppButton.secondary(label: 'Pay another way', loading: _retrying, onPressed: _retrying ? null : _retry),
      ],
      PaymentStage.processing || PaymentStage.done => <Widget>[
        AppButton.secondary(
          label: friend ? 'Back to the invite' : 'See my booking',
          onPressed: () => context.go(friend ? Routes.pay(vm.shareToken!) : Routes.booking(vm.booking.code)),
        ),
      ],
      PaymentStage.failed => <Widget>[
        AppButton(label: 'Try again', variant: AppButtonVariant.sun, loading: _retrying, onPressed: _retrying ? null : _retry),
        if (signedIn) ...<Widget>[gap, AppButton.secondary(label: 'Use another UPI ID or card', onPressed: () => context.push(Routes.paymentMethods))],
      ],
      PaymentStage.refunded || PaymentStage.ended => <Widget>[
        if (vm.purpose == PaymentPurpose.dateChange)
          AppButton(label: 'Back to my booking', onPressed: () => context.go(Routes.booking(vm.booking.code)))
        else if (!friend && vm.booking.status == BookingStatus.expired)
          AppButton(label: 'Pick a date again', onPressed: () => context.go(Routes.pickDate(vm.experience.slug)))
        else
          AppButton(
            label: friend ? 'Back to the invite' : 'See my booking',
            onPressed: () => context.go(friend ? Routes.pay(vm.shareToken!) : Routes.booking(vm.booking.code)),
          ),
      ],
    };
  }
}
