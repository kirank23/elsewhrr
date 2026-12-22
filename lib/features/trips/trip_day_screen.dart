import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../core/responsive.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import '../common/trip.dart';
import '../safety/call.dart';
import '../safety/sos_sharing.dart';

/// Meeting point, timeline, packing list, QR ticket, chats and SOS.
class TripDayScreen extends ConsumerStatefulWidget {
  const TripDayScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<TripDayScreen> createState() => _TripDayScreenState();
}

class _TripDayScreenState extends ConsumerState<TripDayScreen> {
  final Set<String> _packed = <String>{};

  Future<void> _chat(BookingDetailVm vm) async {
    final r = await ref
        .read(messagingRepositoryProvider)
        .threadForBooking(vm.booking.id);
    if (!mounted) return;
    r.fold(
      (id) => context.push(Routes.thread(id)),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.code));
    return AppScaffold(
      topBar: const TopBar(title: 'Ticket', fallbackRoute: Routes.trips),
      bottomBar: _actions(booking.value),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(widget.code)),
        isEmpty: (b) => b == null,
        empty: const EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Booking not found',
          message: 'Check your list in Bookings.',
        ),
        builder: (context, vm) => vm!.offer == null
            ? (_hasTicket(vm.booking.status) ? _body(vm) : _noTicket(vm))
            : EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'Your host cancelled this date',
                message:
                    'They’ve offered you ${vm.offer!.slot.startsAt.dayTime} instead.',
                actionLabel: 'Move or take the refund',
                onAction: () => context.push(Routes.booking(vm.booking.code)),
              ),
      ),
    );
  }

  static bool _hasTicket(BookingStatus s) => s == BookingStatus.confirmed || s == BookingStatus.completed;

  /// No QR until the place is really booked, so nobody turns up without one.
  Widget _noTicket(BookingDetailVm vm) {
    final waiting = vm.booking.status == BookingStatus.awaitingFriends || vm.booking.status == BookingStatus.pendingPayment;
    return EmptyState(
      icon: waiting ? Icons.hourglass_top_rounded : Icons.event_busy_rounded,
      title: waiting ? 'Not confirmed yet' : 'No ticket for this booking',
      message: switch (vm.booking.status) {
        BookingStatus.awaitingFriends => 'Your ticket appears here once all your friends have paid.',
        BookingStatus.pendingPayment => 'Your ticket appears here once the payment goes through.',
        BookingStatus.expired => 'It ran out before it was paid for.',
        _ => 'It was cancelled.',
      },
      actionLabel: 'View booking',
      onAction: () => context.push(Routes.booking(vm.booking.code)),
    );
  }

  /// SOS is here even before the booking loads.
  Widget _actions(BookingDetailVm? vm) {
    final open = ref.watch(openSosProvider).value != null;
    return StickyBar(
      child: ContentWidth(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton.secondary(
                label: 'Group',
                size: AppButtonSize.small,
                semanticLabel: 'Group chat',
                onPressed: vm == null
                    ? null
                    : () => openTripGroup(context, ref, vm.booking.id),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton.secondary(
                label: 'Host',
                size: AppButtonSize.small,
                semanticLabel: 'Chat with ${vm?.host.shortName ?? 'host'}',
                onPressed: vm == null ? null : () => _chat(vm),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton.danger(
                label: open ? 'SOS on' : 'SOS',
                size: AppButtonSize.small,
                semanticLabel: open
                    ? 'SOS is on. Open emergency help'
                    : 'SOS. Open emergency help',
                onPressed: () => context.push(Routes.sos(widget.code)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BookingDetailVm vm) {
    final scale = AppResponsive.scale(context);
    final e = vm.experience;
    final me = ref.watch(sessionProvider).value?.userId;
    final guest =
        vm.guests.where((g) => g.userId == me).firstOrNull ??
        vm.guests.where((g) => g.isOrganiser).firstOrNull;
    final checkedIn = guest?.status == GuestStatus.checkedIn;
    final start = vm.slot.startsAt;
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    final place = meetingPointText(e, start, now);
    final timeline = <(String, String)>[
      (
        start.subtract(const Duration(minutes: 10)).time,
        e.isMystery
            ? 'Arrive at the meeting point'
            : 'Arrive at ${e.meetingPointName}',
      ),
      (start.time, 'Meet ${vm.host.shortName} and check in with your QR'),
      (vm.slot.endsAt.time, 'Wrap up. Rate it${xpNote(ref, 30)}'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.huge,
      ),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Sticker(
                  start.isAfter(now)
                      ? 'Starts in ${formatCountdown(start.difference(now))}'
                      : (vm.slot.endsAt.isAfter(now)
                            ? 'Happening now'
                            : 'Wrapped up'),
                  color: start.isAfter(now)
                      ? AppColors.sky
                      : AppColors.greenLight,
                  icon: Icons.timer_rounded,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(e.title, style: AppText.h2),
              Text(start.dayTime, style: AppText.bodyMuted),
              const SizedBox(height: AppSpacing.lg),
              if (guest != null)
                QrCard(
                  data: guest.qrToken,
                  title: checkedIn ? 'You’re checked in' : 'Your ticket',
                  caption: checkedIn
                      ? 'Checked in at ${guest.checkedInAt?.time ?? ''}. Enjoy!'
                      : '${guest.name} · ${vm.booking.guests} ${vm.booking.guests == 1 ? 'guest' : 'guests'} · ${vm.booking.code}',
                ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Row(
                  children: <Widget>[
                    const IconTile(Icons.place_rounded, color: AppColors.coral),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(place, style: AppText.bodyStrong),
                          Text(
                            'Be there by ${start.subtract(const Duration(minutes: 10)).time}',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                    if (meetingPointKnown(e, start, now))
                      const SizedBox(width: AppSpacing.sm),
                    if (meetingPointKnown(e, start, now))
                      AppButton(
                        label: 'Go',
                        trailingIcon: Icons.arrow_forward_rounded,
                        size: AppButtonSize.small,
                        expand: false,
                        semanticLabel:
                            'Directions to ${e.isMystery ? 'the meeting point' : e.meetingPointName} in Google Maps',
                        onPressed: () => openDirections(context, e),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (now.isBefore(vm.slot.endsAt)) ...<Widget>[
                AppCard(
                  color: vm.slot.hostStatus == null
                      ? AppColors.surface
                      : AppColors.greenLight,
                  shadow: false,
                  child: Row(
                    children: <Widget>[
                      const AppIcon(Icons.person_pin_circle_outlined),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            hostStatusLine(vm, now),
                            style: AppText.bodyStrong,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppButton.secondary(
                label: 'Call ${vm.host.shortName}',
                icon: Icons.call_outlined,
                onPressed: () => callHost(context, vm.host),
              ),
              const SizedBox(height: AppSpacing.md),
              if (gameOn(ref, LaterGame.trivia))
                AppCard(
                  color: AppColors.violetLight,
                  shadow: false,
                  onTap: () => context.push(Routes.trivia(vm.booking.code)),
                  child: const Row(
                    children: <Widget>[
                      AppIcon(Icons.quiz_rounded, color: AppColors.violet),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Trivia warm-up · +10 XP per correct answer',
                          style: AppText.bodyStrong,
                        ),
                      ),
                      AppIcon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: const Text('Timeline', style: AppText.h3),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final (i, (time, text)) in timeline.indexed)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        width: 72 * scale,
                        child: Text(
                          time,
                          style: AppText.small.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Column(
                        children: <Widget>[
                          Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(top: AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: i == 0 ? AppColors.sun : AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(width: AppSizes.outline),
                            ),
                          ),
                          if (i < timeline.length - 1)
                            const Expanded(
                              child: VerticalDivider(
                                color: AppColors.divider,
                                width: 12,
                                thickness: 2,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                          child: Text(text, style: AppText.body),
                        ),
                      ),
                    ],
                  ),
                ),
              if (e.whatToBring.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: const Text('Packing checklist', style: AppText.h3),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    children: <Widget>[
                      for (final item in e.whatToBring)
                        CheckboxListTile(
                          value: _packed.contains(item),
                          title: Text(
                            item,
                            style: AppText.body.copyWith(
                              decoration: _packed.contains(item)
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          onChanged: (v) => setState(
                            () => v == true
                                ? _packed.add(item)
                                : _packed.remove(item),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (guest?.note != null && guest!.note!.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  color: AppColors.sunLight,
                  shadow: false,
                  child: Text(
                    'Your note to the host: ${guest.note}',
                    style: AppText.small,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
