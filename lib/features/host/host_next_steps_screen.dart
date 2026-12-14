import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Application status (before approval) and the onboarding checklist.
class HostNextStepsScreen extends ConsumerWidget {
  const HostNextStepsScreen({super.key});

  Future<void> _addPayout(BuildContext context, WidgetRef ref) async {
    final ok = await BottomSheetX.show<bool>(context, title: 'Payout account', builder: (_) => const _PayoutSheet());
    if (ok != true || !context.mounted) return;
    final r = await ref.read(hostRepositoryProvider).completeOnboardingStep(OnboardingSteps.payout);
    if (!context.mounted) return;
    r.fold((_) => Toast.show(context, 'Payout account saved', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = ref.watch(myHostProvider);
    final app = ref.watch(myApplicationProvider).value;
    return AppScaffold(
      topBar: const TopBar(title: 'Next steps', fallbackRoute: Routes.profile),
      body: AsyncView<Host?>(
        value: host,
        onRetry: () => ref.invalidate(myHostProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        isEmpty: (h) => h == null && app == null,
        empty: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'No application yet',
          message: 'Apply to host and we’ll guide you through setup.',
          actionLabel: 'Become a host',
          onAction: () => context.push(Routes.hostApply),
        ),
        builder: (context, h) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: h == null ? _Application(app: app!) : _Checklist(host: h, onPayout: () => _addPayout(context, ref)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Application extends StatelessWidget {
  const _Application({required this.app});

  final HostApplication app;

  @override
  Widget build(BuildContext context) {
    final s = app.status;
    final steps = <(String, String, bool)>[
      ('Application sent', app.createdAt.longDate, true),
      ('Review by our team', 'Usually within 2 days', s != HostApplicationStatus.submitted),
      ('Trial visit', app.trialVisitAt == null ? 'We’ll call to schedule it' : app.trialVisitAt!.dayTime, s == HostApplicationStatus.approved),
      ('Approved', 'Switch to host mode and publish your first listing', s == HostApplicationStatus.approved),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(app.businessName, style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        StatusPill(
          label: switch (s) {
            HostApplicationStatus.submitted => 'Submitted',
            HostApplicationStatus.trialScheduled => 'Trial visit scheduled',
            HostApplicationStatus.approved => 'Approved',
            HostApplicationStatus.rejected => 'Not approved',
          },
          color: s == HostApplicationStatus.rejected ? AppColors.dangerLight : AppColors.skyLight,
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final (i, st) in steps.indexed) _Step(index: i + 1, title: st.$1, subtitle: st.$2, done: st.$3, last: i == steps.length - 1),
        if (s == HostApplicationStatus.rejected) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          if (app.adminNote != null) Text(app.adminNote!, style: AppText.body),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Apply again', onPressed: () => context.push(Routes.hostApply)),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton.secondary(label: 'Questions? Chat with us', icon: Icons.chat_rounded, onPressed: () => context.push(Routes.help)),
      ],
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.host, required this.onPayout});

  final Host host;
  final VoidCallback onPayout;

  @override
  Widget build(BuildContext context) {
    final done = OnboardingSteps.done(host.onboardingSteps);
    final total = OnboardingSteps.all.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(done == total ? 'You’re all set!' : 'Finish setting up', style: AppText.h2),
        const SizedBox(height: AppSpacing.sm),
        ProgressBar(value: done / total, color: done == total ? AppColors.success : AppColors.sun, semanticLabel: '$done of $total steps done'),
        const SizedBox(height: AppSpacing.xs),
        Text('$done of $total steps done', style: AppText.caption),
        const SizedBox(height: AppSpacing.xl),
        for (final (i, (key, title, subtitle)) in OnboardingSteps.all.indexed)
          _Step(
            index: i + 1,
            title: title,
            subtitle: subtitle,
            done: host.onboardingSteps[key] ?? false,
            last: i == total - 1,
            action: host.onboardingSteps[key] ?? false
                ? null
                : switch (key) {
                    OnboardingSteps.payout => AppButton.secondary(label: 'Add account', size: AppButtonSize.small, expand: false, onPressed: onPayout),
                    OnboardingSteps.firstListing => AppButton.secondary(
                      label: 'Create listing',
                      size: AppButtonSize.small,
                      expand: false,
                      onPressed: () => context.push(Routes.newListing),
                    ),
                    _ => null,
                  },
          ),
        if (done == total) ...<Widget>[const SizedBox(height: AppSpacing.lg), AppButton(label: 'Go to Today', onPressed: () => context.go(Routes.host))],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.title, required this.subtitle, required this.done, required this.last, this.action});

  final int index;
  final String title;
  final String subtitle;
  final bool done;
  final bool last;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$title, ${done ? 'done' : 'to do'}. $subtitle',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Column(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.success : AppColors.surface,
                    border: Border.all(color: done ? AppColors.success : AppColors.line, width: 2),
                  ),
                  child: done
                      ? const Icon(Icons.check_rounded, size: 18, color: AppColors.onInk)
                      : Text('$index', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (!last) Expanded(child: Container(width: 2, color: done ? AppColors.success : AppColors.line)),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppText.bodyStrong),
                    Text(subtitle, style: AppText.caption),
                    if (action != null) ...<Widget>[const SizedBox(height: AppSpacing.sm), action!],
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

class _PayoutSheet extends StatefulWidget {
  const _PayoutSheet();

  @override
  State<_PayoutSheet> createState() => _PayoutSheetState();
}

class _PayoutSheetState extends State<_PayoutSheet> {
  final _form = GlobalKey<FormState>();
  final _upi = TextEditingController();

  @override
  void dispose() {
    _upi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text('Earnings are paid to this UPI ID 24 hours after each session.', style: AppText.smallMuted),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'UPI ID',
                controller: _upi,
                hint: 'name@bank',
                autofocus: true,
                validator: (v) => RegExp(r'^[a-zA-Z0-9.\-_]{2,}@[a-zA-Z]{2,}$').hasMatch((v ?? '').trim()) ? null : 'Enter a UPI ID like name@bank',
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Save',
                onPressed: () {
                  if (_form.currentState?.validate() ?? false) Navigator.of(context).pop(true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
