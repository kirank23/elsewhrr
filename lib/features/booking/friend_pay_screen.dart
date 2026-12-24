import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/iterable_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_labels.dart';
import '../common/booking_widgets.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';

/// A friend's invite link, `https://elsewhrr.com/pay/<token>`. Opens without
/// an account.
class FriendPayScreen extends ConsumerStatefulWidget {
  const FriendPayScreen({super.key, required this.token});

  final String token;

  @override
  ConsumerState<FriendPayScreen> createState() => _FriendPayScreenState();
}

class _FriendPayScreenState extends ConsumerState<FriendPayScreen> {
  bool _busy = false;

  Future<void> _pay() async {
    setState(() => _busy = true);
    final r = await ref.read(paymentRepositoryProvider).orderForShare(widget.token);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      Toast.show(context, f.message, kind: ToastKind.error);
    } else {
      await PaymentFlow.pay(context, ref, r.valueOrNull!);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _decline(String organiser) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Can’t make it?',
      message: 'Your seat goes back on sale and we’ll tell $organiser. You won’t be charged.',
      confirmLabel: 'Give up my seat',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(paymentRepositoryProvider).declineShare(widget.token);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.failureOrNull case final f?) Toast.show(context, f.message, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final link = ref.watch(shareLinkProvider(widget.token));
    final vm = link.value;
    final organiser = vm?.organiserName.firstName;
    final b = vm?.detail.booking;
    return AppScaffold(
      topBar: TopBar(
        title: 'Are you in?',
        highlight: 'in',
        kicker: organiser == null ? null : '$organiser invited you',
        subtitle: b == null ? null : '$organiser booked ${b.guests} ${b.guests == 1 ? 'seat' : 'seats'} and split the cost. Pay your share to keep your seat.',
        fallbackRoute: b != null && vm!.isOrganiser ? Routes.splitWaiting(b.code) : Routes.explore,
      ),
      body: AsyncView<ShareLinkVm>(
        value: link,
        onRetry: () => ref.invalidate(shareLinkProvider(widget.token)),
        skeleton: const SkeletonList(count: 3, withAvatar: false),
        builder: (context, vm) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[ContentWidth(maxWidth: 480, child: _content(vm))],
        ),
      ),
    );
  }

  Widget _content(ShareLinkVm vm) {
    final d = vm.detail;
    final b = d.booking;
    final e = d.experience;
    final s = vm.share;
    final organiser = vm.organiserName.firstName;
    final amount = Money.format(s.amountPaise);
    final hold = b.holdExpiresAt;
    final payers = 1 + d.friendShares.length;
    final seatEach = payers == b.guests;
    final signedIn = ref.watch(sessionProvider).value != null;
    const gap = SizedBox(height: AppSpacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Transform.rotate(
          angle: AppTilt.radians(-1),
          child: AppCard(
            pop: true,
            onTap: () => context.push(Routes.experience(e.slug)),
            child: Row(
              children: <Widget>[
                ExperienceImage(url: d.coverImage, categoryId: e.categoryId, alt: e.title, width: 62, height: 62, borderRadius: AppRadii.mdR, cacheWidth: 200),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(e.title, style: AppText.cardTitle),
                      const SizedBox(height: AppSpacing.xxs),
                      Text('${d.slot.startsAt.dayTime} · ${e.meetingPointName}', style: AppText.caption),
                      Text(
                        'Rated ${e.ratingAvg.toStringAsFixed(1)} · host ${d.host.displayName.firstName} · ${formatDurationMinutes(e.durationMinutes)}',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Column(
            children: <Widget>[
              if (seatEach) ...<Widget>[
                KeyValueRow(label: '1 seat', value: Money.format(b.seatPricePaise)),
                if (b.seatPricePaise > s.amountPaise)
                  KeyValueRow(
                    label: 'Your part of $organiser’s discount',
                    value: '−${Money.format(b.seatPricePaise - s.amountPaise)}',
                    valueColor: AppColors.green,
                  ),
              ] else
                KeyValueRow(label: '${b.guests} seats split $payers ways', value: Money.format(b.totalPaise)),
              KeyValueRow(label: 'Your share', value: amount, emphasis: true),
            ],
          ),
        ),
        gap,
        if (s.status == ShareStatus.paid) ...<Widget>[
          AppCard(
            color: AppColors.greenLight,
            shadow: false,
            child: Row(
              children: <Widget>[
                const AppIcon(Icons.check_circle_rounded, color: AppColors.green),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    b.status == BookingStatus.awaitingFriends
                        ? 'You’ve paid your share. We’ll confirm the booking when everyone has, or at ${hold?.time ?? 'the deadline'}.'
                        : b.status.isCancelledLike
                        ? 'This booking was cancelled. Your refund goes back to how you paid.'
                        : 'You’re in! See you on ${d.slot.startsAt.dayTime}.',
                    style: AppText.bodyStrong.copyWith(color: AppColors.greenText),
                  ),
                ),
              ],
            ),
          ),
          gap,
          if (signedIn && !vm.isOrganiser) AppButton(label: 'See the booking', onPressed: () => context.go(Routes.booking(b.code))),
        ] else if (s.status != ShareStatus.pending || b.status.isCancelledLike) ...<Widget>[
          EmptyState(
            compact: true,
            icon: Icons.event_seat_outlined,
            title: 'This seat was released',
            message: s.status == ShareStatus.refunded
                ? 'Your share is being refunded to how you paid.'
                : 'You weren’t charged. Want to come anyway? You can book your own seat.',
            actionLabel: 'See the experience',
            onAction: () => context.push(Routes.experience(e.slug)),
          ),
        ] else ...<Widget>[
          if (hold != null)
            SunNote(
              icon: Icons.schedule_rounded,
              child: Text('Pay by ${hold.dayTime} to keep your seat.', style: AppText.small),
            ),
          const SizedBox(height: AppSpacing.lg),
          if (vm.isOrganiser)
            InfoNote('This is what ${s.payerName.firstName} sees. Only your friends can pay from here.', icon: Icons.visibility_outlined)
          else ...<Widget>[
            AppButton(label: 'Pay $amount', icon: Icons.lock_rounded, loading: _busy, onPressed: _busy ? null : _pay),
            gap,
            AppButton.secondary(label: 'I can’t make it', onPressed: _busy ? null : () => _decline(organiser)),
          ],
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          'This page opens in a browser too, no app needed. '
          '${CancellationPolicy.forSession(d.slot.startsAt, d.booking.cancellationHours, ref.read(clockProvider).now(), canCancel: d.booking.allowCancellation, canMove: d.booking.allowDateChange)}',
          style: AppText.caption,
          textAlign: TextAlign.center,
        ),
        if (!signedIn) ...<Widget>[
          gap,
          AppButton.ghost(label: 'New here? Create a free account', expand: true, onPressed: () => context.push(Routes.signIn())),
        ],
      ],
    );
  }
}
