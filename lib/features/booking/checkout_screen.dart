import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/iterable_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/currency_estimate.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';

/// Guests, split with friends, promo, credits, payment method and a live
/// price breakdown. All numbers come from the backend quote.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.slotId});

  final String slotId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int _guests = 1;
  bool _split = false;
  final List<PersonVm> _friends = <PersonVm>[];
  final List<String> _extraNames = <String>[];
  String? _promo;
  bool _useCredits = false;
  String? _methodId;
  bool _methodTouched = false;
  final _note = TextEditingController();
  final _promoField = TextEditingController();

  AsyncValue<CheckoutQuote> _quote = const AsyncLoading<CheckoutQuote>();
  bool _quoting = false;
  int _quoteSeq = 0;

  OrderResult? _created;
  bool _paying = false;

  int get _payers => _split ? 1 + _friends.length + _extraNames.length : 1;

  @override
  void initState() {
    super.initState();
    _guests = 2;
    unawaited(_requote(initial: true));
  }

  @override
  void dispose() {
    _note.dispose();
    _promoField.dispose();
    super.dispose();
  }

  CheckoutRequest get _request => CheckoutRequest(
    slotId: widget.slotId,
    guests: _guests,
    promoCode: _promo,
    friendUserIds: _split ? _friends.map((f) => f.profile.id).toList() : const <String>[],
    friendNames: _split ? _extraNames : const <String>[],
    useCredits: _useCredits,
    note: _note.text.trim().isEmpty ? null : _note.text.trim(),
  );

  Future<void> _requote({bool initial = false}) async {
    final seq = ++_quoteSeq;
    setState(() => _quoting = true);
    final r = await ref.read(bookingRepositoryProvider).quote(_request);
    if (!mounted || seq != _quoteSeq) return;
    setState(() {
      _quoting = false;
      r.fold(
        (q) {
          if (initial) {
            final maxGuests = q.slot.seatsLeft;
            if (_guests > maxGuests) _guests = maxGuests < 1 ? 1 : maxGuests;
          }
          _quote = AsyncData<CheckoutQuote>(q);
        },
        (f) {
          if (!_quote.hasValue) {
            _quote = AsyncError<CheckoutQuote>(f, StackTrace.current);
          } else {
            Toast.show(context, f.message, kind: ToastKind.error);
          }
        },
      );
    });
    if (initial && r.isOk && _guests != 2) unawaited(_requote());
  }

  void _setGuests(int v) {
    setState(() => _guests = v);
    unawaited(_requote());
  }

  Future<void> _applyPromo() async {
    final code = _promoField.text.trim().toUpperCase();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _promo = code);
    await _requote();
  }

  void _removePromo() {
    _promoField.clear();
    setState(() => _promo = null);
    unawaited(_requote());
  }

  Future<void> _pickFriends(int maxPayers) async {
    final result = await BottomSheetX.show<(List<PersonVm>, List<String>)>(
      context,
      title: 'Split with friends',
      fullHeight: true,
      builder: (_) => _FriendsPicker(selected: _friends, extraNames: _extraNames, maxFriends: maxPayers - 1),
    );
    if (result == null) return;
    setState(() {
      _friends
        ..clear()
        ..addAll(result.$1);
      _extraNames
        ..clear()
        ..addAll(result.$2);
      _split = _friends.isNotEmpty || _extraNames.isNotEmpty;
      if (_guests < _payers) _guests = _payers;
    });
    unawaited(_requote());
  }

  Future<void> _pay(CheckoutQuote q, PaymentMethod? method) async {
    if (_paying) return;
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _paying = true);
    final bookings = ref.read(bookingRepositoryProvider);
    GatewayOrder? order;
    if (_created == null) {
      final r = await bookings.createOrder(_request);
      if (!mounted) return;
      final failure = r.failureOrNull;
      if (failure != null) {
        setState(() => _paying = false);
        Toast.show(context, failure.message, kind: ToastKind.error);
        if (failure.code == 'not_enough_seats') unawaited(_requote());
        return;
      }
      _created = r.valueOrNull;
      order = _created!.order;
      if (order == null) {
        context.go(Routes.bookingConfirmed(_created!.booking.code));
        return;
      }
    } else {
      final r = await bookings.retryOrder(_created!.booking.id);
      if (!mounted) return;
      final failure = r.failureOrNull;
      if (failure != null) {
        setState(() => _paying = false);
        Toast.show(context, failure.message, kind: ToastKind.error);
        if (failure.code == 'hold_expired') {
          setState(() => _created = null);
          unawaited(_requote());
        }
        return;
      }
      order = r.valueOrNull;
    }
    await PaymentFlow.pay(context, ref, order!);
    if (mounted) setState(() => _paying = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: const TopBar(title: 'Checkout', fallbackRoute: Routes.explore),
      body: AsyncView<CheckoutQuote>(
        value: _quote,
        onRetry: () {
          setState(() => _quote = const AsyncLoading<CheckoutQuote>());
          unawaited(_requote(initial: true));
        },
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, q) => _body(q),
      ),
    );
  }

  Widget _body(CheckoutQuote q) {
    final methods = ref.watch(paymentMethodsProvider).value ?? const <PaymentMethod>[];
    if (!_methodTouched && _methodId == null && methods.isNotEmpty) {
      _methodId = (methods.firstWhereOrNull((m) => m.isDefault) ?? methods.first).id;
    }
    final method = methods.firstWhereOrNull((m) => m.id == _methodId);
    final locked = _created != null;
    final maxGuests = (q.slot.seatsLeft + (locked ? _guests : 0)).clamp(1, 20);
    final p = q.quote;
    final payNow = p.organiserCashPaise;
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _Summary(quote: q),
                    if (locked) ...<Widget>[const SizedBox(height: AppSpacing.md), _HoldBanner(until: _created!.booking.holdExpiresAt)],
                    const SizedBox(height: AppSpacing.xl),
                    _Group(
                      title: 'Guests',
                      child: Row(
                        children: <Widget>[
                          Expanded(child: Text(q.slot.seatsLeft <= 3 ? 'Only ${q.slot.seatsLeft} seats left' : 'Up to $maxGuests', style: AppText.smallMuted)),
                          _Stepper(value: _guests, min: _payers, max: maxGuests, enabled: !locked && !_quoting, onChanged: _setGuests),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _Group(
                      title: 'Split with friends',
                      trailing: Switch(
                        value: _split,
                        activeTrackColor: AppColors.ink,
                        onChanged: locked || _guests < 2
                            ? null
                            : (v) {
                                if (v && _friends.isEmpty && _extraNames.isEmpty) {
                                  _pickFriends(_guests);
                                } else {
                                  setState(() => _split = v);
                                  unawaited(_requote());
                                }
                              },
                      ),
                      child: _split
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: <Widget>[
                                    const StatusPill(label: 'You', color: AppColors.sun),
                                    for (final f in _friends) StatusPill(label: f.profile.fullName.firstName, color: AppColors.skyLight),
                                    for (final n in _extraNames) StatusPill(label: n, color: AppColors.skyLight),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const Text('Everyone gets a payment link. Seats are held for 2 hours while friends pay.', style: AppText.caption),
                                if (!locked) AppButton.ghost(label: 'Edit who’s paying', icon: Icons.edit_rounded, onPressed: () => _pickFriends(_guests)),
                              ],
                            )
                          : Text(_guests < 2 ? 'Add a guest to split the cost.' : 'Each friend pays their share by link.', style: AppText.smallMuted),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _Group(title: 'Promo code', child: _promoSection(q, locked)),
                    if (q.creditsAvailablePaise > 0) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
                        child: ToggleRow(
                          title: 'Use my credits',
                          subtitle: '${Money.format(q.creditsAvailablePaise)} available · applies to your share',
                          icon: Icons.savings_rounded,
                          value: _useCredits,
                          onChanged: locked
                              ? null
                              : (v) {
                                  setState(() => _useCredits = v);
                                  unawaited(_requote());
                                },
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _Group(title: 'Pay with', child: _methods(methods, payNow == 0)),
                    const SizedBox(height: AppSpacing.md),
                    _Group(
                      title: 'Note for the host',
                      child: AppTextField(
                        label: 'Optional',
                        controller: _note,
                        hint: 'Dietary needs, first time trekking, celebrating something…',
                        maxLines: 3,
                        minLines: 2,
                        maxLength: 280,
                        enabled: !locked,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _Breakdown(quote: q, updating: _quoting),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Free cancellation up to ${q.experience.cancellationHours} hours before. Prices include all taxes. No booking fee.',
                      style: AppText.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _PayBar(amount: payNow, method: method, loading: _paying, enabled: !_quoting, onPay: () => _pay(q, method)),
      ],
    );
  }

  Widget _promoSection(CheckoutQuote q, bool locked) {
    final check = q.promo;
    if (_promo != null && check != null && check.isOk) {
      return Row(
        children: <Widget>[
          const Icon(Icons.check_circle_rounded, color: AppColors.success),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text('$_promo applied · −${Money.format(q.quote.promoDiscountPaise)}', style: AppText.bodyStrong.copyWith(color: AppColors.success)),
          ),
          if (!locked) AppButton.ghost(label: 'Remove', size: AppButtonSize.small, onPressed: _removePromo),
        ],
      );
    }
    final error = _promo != null && check != null && !check.isOk ? check.message : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _promoField,
                enabled: !locked,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _applyPromo(),
                style: AppText.body.copyWith(color: AppColors.ink),
                decoration: InputDecoration(hintText: 'e.g. MONSOON20', errorText: error, errorMaxLines: 2),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton.secondary(label: 'Apply', expand: false, loading: _quoting && _promo != null, onPressed: locked ? null : _applyPromo),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton.ghost(label: 'See my codes', size: AppButtonSize.small, onPressed: () => context.push(Routes.promoCodes)),
        ),
      ],
    );
  }

  Widget _methods(List<PaymentMethod> methods, bool free) {
    if (free) return Text('Fully covered by credits. Nothing to pay now.', style: AppText.bodyStrong.copyWith(color: AppColors.success));
    return Column(
      children: <Widget>[
        for (final m in methods)
          _MethodRow(
            icon: methodIcon(m),
            title: m.label,
            subtitle: m.isDefault ? 'Default' : null,
            selected: _methodId == m.id,
            onTap: () => setState(() {
              _methodTouched = true;
              _methodId = m.id;
            }),
          ),
        _MethodRow(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Choose at payment',
          subtitle: 'UPI apps, cards, netbanking, wallets',
          selected: _methodId == null,
          onTap: () => setState(() {
            _methodTouched = true;
            _methodId = null;
          }),
        ),
      ],
    );
  }
}

