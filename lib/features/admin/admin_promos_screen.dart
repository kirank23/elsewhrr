import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/ids.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import '../common/customer_providers.dart';
import 'admin_page.dart';

/// Promo codes with usage, budget burn, create/edit and pause/resume.
class AdminPromosScreen extends ConsumerWidget {
  const AdminPromosScreen({super.key});

  static String describe(PromoCode p) {
    final off = p.type == PromoType.percent
        ? '${p.percentOff}% off${p.maxDiscountPaise == null ? '' : ' up to ${Money.format(p.maxDiscountPaise!)}'}'
        : '${Money.format(p.amountOffPaise ?? 0)} off';
    return <String>[
      off,
      if (p.minOrderPaise > 0) 'min ${Money.format(p.minOrderPaise)}',
      if (p.minGuests > 1) '${p.minGuests}+ guests',
      if (p.firstBookingOnly) 'first booking',
      '${p.fundedBy.dbValue}-funded',
    ].join(' · ');
  }

  Future<void> _edit(BuildContext context, PromoCode? p) async {
    final saved = await BottomSheetX.show<PromoCode>(
      context,
      title: p == null ? 'New promo code' : 'Edit ${p.code}',
      builder: (_) => _PromoSheet(initial: p),
    );
    if (saved != null && context.mounted) Toast.show(context, '${saved.code} saved', kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(adminPromosProvider);
    final now = ref.watch(clockProvider).now();
    return AdminPage(
      title: 'Promo codes',
      actions: <Widget>[AppIconButton(icon: Icons.add_rounded, label: 'New promo code', onPressed: () => _edit(context, null))],
      body: AsyncView<List<PromoStatsVm>>(
        value: promos,
        onRetry: () => ref.invalidate(adminPromosProvider),
        skeleton: const SkeletonList(count: 5),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.local_offer_outlined,
          title: 'No promo codes',
          message: 'Create one to run a campaign.',
          actionLabel: 'New promo code',
          onAction: () => _edit(context, null),
        ),
        builder: (context, list) => AdminBody(
          children: <Widget>[
            for (final s in list)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => _edit(context, s.promo),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(s.promo.code, style: AppText.title),
                                Text(s.promo.title, style: AppText.small),
                              ],
                            ),
                          ),
                          Semantics(
                            label: '${s.promo.code} active',
                            child: Switch(
                              value: s.promo.isActive,
                              activeTrackColor: AppColors.success,
                              onChanged: (v) => adminAction(
                                context,
                                () => ref.read(adminRepositoryProvider).setPromoActive(s.promo.id, v),
                                v ? '${s.promo.code} resumed' : '${s.promo.code} paused',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(describe(s.promo), style: AppText.caption),
                      Text(
                        '${s.promo.startsAt.longDate} – ${s.promo.endsAt.longDate}${s.promo.endsAt.isBefore(now) ? ' (ended)' : ''}',
                        style: AppText.caption,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.lg,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          Text(
                            '${s.redemptions} uses${s.promo.totalLimit == null ? '' : ' of ${s.promo.totalLimit}'}',
                            style: AppText.small.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text('${Money.format(s.discountGivenPaise)} given', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                      if (s.promo.budgetPaise != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        ProgressBar(
                          value: (s.discountGivenPaise / s.promo.budgetPaise!).clamp(0, 1),
                          color: s.discountGivenPaise >= s.promo.budgetPaise! * 0.9 ? AppColors.danger : AppColors.sun,
                          semanticLabel: 'Budget used',
                        ),
                        Text('Budget ${Money.format(s.promo.budgetPaise!)}', style: AppText.caption),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PromoSheet extends ConsumerStatefulWidget {
  const _PromoSheet({this.initial});

  final PromoCode? initial;

  @override
  ConsumerState<_PromoSheet> createState() => _PromoSheetState();
}

class _PromoSheetState extends ConsumerState<_PromoSheet> {
  late final _code = TextEditingController(text: widget.initial?.code ?? '');
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _value = TextEditingController(
    text: widget.initial == null
        ? ''
        : (widget.initial!.type == PromoType.percent ? '${widget.initial!.percentOff ?? ''}' : '${(widget.initial!.amountOffPaise ?? 0) ~/ 100}'),
  );
  late final _cap = TextEditingController(text: widget.initial?.maxDiscountPaise == null ? '' : '${widget.initial!.maxDiscountPaise! ~/ 100}');
  late final _budget = TextEditingController(text: widget.initial?.budgetPaise == null ? '' : '${widget.initial!.budgetPaise! ~/ 100}');
  late PromoType _type = widget.initial?.type ?? PromoType.percent;
  late FundedBy _funded = widget.initial?.fundedBy ?? FundedBy.platform;
  late bool _first = widget.initial?.firstBookingOnly ?? false;
  late int _minGuests = widget.initial?.minGuests ?? 1;
  late String? _cityId = widget.initial?.cityId;
  int _weeks = 4;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in <TextEditingController>[_code, _title, _value, _cap, _budget]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _rupees(TextEditingController c) => int.tryParse(c.text.trim()) == null ? null : int.parse(c.text.trim()) * 100;

  Future<void> _save() async {
    final now = ref.read(clockProvider).now();
    final v = int.tryParse(_value.text.trim()) ?? 0;
    final base = widget.initial;
    final promo = PromoCode(
      id: base?.id ?? Ids.uuid(),
      code: _code.text.trim().toUpperCase(),
      title: _title.text.trim(),
      description: base?.description,
      type: _type,
      percentOff: _type == PromoType.percent ? v : null,
      maxDiscountPaise: _type == PromoType.percent ? _rupees(_cap) : null,
      amountOffPaise: _type == PromoType.fixed ? v * 100 : null,
      minOrderPaise: base?.minOrderPaise ?? 0,
      minGuests: _minGuests,
      firstBookingOnly: _first,
      stacksWithDeals: base?.stacksWithDeals ?? false,
      cityId: _cityId,
      categoryId: base?.categoryId,
      questId: base?.questId,
      perUserLimit: base?.perUserLimit ?? 1,
      totalLimit: base?.totalLimit,
      usedCount: base?.usedCount ?? 0,
      fundedBy: _funded,
      budgetPaise: _rupees(_budget),
      startsAt: base?.startsAt ?? now,
      endsAt: base?.endsAt ?? now.add(Duration(days: _weeks * 7)),
      isActive: base?.isActive ?? true,
    );
    setState(() => _busy = true);
    final r = await ref.read(adminRepositoryProvider).savePromo(promo);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((p) => Navigator.of(context).pop(p), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final digits = <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(
              label: 'Code',
              controller: _code,
              hint: 'MONSOON20',
              textCapitalization: TextCapitalization.characters,
              inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')), LengthLimitingTextInputFormatter(16)],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Title customers see', controller: _title),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                AppChip(label: '% off', selected: _type == PromoType.percent, onTap: () => setState(() => _type = PromoType.percent)),
                AppChip(label: '₹ off', selected: _type == PromoType.fixed, onTap: () => setState(() => _type = PromoType.fixed)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    label: _type == PromoType.percent ? 'Percent off' : 'Amount off (₹)',
                    controller: _value,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                  ),
                ),
                if (_type == PromoType.percent) ...<Widget>[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(label: 'Max off (₹)', controller: _cap, keyboardType: TextInputType.number, inputFormatters: digits),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Budget (₹, optional)', controller: _budget, keyboardType: TextInputType.number, inputFormatters: digits),
            const SizedBox(height: AppSpacing.md),
            Text('Who pays for the discount', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                AppChip(label: 'Wanderture', selected: _funded == FundedBy.platform, onTap: () => setState(() => _funded = FundedBy.platform)),
                AppChip(label: 'Host', selected: _funded == FundedBy.host, onTap: () => setState(() => _funded = FundedBy.host)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('City', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                AppChip(label: 'All cities', selected: _cityId == null, onTap: () => setState(() => _cityId = null)),
                for (final c in cities) AppChip(label: c.name, selected: _cityId == c.id, onTap: () => setState(() => _cityId = c.id)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                const Expanded(child: Text('Minimum guests', style: AppText.body)),
                AppIconButton(icon: Icons.remove_rounded, label: 'Fewer guests', onPressed: _minGuests <= 1 ? null : () => setState(() => _minGuests--)),
                SizedBox(
                  width: 36,
                  child: Text('$_minGuests', style: AppText.title, textAlign: TextAlign.center),
                ),
                AppIconButton(icon: Icons.add_rounded, label: 'More guests', onPressed: _minGuests >= 10 ? null : () => setState(() => _minGuests++)),
              ],
            ),
            ToggleRow(title: 'First booking only', value: _first, onChanged: (v) => setState(() => _first = v)),
            if (widget.initial == null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text('Runs for', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: <Widget>[
                  for (final w in <int>[1, 2, 4, 8])
                    AppChip(label: '$w ${w == 1 ? 'week' : 'weeks'}', selected: _weeks == w, onTap: () => setState(() => _weeks = w)),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Save', loading: _busy, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}
