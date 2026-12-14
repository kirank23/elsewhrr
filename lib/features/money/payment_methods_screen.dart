import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../booking/checkout_screen.dart' show methodIcon;
import '../common/customer_providers.dart';

/// Saved UPI IDs and cards, stored only as gateway tokens.
class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  Future<void> _addUpi(BuildContext context, WidgetRef ref) async {
    final handle = await BottomSheetX.show<String>(context, title: 'Add a UPI ID', builder: (_) => const _UpiForm());
    if (handle == null || !context.mounted) return;
    final r = await ref.read(paymentRepositoryProvider).addUpi(handle);
    if (!context.mounted) return;
    r.fold((_) => Toast.show(context, 'UPI ID saved', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _addCard(BuildContext context, WidgetRef ref) async {
    final token = await ref.read(paymentGatewayProvider).tokeniseCard(context);
    if (token == null || !context.mounted) return;
    final r = await ref.read(paymentRepositoryProvider).addCard(token);
    if (!context.mounted) return;
    r.fold(
      (_) => Toast.show(context, '${token.brand} ending ${token.last4} saved', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref, PaymentMethod m) async {
    final action = await BottomSheetX.show<String>(
      context,
      title: m.label,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (!m.isDefault) SettingsRow(title: 'Make default', icon: Icons.star_outline_rounded, onTap: () => Navigator.of(ctx).pop('default')),
              SettingsRow(title: 'Remove', icon: Icons.delete_outline_rounded, destructive: true, onTap: () => Navigator.of(ctx).pop('remove')),
            ],
          ),
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    final repo = ref.read(paymentRepositoryProvider);
    if (action == 'remove') {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Remove ${m.label}?',
        message: 'You can add it again any time.',
        confirmLabel: 'Remove',
        destructive: true,
      );
      if (!ok || !context.mounted) return;
    }
    final r = action == 'default' ? await repo.setDefault(m.id) : await repo.removeMethod(m.id);
    if (!context.mounted) return;
    r.fold(
      (_) => Toast.show(context, action == 'default' ? '${m.label} is now your default' : 'Removed', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final methods = ref.watch(paymentMethodsProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Payment methods'),
      body: AsyncView<List<PaymentMethod>>(
        value: methods,
        onRetry: () => ref.invalidate(paymentMethodsProvider),
        skeleton: const SkeletonList(count: 3),
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (list.isEmpty)
                    const EmptyState(
                      compact: true,
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'No saved methods',
                      message: 'Save a UPI ID or card for one-tap payments next time.',
                    )
                  else
                    RowGroup(
                      title: 'Saved',
                      children: <Widget>[
                        for (final m in list)
                          SettingsRow(
                            title: m.label,
                            subtitle: <String>[if (m.isDefault) 'Default', if (m.cardExpiry != null) 'Expires ${m.cardExpiry}'].join(' · '),
                            icon: methodIcon(m),
                            onTap: () => _actions(context, ref, m),
                          ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton.secondary(label: 'Add UPI ID', icon: Icons.add_rounded, onPressed: () => _addUpi(context, ref)),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(label: 'Add card', icon: Icons.add_card_rounded, onPressed: () => _addCard(context, ref)),
                  const SizedBox(height: AppSpacing.xl),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.lock_rounded, size: AppSizes.iconSm, color: AppColors.muted),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Wanderture never stores your full card number. Cards are saved by our payment partner as a secure token.',
                          style: AppText.caption,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpiForm extends StatefulWidget {
  const _UpiForm();

  @override
  State<_UpiForm> createState() => _UpiFormState();
}

class _UpiFormState extends State<_UpiForm> {
  final _form = GlobalKey<FormState>();
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState?.validate() ?? false) Navigator.of(context).pop(_c.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xl),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(
                label: 'UPI ID',
                controller: _c,
                hint: 'name@bank',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                validator: Validators.upiId,
                onSubmitted: (_) => _save(),
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
