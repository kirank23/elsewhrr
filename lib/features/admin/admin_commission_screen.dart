import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import '../common/customer_providers.dart';
import 'admin_page.dart';

/// Commission rules (versioned, never edited in place), scheduled changes
/// with notice, and a "check a booking" calculator. Read-only unless the
/// signed-in admin has admin_finance.
class AdminCommissionScreen extends ConsumerWidget {
  const AdminCommissionScreen({super.key});

  static String scopeLabel(CommissionScope s) => switch (s) {
    CommissionScope.standard => 'Standard',
    CommissionScope.category => 'Category',
    CommissionScope.host => 'Host-specific',
    CommissionScope.starHost => 'Star Host',
    CommissionScope.deal => 'Deal',
  };

  Future<void> _schedule(BuildContext context, WidgetRef ref) async {
    final ok = await BottomSheetX.show<bool>(context, title: 'Schedule a rate change', builder: (_) => const _ScheduleSheet());
    if (ok == true && context.mounted) Toast.show(context, 'Change scheduled. Affected hosts have been notified.', kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(commissionRulesProvider);
    final finance = ref.watch(sessionProvider).value?.isFinanceAdmin ?? false;
    final now = ref.watch(clockProvider).now();
    final cats = <String, String>{for (final c in ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[]) c.id: c.name};
    final hosts = ref.watch(hostNamesProvider).value ?? const <String, String>{};
    return AdminPage(
      title: 'Commission and fees',
      actions: <Widget>[if (finance) AppIconButton(icon: Icons.add_rounded, label: 'Schedule a rate change', onPressed: () => _schedule(context, ref))],
      body: AsyncView<List<CommissionRule>>(
        value: rules,
        onRetry: () => ref.invalidate(commissionRulesProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, all) {
          String target(CommissionRule r) => switch (r.scope) {
            CommissionScope.category => cats[r.categoryId] ?? 'Category',
            CommissionScope.host => hosts[r.hostId] ?? 'Host-specific',
            _ => scopeLabel(r.scope),
          };
          bool effective(CommissionRule r) => !now.isBefore(r.effectiveFrom) && (r.effectiveTo == null || now.isBefore(r.effectiveTo!));
          final current = all.where(effective).toList()..sort((a, b) => a.scope.index.compareTo(b.scope.index));
          final scheduled = all.where((r) => r.effectiveFrom.isAfter(now)).toList()..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
          final past = all.where((r) => r.effectiveTo != null && !now.isBefore(r.effectiveTo!)).toList()
            ..sort((a, b) => b.effectiveTo!.compareTo(a.effectiveTo!));
          return AdminBody(
            children: <Widget>[
              if (!finance)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppCard(
                    color: AppColors.skyLight,
                    shadow: false,
                    child: Row(
                      children: <Widget>[
                        AppIcon(Icons.lock_outline_rounded),
                        SizedBox(width: AppSpacing.md),
                        Expanded(child: Text('Read-only. Changing commission needs the finance admin role.', style: AppText.small)),
                      ],
                    ),
                  ),
                ),
              SettingsGroup(
                children: <Widget>[
                  ToggleRow(
                    title: 'Hosts’ own links',
                    subtitle: 'A new customer’s first booking from a host’s link has no commission. The host pays exactly what Razorpay charges.',
                    icon: Icons.link_rounded,
                    value: ref.watch(hostLinksOnProvider).value ?? true,
                    onChanged: finance
                        ? (v) => adminAction(context, () => ref.read(adminRepositoryProvider).setHostLinksOn(v), v ? 'Host links are on' : 'Host links are off')
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const _CheckBooking(),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'In effect now',
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
              ),
              AdminGrid(
                children: <Widget>[
                  for (final r in current)
                    StatTile(
                      label: target(r),
                      value: Money.formatBps(r.rateBps),
                      caption: 'v${r.version} since ${r.effectiveFrom.longDate}',
                      icon: Icons.percent_rounded,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Scheduled',
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
              ),
              if (scheduled.isEmpty)
                const Text('No changes scheduled.', style: AppText.bodyMuted)
              else
                for (final r in scheduled)
                  AdminRow(
                    leading: const AppIcon(Icons.schedule_rounded),
                    title: '${target(r)} → ${Money.formatBps(r.rateBps)}',
                    subtitle: 'From ${r.effectiveFrom.longDate}${r.reason == null ? '' : ' · ${r.reason}'}',
                    trailing: finance
                        ? AppButton.ghost(
                            label: 'Cancel',
                            onPressed: () async {
                              final ok = await ConfirmDialog.show(
                                context,
                                title: 'Cancel this change?',
                                message: 'Hosts who were told about it will get a notice that it’s off.',
                                confirmLabel: 'Cancel change',
                                destructive: true,
                              );
                              if (ok && context.mounted) {
                                await adminAction(context, () => ref.read(commissionRepositoryProvider).cancelScheduled(r.id), 'Scheduled change cancelled');
                              }
                            },
                          )
                        : null,
                  ),
              if (past.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Previous versions',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                ShowMore<CommissionRule>(
                  items: past,
                  resetKey: null,
                  builder: (context, shown) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final r in shown)
                        AdminRow(
                          leading: const AppIcon(Icons.history_rounded, color: AppColors.muted),
                          title: '${target(r)} · ${Money.formatBps(r.rateBps)} (v${r.version})',
                          subtitle: '${r.effectiveFrom.longDate} – ${r.effectiveTo!.longDate}${r.reason == null ? '' : ' · ${r.reason}'}',
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CheckBooking extends ConsumerStatefulWidget {
  const _CheckBooking();

  @override
  ConsumerState<_CheckBooking> createState() => _CheckBookingState();
}

class _CheckBookingState extends ConsumerState<_CheckBooking> {
  final _c = TextEditingController();
  BookingCommissionCheck? _result;
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_c.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final r = await ref.read(commissionRepositoryProvider).checkBooking(_c.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = r.valueOrNull;
    });
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('Check a booking', style: AppText.title),
          const Text('See exactly which rule and rate a booking used.', style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  label: 'Booking code',
                  controller: _c,
                  hint: 'EL-XXXXXX',
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _check(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(label: 'Check', expand: false, loading: _busy, onPressed: _busy ? null : _check),
            ],
          ),
          if (r != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text('${r.booking.code} · ${r.experienceTitle} · ${r.hostName}', style: AppText.bodyStrong),
            KeyValueRow(label: 'Rule', value: '${AdminCommissionScreen.scopeLabel(r.rule.scope)} v${r.rule.version}'),
            KeyValueRow(label: 'Rate', value: r.booking.viaHostLink ? 'Host’s link, payment fee only' : Money.formatBps(r.booking.commissionRateBps)),
            KeyValueRow(label: 'Base', value: Money.format(r.booking.commissionBasePaise)),
            KeyValueRow(label: r.booking.viaHostLink ? 'Payment fee' : 'Commission', value: Money.format(r.booking.commissionPaise), emphasis: true),
            KeyValueRow(
              label: r.booking.viaHostLink ? 'GST on the payment fee' : 'GST on commission',
              value: Money.format(r.booking.commissionBasePaise - r.booking.commissionPaise - r.booking.hostSharePaise),
            ),
            KeyValueRow(label: 'Host share', value: Money.format(r.booking.hostSharePaise)),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.ghost(label: 'Open booking', onPressed: () => context.push(Routes.adminBooking(r.booking.id))),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleSheet extends ConsumerStatefulWidget {
  const _ScheduleSheet();

  @override
  ConsumerState<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends ConsumerState<_ScheduleSheet> {
  CommissionScope _scope = CommissionScope.standard;
  String? _categoryId;
  String? _hostId;
  String _hostText = '';
  final _rate = TextEditingController();
  final _reason = TextEditingController();
  int _days = 30;
  bool _busy = false;

  @override
  void dispose() {
    _rate.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _bps {
    final v = double.tryParse(_rate.text.trim());
    if (v == null) return null;
    return (v * 100).round();
  }

  Future<void> _save() async {
    final bps = _bps;
    if (bps == null) return;
    setState(() => _busy = true);
    final from = startOfIstDay(ref.read(clockProvider).now()).add(Duration(days: _days));
    final r = await ref
        .read(commissionRepositoryProvider)
        .scheduleChange(
          scope: _scope,
          categoryId: _scope == CommissionScope.category ? _categoryId : null,
          hostId: _scope == CommissionScope.host ? _hostId : null,
          rateBps: bps,
          effectiveFrom: from,
          reason: _reason.text.trim(),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) => Navigator.of(context).pop(true), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final bps = _bps;
    final valid =
        bps != null &&
        bps > 0 &&
        bps <= 5000 &&
        _reason.text.trim().length >= 3 &&
        (_scope != CommissionScope.category || _categoryId != null) &&
        (_scope != CommissionScope.host || _hostId != null);
    final hosts =
        (ref.watch(hostNamesProvider).value ?? const <String, String>{}).entries
            .where((h) => h.key == _hostId || h.value.toLowerCase().contains(_hostText))
            .toList()
          ..sort((a, b) => a.key == _hostId ? -1 : (b.key == _hostId ? 1 : a.value.compareTo(b.value)));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('A new version is created; old bookings keep their rate. Raises need at least 30 days’ notice.', style: AppText.smallMuted),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final s in <CommissionScope>[
                  CommissionScope.standard,
                  CommissionScope.category,
                  CommissionScope.host,
                  CommissionScope.starHost,
                  CommissionScope.deal,
                ])
                  AppChip(label: AdminCommissionScreen.scopeLabel(s), selected: _scope == s, onTap: () => setState(() => _scope = s)),
              ],
            ),
            if (_scope == CommissionScope.category) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final c in cats) AppChip(label: c.name, selected: _categoryId == c.id, onTap: () => setState(() => _categoryId = c.id)),
                ],
              ),
            ],
            if (_scope == CommissionScope.host) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Find a host', hint: 'Name', onChanged: (v) => setState(() => _hostText = v.trim().toLowerCase())),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final h in hosts.take(8)) AppChip(label: h.value, selected: _hostId == h.key, onTap: () => setState(() => _hostId = h.key)),
                ],
              ),
              if (hosts.length > 8) Text('${hosts.length - 8} more. Type a name to narrow it down.', style: AppText.caption),
            ],
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'New rate (%)',
              controller: _rate,
              hint: 'e.g. 17.5',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Takes effect in', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                for (final d in <int>[7, 30, 60]) AppChip(label: '$d days', selected: _days == d, onTap: () => setState(() => _days = d)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Reason (hosts see this)', controller: _reason, onChanged: (_) => setState(() {})),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Schedule change', loading: _busy, onPressed: valid && !_busy ? _save : null),
          ],
        ),
      ),
    );
  }
}
