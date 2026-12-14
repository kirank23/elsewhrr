import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Pick sessions in the next 72 hours and a discount; see the live customer
/// price and your earning per seat before publishing.
class FillEmptySeatsScreen extends ConsumerStatefulWidget {
  const FillEmptySeatsScreen({super.key});

  @override
  ConsumerState<FillEmptySeatsScreen> createState() => _FillEmptySeatsScreenState();
}

class _FillEmptySeatsScreenState extends ConsumerState<FillEmptySeatsScreen> {
  final Set<String> _picked = <String>{};
  int _pct = 20;
  List<DealPreview>? _preview;
  bool _previewing = false;
  bool _creating = false;
  int _req = 0;

  Future<void> _refresh() async {
    if (_picked.isEmpty) {
      setState(() => _preview = null);
      return;
    }
    final req = ++_req;
    setState(() => _previewing = true);
    final r = await ref.read(hostRepositoryProvider).previewDeals(_picked.toList(), _pct);
    if (!mounted || req != _req) return;
    setState(() {
      _previewing = false;
      _preview = r.valueOrNull;
    });
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  Future<void> _create() async {
    final ok = (_preview ?? const <DealPreview>[]).where((p) => p.check.isOk).map((p) => p.slot.slot.id).toList();
    if (ok.isEmpty) return;
    setState(() => _creating = true);
    final r = await ref.read(hostRepositoryProvider).createDeals(ok, _pct);
    if (!mounted) return;
    setState(() => _creating = false);
    r.fold((n) {
      Toast.show(context, n == 1 ? 'Deal is live in Last-minute deals' : '$n deals are live in Last-minute deals', kind: ToastKind.success);
      ref.invalidate(emptySeatSlotsProvider);
      setState(() {
        _picked.clear();
        _preview = null;
      });
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final slots = ref.watch(emptySeatSlotsProvider);
    final titles = <String, String>{for (final l in ref.watch(hostListingsProvider).value ?? const <ListingVm>[]) l.experience.id: l.experience.title};
    final okCount = (_preview ?? const <DealPreview>[]).where((p) => p.check.isOk).length;
    return AppScaffold(
      topBar: const TopBar(title: 'Fill empty seats', fallbackRoute: Routes.host),
      bottomBar: _picked.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
                child: ContentWidth(
                  child: AppButton(
                    label: okCount == 0 ? 'Fix the issues above' : 'Publish $_pct% off on $okCount ${okCount == 1 ? 'session' : 'sessions'}',
                    loading: _creating,
                    onPressed: okCount == 0 || _creating || _previewing ? null : _create,
                  ),
                ),
              ),
            ),
      body: AsyncView<List<SlotVm>>(
        value: slots,
        onRetry: () => ref.invalidate(emptySeatSlotsProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.event_seat_rounded,
          title: 'No empty seats in the next 72 hours',
          message: 'Deals can only go on sessions starting soon. Nice work!',
          actionLabel: 'Back to Today',
          onAction: () => context.go(Routes.host),
        ),
        builder: (context, list) {
          final byId = <String, DealPreview>{for (final p in _preview ?? const <DealPreview>[]) p.slot.slot.id: p};
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text(
                      'Deals show in Last-minute deals and on your listing. The price customers see is the real one, and seats left are always the real number.',
                      style: AppText.bodyMuted,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Text('Discount', style: AppText.title),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final p in <int>[10, 20, 30, 40])
                          AppChip(
                            label: '$p% off',
                            selected: _pct == p,
                            onTap: () {
                              setState(() => _pct = p);
                              _refresh();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const Text('Sessions with empty seats', style: AppText.title),
                    const SizedBox(height: AppSpacing.sm),
                    for (final s in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _SlotRow(
                          vm: s,
                          title: titles[s.slot.experienceId] ?? 'Session',
                          picked: _picked.contains(s.slot.id),
                          preview: byId[s.slot.id],
                          onToggle: () {
                            setState(() => _picked.contains(s.slot.id) ? _picked.remove(s.slot.id) : _picked.add(s.slot.id));
                            _refresh();
                          },
                        ),
                      ),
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

class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.vm, required this.title, required this.picked, required this.preview, required this.onToggle});

  final SlotVm vm;
  final String title;
  final bool picked;
  final DealPreview? preview;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final p = preview;
    return AppCard(
      color: picked ? AppColors.sunLight : AppColors.surface,
      onTap: vm.hasDeal ? null : onToggle,
      semanticLabel: '$title, ${vm.slot.startsAt.dayTime}, ${vm.seatsLeft} seats left${vm.hasDeal ? ', already has a deal' : ''}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                vm.hasDeal ? Icons.local_offer_rounded : (picked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded),
                color: vm.hasDeal ? AppColors.success : AppColors.ink,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text('${vm.slot.startsAt.dayTime} · ${vm.seatsLeft} of ${vm.slot.capacity} seats left', style: AppText.caption),
                    if (vm.hasDeal) Text('${vm.deal!.percentOff}% deal already live', style: AppText.caption.copyWith(color: AppColors.success)),
                  ],
                ),
              ),
            ],
          ),
          if (picked && p != null) ...<Widget>[
            const Divider(color: AppColors.line, height: AppSpacing.xl),
            if (p.check.isOk) ...<Widget>[
              KeyValueRow(label: 'Customers pay', value: '${Money.format(p.check.dealPricePaise)} (was ${Money.format(p.check.referencePricePaise)})'),
              KeyValueRow(
                label: 'You earn per seat',
                value: Money.format(p.earningPerSeatPaise),
                hint: 'After ${Money.formatBps(p.rateBps)} deal commission',
                emphasis: true,
              ),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.danger),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(p.check.failure!.message, style: AppText.small.copyWith(color: AppColors.danger)),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
