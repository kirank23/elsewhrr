import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/validators.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../enums/enums.dart';
import '../models/models.dart';
import '../repositories/booking_repository.dart';
import '../repositories/payment_gateway.dart';

/// A generic, unbranded payment sheet that behaves like a real gateway's
/// checkout: pick a method → 1.5 s processing → (demo) outcome picker that
/// defaults to Success after 3 s.
class MockPaymentGateway implements PaymentGateway {
  MockPaymentGateway({required this.savedMethods, this.processing = const Duration(milliseconds: 1500), this.autoSuccess = const Duration(seconds: 3)});

  /// The signed-in user's saved methods (tokens only).
  final List<PaymentMethod> Function() savedMethods;
  final Duration processing;
  final Duration autoSuccess;

  @override
  Future<PaymentOutcome> openCheckout(BuildContext context, GatewayOrder order, {required bool demoMode}) async {
    final result = await BottomSheetX.show<PaymentOutcome>(
      context,
      fullHeight: true,
      builder: (_) => _CheckoutSheet(order: order, demoMode: demoMode, saved: savedMethods(), processing: processing, autoSuccess: autoSuccess),
    );
    return result ?? const PaymentOutcome(PaymentOutcomeKind.cancelled);
  }

  @override
  Future<CardToken?> tokeniseCard(BuildContext context) =>
      BottomSheetX.show<CardToken>(context, title: 'Add a card · Test mode', builder: (_) => const _TestCardPicker());
}

enum _Stage { choose, processing, decide, failed }

