import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

/// Up to three people who get your trip plans and SOS location.
class EmergencyContactsScreen extends ConsumerWidget {
  const EmergencyContactsScreen({super.key});

  static const int max = 3;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final ok = await BottomSheetX.show<bool>(context, title: 'Add emergency contact', builder: (_) => const _ContactForm());
    if (ok == true && context.mounted) Toast.show(context, 'Contact added', kind: ToastKind.success);
  }

  static String _masked(String phone) => phone.length < 5 ? phone : '••••• •${phone.substring(phone.length - 4)}';

  Future<void> _remove(BuildContext context, WidgetRef ref, EmergencyContact c) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Remove ${c.name}?',
      message: 'They won’t get your trip plans or SOS alerts.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final r = await ref.read(profileRepositoryProvider).removeEmergencyContact(c.id);
    if (!context.mounted) return;
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(emergencyContactsProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Emergency contacts', fallbackRoute: Routes.accountSettings),
      body: AsyncView<List<EmergencyContact>>(
        value: contacts,
        onRetry: () => ref.invalidate(emergencyContactsProvider),
        skeleton: const SkeletonList(count: 3),
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppCard(
                    color: AppColors.danger,
                    pop: true,
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.sos_rounded, color: AppColors.onInk, size: AppSizes.iconXl),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'On trip day, SOS lets you call 112 and text these people your live location. They can also get your meeting point and time.',
                            style: AppText.small.copyWith(color: AppColors.onInk),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (list.isEmpty)
                    const EmptyState(
                      compact: true,
                      icon: Icons.health_and_safety_outlined,
                      title: 'No contacts yet',
                      message: 'Add someone you trust. You can add up to 3.',
                    ),
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppCard(
                        child: Column(
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Avatar(name: c.name),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(c.name, style: AppText.bodyStrong),
                                      Text(<String>[?c.relation, _masked(c.phoneE164)].join(' · '), style: AppText.caption),
                                    ],
                                  ),
                                ),
                                AppIconButton(icon: Icons.delete_outline_rounded, label: 'Remove ${c.name}', onPressed: () => _remove(context, ref, c)),
                              ],
                            ),
                            ToggleRow(
                              title: 'Share my trip plans',
                              value: c.shareTripPlans,
                              onChanged: (v) => ref.read(profileRepositoryProvider).setShareTripPlans(c.id, v),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  if (list.length < max)
                    DashedAddButton(label: 'Add a contact', onTap: () => _add(context, ref))
                  else
                    const Text('You’ve added 3 contacts, the most you can have.', style: AppText.caption, textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactForm extends ConsumerStatefulWidget {
  const _ContactForm();

  @override
  ConsumerState<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<_ContactForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _relation;
  bool _share = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final r = await ref
        .read(profileRepositoryProvider)
        .addEmergencyContact(name: _name.text.trim(), phone: _phone.text.trim(), relation: _relation, shareTripPlans: _share);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) => Navigator.of(context).pop(true), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(label: 'Name', controller: _name, validator: Validators.name, textCapitalization: TextCapitalization.words, autofocus: true),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Mobile number',
                controller: _phone,
                prefixText: '+91  ',
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
                inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')), LengthLimitingTextInputFormatter(12)],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Relation', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final r in <String>['Parent', 'Partner', 'Sibling', 'Friend', 'Other'])
                    AppChip(label: r, selected: _relation == r, onTap: () => setState(() => _relation = r)),
                ],
              ),
              ToggleRow(title: 'Share my trip plans', value: _share, onChanged: (v) => setState(() => _share = v)),
              const SizedBox(height: AppSpacing.md),
              AppButton(label: 'Add contact', loading: _busy, onPressed: _busy ? null : _save),
            ],
          ),
        ),
      ),
    );
  }
}