IconData methodIcon(PaymentMethod m) => switch (m.type.dbValue) {
  'card' => Icons.credit_card_rounded,
  'netbanking' => Icons.account_balance_rounded,
  'wallet' => Icons.account_balance_wallet_rounded,
  _ => Icons.qr_code_2_rounded,
};

class _Summary extends StatelessWidget {
  const _Summary({required this.quote});

  final CheckoutQuote quote;

  @override
  Widget build(BuildContext context) {
    final e = quote.experience;
    return AppCard(
      child: Row(
        children: <Widget>[
          ExperienceImage(
            url: 'assets/images/experiences/${e.slug}.jpg',
            categoryId: e.categoryId,
            alt: e.title,
            width: 72,
            height: 72,
            borderRadius: AppRadii.mdR,
            cacheWidth: 200,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(e.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xxs),
                Text(quote.slot.slot.startsAt.dayTime, style: AppText.small),
                Text(e.meetingPointName, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldBanner extends ConsumerStatefulWidget {
  const _HoldBanner({required this.until});

  final DateTime? until;

  @override
  ConsumerState<_HoldBanner> createState() => _HoldBannerState();
}

class _HoldBannerState extends ConsumerState<_HoldBanner> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final until = widget.until;
    if (until == null) return const SizedBox.shrink();
    final left = until.difference(ref.read(clockProvider).now());
    return AppCard(
      color: AppColors.sunLight,
      shadow: false,
      child: Row(
        children: <Widget>[
          const Icon(Icons.timer_rounded, color: AppColors.ink),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              left.isNegative ? 'Your hold has ended. Tap Pay to try again.' : 'Seats held for you · ${formatCountdown(left)} left',
              style: AppText.small.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(header: true, child: Text(title, style: AppText.title)),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.min, required this.max, required this.enabled, required this.onChanged});

  final int value;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppIconButton(icon: Icons.remove_rounded, label: 'Fewer guests', filled: true, onPressed: enabled && value > min ? () => onChanged(value - 1) : null),
        Semantics(
          liveRegion: true,
          label: '$value guests',
          child: SizedBox(
            width: 40,
            child: Text('$value', style: AppText.h3, textAlign: TextAlign.center),
          ),
        ),
        AppIconButton(icon: Icons.add_rounded, label: 'More guests', filled: true, onPressed: enabled && value < max ? () => onChanged(value + 1) : null),
      ],
    );
  }
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({required this.icon, required this.title, required this.selected, required this.onTap, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdR,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              Icon(icon, color: AppColors.ink),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppText.bodyStrong),
                    if (subtitle != null) Text(subtitle!, style: AppText.caption),
                  ],
                ),
              ),
              Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.ink : AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.quote, required this.updating});