class _Method {
  const _Method(this.type, this.label, this.icon);
  final PaymentMethodType type;
  final String label;
  final IconData icon;
}

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet({required this.order, required this.demoMode, required this.saved, required this.processing, required this.autoSuccess});

  final GatewayOrder order;
  final bool demoMode;
  final List<PaymentMethod> saved;
  final Duration processing;
  final Duration autoSuccess;

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  _Stage _stage = _Stage.choose;
  _Method? _method;
  Timer? _timer;
  int _countdown = 3;
  final TextEditingController _upi = TextEditingController();
  String? _upiError;
  String? _expanded;

  static const List<_Method> _upiApps = <_Method>[
    _Method(PaymentMethodType.upiApp, 'Google Pay', Icons.account_balance_wallet_outlined),
    _Method(PaymentMethodType.upiApp, 'PhonePe', Icons.phone_android_outlined),
    _Method(PaymentMethodType.upiApp, 'Paytm', Icons.qr_code_2_outlined),
  ];
  static const List<String> _banks = <String>['State Bank of India', 'HDFC Bank', 'ICICI Bank', 'Axis Bank', 'Kotak Mahindra Bank', 'Bank of Baroda'];
  static const List<String> _wallets = <String>['Amazon Pay', 'Mobikwik', 'Freecharge'];

  @override
  void dispose() {
    _timer?.cancel();
    _upi.dispose();
    super.dispose();
  }

  void _pay(_Method m) {
    HapticFeedback.selectionClick();
    setState(() {
      _method = m;
      _stage = _Stage.processing;
    });
    _timer?.cancel();
    _timer = Timer(widget.processing, () {
      if (!mounted) return;
      if (!widget.demoMode) return _finish(PaymentOutcomeKind.success);
      setState(() {
        _stage = _Stage.decide;
        _countdown = widget.autoSuccess.inSeconds;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_countdown <= 1) {
          t.cancel();
          _finish(PaymentOutcomeKind.success);
        } else {
          setState(() => _countdown--);
        }
      });
    });
  }

  void _finish(PaymentOutcomeKind kind) {
    _timer?.cancel();
    if (kind == PaymentOutcomeKind.failure) {
      HapticFeedback.heavyImpact();
      setState(() => _stage = _Stage.failed);
      return;
    }
    Navigator.of(context).pop(PaymentOutcome(kind, paymentId: Ids.gateway('pay'), method: _method?.type.dbValue));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Header(order: widget.order),
        const Divider(height: 1, color: AppColors.line),
        Expanded(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state,
            child: switch (_stage) {
              _Stage.choose => _chooser(),
              _Stage.processing => _Processing(key: const ValueKey<String>('processing'), method: _method!),
              _Stage.decide => _decide(),
              _Stage.failed => _failed(),
            },
          ),
        ),
      ],
    );
  }

  Widget _chooser() {
    return ListView(
      key: const ValueKey<String>('choose'),
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxl),
      children: <Widget>[
        const Text('UPI apps', style: AppText.overline),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            for (final m in _upiApps)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: _Tile(label: m.label, icon: m.icon, onTap: () => _pay(m)),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _Section(
          title: 'UPI ID',
          icon: Icons.alternate_email,
          expanded: _expanded == 'upi',
          onToggle: () => setState(() => _expanded = _expanded == 'upi' ? null : 'upi'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                key: const Key('gateway_upi_input'),
                controller: _upi,
                style: AppText.body,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(hintText: 'name@bank', errorText: _upiError),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Verify and pay',
                onPressed: () {
                  final err = Validators.upiId(_upi.text);
                  if (err != null) return setState(() => _upiError = err);
                  _pay(_Method(PaymentMethodType.upiId, _upi.text.trim(), Icons.alternate_email));
                },
              ),
            ],
          ),
        ),
        _Section(
          title: 'Cards',
          icon: Icons.credit_card,
          expanded: _expanded == 'card',
          onToggle: () => setState(() => _expanded = _expanded == 'card' ? null : 'card'),
          child: widget.saved.where((m) => m.type == PaymentMethodType.card).isEmpty
              ? const Text('No saved cards. Add one from Payment methods in your profile.', style: AppText.bodyMuted)
              : Column(
                  children: <Widget>[
                    for (final c in widget.saved.where((m) => m.type == PaymentMethodType.card))
                      _Row(
                        label: c.label,
                        detail: 'Expires ${c.cardExpiry ?? '--/--'}',
                        icon: Icons.credit_card,
                        onTap: () => _pay(_Method(PaymentMethodType.card, c.label, Icons.credit_card)),
                      ),
                  ],
                ),
        ),
        _Section(
          title: 'Netbanking',
          icon: Icons.account_balance_outlined,
          expanded: _expanded == 'bank',
          onToggle: () => setState(() => _expanded = _expanded == 'bank' ? null : 'bank'),
          child: Column(
            children: <Widget>[
              for (final b in _banks)
                _Row(
                  label: b,
                  icon: Icons.account_balance_outlined,
                  onTap: () => _pay(_Method(PaymentMethodType.netbanking, b, Icons.account_balance_outlined)),
                ),
            ],
          ),
        ),
        _Section(
          title: 'Wallets',
          icon: Icons.wallet_outlined,
          expanded: _expanded == 'wallet',
          onToggle: () => setState(() => _expanded = _expanded == 'wallet' ? null : 'wallet'),
          child: Column(
            children: <Widget>[
              for (final w in _wallets)
                _Row(label: w, icon: Icons.wallet_outlined, onTap: () => _pay(_Method(PaymentMethodType.wallet, w, Icons.wallet_outlined))),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.lock_outline, size: AppSizes.iconSm, color: AppColors.muted),
            SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text('Test mode · no real money moves', style: AppText.smallMuted, textAlign: TextAlign.center),
            ),
          ],
        ),
      ],
    );
  }

  Widget _decide() {
    return ListView(
      key: const ValueKey<String>('decide'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(color: AppColors.sunLight, borderRadius: AppRadii.mdR),
          child: Row(
            children: <Widget>[
              const Icon(Icons.science_outlined, color: AppColors.ink),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text('Demo mode: choose how this payment ends. Success in $_countdown s.', style: AppText.body)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(key: const Key('gateway_success'), label: 'Success', icon: Icons.check_circle_outline, onPressed: () => _finish(PaymentOutcomeKind.success)),
        const SizedBox(height: AppSpacing.md),
        AppButton.secondary(
          key: const Key('gateway_pending'),
          label: 'Pending',
          icon: Icons.hourglass_bottom,
          onPressed: () => _finish(PaymentOutcomeKind.pending),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('gateway_failure'),
          label: 'Failure',
          icon: Icons.error_outline,
          variant: AppButtonVariant.danger,
          onPressed: () => _finish(PaymentOutcomeKind.failure),
        ),
      ],
    );
  }

  Widget _failed() {
    return ListView(
      key: const ValueKey<String>('failed'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: <Widget>[
        const SizedBox(height: AppSpacing.xl),
        const Icon(Icons.error_outline, size: 56, color: AppColors.danger),
        const SizedBox(height: AppSpacing.lg),
        const Text('Payment didn’t go through', style: AppText.h2, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.sm),
        const Text('Your bank declined it. No money was taken, and your seats are still held.', style: AppText.bodyMuted, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xxl),
        AppButton(label: 'Try again', icon: Icons.refresh, onPressed: () => _pay(_method!)),
        const SizedBox(height: AppSpacing.md),
        AppButton.secondary(label: 'Change method', onPressed: () => setState(() => _stage = _Stage.choose)),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Close',
          variant: AppButtonVariant.ghost,
          onPressed: () =>
              Navigator.of(context).pop(PaymentOutcome(PaymentOutcomeKind.failure, method: _method?.type.dbValue, failureReason: 'Payment declined by bank')),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final GatewayOrder order;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: AppColors.skyLight, borderRadius: AppRadii.smR),
            child: const Icon(Icons.lock_outline, color: AppColors.ink),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Secure payment · Test mode', style: AppText.title),
                Text('Wanderture · ${order.description}', style: AppText.smallMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(Money.format(order.amountPaise), style: AppText.price),
        ],
      ),
    );
  }
}

class _Processing extends StatelessWidget {
  const _Processing({super.key, required this.method});

  final _Method method;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.ink, backgroundColor: AppColors.line),
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Processing payment…', style: AppText.h3, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text('via ${method.label}. Don’t close the app.', style: AppText.bodyMuted, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Pay with $label',
      child: Material(
        color: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.mdR,
          side: BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: AppRadii.mdR,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.xs),
            child: Column(
              children: <Widget>[
                Icon(icon, color: AppColors.ink),
                const SizedBox(height: AppSpacing.xs),
                Text(label, style: AppText.small, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.icon, required this.expanded, required this.onToggle, required this.child});

  final String title;
  final IconData icon;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        InkWell(
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget + 8),
            child: Row(
              children: <Widget>[
                Icon(icon, color: AppColors.ink),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(title, style: AppText.bodyStrong)),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state,
                  child: const Icon(Icons.expand_more, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state,
          curve: AppDurations.enter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
        const Divider(height: 1, color: AppColors.line),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.icon, required this.onTap, this.detail});

  final String label;
  final String? detail;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: AppSizes.tapTarget,
      leading: Icon(icon, color: AppColors.muted),
      title: Text(label, style: AppText.body),
      subtitle: detail == null ? null : Text(detail!, style: AppText.smallMuted),
      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      onTap: onTap,
    );
  }
}

