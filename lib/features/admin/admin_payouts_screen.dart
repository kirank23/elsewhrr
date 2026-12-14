import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Payouts by status; finance admins can release scheduled ones in bulk.
class AdminPayoutsScreen extends ConsumerStatefulWidget {
  const AdminPayoutsScreen({super.key});

  @override
  ConsumerState<AdminPayoutsScreen> createState() => _AdminPayoutsScreenState();
}

class _AdminPayoutsScreenState extends ConsumerState<AdminPayoutsScreen> {
  PayoutStatus _status = PayoutStatus.scheduled;
  final Set<String> _picked = <String>{};
  bool _busy = false;

  Future<void> _release() async {
    final n = _picked.length;
    final ok = await ConfirmDialog.show(
      context,
      title: 'Release $n ${n == 1 ? 'payout' : 'payouts'}?',
      message: 'Money is sent to the hosts’ payout accounts.',
      confirmLabel: 'Release',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final done = await adminAction(context, () => ref.read(adminRepositoryProvider).releasePayouts(_picked.toList()), '$n released');
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (done) _picked.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final finance = ref.watch(sessionProvider).value?.isFinanceAdmin ?? false;
    final list = ref.watch(adminPayoutsProvider(_status));
    final canRelease = finance && _status == PayoutStatus.scheduled;
    final rows = list.value ?? const <AdminPayoutVm>[];
    final pickedTotal = rows.where((p) => _picked.contains(p.payout.id)).fold<int>(0, (a, p) => a + p.payout.amountPaise);
    return AdminPage(
      title: 'Payouts',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChipRow(
            children: <Widget>[
              for (final (s, label) in <(PayoutStatus, String)>[
                (PayoutStatus.scheduled, 'Ready to release'),
                (PayoutStatus.onHold, 'On hold'),
                (PayoutStatus.paid, 'Paid'),
                (PayoutStatus.reversed, 'Reversed'),
              ])
                AppChip(
                  label: label,
                  selected: _status == s,
                  onTap: () => setState(() {
                    _status = s;
                    _picked.clear();
                  }),
                ),
            ],
          ),
          if (canRelease && rows.isNotEmpty)
            Padding(
              padding: AppSpacing.pageInsets,
              child: ContentWidth(
                maxWidth: 1200,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    AppButton.ghost(
                      label: _picked.length == rows.length ? 'Clear' : 'Select all',
                      size: AppButtonSize.small,
                      onPressed: () => setState(() => _picked.length == rows.length ? _picked.clear() : _picked.addAll(rows.map((p) => p.payout.id))),
                    ),
                    AppButton(
                      label: _picked.isEmpty ? 'Release' : 'Release ${Money.format(pickedTotal)}',
                      expand: false,
                      size: AppButtonSize.small,
                      loading: _busy,
                      onPressed: _picked.isEmpty || _busy ? null : _release,
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: AsyncView<List<AdminPayoutVm>>(
              value: list,
              onRetry: () => ref.invalidate(adminPayoutsProvider(_status)),
              skeleton: const SkeletonList(count: 6),
              isEmpty: (l) => l.isEmpty,
              empty: const EmptyState(icon: Icons.payments_outlined, title: 'Nothing here', message: 'No payouts with this status.'),
              builder: (context, list) => AdminBody(
                children: <Widget>[
                  if (_status == PayoutStatus.scheduled && !finance)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text('Releasing payouts needs the finance admin role.', style: AppText.caption),
                    ),
                  for (final p in list)
                    AdminRow(
                      leading: canRelease
                          ? Checkbox(
                              value: _picked.contains(p.payout.id),
                              activeColor: AppColors.ink,
                              onChanged: (v) => setState(() => v! ? _picked.add(p.payout.id) : _picked.remove(p.payout.id)),
                            )
                          : Avatar(name: p.hostName, size: AppSizes.avatarMd),
                      title: '${p.hostName} · ${Money.format(p.payout.amountPaise)}',
                      subtitle:
                          '${p.bookingCode} · ${p.experienceTitle} · ${p.payout.paidAt != null ? 'paid ${p.payout.paidAt!.dayTime}' : 'release ${p.payout.releaseAt.dayTime}'}',
                      pills: <Widget>[if (p.payout.gatewayTransferId != null) StatusPill(label: p.payout.gatewayTransferId!, color: AppColors.line)],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
