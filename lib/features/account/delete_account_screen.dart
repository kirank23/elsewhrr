import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

/// Consequences, upcoming bookings, OTP confirm and a 14-day grace period.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  String? _reason;
  bool _confirming = false;
  bool _busy = false;
  String? _error;

  static const List<String> _reasons = <String>[
    'I don’t use it any more',
    'Too many notifications',
    'Privacy concerns',
    'I had a bad experience',
    'Something else',
  ];

  Future<void> _submit(String otp) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(privacyRepositoryProvider).requestDeletion(otp: otp, reason: _reason);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((d) {
      setState(() => _confirming = false);
      Toast.show(context, 'Deletion scheduled for ${d.scheduledFor.longDate}', kind: ToastKind.success);
    }, (f) => setState(() => _error = f.message));
  }

  Future<void> _cancel() async {
    setState(() => _busy = true);
    final r = await ref.read(privacyRepositoryProvider).cancelDeletion();
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (_) => Toast.show(context, 'Deletion cancelled. Glad you’re staying!', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheduled = ref.watch(deletionProvider).value;
    final impact = ref.watch(deletionImpactProvider);
    final active = scheduled != null && scheduled.status == DeletionStatus.scheduled;
    return AppScaffold(
      topBar: const TopBar(title: 'Delete account', fallbackRoute: Routes.accountSettings),
      body: active
          ? _scheduled(scheduled)
          : AsyncView<DeletionImpact>(
              value: impact,
              onRetry: () => ref.invalidate(deletionImpactProvider),
              skeleton: const SkeletonList(count: 4, withAvatar: false),
              builder: (context, i) => _impact(i),
            ),
    );
  }

  Widget _scheduled(DeletionRequest d) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(
                child: IconTile(Icons.hourglass_top_rounded, size: 72, color: AppColors.dangerLight, iconColor: AppColors.danger),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Your account will be deleted on ${d.scheduledFor.longDate}', style: AppText.h2, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Changed your mind? Cancel any time before then and everything stays as it is.',
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(label: 'Keep my account', loading: _busy, onPressed: _busy ? null : _cancel),
            ],
          ),
        ),
      ],
    );
  }

  Widget _impact(DeletionImpact i) {
    final upcoming = i.upcomingBookings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Align(
                alignment: Alignment.centerLeft,
                child: IconTile(Icons.delete_outline_rounded, size: 56, color: AppColors.dangerLight, iconColor: AppColors.danger),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('We’re sorry to see you go', style: AppText.h2),
              const SizedBox(height: AppSpacing.sm),
              const Text('Here’s what happens when you delete your account:', style: AppText.bodyMuted),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  children: <Widget>[
                    const _Consequence(icon: Icons.schedule_rounded, text: 'You have 14 days to change your mind. After that it’s permanent.'),
                    _Consequence(
                      icon: Icons.event_busy_rounded,
                      text: upcoming.isEmpty
                          ? 'You have no upcoming bookings.'
                          : '${upcoming.length} upcoming ${upcoming.length == 1 ? 'booking is' : 'bookings are'} cancelled, with refunds under each cancellation policy.',
                    ),
                    if (i.creditsPaise > 0) _Consequence(icon: Icons.savings_outlined, text: 'Your ${Money.format(i.creditsPaise)} in credits will be lost.'),
                    if (i.areaQuests > 0) const _Consequence(icon: Icons.map_outlined, text: 'Your Sidequests progress, stamps and photos will be erased.'),
                    if (i.isHost) const _Consequence(icon: Icons.storefront_outlined, text: 'Your listings are paused. Pending payouts are still paid.'),
                    const _Consequence(icon: Icons.receipt_long_outlined, text: 'We keep invoices for 8 years, as Indian tax law requires.'),
                  ],
                ),
              ),
              if (upcoming.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                for (final b in upcoming)
                  SettingsRow(
                    title: 'Booking ${b.code}',
                    subtitle: 'Tap to review before deleting.',
                    icon: Icons.luggage_outlined,
                    onTap: () => context.push(Routes.booking(b.code)),
                  ),
              ],
              const SizedBox(height: AppSpacing.xl),
              const Text('Why are you leaving? (optional)', style: AppText.title),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[for (final r in _reasons) AppChip(label: r, selected: _reason == r, onTap: () => setState(() => _reason = r))],
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(label: 'Keep my account', onPressed: () => context.canPop() ? context.pop() : context.go(Routes.profile)),
              const SizedBox(height: AppSpacing.md),
              if (!_confirming)
                AppButton.danger(label: 'Send code and delete', onPressed: () => setState(() => _confirming = true))
              else ...<Widget>[
                const Text('Enter the code we sent to your phone to confirm. (Demo: 123456)', style: AppText.body),
                const SizedBox(height: AppSpacing.md),
                OtpField(onCompleted: _submit, hasError: _error != null, enabled: !_busy),
                if (_error != null) ...<Widget>[const SizedBox(height: AppSpacing.sm), Text(_error!, style: AppText.small.copyWith(color: AppColors.danger))],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Consequence extends StatelessWidget {
  const _Consequence({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppIcon(icon, size: AppSizes.iconMd, color: AppColors.danger),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: AppText.body)),
        ],
      ),
    );
  }
}
