import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Hands payout details over to Razorpay. Nothing here asks for a bank
/// account or PAN number, and nothing should.
class PayoutSetupScreen extends ConsumerStatefulWidget {
  const PayoutSetupScreen({super.key});

  @override
  ConsumerState<PayoutSetupScreen> createState() => _PayoutSetupScreenState();
}

class _PayoutSetupScreenState extends ConsumerState<PayoutSetupScreen> {
  VendorType? _picked;
  bool _busy = false;

  static const Map<VendorType, String> _kinds = <VendorType, String>{
    VendorType.individual: 'Individual',
    VendorType.smallBusiness: 'Sole proprietor',
    VendorType.agency: 'Company or LLP',
    VendorType.ngo: 'Trust or NGO',
  };

  void _leave() => context.canPop() ? context.pop() : context.go(Routes.hostNextSteps);

  Future<void> _continue(VendorType kind) async {
    final status = await BottomSheetX.show<HostPayoutStatus>(context, title: 'Razorpay · test page', builder: (_) => const _RazorpayStandIn());
    if (status == null || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(hostRepositoryProvider).payoutSetupReturned(kind, status);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (_) => Toast.show(context, switch (status) {
        HostPayoutStatus.active => 'You’re verified. We’ll pay you on Fridays.',
        HostPayoutStatus.actionNeeded => 'Razorpay needs something else from you.',
        _ => 'Sent. Razorpay is checking your details.',
      }, kind: status == HostPayoutStatus.actionNeeded ? ToastKind.error : ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final host = ref.watch(myHostProvider);
    final h = host.value;
    final status = h?.payoutStatus ?? HostPayoutStatus.notStarted;
    final kind = _picked ?? h?.vendorType ?? VendorType.individual;
    final active = status == HostPayoutStatus.active;
    return AppScaffold(
      topBar: const TopBar(
        kicker: 'Step 5 of 6 · Payouts',
        title: 'Where should we pay you?',
        highlight: 'pay',
        subtitle: 'Every Friday, for sessions that ended at least 24 hours earlier.',
        fallbackRoute: Routes.hostNextSteps,
      ),
      bottomBar: h == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (active)
                  AppButton(label: 'Done', variant: AppButtonVariant.sun, tall: true, onPressed: _leave)
                else ...<Widget>[
                  AppButton(
                    label: switch (status) {
                      HostPayoutStatus.pending => 'Check on Razorpay',
                      HostPayoutStatus.actionNeeded => 'Fix it on Razorpay',
                      _ => 'Continue to Razorpay',
                    },
                    variant: AppButtonVariant.sun,
                    tall: true,
                    trailingIcon: Icons.open_in_new_rounded,
                    loading: _busy,
                    onPressed: _busy ? null : () => _continue(kind),
                  ),
                  AppButton.ghost(label: 'I’ll do this later', expand: true, onPressed: _leave),
                ],
              ],
            ),
      body: AsyncView<Host?>(
        value: host,
        onRetry: () => ref.invalidate(myHostProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        isEmpty: (h) => h == null,
        empty: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'You’re not a host yet',
          message: 'Set up payouts once you’re approved.',
          actionLabel: 'Become a host',
          onAction: () => context.push(Routes.hostApply),
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xl),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (status != HostPayoutStatus.notStarted) ...<Widget>[_StatusNote(status), const SizedBox(height: AppSpacing.lg)],
                  if (!active) ...<Widget>[
                    const Text('You are', style: AppText.title),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final MapEntry(key: k, value: label) in _kinds.entries)
                          AppChip(label: label, selected: k == kind, onTap: () => setState(() => _picked = k)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  const AppCard(
                    child: Column(
                      children: <Widget>[
                        _Row(1, 'Verify with Razorpay', 'Bank account, PAN and a selfie on Razorpay’s own secure page. About 5 minutes.'),
                        Divider(height: AppSpacing.xxl, color: AppColors.divider),
                        _Row(2, 'Razorpay checks it', 'Usually 1 to 2 working days. You’ll see the result here.'),
                        Divider(height: AppSpacing.xxl, color: AppColors.divider),
                        _Row(3, 'Get paid every Friday', 'Straight to your bank. Statements are in Earnings.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _Banner(
                    icon: Icons.lock_outline_rounded,
                    color: AppColors.greenLight,
                    text:
                        'Elsewhrr never sees or stores your full bank account number or PAN. You can take bookings before this is done. '
                        'Your earnings wait safely until you’re verified.',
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

class _StatusNote extends StatelessWidget {
  const _StatusNote(this.status);

  final HostPayoutStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
    HostPayoutStatus.active => const _Banner(
      icon: Icons.verified_rounded,
      color: AppColors.greenLight,
      text: 'You’re verified with Razorpay. Payouts go to your bank every Friday.',
    ),
    HostPayoutStatus.actionNeeded => const _Banner(
      icon: Icons.error_outline_rounded,
      color: AppColors.dangerLight,
      text: 'Razorpay couldn’t confirm your details. Open their page to see what’s missing.',
    ),
    _ => const _Banner(
      icon: Icons.hourglass_top_rounded,
      color: AppColors.sunLight,
      text: 'Razorpay is checking your details. This usually takes 1 to 2 working days.',
    ),
  };
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    color: color,
    shadow: false,
    border: Border.all(width: AppSizes.outline),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppIcon(icon, size: AppSizes.iconMd),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(text, style: AppText.small)),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.number, this.title, this.text);

  final int number;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Container(
        width: AppSizes.iconXl,
        height: AppSizes.iconXl,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(width: AppSizes.outline),
        ),
        child: Text(
          '$number',
          style: AppText.small.copyWith(fontWeight: FontWeight.w800),
          textScaler: TextScaler.noScaling,
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: AppText.title),
            Text(text, style: AppText.caption),
          ],
        ),
      ),
    ],
  );
}

/// Stands in for Razorpay's hosted page in the demo. It has no fields on
/// purpose: bank and PAN details are only ever typed on Razorpay's own page.
class _RazorpayStandIn extends StatelessWidget {
  const _RazorpayStandIn();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: <Widget>[
          const Text('The real app opens Razorpay’s own secure page here. Nothing is sent in this demo. Pick how their check ends.', style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.xs),
          AppButton(label: 'Verified', onPressed: () => Navigator.of(context).pop(HostPayoutStatus.active)),
          AppButton.secondary(label: 'Still checking', onPressed: () => Navigator.of(context).pop(HostPayoutStatus.pending)),
          AppButton.secondary(label: 'Something’s missing', onPressed: () => Navigator.of(context).pop(HostPayoutStatus.actionNeeded)),
        ],
      ),
    );
  }
}
