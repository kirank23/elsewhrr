import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/paging.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';
import 'earnings_statement_pdf.dart';

/// What the host is paid: the next payout, earnings month by month, and every
/// payout with search and filters.
class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  /// The chosen month, or null for the current one. [_allTime] wins.
  DateTime? _picked;
  bool _allTime = false;

  void _pick(DateTime? month) => setState(() {
        _allTime = month == null;
        _picked = month;
      });

  @override
  Widget build(BuildContext context) {
    final earnings = ref.watch(hostEarningsProvider);
    return AppScaffold(
      hasFloatingNav: true,
      topBar: const TopBar(title: 'Earnings', showBack: false),
      body: AsyncView<EarningsVm>(
        value: earnings,
        onRetry: () => ref.invalidate(hostEarningsProvider),
        skeleton: const SkeletonList(count: 5),
        builder: (context, vm) {
          final now = ref.watch(clockProvider).now().ist;
          final months = vm.months.isEmpty ? <MonthEarningsVm>[MonthEarningsVm(month: DateTime.utc(now.year, now.month))] : vm.months;
          final month = _allTime ? null : months.lastWhere((m) => m.month == _picked, orElse: () => months.last);
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _NextPayout(vm: vm, paidThisMonthPaise: months.last.paidPaise),
                    if (vm.payoutStatus != HostPayoutStatus.active) ...<Widget>[const SizedBox(height: AppSpacing.md), _PayoutSetup(status: vm.payoutStatus)],
                    const SizedBox(height: AppSpacing.xl),
                    _Months(months: months, selected: month, onPick: _pick),
                    const SizedBox(height: AppSpacing.xl),
                    _Payouts(month: month?.month),
                    const SizedBox(height: AppSpacing.xl),
                    SettingsGroup(
                      children: <Widget>[
                        SettingsRow(
                          title: 'Your commission: ${Money.formatBps(vm.rateBps)}',
                          subtitle: vm.rateBps > vm.starRateBps ? 'Star Hosts pay ${Money.formatBps(vm.starRateBps)}' : 'See how fees work',
                          icon: Icons.percent_rounded,
                          onTap: () => context.push(Routes.hostCommission),
                        ),
                      ],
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

/// The next Friday's money, with what's held and what has already gone out.
class _NextPayout extends StatelessWidget {
  const _NextPayout({required this.vm, required this.paidThisMonthPaise});

  final EarningsVm vm;
  final int paidThisMonthPaise;

  @override
  Widget build(BuildContext context) {
    Widget fact(String label, int paise) => Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppText.caption.copyWith(color: AppColors.mutedOnInk)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(Money.format(paise), style: AppText.h3.copyWith(color: AppColors.onInk)),
                ),
              ],
            ),
          ),
        );
    return AppCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('NEXT PAYOUT', style: AppText.overline.copyWith(color: AppColors.mutedOnInk)),
                    const SizedBox(height: AppSpacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CountUp(value: vm.nextPayoutPaise, format: Money.format, style: AppText.hero.copyWith(color: AppColors.sun)),
                    ),
                  ],
                ),
              ),
              const IconTile(Icons.savings_rounded, size: 52),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Sticker(vm.nextPayoutAt == null ? 'Nothing scheduled yet' : 'Arrives ${vm.nextPayoutAt!.dayTime}', color: AppColors.sky),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(height: 1, color: AppColors.inkSoft),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              fact('On hold', vm.onHoldPaise),
              const SizedBox(width: AppSpacing.md),
              fact('Paid this month', paidThisMonthPaise),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'We pay on Fridays, 24 hours or more after a session ends.',
            style: AppText.caption.copyWith(color: AppColors.mutedOnInk),
          ),
        ],
      ),
    );
  }
}

/// Shown until Razorpay has verified the host's bank account.
class _PayoutSetup extends StatelessWidget {
  const _PayoutSetup({required this.status});

  final HostPayoutStatus status;

  @override
  Widget build(BuildContext context) => AppCard(
        color: AppColors.sunLight,
        shadow: false,
        border: Border.all(width: AppSizes.outline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const AppIcon(Icons.lock_clock_outlined, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                      switch (status) {
                        HostPayoutStatus.pending => 'Razorpay is checking your details. Your earnings wait safely until they’re done.',
                        HostPayoutStatus.actionNeeded => 'Razorpay needs something else from you. Your earnings wait safely until then.',
                        _ => 'Set up payouts so we can pay you. Your earnings wait safely until then.',
                      },
                      style: AppText.small),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Open payout setup', onPressed: () => context.push(Routes.hostPayout)),
          ],
        ),
      );
}

