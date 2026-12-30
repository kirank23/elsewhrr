import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/motion/motion.dart';
import '../../core/responsive.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';
import '../common/host_providers.dart';
import 'host_status_picker.dart';

/// Guest list for one session: scan QR, simulate a scan, manual check-in,
/// no-shows after 30 minutes, and Great Guest awards.
class GuestCheckInScreen extends ConsumerStatefulWidget {
  const GuestCheckInScreen({super.key, required this.slotId});

  final String slotId;

  @override
  ConsumerState<GuestCheckInScreen> createState() => _GuestCheckInScreenState();
}

class _GuestCheckInScreenState extends ConsumerState<GuestCheckInScreen> {
  bool _camera = false;
  bool _busy = false;
  CheckInResult? _last;

  static bool get _cameraSupported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _checkIn({String? qrToken, String? guestId}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final r = await ref.read(hostRepositoryProvider).checkIn(qrToken: qrToken, guestId: guestId);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((res) {
      Haptics.instance.mediumImpact();
      setState(() {
        _last = res;
        _camera = false;
      });
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _simulate(SessionVm s) async {
    final next = s.guests.where((g) => g.guest.status == GuestStatus.booked).firstOrNull;
    if (next == null) {
      Toast.show(context, 'Everyone is checked in');
      return;
    }
    await _checkIn(qrToken: next.guest.qrToken);
  }

  Future<void> _noShow(SessionGuestVm g) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Mark ${g.guest.name} as a no-show?',
      message: 'They won’t get a refund. Only do this if they haven’t turned up or called.',
      confirmLabel: 'Mark no-show',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final r = await ref.read(hostRepositoryProvider).markNoShow(g.guest.id);
    if (!mounted) return;
    r.fold((_) => Toast.show(context, 'Marked as no-show'), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _great(SessionGuestVm g) async {
    final r = await ref.read(hostRepositoryProvider).giveGreatGuest(g.guest.id);
    if (!mounted) return;
    r.fold(
      (_) => Toast.show(context, '${g.guest.name.split(' ').first} got a Great Guest award', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(hostSessionProvider(widget.slotId));
    final now = ref.watch(clockProvider).now();
    return AppScaffold(
      topBar: TopBar(title: 'Check in guests', subtitle: session.value?.experience.title, fallbackRoute: Routes.host),
      body: AsyncView<SessionVm?>(
        value: session,
        onRetry: () => ref.invalidate(hostSessionProvider(widget.slotId)),
        skeleton: const SkeletonList(count: 5),
        isEmpty: (s) => s == null,
        empty: const EmptyState(icon: Icons.event_busy_outlined, title: 'Session not found', message: 'It may have been cancelled.'),
        builder: (context, s) {
          final vm = s!;
          final canNoShow = !now.isBefore(vm.slot.startsAt.add(const Duration(minutes: 30)));
          final active = vm.guests.where((g) => g.guest.status != GuestStatus.cancelled).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(vm.slot.startsAt.dayTime, style: AppText.bodyMuted),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[Expanded(child: Text('${vm.checkedIn} of ${active.length} here', style: AppText.h2))],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ProgressBar(
                      height: 18,
                      value: active.isEmpty ? 0 : vm.checkedIn / active.length,
                      color: AppColors.green,
                      semanticLabel: '${vm.checkedIn} of ${active.length} checked in',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    HostStatusPicker(slot: vm.slot, explain: true),
                    if (_camera && _cameraSupported)
                      ClipRRect(
                        borderRadius: AppRadii.cardR,
                        child: SizedBox(
                          height: 280,
                          child: MobileScanner(
                            onDetect: (c) {
                              final raw = c.barcodes.firstOrNull?.rawValue;
                              if (raw != null) _checkIn(qrToken: raw);
                            },
                            errorBuilder: (context, e) => ColoredBox(
                              color: AppColors.ink,
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  child: Text(
                                    'Camera unavailable. Use “Demo” or check guests in by name below.',
                                    style: AppText.body.copyWith(color: AppColors.onInk),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_camera && _cameraSupported) const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        if (_cameraSupported) ...<Widget>[
                          Expanded(
                            child: AppButton(
                              variant: AppButtonVariant.sun,
                              label: _camera ? 'Close camera' : 'Scan QR',
                              icon: Icons.qr_code_scanner_rounded,
                              onPressed: () => setState(() => _camera = !_camera),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: AppButton.secondary(label: 'Demo', icon: Icons.bolt_rounded, loading: _busy, onPressed: _busy ? null : () => _simulate(vm)),
                        ),
                      ],
                    ),
                    AnimatedSwitcher(
                      duration: AppDurations.state,
                      child: _last == null
                          ? const SizedBox(height: AppSpacing.lg)
                          : Padding(
                              key: ValueKey<String>('${_last!.guestName}${_last!.xpAwarded}'),
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                              child: AppCard(
                                color: _last!.alreadyCheckedIn ? AppColors.sunLight : AppColors.greenLight,
                                shadow: false,
                                child: Row(
                                  children: <Widget>[
                                    const SizedBox(
                                      width: 48,
                                      height: 48,
                                      child: TicketTear(child: AppLottie(AppLotties.successTick, decorative: false, semanticLabel: 'Checked in')),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            _last!.alreadyCheckedIn ? '${_last!.guestName} was already in' : '${_last!.guestName} is checked in',
                                            style: AppText.bodyStrong,
                                          ),
                                          if (!_last!.alreadyCheckedIn)
                                            Text(
                                              <String>[
                                                if (gameOn(ref, LaterGame.xpLevels)) '+${_last!.xpAwarded} XP for them',
                                                if (_last!.areaName != null) '${_last!.areaName} ${_last!.areaProgress ?? ''}'.trim(),
                                                if (_last!.stamp != null) '${_last!.stamp} stamp!',
                                              ].join(' · '),
                                              style: AppText.caption,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                    if (active.isEmpty)
                      const EmptyState(
                        compact: true,
                        icon: Icons.people_outline_rounded,
                        title: 'No guests booked',
                        message: 'Guests appear here as soon as they book.',
                      )
                    else
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: <Widget>[
                            for (final (i, g) in active.indexed) ...<Widget>[
                              if (i > 0) const Divider(height: 1, color: AppColors.divider),
                              _GuestRow(
                                vm: g,
                                canNoShow: canNoShow,
                                onCheckIn: () => _checkIn(guestId: g.guest.id),
                                onNoShow: () => _noShow(g),
                                onGreat: () => _great(g),
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (!canNoShow) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      InfoNote('No-shows can be marked from ${vm.slot.startsAt.add(const Duration(minutes: 30)).time}. They don’t get a refund.'),
                    ],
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

class _GuestRow extends StatelessWidget {
  const _GuestRow({required this.vm, required this.canNoShow, required this.onCheckIn, required this.onNoShow, required this.onGreat});

  final SessionGuestVm vm;
  final bool canNoShow;
  final VoidCallback onCheckIn;
  final VoidCallback onNoShow;
  final VoidCallback onGreat;

  @override
  Widget build(BuildContext context) {
    final g = vm.guest;
    final status = switch (g.status) {
      GuestStatus.checkedIn => ('Here ${g.checkedInAt?.time ?? ''}'.trim(), AppColors.greenLight),
      GuestStatus.noShow => ('No-show', AppColors.dangerLight),
      _ => ('Booked', AppColors.line),
    };
    final stacked = AppResponsive.stacks(context);
    final actions = <Widget>[
      if (g.status == GuestStatus.booked) ...<Widget>[
        if (canNoShow) AppButton.ghost(label: 'No-show', onPressed: onNoShow),
        AppButton.secondary(label: 'Check in', expand: false, onPressed: onCheckIn),
      ] else if (g.status == GuestStatus.checkedIn && !vm.greatGuest)
        AppIconButton(icon: Icons.star_rounded, label: 'Give ${g.name} a Great Guest award', onPressed: onGreat),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Avatar(name: g.name, size: AppSizes.avatarMd),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(g.name + (g.isOrganiser ? ' · organiser' : ''), style: AppText.bodyStrong),
                if (g.note != null && g.note!.isNotEmpty) Text(g.note!, style: AppText.caption),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    StatusPill(label: status.$1, color: status.$2),
                    if (vm.greatGuest) const StatusPill(label: 'Great Guest', icon: Icons.star_rounded, color: AppColors.sunLight),
                  ],
                ),
                // Large text puts these under the name, so neither is squeezed.
                if (stacked) Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: actions),
              ],
            ),
          ),
          if (!stacked) ...actions,
        ],
      ),
    );
  }
}
