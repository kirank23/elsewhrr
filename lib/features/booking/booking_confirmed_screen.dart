import 'dart:async';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

class BookingConfirmedScreen extends ConsumerWidget {
  const BookingConfirmedScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(code));
    return AppScaffold(
      topBar: TopBar(
        showBack: false,
        actions: <Widget>[AppIconButton(icon: Icons.close_rounded, label: 'Close', filled: true, onPressed: () => context.go(Routes.trips))],
      ),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(code)),
        isEmpty: (b) => b == null,
        empty: EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Booking not found',
          message: 'Check My trips for all your bookings.',
          actionLabel: 'My trips',
          onAction: () => context.go(Routes.trips),
        ),
        builder: (context, b) => _Body(vm: b!),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.vm});

  final BookingDetailVm vm;

  Future<void> _addToCalendar(BuildContext context) async {
    final e = vm.experience;
    try {
      final ok = await Add2Calendar.addEvent2Cal(
        Event(
          title: e.title,
          description: 'Wanderture booking ${vm.booking.code}. Host: ${vm.host.displayName}.',
          location: e.meetingPointName,
          startDate: vm.slot.startsAt.toLocal(),
          endDate: vm.slot.endsAt.toLocal(),
        ),
      );
      if (!context.mounted) return;
      if (!ok) Toast.show(context, 'Couldn’t open your calendar. The details are in My trips.');
    } on Object {
      if (context.mounted) Toast.show(context, 'Calendar isn’t available on this device. The details are in My trips.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = vm.booking;
    final status = b.status;
    final confirming = status == BookingStatus.pendingPayment;
    final waiting = status == BookingStatus.awaitingFriends;
    final me = ref.watch(meProvider).value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Hero(state: confirming ? _HeroState.confirming : (waiting ? _HeroState.waiting : _HeroState.done)),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  confirming
                      ? 'Confirming your payment…'
                      : waiting
                      ? 'You’re in! Now your friends pay.'
                      : 'You’re going!',
                  style: AppText.display,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                confirming
                    ? 'This usually takes a few seconds.'
                    : waiting
                    ? 'Your seats are held while friends pay their share.'
                    : 'Booking ${b.code} · we’ve sent the details to your phone.',
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppCard(
                onTap: () => context.push(Routes.booking(b.code)),
                child: Row(
                  children: <Widget>[
                    ExperienceImage(
                      url: vm.coverImage,
                      categoryId: vm.experience.categoryId,
                      alt: vm.experience.title,
                      width: 64,
                      height: 64,
                      borderRadius: AppRadii.mdR,
                      cacheWidth: 200,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(vm.experience.title, style: AppText.title),
                          Text(vm.slot.startsAt.dayTime, style: AppText.small),
                          Text('${b.guests} ${b.guests == 1 ? 'guest' : 'guests'} · ${Money.format(b.totalPaise)}', style: AppText.caption),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              if (waiting) ...<Widget>[const SizedBox(height: AppSpacing.md), ShareLinksCard(vm: vm)],
              if (!confirming) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                AppButton.secondary(label: 'Add to calendar', icon: Icons.event_rounded, onPressed: () => _addToCalendar(context)),
                const SizedBox(height: AppSpacing.md),
                AppButton.secondary(
                  label: 'Bring a friend',
                  icon: Icons.person_add_alt_1_rounded,
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text:
                          'I’m going to ${vm.experience.title} on ${vm.slot.startsAt.dayTime}. Join me on Wanderture: '
                          'https://wanderture.in/experience/${vm.experience.slug}'
                          '${me == null ? '' : ' (use my code ${me.profile.referralCode} for ₹150 off your first booking)'}',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Semantics(header: true, child: const Text('What’s next', style: AppText.h3)),
                const SizedBox(height: AppSpacing.md),
                const _Next(icon: Icons.notifications_active_rounded, text: 'We’ll remind you the evening before with the meeting point.'),
                const _Next(icon: Icons.qr_code_2_rounded, text: 'Your QR ticket is in My trips. Show it to the host to check in.'),
                const _Next(icon: Icons.emoji_events_rounded, text: 'Checking in earns 100 XP and moves your quests forward.'),
                const SizedBox(height: AppSpacing.xl),
                AppButton(label: 'View booking', onPressed: () => context.go(Routes.booking(b.code))),
                const SizedBox(height: AppSpacing.sm),
                AppButton.ghost(label: 'Keep exploring', expand: true, onPressed: () => context.go(Routes.explore)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Next extends StatelessWidget {
  const _Next({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(color: AppColors.skyLight, shape: BoxShape.circle),
            child: Icon(icon, size: AppSizes.iconMd, color: AppColors.ink),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(text, style: AppText.body),
            ),
          ),
        ],
      ),
    );
  }
}

enum _HeroState { confirming, waiting, done }

class _Hero extends StatelessWidget {
  const _Hero({required this.state});

  final _HeroState state;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final (IconData icon, Color bg) = switch (state) {
      _HeroState.confirming => (Icons.hourglass_top_rounded, AppColors.skyLight),
      _HeroState.waiting => (Icons.group_rounded, AppColors.sunLight),
      _HeroState.done => (Icons.check_rounded, AppColors.sun),
    };
    if (state == _HeroState.done) {
      HapticFeedback.mediumImpact();
      return const Center(child: AppLottie(AppLotties.successTick, width: 128, height: 128, semanticLabel: 'Booking confirmed'));
    }
    return Center(
      child: TweenAnimationBuilder<double>(
        key: ValueKey<_HeroState>(state),
        tween: Tween<double>(begin: reduce ? 1 : 0.6, end: 1),
        duration: AppDurations.page,
        curve: Curves.elasticOut,
        builder: (context, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle, boxShadow: AppShadows.raised),
          child: Icon(icon, size: 56, color: AppColors.ink, semanticLabel: state.name),
        ),
      ),
    );
  }
}

/// Friends' payment links with live hold countdown, share and remind.
class ShareLinksCard extends ConsumerStatefulWidget {
  const ShareLinksCard({super.key, required this.vm});

  final BookingDetailVm vm;

  @override
  ConsumerState<ShareLinksCard> createState() => _ShareLinksCardState();
}

class _ShareLinksCardState extends ConsumerState<ShareLinksCard> {
  Timer? _t;
  bool _payingRest = false;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _remind(PaymentShare s) async {
    final r = await ref.read(bookingRepositoryProvider).remindFriend(s.id);
    if (!mounted) return;
    r.fold((m) => Toast.show(context, m, kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _payRemaining() async {
    setState(() => _payingRest = true);
    final r = await ref.read(bookingRepositoryProvider).payRemaining(widget.vm.booking.id);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      setState(() => _payingRest = false);
      Toast.show(context, f.message, kind: ToastKind.error);
      return;
    }
    final gateway = ref.read(paymentGatewayProvider);
    final order = r.valueOrNull!;
    final outcome = await gateway.openCheckout(context, order, demoMode: true);
    if (outcome.kind != PaymentOutcomeKind.cancelled) await ref.read(paymentRepositoryProvider).verify(order, outcome);
    if (!mounted) return;
    setState(() => _payingRest = false);
    if (outcome.kind == PaymentOutcomeKind.success) Toast.show(context, 'Paid for everyone. Booking confirmed!', kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final friends = vm.shares.where((s) => s.paymentLinkUrl != null).toList();
    final pending = friends.where((s) => s.status == ShareStatus.pending).toList();
    final hold = vm.booking.holdExpiresAt;
    final left = hold?.difference(ref.read(clockProvider).now());
    final remaining = pending.fold<int>(0, (a, s) => a + s.amountPaise);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(header: true, child: const Text('Friends’ shares', style: AppText.title)),
              ),
              Text('${friends.length - pending.length}/${friends.length} paid', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          if (left != null && pending.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              liveRegion: false,
              child: Text(
                left.isNegative ? 'Hold ended' : 'Seats held for ${formatCountdown(left)}',
                style: AppText.small.copyWith(color: left.inMinutes < 15 ? AppColors.danger : AppColors.muted, fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          for (final s in friends)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  Avatar(name: s.payerName, size: AppSizes.avatarSm + 4),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(s.payerName, style: AppText.bodyStrong),
                        Text(
                          s.status == ShareStatus.paid ? 'Paid ${Money.format(s.amountPaise)}' : 'Owes ${Money.format(s.amountPaise)}',
                          style: AppText.caption.copyWith(color: s.status == ShareStatus.paid ? AppColors.success : AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  if (s.status == ShareStatus.pending) ...<Widget>[
                    AppIconButton(
                      icon: Icons.ios_share_rounded,
                      label: 'Share ${s.payerName}’s link',
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(text: 'Pay your share for ${vm.experience.title} (${Money.format(s.amountPaise)}): ${s.paymentLinkUrl}'),
                      ),
                    ),
                    AppIconButton(
                      icon: Icons.copy_rounded,
                      label: 'Copy link',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: s.paymentLinkUrl!));
                        Toast.show(context, 'Link copied');
                      },
                    ),
                    AppIconButton(icon: Icons.notifications_active_outlined, label: 'Remind ${s.payerName}', onPressed: () => _remind(s)),
                  ] else
                    const Icon(Icons.check_circle_rounded, color: AppColors.success, semanticLabel: 'Paid'),
                ],
              ),
            ),
          if (pending.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(
              label: 'Pay the remaining ${Money.format(remaining)} myself',
              loading: _payingRest,
              onPressed: _payingRest ? null : _payRemaining,
            ),
          ],
        ],
      ),
    );
  }
}