  final CheckoutQuote quote;
  final bool updating;

  @override
  Widget build(BuildContext context) {
    final p = quote.quote;
    final friends = p.payers - 1;
    return AppCard(
      child: AnimatedOpacity(
        opacity: updating ? 0.5 : 1,
        duration: AppDurations.tap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(header: true, child: const Text('Price details', style: AppText.title)),
            const SizedBox(height: AppSpacing.sm),
            KeyValueRow(
              label: '${Money.format(p.seatPricePaise)} × ${p.guests} ${p.guests == 1 ? 'guest' : 'guests'}',
              value: Money.format(p.subtotalPaise),
              hint: p.isDeal ? 'Deal price, was ${Money.format(p.referencePricePaise)}' : null,
            ),
            if (p.promoDiscountPaise > 0) KeyValueRow(label: 'Promo discount', value: '−${Money.format(p.promoDiscountPaise)}', valueColor: AppColors.success),
            const Divider(color: AppColors.line, height: AppSpacing.xl),
            KeyValueRow(label: 'Total', value: Money.format(p.totalPaise), emphasis: true),
            Align(
              alignment: Alignment.centerRight,
              child: CurrencyEstimate(paise: p.totalPaise, suffix: ' · charged in INR'),
            ),
            if (p.isSplit) ...<Widget>[
              KeyValueRow(label: 'Your share', value: Money.format(p.organiserSharePaise)),
              KeyValueRow(label: '$friends ${friends == 1 ? 'friend pays' : 'friends pay'} by link', value: '${Money.format(p.friendSharePaise)} each'),
            ],
            if (p.creditsUsedPaise > 0) KeyValueRow(label: 'Credits used', value: '−${Money.format(p.creditsUsedPaise)}', valueColor: AppColors.success),
            const Divider(color: AppColors.line, height: AppSpacing.xl),
            KeyValueRow(label: 'You pay now', value: Money.format(p.organiserCashPaise), emphasis: true),
          ],
        ),
      ),
    );
  }
}

