import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/hosts/star_host_rules.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// A host cancels one session: why, another date for guests, what is refunded
/// and what it does to their Star Host status.
class CancelSessionScreen extends ConsumerStatefulWidget {
  const CancelSessionScreen({super.key, required this.slotId});

  final String slotId;

  @override
  ConsumerState<CancelSessionScreen> createState() => _CancelSessionScreenState();
}

class _CancelSessionScreenState extends ConsumerState<CancelSessionScreen> {
  static const String _weather = 'Heavy rain or weather warning';
  static const String _other = 'Something else';
  static const List<String> _reasons = <String>[_weather, 'I’m unwell', 'Safety concern', 'Too few guests', _other];

  final _own = TextEditingController();
  String _reason = _weather;
  bool _offer = true;
  String? _date;
  bool _busy = false;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _leave() => context.canPop() ? context.pop() : context.go(Routes.hostCalendar);

  Slot? _offered(CancelSessionVm vm) => !_offer ? null : vm.otherDates.where((s) => s.id == _date).firstOrNull ?? vm.otherDates.firstOrNull;

  Future<void> _cancel(CancelSessionVm vm) async {
    final reason = _reason == _other ? _own.text.trim() : _reason;
    if (reason.isEmpty) {
      Toast.show(context, 'Tell guests why you’re cancelling.', kind: ToastKind.error);
      return;
    }
    final to = _offered(vm);
    final ok = await ConfirmDialog.show(
      context,
      title: 'Cancel this session?',
      message: vm.guests == 0
          ? 'No one has booked yet. You can’t undo this.'
          : to == null
          ? 'Everyone gets a full refund. You can’t undo this.'
          : 'We offer guests ${to.startsAt.dayTime} and refund anyone who can’t make it. You can’t undo this.',
      confirmLabel: 'Cancel session',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(hostRepositoryProvider).cancelSession(widget.slotId, reason, offerSlotId: to?.id);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (n) {
        Toast.show(
          context,
          n == 0
              ? 'Session cancelled'
              : to == null
              ? 'Session cancelled. ${_guests(n)} refunded in full.'
              : 'Session cancelled. ${_guests(n)} told about the new date.',
          kind: ToastKind.success,
        );
        _leave();
      },
      (f) {
        Toast.show(context, f.message, kind: ToastKind.error);
        ref.invalidate(cancelPreviewProvider(widget.slotId));
      },
    );
  }

  static String _guests(int n) => n == 1 ? '1 guest' : '$n guests';

  static String _percent(int bps) => '${(bps / 100).toStringAsFixed(1)}%';

  @override
  Widget build(BuildContext context) {
    final preview = ref.watch(cancelPreviewProvider(widget.slotId));
    final vm = preview.value;
    return AppScaffold(
      topBar: TopBar(
        kicker: vm?.slot.startsAt.dayTime,
        title: 'Cancel this session?',
        highlight: 'Cancel',
        subtitle: vm == null
            ? null
            : vm.guests == 0
            ? '${vm.experience.title} · no bookings yet'
            : '${vm.experience.title} · ${_guests(vm.guests)} in ${vm.bookings} ${vm.bookings == 1 ? 'booking' : 'bookings'}',
        fallbackRoute: Routes.hostCalendar,
      ),
      bottomBar: vm == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppButton.danger(
                  tall: true,
                  label: vm.guests == 0
                      ? 'Cancel session'
                      : _offered(vm) == null
                      ? 'Cancel and refund ${_guests(vm.guests)}'
                      : 'Cancel and offer the new date',
                  loading: _busy,
                  onPressed: _busy ? null : () => _cancel(vm),
                ),
                if (vm.guests == 0)
                  AppButton.ghost(label: 'Keep it', expand: true, onPressed: _leave)
                else
                  AppButton.ghost(label: 'Message the guests instead', expand: true, onPressed: () => context.go(Routes.hostMessages)),
              ],
            ),
      body: AsyncView<CancelSessionVm>(
        value: preview,
        onRetry: () => ref.invalidate(cancelPreviewProvider(widget.slotId)),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, vm) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xl),
          children: <Widget>[
            ContentWidth(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: vm.guests == 0 ? _empty() : _body(vm)),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _empty() => const <Widget>[
    InfoNote('No one has booked, so there’s nothing to refund and this doesn’t count against your Star Host status.', icon: Icons.check_circle_outline_rounded),
  ];

  List<Widget> _body(CancelSessionVm vm) {
    final to = _offered(vm);
    return <Widget>[
      const Text('Why are you cancelling?', style: AppText.title),
      const Text('Guests see this reason', style: AppText.caption),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[for (final r in _reasons) AppChip(label: r, selected: _reason == r, onTap: () => setState(() => _reason = r))],
      ),
      if (_reason == _other) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Tell guests why',
          controller: _own,
          maxLength: 140,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
        ),
      ],
      const SizedBox(height: AppSpacing.lg),
      if (vm.otherDates.isEmpty)
        InfoNote(
          vm.movingGuests == 0
              ? 'No one has paid in full yet, so there’s no one to move.'
              : 'To offer another date, first add a session with room for ${_guests(vm.movingGuests)}.',
          icon: Icons.event_outlined,
        )
      else
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ToggleRow(
                title: to == null ? 'Offer guests another date first' : 'Offer guests ${to.startsAt.dayTime} first',
                subtitle: 'They can move for free in one tap. No answer in 24 hours means a full refund.',
                value: _offer,
                onChanged: (v) => setState(() => _offer = v),
              ),
              if (_offer && vm.otherDates.length > 1) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final s in vm.otherDates)
                      AppChip(label: s.startsAt.dayTime, dense: true, selected: s.id == to?.id, onTap: () => setState(() => _date = s.id)),
                  ],
                ),
              ],
            ],
          ),
        ),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            KeyValueRow(label: to == null ? 'Refunded to guests' : 'Refunded if no one moves', value: '${Money.format(vm.refundPaise)} · in full'),
            KeyValueRow(label: to == null ? 'Not paid out to you' : 'You lose, if no one moves', value: Money.format(vm.hostSharePaise)),
            const SizedBox(height: AppSpacing.xs),
            const Text('We tell guests straight away and close the session. Refunded guests also get a ₹200 credit from Elsewhrr.', style: AppText.caption),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        color: AppColors.sunLight,
        shadow: false,
        border: Border.all(width: AppSizes.outline),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppIcon(_reason == _weather ? Icons.thunderstorm_outlined : Icons.workspace_premium_outlined, size: AppSizes.iconMd),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                _reason == _weather
                    ? 'If there’s an official weather warning, our team makes sure this doesn’t count against your Star Host status.'
                    : 'This counts as a host cancellation. Your rate goes from ${_percent(vm.rateBps)} to ${_percent(vm.rateAfterBps)}. '
                          'Star Hosts stay at ${_percent(StarHostRules.maxCancellationBps)} or less.',
                style: AppText.small,
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
