import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/iterable_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/hold_clock.dart';
import '../common/payment_flow.dart';

/// A split booking on hold: who has paid, and what to do about who hasn't.
/// Opens Booking confirmed by itself once nobody is left to pay.
class SplitWaitingScreen extends ConsumerStatefulWidget {
  const SplitWaitingScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<SplitWaitingScreen> createState() => _SplitWaitingScreenState();
}

class _SplitWaitingScreenState extends ConsumerState<SplitWaitingScreen> {
  bool _moved = false;
  bool _paying = false;

  static String _first(PaymentShare s) => s.payerName.firstName;

  void _moveOn(BookingDetailVm? vm) {
    if (_moved || vm == null || vm.booking.status == BookingStatus.awaitingFriends) return;
    _moved = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Leaves screens on top alone (a payment in progress, the preview).
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.go(PaymentFlow.afterPayment(vm.booking));
      } else {
        _moved = false;
      }
    });
  }

  Future<void> _nudge(PaymentShare s) async {
    final r = await ref.read(bookingRepositoryProvider).remindFriend(s.id);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) return Toast.show(context, f.message, kind: ToastKind.error);
    if (s.payerUserId != null) {
      Toast.show(context, 'Nudged ${_first(s)}', kind: ToastKind.success);
    } else {
      // Not on the app, so the message goes out from the organiser's phone.
      await SharePlus.instance.share(ShareParams(text: r.valueOrNull));
    }
  }

  Future<void> _payRest(BookingDetailVm vm) async {
    setState(() => _paying = true);
    final r = await ref.read(bookingRepositoryProvider).payRemaining(vm.booking.id);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      Toast.show(context, f.message, kind: ToastKind.error);
    } else {
      await PaymentFlow.pay(context, ref, r.valueOrNull!);
    }
    if (mounted) setState(() => _paying = false);
  }

  Future<void> _shareLinks(BookingDetailVm vm) => SharePlus.instance.share(
    ShareParams(
      text: <String>[
        '${vm.experience.title}, ${vm.slot.startsAt.dayTime}. Pay your share by ${vm.booking.holdExpiresAt?.time ?? 'the deadline'} to keep your seat:',
        for (final s in vm.unpaidShares) '${_first(s)} (${Money.format(s.amountPaise)}): ${s.paymentLinkUrl}',
      ].join('\n'),
    ),
  );

  Future<void> _drop(BookingDetailVm vm) async {
    final unpaid = vm.unpaidShares;
    final s = unpaid.length == 1
        ? unpaid.single
        : await BottomSheetX.show<PaymentShare>(
            context,
            title: 'Whose seat?',
            builder: (ctx) => SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xl),
                child: SettingsGroup(
                  children: <Widget>[
                    for (final s in unpaid)
                      SettingsRow(title: _first(s), subtitle: '${Money.format(s.amountPaise)} · hasn’t paid', onTap: () => Navigator.of(ctx).pop(s)),
                  ],
                ),
              ),
            ),
          );
    if (s == null || !mounted) return;
    final ok = await ConfirmDialog.show(
      context,
      title: 'Drop ${_first(s)}’s seat?',
      message: 'It goes back on sale and ${_first(s)} isn’t charged. Everyone else pays the same share.',
      confirmLabel: 'Drop seat',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final r = await ref.read(bookingRepositoryProvider).dropSeat(s.id);
    if (!mounted) return;
    r.fold(
      (_) => Toast.show(context, '${_first(s)}’s seat is back on sale', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.code));
    final vm = booking.value;
    _moveOn(vm);
    return AppScaffold(
      topBar: TopBar(
        title: 'Waiting on your squad',
        kicker: 'Booking ${widget.code} · on hold',
        subtitle: vm == null
            ? null
            : '${vm.experience.title} · ${vm.slot.startsAt.dayTime} · ${vm.booking.guests} ${vm.booking.guests == 1 ? 'guest' : 'guests'}',
        fallbackRoute: Routes.trips,
      ),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(widget.code)),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (b) => b == null,
        empty: EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Booking not found',
          message: 'It may belong to another account.',
          actionLabel: 'See my bookings',
          onAction: () => context.go(Routes.trips),
        ),
        builder: (context, vm) => _body(vm!),
      ),
    );
  }

  Widget _body(BookingDetailVm vm) {
    final me = ref.watch(sessionProvider).value?.userId;
    final organiser = vm.booking.userId == me;
    final shares = vm.shares.where((s) => s.status == ShareStatus.paid || s.status == ShareStatus.pending).toList();
    final paid = shares.where((s) => s.status == ShareStatus.paid).toList();
    final unpaid = vm.unpaidShares;
    final hold = vm.booking.holdExpiresAt;
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (hold != null)
                Transform.rotate(
                  angle: AppTilt.radians(-1),
                  child: AppCard(
                    pop: true,
                    color: AppColors.sun,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('SEATS HELD FOR', style: AppText.overline),
                        HoldClock(
                          until: hold,
                          builder: (context, left) => FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(left, style: AppText.hero),
                          ),
                        ),
                        Text(
                          '${paid.length} of ${shares.length} paid · ${Money.format(paid.fold(0, (a, s) => a + s.amountPaise))} of ${Money.format(vm.booking.totalPaise)}',
                          style: AppText.small,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  children: <Widget>[
                    for (final (i, s) in shares.indexed) ...<Widget>[
                      if (i > 0) const Divider(color: AppColors.divider, height: AppSpacing.xl),
                      _PersonRow(
                        share: s,
                        you: s.payerUserId != null && s.payerUserId == me,
                        detail: _detail(vm, s, now),
                        onNudge: organiser && s.status == ShareStatus.pending ? () => unawaited(_nudge(s)) : null,
                      ),
                    ],
                  ],
                ),
              ),
              if (organiser && unpaid.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label:
                      'Pay for ${unpaid.length > 2 ? '${unpaid.length} friends' : joinNames(unpaid.map(_first))} · ${Money.format(unpaid.fold(0, (a, s) => a + s.amountPaise))}',
                  variant: AppButtonVariant.sun,
                  loading: _paying,
                  onPressed: _paying ? null : () => _payRest(vm),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton.secondary(label: 'Share the pay link again', icon: Icons.ios_share_rounded, onPressed: () => _shareLinks(vm)),
                const SizedBox(height: AppSpacing.sm),
                AppButton.ghost(label: unpaid.length == 1 ? 'Drop ${_first(unpaid.single)}’s seat' : 'Drop a seat', expand: true, onPressed: () => _drop(vm)),
                AppButton.ghost(
                  label: 'Preview what friends see',
                  expand: true,
                  onPressed: () => context.push(Routes.pay(Uri.parse(unpaid.first.paymentLinkUrl!).pathSegments.last)),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: AppSpacing.cardInsets,
                decoration: const BoxDecoration(color: AppColors.skyLight, borderRadius: AppRadii.groupR),
                child: Text(
                  organiser
                      ? 'If someone hasn’t paid by ${hold?.time ?? 'the deadline'}, pay their share or drop their seat before then. After that we drop unpaid seats and confirm everyone who paid. Nobody is charged for a seat they didn’t get.'
                      : 'Seats not paid for by ${hold?.time ?? 'the deadline'} go back on sale. Everyone who paid is confirmed.',
                  style: AppText.small.copyWith(color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _detail(BookingDetailVm vm, PaymentShare s, DateTime now) {
    final amount = Money.format(s.amountPaise);
    if (s.status == ShareStatus.paid) return '$amount · paid ${s.paidAt == null ? '' : timeAgo(s.paidAt!, now)}'.trim();
    final nudged = s.reminderSentAt;
    return nudged == null ? '$amount · link ready to pay' : '$amount · nudged ${timeAgo(nudged, now)}';
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.share, required this.you, required this.detail, required this.onNudge});

  final PaymentShare share;
  final bool you;
  final String detail;
  final VoidCallback? onNudge;

  @override
  Widget build(BuildContext context) {
    final paid = share.status == ShareStatus.paid;
    return Row(
      children: <Widget>[
        Avatar(name: share.payerName, size: AppSizes.avatarMd),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(you ? 'You' : share.payerName.firstName, style: AppText.title),
              Text(detail, style: AppText.caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        if (paid)
          const StatusPill(label: 'PAID', color: AppColors.greenLight, textColor: AppColors.greenText)
        else if (onNudge != null)
          AppButton.secondary(label: 'Nudge', semanticLabel: 'Nudge ${share.payerName.firstName}', size: AppButtonSize.small, expand: false, onPressed: onNudge)
        else
          const StatusPill(label: 'NOT PAID', color: AppColors.sunLight),
      ],
    );
  }
}
