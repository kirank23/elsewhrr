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

/// Promo codes with usage, budget burn, create/edit and pause/resume, and what
/// "Offers for you" shows on Home.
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

  Future<void> _delete(BuildContext context, WidgetRef ref, PromoStatsVm s) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Delete ${s.promo.code}?',
      message: s.redemptions == 0
          ? 'It stops working at once. This can’t be undone.'
          : 'It stops working at once. The ${s.redemptions} ${s.redemptions == 1 ? 'booking' : 'bookings'} that used it keep their discount. This can’t be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (ok && context.mounted) await adminAction(context, () => ref.read(adminRepositoryProvider).deletePromo(s.promo.id), '${s.promo.code} deleted');
  }

  Future<void> _edit(BuildContext context, PromoCode? p, {bool onHome = true, bool cardOffer = false}) async {
    final saved = await BottomSheetX.show<PromoCode>(
      context,
      title: p == null ? 'New promo code' : 'Edit ${p.code}',
      fullHeight: true,
      builder: (_) => _PromoSheet(initial: p, onHome: onHome, cardOffer: cardOffer),
    );
    if (saved != null && context.mounted) Toast.show(context, '${saved.code} saved', kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(adminPromosProvider);
    final now = ref.watch(clockProvider).now();
    return AdminPage(
      title: 'Offers and promo codes',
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
            SettingsGroup(
              children: <Widget>[
                ToggleRow(
                  title: 'Last-minute deals on Home',
                  subtitle: 'The first card under “Offers for you”. It shows only while there are deals.',
                  icon: Icons.bolt_rounded,
                  value: ref.watch(dealsOnHomeProvider).value ?? true,
                  onChanged: (v) => adminAction(
                    context,
                    () => ref.read(adminRepositoryProvider).setDealsOnHome(v),
                    v ? 'The deals card is on Home' : 'The deals card is hidden',
                  ),
                ),
                ToggleRow(
                  title: 'Scratch cards',
                  subtitle: 'Off hides every unscratched card. To stop just one, use its own switch below.',
                  icon: Icons.redeem_rounded,
                  value: ref.watch(scratchCardsOnProvider).value ?? true,
                  onChanged: (v) => adminAction(
                    context,
                    () => ref.read(adminRepositoryProvider).setScratchCardsOn(v),
                    v ? 'Scratch cards are on' : 'Scratch cards are off',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            for (final s in list)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => _edit(context, s.promo, onHome: s.onHome, cardOffer: s.isCardOffer),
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
                          if (!s.promo.requiresEntitlement)
                            AppIconButton(icon: Icons.delete_outline_rounded, label: 'Delete ${s.promo.code}', onPressed: () => _delete(context, ref, s)),
                          Semantics(
                            label: '${s.promo.code} active',
                            child: AppSwitch(
                              value: s.promo.isActive,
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
                        '${s.promo.startsAt.longDate} – ${s.promo.endsAt.longDate}${s.promo.endsAt.isBefore(now)
                            ? ' (ended)'
                            : s.promo.startsAt.isAfter(now)
                            ? ' (not started)'
                            : ''}${s.onHome ? ' · on Home' : ''} · ${s.isCardOffer ? 'card offer' : 'scratch card'}',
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
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          s.spent
                              ? 'Budget of ${Money.format(s.promo.budgetPaise!)} spent. The code has stopped.'
                              : '${Money.format((s.promo.budgetPaise! - s.discountGivenPaise).clamp(0, s.promo.budgetPaise!))} left of ${Money.format(s.promo.budgetPaise!)}',
                          style: AppText.caption.copyWith(color: s.spent ? AppColors.danger : null),
                        ),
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
  const _PromoSheet({this.initial, required this.onHome, required this.cardOffer});

  final PromoCode? initial;
  final bool onHome;
  final bool cardOffer;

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
  late final _minOrder = TextEditingController(text: (widget.initial?.minOrderPaise ?? 0) == 0 ? '' : '${widget.initial!.minOrderPaise ~/ 100}');
  late final _perUser = TextEditingController(text: '${widget.initial?.perUserLimit ?? 1}');
  late final _total = TextEditingController(text: widget.initial?.totalLimit == null ? '' : '${widget.initial!.totalLimit}');
  late bool _stacks = widget.initial?.stacksWithDeals ?? false;
  late bool _onHome = widget.onHome;
  late bool _cardOffer = widget.cardOffer;
  late DateTime _starts = widget.initial?.startsAt ?? ref.read(clockProvider).now();
  late DateTime _ends = widget.initial?.endsAt ?? _endOfDay(_starts.add(const Duration(days: 28)));
  bool _busy = false;

  @override
  void dispose() {
    for (final c in <TextEditingController>[_code, _title, _value, _cap, _budget, _minOrder, _perUser, _total]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _rupees(TextEditingController c) => int.tryParse(c.text.trim()) == null ? null : int.parse(c.text.trim()) * 100;

  /// The last minute of that day in India, so a code works all of its last day.
  static DateTime _endOfDay(DateTime t) => fromIst(t.ist.year, t.ist.month, t.ist.day, 23, 59);

  Future<void> _pick({required bool end}) async {
    final now = ref.read(clockProvider).now().ist;
    final at = (end ? _ends : _starts).ist;
    final first = DateTime(now.year - 1, now.month, now.day), last = DateTime(now.year + 3, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);
    final d = await showDatePicker(
      context: context,
      initialDate: day.isBefore(first) ? first : (day.isAfter(last) ? last : day),
      firstDate: first,
      lastDate: last,
      helpText: end ? 'Last day' : 'First day',
    );
    if (d == null || !mounted) return;
    setState(() {
      if (end) {
        _ends = fromIst(d.year, d.month, d.day, 23, 59);
      } else {
        _starts = fromIst(d.year, d.month, d.day);
      }
    });
  }

  Future<void> _save() async {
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
      minOrderPaise: _rupees(_minOrder) ?? 0,
      minGuests: _minGuests,
      firstBookingOnly: _first,
      stacksWithDeals: _stacks,
      cityId: _cityId,
      categoryId: base?.categoryId,
      requiresEntitlement: base?.requiresEntitlement ?? false,
      perUserLimit: (int.tryParse(_perUser.text) ?? 1).clamp(1, 1000),
      totalLimit: int.tryParse(_total.text),
      usedCount: base?.usedCount ?? 0,
      fundedBy: _funded,
      budgetPaise: _rupees(_budget),
      startsAt: _starts,
      endsAt: _ends,
      isActive: base?.isActive ?? true,
    );
    setState(() => _busy = true);
    final repo = ref.read(adminRepositoryProvider);
    final r = await repo.savePromo(promo);
    if (r.valueOrNull != null && _onHome != widget.onHome) await repo.setPromoOnHome(promo.id, _onHome);
    if (r.valueOrNull != null && _cardOffer != widget.cardOffer) await repo.setCardOffer(promo.id, _cardOffer);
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
            AppTextField(label: 'Budget (₹, optional)', controller: _budget, hint: 'e.g. 50000', keyboardType: TextInputType.number, inputFormatters: digits),
            const SizedBox(height: AppSpacing.xs),
            const Text('The code stops by itself once it has given this much off in total. Empty means no limit.', style: AppText.caption),
            const SizedBox(height: AppSpacing.md),
            Text('Who pays for the discount', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                AppChip(label: 'Elsewhrr', selected: _funded == FundedBy.platform, onTap: () => setState(() => _funded = FundedBy.platform)),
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
            ToggleRow(title: 'Works with last-minute deals', value: _stacks, onChanged: (v) => setState(() => _stacks = v)),
            ToggleRow(
              title: 'Bank or card offer',
              subtitle: 'Shown openly. Everything else is a scratch card. This doesn’t check which card the guest pays with.',
              value: _cardOffer,
              onChanged: (v) => setState(() => _cardOffer = v),
            ),
            ToggleRow(
              title: 'Show in “Offers for you”',
              subtitle: 'On Home, to people who can use it. Hidden codes still work.',
              value: _onHome,
              onChanged: (v) => setState(() => _onHome = v),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Valid', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                AppChip(label: 'From ${_starts.longDate}', icon: Icons.event_rounded, onTap: () => _pick(end: false)),
                AppChip(label: 'Till ${_ends.longDate}', icon: Icons.event_rounded, onTap: () => _pick(end: true)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Minimum order (₹, optional)', controller: _minOrder, keyboardType: TextInputType.number, inputFormatters: digits),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Uses per person', controller: _perUser, keyboardType: TextInputType.number, inputFormatters: digits),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Uses in total (optional)', controller: _total, keyboardType: TextInputType.number, inputFormatters: digits),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Save', loading: _busy, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}
