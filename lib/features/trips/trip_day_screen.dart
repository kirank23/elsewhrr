import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

/// Meeting point, timeline, packing list, QR ticket, call/chat and SOS.
class TripDayScreen extends ConsumerStatefulWidget {
  const TripDayScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<TripDayScreen> createState() => _TripDayScreenState();
}

class _TripDayScreenState extends ConsumerState<TripDayScreen> {
  final Set<String> _packed = <String>{};

  Future<void> _sos() async {
    final contacts = await ref.read(profileRepositoryProvider).watchEmergencyContacts().first;
    if (!mounted) return;
    final ok = await BottomSheetX.show<bool>(
      context,
      title: 'Call emergency services?',
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                contacts.isEmpty
                    ? 'We’ll call 112. Add emergency contacts so we can also share your location with them.'
                    : 'We’ll call 112 and share your live location with ${contacts.map((c) => c.name).join(', ')} by SMS.',
                style: AppText.body,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.danger(label: 'Call 112 now', icon: Icons.sos_rounded, onPressed: () => Navigator.of(ctx).pop(true)),
              const SizedBox(height: AppSpacing.sm),
              AppButton.secondary(label: 'Cancel', onPressed: () => Navigator.of(ctx).pop(false)),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    if (contacts.isNotEmpty) {
      Toast.show(context, 'Location shared with your emergency contacts', kind: ToastKind.success);
    }
    try {
      await launchUrl(Uri(scheme: 'tel', path: '112'));
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t start a call on this device. Dial 112.', kind: ToastKind.error);
    }
  }

  Future<void> _chat(BookingDetailVm vm) async {
    final r = await ref.read(messagingRepositoryProvider).threadForBooking(vm.booking.id);
    if (!mounted) return;
    r.fold((id) => context.push(Routes.thread(id)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _callHost(BookingDetailVm vm) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Call ${vm.host.displayName}?',
      message: 'Calls go through a masked number, so neither of you sees the other’s phone number.',
      confirmLabel: 'Call',
    );
    if (!ok || !mounted) return;
    try {
      await launchUrl(Uri(scheme: 'tel', path: '+918000000000'));
    } on Object {
      if (mounted) Toast.show(context, 'Calls aren’t available on this device. Try chat instead.', kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.code));
    return AppScaffold(
      topBar: TopBar(
        title: 'Trip day',
        fallbackRoute: Routes.trips,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: AppButton.danger(label: 'SOS', icon: Icons.sos_rounded, size: AppButtonSize.small, expand: false, onPressed: _sos),
          ),
        ],
      ),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(widget.code)),
        isEmpty: (b) => b == null,
        empty: const EmptyState(icon: Icons.receipt_long_rounded, title: 'Booking not found', message: 'Check My trips.'),
        builder: (context, vm) => _body(vm!),
      ),
    );
  }

  Widget _body(BookingDetailVm vm) {
    final e = vm.experience;
    final me = ref.watch(sessionProvider).value?.userId;
    final guest = vm.guests.where((g) => g.userId == me).firstOrNull ?? vm.guests.where((g) => g.isOrganiser).firstOrNull;
    final checkedIn = guest?.status == GuestStatus.checkedIn;
    final start = vm.slot.startsAt;
    final timeline = <(String, String)>[
      (start.subtract(const Duration(minutes: 15)).time, 'Arrive at ${e.meetingPointName}'),
      (start.time, 'Meet ${vm.host.displayName} and check in with your QR'),
      (vm.slot.endsAt.time, 'Wrap up. Rate it for +30 XP'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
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
                onTap: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${e.meetingLat},${e.meetingLng}')),
                semanticLabel: 'Meeting point ${e.meetingPointName}. Open in maps',
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: const BoxDecoration(color: AppColors.skyLight, shape: BoxShape.circle),
                      child: const Icon(Icons.place_rounded, color: AppColors.link),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text('Meeting point', style: AppText.caption),
                          Text(e.meetingPointName, style: AppText.bodyStrong),
                        ],
                      ),
                    ),
                    const Text('Directions', style: AppText.link),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton.secondary(label: 'Call host', icon: Icons.call_rounded, onPressed: () => _callHost(vm)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton.secondary(label: 'Chat', icon: Icons.chat_bubble_outline_rounded, onPressed: () => _chat(vm)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(header: true, child: const Text('Timeline', style: AppText.h3)),
              const SizedBox(height: AppSpacing.md),
              for (final (i, (time, text)) in timeline.indexed)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        width: 72,
                        child: Text(time, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Column(
                        children: <Widget>[
                          Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(top: AppSpacing.xs),
                            decoration: BoxDecoration(color: i == 0 ? AppColors.sun : AppColors.line, shape: BoxShape.circle),
                          ),
                          if (i < timeline.length - 1) const Expanded(child: VerticalDivider(color: AppColors.line, width: 12, thickness: 2)),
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
                Semantics(header: true, child: const Text('Packing checklist', style: AppText.h3)),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    children: <Widget>[
                      for (final item in e.whatToBring)
                        CheckboxListTile(
                          value: _packed.contains(item),
                          activeColor: AppColors.ink,
                          title: Text(item, style: AppText.body.copyWith(decoration: _packed.contains(item) ? TextDecoration.lineThrough : null)),
                          onChanged: (v) => setState(() => v == true ? _packed.add(item) : _packed.remove(item)),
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
                  child: Text('Your note to the host: ${guest.note}', style: AppText.small),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