/// A bar for each month. Tapping one shows that month's sums here, and its
/// payouts below.
class _Months extends ConsumerStatefulWidget {
  const _Months({required this.months, required this.selected, required this.onPick});

  final List<MonthEarningsVm> months;

  /// Null for all time.
  final MonthEarningsVm? selected;
  final ValueChanged<DateTime?> onPick;

  @override
  ConsumerState<_Months> createState() => _MonthsState();
}

class _MonthsState extends ConsumerState<_Months> {
  bool _exporting = false;

  Future<void> _statement(MonthEarningsVm m) async {
    final host = ref.read(myHostProvider).value;
    if (host == null) return;
    setState(() => _exporting = true);
    try {
      // The whole month, however many pages it takes on screen.
      final payouts = await ref.read(hostRepositoryProvider).watchPayouts(HostPayoutQuery(month: m.month, pageSize: 100000)).first;
      await EarningsStatementPdf.share(host: host, month: m, payouts: payouts.items, now: ref.read(clockProvider).now());
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t create the statement. Try again.', kind: ToastKind.error);
    }
    if (mounted) setState(() => _exporting = false);
  }

  @override
  Widget build(BuildContext context) {
    final _Months(:months, :selected, :onPick) = widget;
    int sum(int Function(MonthEarningsVm m) f) => selected == null ? months.fold<int>(0, (a, m) => a + f(m)) : f(selected);
    final sessions = sum((m) => m.sessions), guests = sum((m) => m.guests);
    final most = months.fold<int>(1, (a, m) => math.max(a, m.sharePaise));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(header: true, child: const Text('Month by month', style: AppText.h3)),
            ),
            AppChip(
              label: 'All time',
              selected: selected == null,
              onTap: () => onPick(selected == null ? months.last.month : null),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Newest on the right, and in view; older months scroll in.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    for (final m in months)
                      _Bar(month: m, share: m.sharePaise / most, selected: selected == null || m.month == selected.month, onTap: () => onPick(m.month)),
                  ],
                ),
              ),
              const Divider(height: AppSpacing.xxl, color: AppColors.divider),
              Text(selected == null ? 'All time' : DateFormat('MMMM y', 'en_US').format(selected.month), style: AppText.title),
              Text(
                '$sessions ${sessions == 1 ? 'session' : 'sessions'} · $guests ${guests == 1 ? 'guest' : 'guests'}',
                style: AppText.caption,
              ),
              const SizedBox(height: AppSpacing.sm),
              KeyValueRow(label: 'Bookings', value: Money.format(sum((m) => m.grossPaise))),
              KeyValueRow(label: 'Elsewhrr fee', value: '−${Money.format(sum((m) => m.commissionPaise))}'),
              KeyValueRow(label: 'GST on the fee', value: '−${Money.format(sum((m) => m.feeGstPaise))}'),
              if (sum((m) => m.linkFeePaise) > 0)
                KeyValueRow(label: 'Payment fees, your link', value: '−${Money.format(sum((m) => m.linkFeePaise))}'),
              const Divider(color: AppColors.divider),
              KeyValueRow(
                label: 'Your share',
                value: Money.format(sum((m) => m.sharePaise)),
                emphasis: true,
                hint: selected == null || selected.month == months.last.month ? 'Includes sessions still to come this month' : null,
              ),
              if (selected != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AppButton.secondary(
                  label: 'Download statement',
                  icon: Icons.download_rounded,
                  loading: _exporting,
                  onPressed: _exporting ? null : () => _statement(selected),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.month, required this.share, required this.selected, required this.onTap});

  final MonthEarningsVm month;

  /// Of the tallest bar, 0 to 1.
  final double share;
  final bool selected;
  final VoidCallback onTap;

  static const double _height = 96;

  @override
  Widget build(BuildContext context) {
    final january = month.month.month == 1;
    return Semantics(
      button: true,
      selected: selected,
      label: '${DateFormat('MMMM y', 'en_US').format(month.month)}, ${Money.format(month.sharePaise)}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: AppRadii.smR,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  height: _height,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state,
                      width: 24,
                      height: math.max(3, _height * share),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.royal : AppColors.sky,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  DateFormat('MMM', 'en_US').format(month.month),
                  style: AppText.caption.copyWith(
                    color: selected ? AppColors.ink : AppColors.muted,
                    fontWeight: selected ? FontWeight.w800 : null,
                  ),
                ),
                // Every bar keeps the line, so they stay level.
                Text(january ? '${month.month.year}' : '', style: AppText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Payouts of the chosen month, or of all time, ten to a page.
class _Payouts extends ConsumerStatefulWidget {
  const _Payouts({required this.month});

  final DateTime? month;

  @override
  ConsumerState<_Payouts> createState() => _PayoutsState();
}

class _PayoutsState extends ConsumerState<_Payouts> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _text = '';
  PayoutStatus? _status;
  int _page = 0;

  /// Stays up while the next page loads, so the list doesn't jump.
  Paged<PayoutVm>? _last;

  static (String, Color) _pill(PayoutStatus s) => switch (s) {
        PayoutStatus.onHold => ('On hold', AppColors.sunLight),
        PayoutStatus.scheduled => ('Scheduled', AppColors.skyLight),
        PayoutStatus.paid => ('Paid', AppColors.greenLight),
        PayoutStatus.reversed => ('Reversed', AppColors.dangerLight),
      };

  @override
  void didUpdateWidget(_Payouts old) {
    super.didUpdateWidget(old);
    if (old.month != widget.month) _page = 0;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _text = v.trim();
        _page = 0;
      });
    });
  }

  void _filter(PayoutStatus? s) => setState(() {
        _status = s;
        _page = 0;
      });

  @override
  Widget build(BuildContext context) {
    final query = HostPayoutQuery(month: widget.month, status: _status, text: _text, page: _page);
    final async = ref.watch(hostPayoutsProvider(query));
    final page = _last = async.value ?? _last;
    final filtered = _text.isNotEmpty || _status != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(widget.month == null ? 'Payouts' : 'Payouts in ${DateFormat('MMMM', 'en_US').format(widget.month!)}', style: AppText.h3),
        ),
        const SizedBox(height: AppSpacing.md),
        SearchField(controller: _search, hint: 'Booking code or experience', onChanged: _onSearch),
        const SizedBox(height: AppSpacing.sm),
        ChipRow(
          padding: EdgeInsets.zero,
          children: <Widget>[
            AppChip(label: 'All', selected: _status == null, onTap: () => _filter(null)),
            for (final s in const <PayoutStatus>[PayoutStatus.paid, PayoutStatus.scheduled, PayoutStatus.onHold, PayoutStatus.reversed])
              AppChip(label: _pill(s).$1, selected: _status == s, onTap: () => _filter(s)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (async.hasError && page == null)
          ErrorState(error: async.error, compact: true, onRetry: () => ref.invalidate(hostPayoutsProvider(query)))
        else if (page == null)
          const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
        else if (page.total == 0)
          EmptyState(
            compact: true,
            icon: filtered ? Icons.search_off_rounded : Icons.payments_outlined,
            title: filtered ? 'No matches' : 'No payouts here',
            message: filtered
                ? 'Try another search or filter.'
                : widget.month == null
                    ? 'We pay every Friday, for sessions that ended at least 24 hours earlier.'
                    : 'Pick another month, or All time.',
          )
        else ...<Widget>[
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (final (i, p) in page.items.indexed) ...<Widget>[if (i > 0) const Divider(height: 1, color: AppColors.divider), _row(p)],
              ],
            ),
          ),
          Pager(page: page, onPage: (p) => setState(() => _page = p)),
        ],
      ],
    );
  }

  Widget _row(PayoutVm p) {
    final (label, color) = _pill(p.payout.status);
    final guests = p.booking.guests;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(p.experienceTitle, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(
                    '${(p.payout.paidAt ?? p.payout.releaseAt).dayMonth} · ${p.booking.code} · $guests ${guests == 1 ? 'guest' : 'guests'}',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(Money.format(p.payout.amountPaise), style: AppText.title),
                const SizedBox(height: AppSpacing.xxs),
                StatusPill(label: label, color: color, compact: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
