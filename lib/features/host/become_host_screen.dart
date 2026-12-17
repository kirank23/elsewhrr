import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/host_providers.dart';

/// Host application form.
class BecomeHostScreen extends ConsumerStatefulWidget {
  const BecomeHostScreen({super.key});

  @override
  ConsumerState<BecomeHostScreen> createState() => _BecomeHostScreenState();
}

class _BecomeHostScreenState extends ConsumerState<BecomeHostScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _about = TextEditingController();
  final _insta = TextEditingController();
  final _web = TextEditingController();
  final Set<String> _cats = <String>{};
  String? _cityId;
  int _years = 1;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    _insta.dispose();
    _web.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_cats.isEmpty) {
      Toast.show(context, 'Pick at least one category', kind: ToastKind.error);
      return;
    }
    final cityId = _cityId ?? ref.read(currentCityProvider).value?.id;
    if (cityId == null) return;
    setState(() => _busy = true);
    final r = await ref
        .read(hostRepositoryProvider)
        .apply(
          businessName: _name.text.trim(),
          cityId: cityId,
          categories: _cats.toList(),
          yearsRunning: _years,
          instagramUrl: _insta.text.trim().isEmpty ? null : _insta.text.trim(),
          websiteUrl: _web.text.trim().isEmpty ? null : _web.text.trim(),
          about: _about.text.trim(),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) {
      Toast.show(context, 'Application sent! We’ll be in touch within 2 days.', kind: ToastKind.success);
      context.go(Routes.hostNextSteps);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(myApplicationProvider).value;
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final cityId = _cityId ?? ref.watch(currentCityProvider).value?.id;
    if (app != null && app.status.dbValue != 'rejected') {
      return AppScaffold(
        topBar: const TopBar(title: 'Become a host', fallbackRoute: Routes.profile),
        body: EmptyState(
          icon: Icons.hourglass_top_rounded,
          title: 'Your application is in',
          message: 'See where it’s up to and what happens next.',
          actionLabel: 'View next steps',
          onAction: () => context.go(Routes.hostNextSteps),
        ),
      );
    }
    return AppScaffold(
      topBar: const TopBar(title: 'Become a host', fallbackRoute: Routes.profile),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const StepBar(done: 1, total: 3),
                  const SizedBox(height: AppSpacing.lg),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Sticker('Free to join', color: AppColors.greenLight),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text('Share your corner of India', style: AppText.h2),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Walks, food trails, workshops, treks. If locals love it, travellers will too. We review every host, and someone from our team joins a trial session before you go live.',
                    style: AppText.bodyMuted,
                  ),
                  if (app != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      color: AppColors.dangerLight,
                      shadow: false,
                      child: Text(
                        'Your last application wasn’t approved${app.adminNote == null ? '.' : ': ${app.adminNote}'} You’re welcome to apply again.',
                        style: AppText.small,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    label: 'Your name or business name',
                    controller: _name,
                    validator: Validators.name,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('City', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[for (final c in cities) AppChip(label: c.name, selected: c.id == cityId, onTap: () => setState(() => _cityId = c.id))],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('What would you host?', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final c in categories)
                        AppChip(
                          label: c.name,
                          icon: AppIcons.of(c.icon),
                          selected: _cats.contains(c.id),
                          onTap: () => setState(() => _cats.contains(c.id) ? _cats.remove(c.id) : _cats.add(c.id)),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Years you’ve been doing this', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final (y, label) in <(int, String)>[(0, 'Just starting'), (1, '1 year'), (3, '2–5 years'), (6, '5+ years')])
                        AppChip(label: label, selected: _years == y, onTap: () => setState(() => _years = y)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: 'Tell us about you and what you’d host',
                    controller: _about,
                    maxLines: 6,
                    minLines: 4,
                    maxLength: 1000,
                    validator: (v) => (v ?? '').trim().length < 40 ? 'A few more words, please (at least 40 characters).' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(label: 'Instagram (optional)', controller: _insta, hint: 'instagram.com/yourpage', keyboardType: TextInputType.url),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(label: 'Website (optional)', controller: _web, keyboardType: TextInputType.url),
                  const SizedBox(height: AppSpacing.xxl),
                  const InfoNote(
                    'We don’t ask for bank details here. Our payment partner collects them later, before your first payout.',
                    icon: Icons.lock_outline_rounded,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(label: 'Send application', loading: _busy, onPressed: _busy ? null : _submit),
                  const SizedBox(height: AppSpacing.sm),
                  const Text('By applying you agree to the host terms and community rules.', style: AppText.caption, textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
