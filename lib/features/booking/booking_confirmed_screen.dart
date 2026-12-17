import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';

class BookingConfirmedScreen extends ConsumerStatefulWidget {
  const BookingConfirmedScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends ConsumerState<BookingConfirmedScreen> {
  bool _buzzed = false;

  static bool _isConfirmed(BookingDetailVm vm) => vm.booking.status == BookingStatus.confirmed || vm.booking.status == BookingStatus.completed;

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    final booking = ref.watch(bookingProvider(code));
    if (booking.value case final vm?) {
      if (!_isConfirmed(vm)) {
        // Only the backend confirms a booking, so an old link moves on.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.go(PaymentFlow.afterPayment(vm.booking));
        });
      } else if (!_buzzed) {
        _buzzed = true;
        HapticFeedback.mediumImpact().ignore();
      }
    }
    return AppScaffold(
      gradient: false,
      backgroundColor: AppColors.sun,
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
        builder: (context, b) => _isConfirmed(b!) ? _Body(vm: b) : const SizedBox.shrink(),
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
          description: 'Elsewhrr booking ${vm.booking.code}. Host: ${vm.host.displayName}.',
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
    final me = ref.watch(meProvider).value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: AppLottie(AppLotties.successTick, width: 128, height: 128, semanticLabel: 'Booking confirmed')),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                liveRegion: true,
                child: const Text('You’re going!', style: AppText.display, textAlign: TextAlign.center),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Booking ${b.code} · we’ve sent the details to your phone.', style: AppText.body, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xxl),
              Semantics(
                button: true,
                label: '${vm.experience.title}, ${vm.slot.startsAt.dayTime}, ${b.guests} guests. Open booking',
                child: InkWell(
                  borderRadius: AppRadii.cardR,
                  onTap: () => context.push(Routes.booking(b.code)),
                  child: TicketCard(
                    axis: Axis.vertical,
                    notchColor: AppColors.sun,
                    main: Row(
                      children: <Widget>[
                        ExperienceImage(
                          url: vm.coverImage,
                          categoryId: vm.experience.categoryId,
                          alt: vm.experience.title,
                          width: 72,
                          height: 96,
                          borderRadius: AppRadii.mdR,
                          cacheWidth: 240,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(vm.experience.title, style: AppText.h3),
                              const SizedBox(height: AppSpacing.xs),
                              Text(vm.slot.startsAt.dayTime, style: AppText.bodyStrong),
                              Text(vm.experience.meetingPointName, style: AppText.caption),
                            ],
                          ),
                        ),
                      ],
                    ),
                    stub: Row(
                      children: <Widget>[
                        Expanded(child: Text('${b.guests} ${b.guests == 1 ? 'guest' : 'guests'} · ${Money.format(b.totalPaise)}', style: AppText.bodyStrong)),
                        const SizedBox(width: AppSpacing.sm),
                        Text(b.code, style: AppText.cardTitle),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const SizedBox(height: AppSpacing.xl),
              AppButton.secondary(label: 'Add to calendar', icon: Icons.event_rounded, onPressed: () => _addToCalendar(context)),
              const SizedBox(height: AppSpacing.md),
              AppButton.secondary(
                label: 'Share with friends',
                icon: Icons.person_add_alt_1_rounded,
                onPressed: () => SharePlus.instance.share(
                  ShareParams(
                    text:
                        'I’m going to ${vm.experience.title} on ${vm.slot.startsAt.dayTime}. Join me on Elsewhrr: '
                        'https://elsewhrr.com/experience/${vm.experience.slug}'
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
            decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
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
