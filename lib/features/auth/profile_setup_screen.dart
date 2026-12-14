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

/// Name, city, interests, then notification and location primers.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  int _step = 0;
  String? _cityId;
  final Set<String> _interests = <String>{};
  bool _notifications = true;
  bool _location = false;
  bool _saving = false;

  static const int _steps = 3;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      if (!(_form.currentState?.validate() ?? false)) return;
      if (_cityId == null) {
        Toast.show(context, 'Pick the city you’ll explore first', kind: ToastKind.error);
        return;
      }
    }
    if (_step == 1 && _interests.isEmpty) {
      Toast.show(context, 'Pick at least one thing you enjoy', kind: ToastKind.error);
      return;
    }
    if (_step < _steps - 1) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final r = await ref.read(profileRepositoryProvider).completeSetup(fullName: _name.text.trim(), cityId: _cityId!, interests: _interests.toList());
    if (!mounted) return;
    final failure = r.failureOrNull;
    if (failure != null) {
      setState(() => _saving = false);
      Toast.show(context, failure.message, kind: ToastKind.error);
      return;
    }
    final prefs = await ref.read(profileRepositoryProvider).watchNotificationPreferences().first;
    if (prefs != null && !_notifications) {
      await ref
          .read(profileRepositoryProvider)
          .updateNotificationPreferences(prefs.copyWith(deals: false, friendActivity: false, questUpdates: false, whatsappOffers: false));
    }
    await ref.read(cityRepositoryProvider).selectCity(_cityId!);
    if (!mounted) return;
    setState(() => _saving = false);
    Toast.show(context, 'Welcome to Wanderture, ${_name.text.trim().split(' ').first}!', kind: ToastKind.success);
    context.go(Routes.explore);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: TopBar(showBack: _step > 0, onBack: () => setState(() => _step--), title: 'Step ${_step + 1} of $_steps'),
      bottomBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.lg),
          child: ContentWidth(
            maxWidth: 480,
            child: AppButton(label: _step == _steps - 1 ? 'Start exploring' : 'Continue', loading: _saving, onPressed: _saving ? null : _next),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: ContentWidth(
              maxWidth: 480,
              child: ProgressBar(value: (_step + 1) / _steps, semanticLabel: 'Step ${_step + 1} of $_steps'),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppDurations.state,
              child: KeyedSubtree(
                key: ValueKey<int>(_step),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.xxl),
                  child: ContentWidth(
                    maxWidth: 480,
                    child: switch (_step) {
                      0 => _aboutYou(),
                      1 => _interestsStep(),
                      _ => _primers(),
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutYou() {
    final cities = ref.watch(citiesProvider);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: const Text('Let’s set you up', style: AppText.h1)),
          const SizedBox(height: AppSpacing.sm),
          const Text('Hosts see your first name when you book.', style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.xxl),
          AppTextField(
            label: 'Your name',
            controller: _name,
            hint: 'Full name',
            validator: Validators.name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const <String>[AutofillHints.name],
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Your city', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          AsyncView<List<City>>(
            value: cities,
            onRetry: () => ref.invalidate(citiesProvider),
            skeleton: const SkeletonText(lines: 2),
            builder: (context, list) => Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final c in list.where((c) => c.isLive))
                  AppChip(label: c.name, icon: Icons.location_city_rounded, selected: _cityId == c.id, onTap: () => setState(() => _cityId = c.id)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _interestsStep() {
    final categories = ref.watch(categoriesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(header: true, child: const Text('What do you enjoy?', style: AppText.h1)),
        const SizedBox(height: AppSpacing.sm),
        const Text('We’ll use this to suggest weekends. Pick as many as you like.', style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.xxl),
        AsyncView<List<ExperienceCategory>>(
          value: categories,
          onRetry: () => ref.invalidate(categoriesProvider),
          skeleton: const SkeletonText(lines: 3),
          builder: (context, list) => Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final c in list)
                AppChip(
                  label: c.name,
                  icon: AppIcons.of(c.icon),
                  selected: _interests.contains(c.id),
                  onTap: () => setState(() => _interests.contains(c.id) ? _interests.remove(c.id) : _interests.add(c.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _primers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(header: true, child: const Text('Stay in the loop', style: AppText.h1)),
        const SizedBox(height: AppSpacing.sm),
        const Text('You can change these any time in Settings.', style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.xxl),
        _Primer(
          icon: Icons.notifications_active_rounded,
          title: 'Trip reminders and deals',
          body: 'We’ll remind you the evening before, tell you when friends pay their share, and when a saved experience drops in price.',
          value: _notifications,
          onChanged: (v) => setState(() => _notifications = v),
        ),
        const SizedBox(height: AppSpacing.md),
        _Primer(
          icon: Icons.near_me_rounded,
          title: 'Use my location',
          body: 'Shows how far meeting points are and helps hosts find you on the day. Only while you use the app.',
          value: _location,
          onChanged: (v) => setState(() => _location = v),
        ),
      ],
    );
  }
}

class _Primer extends StatelessWidget {
  const _Primer({required this.icon, required this.title, required this.body, required this.value, required this.onChanged});

  final IconData icon;
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(color: AppColors.sunLight, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.ink),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppText.title),
                const SizedBox(height: AppSpacing.xs),
                Text(body, style: AppText.smallMuted),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeTrackColor: AppColors.ink),
        ],
      ),
    );
  }
}
