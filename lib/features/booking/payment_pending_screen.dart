import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';

/// "Waiting for confirmation from your bank". Moves on by itself when the
/// webhook confirms the payment.
class PaymentPendingScreen extends ConsumerStatefulWidget {
  const PaymentPendingScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<PaymentPendingScreen> createState() => _PaymentPendingScreenState();
}

class _PaymentPendingScreenState extends ConsumerState<PaymentPendingScreen> {
  bool _moved = false;
  bool _retrying = false;

  void _maybeMove(BookingDetailVm? vm) {
    if (_moved || vm == null) return;
    final s = vm.booking.status;
    if (s == BookingStatus.confirmed || s == BookingStatus.awaitingFriends) {
      _moved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.bookingConfirmed(widget.code));
      });
    }
  }

  Future<void> _retry(BookingDetailVm vm) async {
    setState(() => _retrying = true);
    final r = await ref.read(bookingRepositoryProvider).retryOrder(vm.booking.id);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      setState(() => _retrying = false);
      Toast.show(context, f.message, kind: ToastKind.error);
      return;
    }
    await PaymentFlow.pay(context, ref, r.valueOrNull!);
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.code));
    _maybeMove(booking.value);
    return AppScaffold(
      topBar: const TopBar(title: 'Payment', fallbackRoute: Routes.trips),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(widget.code)),
        isEmpty: (b) => b == null,
        empty: const EmptyState(icon: Icons.receipt_long_rounded, title: 'Booking not found', message: 'Check My trips for your bookings.'),
        builder: (context, vm) {
          final b = vm!.booking;
          final last = vm.payments.isEmpty ? null : vm.payments.reduce((a, c) => a.createdAt.isAfter(c.createdAt) ? a : c);
          final failed = last?.status == PaymentStatus.failed;
          final expired = b.status == BookingStatus.expired || b.status == BookingStatus.cancelledByUser;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xxl, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                maxWidth: 480,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: SizedBox(
                        width: 112,
                        height: 112,
                        child: failed || expired
                            ? Container(
                                decoration: const BoxDecoration(color: AppColors.dangerLight, shape: BoxShape.circle),
                                child: const Icon(Icons.error_outline_rounded, size: 56, color: AppColors.danger),
                              )
                            : const _Pulse(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        expired
                            ? 'This booking has ended'
                            : failed
                            ? 'Payment didn’t go through'
                            : 'Waiting for confirmation from your bank',
                        style: AppText.h1,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      expired
                          ? 'The seat hold expired before payment completed. No money was taken.'
                          : failed
                          ? (last?.failureReason ?? 'Your bank declined the payment. No money was taken.')
                          : 'This can take up to a minute. You can leave this screen; we’ll notify you, and it’ll show in My trips.',
                      style: AppText.bodyMuted,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppCard(
                      child: Column(
                        children: <Widget>[
                          KeyValueRow(label: vm.experience.title, value: ''),
                          KeyValueRow(label: 'Booking', value: b.code),
                          KeyValueRow(label: 'Amount', value: Money.format(last?.amountPaise ?? b.totalPaise), emphasis: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (failed && !expired)
                      AppButton(label: 'Try again', loading: _retrying, onPressed: _retrying ? null : () => _retry(vm))
                    else if (expired)
                      AppButton(label: 'Book again', onPressed: () => context.go(Routes.experience(vm.experience.slug)))
                    else
                      AppButton.secondary(label: 'Go to My trips', onPressed: () => context.go(Routes.trips)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse();

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      unawaited(_c.repeat());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Waiting',
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: 112 * (0.7 + 0.3 * _c.value),
              height: 112 * (0.7 + 0.3 * _c.value),
              decoration: BoxDecoration(
                color: AppColors.sun.withValues(alpha: 1 - _c.value),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.sunLight, shape: BoxShape.circle),
              child: const Icon(Icons.account_balance_rounded, color: AppColors.ink, size: AppSizes.iconXl),
            ),
          ],
        ),
      ),
    );
  }
}