/// "Add a card" never takes a card number: the user picks a test card and
/// gets back a token, as a real gateway's tokenisation sheet would.
class _TestCardPicker extends StatefulWidget {
  const _TestCardPicker();

  @override
  State<_TestCardPicker> createState() => _TestCardPickerState();
}

class _TestCardPickerState extends State<_TestCardPicker> {
  static const List<(String brand, String last4, String expiry)> _cards = <(String, String, String)>[
    ('Visa', '4242', '12/29'),
    ('Mastercard', '5454', '08/28'),
    ('RuPay', '6521', '03/30'),
  ];
  int _selected = 0;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xxl),
      children: <Widget>[
        const Text('Card details are entered on the payment provider’s secure page. In test mode, pick a test card.', style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.lg),
        RadioGroup<int>(
          groupValue: _selected,
          onChanged: (v) => setState(() => _selected = v ?? 0),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _cards.length; i++)
                RadioListTile<int>(
                  value: i,
                  activeColor: AppColors.ink,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${_cards[i].$1} •••• ${_cards[i].$2}', style: AppText.bodyStrong),
                  subtitle: Text('Expires ${_cards[i].$3}', style: AppText.smallMuted),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Save card',
          loading: _saving,
          onPressed: () async {
            setState(() => _saving = true);
            await Future<void>.delayed(const Duration(milliseconds: 800));
            if (!context.mounted) return;
            final c = _cards[_selected];
            Navigator.of(context).pop(CardToken(token: 'tok_mock_${Ids.token(14)}', brand: c.$1, last4: c.$2, expiry: c.$3));
          },
        ),
      ],
    );
  }
}