class _PayBar extends StatelessWidget {
  const _PayBar({required this.amount, required this.method, required this.loading, required this.enabled, required this.onPay});

  final int amount;
  final PaymentMethod? method;
  final bool loading;
  final bool enabled;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final label = amount == 0 ? 'Confirm booking' : (method == null ? 'Pay ${Money.format(amount)}' : 'Pay ${Money.format(amount)} with ${method!.label}');
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.md),
          child: ContentWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppButton(label: label, icon: Icons.lock_rounded, loading: loading, onPressed: enabled && !loading ? onPay : null),
                const SizedBox(height: AppSpacing.xs),
                const Text('Secure payment · Test mode', style: AppText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendsPicker extends ConsumerStatefulWidget {
  const _FriendsPicker({required this.selected, required this.extraNames, required this.maxFriends});

  final List<PersonVm> selected;
  final List<String> extraNames;
  final int maxFriends;

  @override
  ConsumerState<_FriendsPicker> createState() => _FriendsPickerState();
}

class _FriendsPickerState extends ConsumerState<_FriendsPicker> {
  late final List<PersonVm> _picked = <PersonVm>[...widget.selected];
  late final List<String> _names = <String>[...widget.extraNames];
  final _name = TextEditingController();

  int get _count => _picked.length + _names.length;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _addName() {
    final n = _name.text.trim();
    if (n.isEmpty) return;
    if (_count >= widget.maxFriends) {
      Toast.show(context, 'Add more guests to split with more people', kind: ToastKind.error);
      return;
    }
    setState(() {
      _names.add(n);
      _name.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final friends = ref.watch(_friendsProvider);
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.md),
          child: Text('Pick up to ${widget.maxFriends} ${widget.maxFriends == 1 ? 'person' : 'people'} (one per extra seat).', style: AppText.smallMuted),
        ),
        Expanded(
          child: AsyncView<List<PersonVm>>(
            value: friends,
            onRetry: () => ref.invalidate(_friendsProvider),
            skeleton: const SkeletonList(count: 4),
            builder: (context, list) => ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              children: <Widget>[
                for (final f in list)
                  CheckboxListTile(
                    value: _picked.any((p) => p.profile.id == f.profile.id),
                    activeColor: AppColors.ink,
                    secondary: Avatar(name: f.profile.fullName, url: f.profile.avatarUrl),
                    title: Text(f.profile.fullName, style: AppText.bodyStrong),
                    subtitle: Text('@${f.profile.username}', style: AppText.caption),
                    onChanged: (v) {
                      if (v == true && _count >= widget.maxFriends) {
                        Toast.show(context, 'Add more guests to split with more people', kind: ToastKind.error);
                        return;
                      }
                      setState(() => v == true ? _picked.add(f) : _picked.removeWhere((p) => p.profile.id == f.profile.id));
                    },
                  ),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No friends on Wanderture yet. Add anyone by name below; they’ll get a link.', style: AppText.smallMuted),
                  ),
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: AppTextField(
                          label: 'Someone not on Wanderture',
                          controller: _name,
                          hint: 'Their name',
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addName(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton.secondary(label: 'Add', expand: false, onPressed: _addName),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    for (final n in _names)
                      AppChip(label: n, dense: true, trailing: const Icon(Icons.close_rounded, size: 16), onTap: () => setState(() => _names.remove(n))),
                  ],
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.lg),
            child: AppButton(label: _count == 0 ? 'Don’t split' : 'Split ${_count + 1} ways', onPressed: () => Navigator.of(context).pop((_picked, _names))),
          ),
        ),
      ],
    );
  }
}

final _friendsProvider = StreamProvider.autoDispose<List<PersonVm>>((ref) => ref.watch(socialRepositoryProvider).watchFriends());
