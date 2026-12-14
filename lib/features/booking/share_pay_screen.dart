import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';

/// A friend's payment link: `https://wanderture.in/pay/<token>`.
class SharePayScreen extends ConsumerStatefulWidget {
  const SharePayScreen({super.key, required this.token});

  final String token;

  @override
  ConsumerState<SharePayScreen> createState() => _SharePayScreenState();
}

class _SharePayScreenState extends ConsumerState<SharePayScreen> {
  bool _paying = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    final r = await ref.read(paymentRepositoryProvider).orderForShare(widget.token);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      setState(() => _paying = false);
      Toast.show(context, f.message, kind: ToastKind.error);
      return;
    }
    final kind = await PaymentFlow.pay(context, ref, r.valueOrNull!, navigate: false);
    if (!mounted) return;
    setState(() => _paying = false);
    if (kind == PaymentOutcomeKind.success || kind == PaymentOutcomeKind.pending) {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (mounted) ref.invalidate(shareLinkProvider(widget.token));
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = ref.watch(shareLinkProvider(widget.token));
    final signedIn = ref.watch(sessionProvider).value != null;
    return AppScaffold(
      topBar: TopBar(title: 'Pay your share', fallbackRoute: signedIn ? Routes.trips : Routes.welcome),
      body: AsyncView<ShareLinkVm>(
        value: link,
        onRetry: () => ref.invalidate(shareLinkProvider(widget.token)),
        builder: (context, vm) {
          final s = vm.share;
          final paid = s.status == ShareStatus.paid;
          final closed =
              s.status == ShareStatus.expired ||
              s.status == ShareStatus.refunded ||
              vm.booking.status == BookingStatus.expired ||
              vm.booking.status == BookingStatus.cancelledByUser ||
              vm.booking.status == BookingStatus.cancelledByHost;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                maxWidth: 480,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: AppRadii.cardR,
                      child: ExperienceImage(
                        url: 'assets/images/experiences/${vm.experience.slug}.jpg',
                        categoryId: vm.experience.categoryId,
                        alt: vm.experience.title,
                        height: 180,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text('${vm.organiserName} invited you', style: AppText.overline),
                    const SizedBox(height: AppSpacing.xs),
                    Semantics(header: true, child: Text(vm.experience.title, style: AppText.h1)),
                    const SizedBox(height: AppSpacing.sm),
                    Text('${vm.slot.startsAt.dayTime} · ${vm.experience.meetingPointName}', style: AppText.bodyMuted),
                    const SizedBox(height: AppSpacing.xl),
                    AppCard(
                      child: Column(
                        children: <Widget>[
                          KeyValueRow(label: 'Paying as', value: s.payerName),
                          KeyValueRow(label: 'Booking', value: vm.booking.code),
                          KeyValueRow(label: 'Your share', value: Money.format(s.amountPaise), emphasis: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (paid)
                      AppCard(
                        color: AppColors.successLight,
                        shadow: false,
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.check_circle_rounded, color: AppColors.success),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text('Paid. See you there!', style: AppText.bodyStrong.copyWith(color: AppColors.success)),
                            ),
                          ],
                        ),
                      )
                    else if (closed)
                      const EmptyState(
                        compact: true,
                        icon: Icons.link_off_rounded,
                        title: 'This link has expired',
                        message: 'The booking was cancelled or the hold ran out. Nothing was charged.',
                      )
                    else
                      AppButton(label: 'Pay ${Money.format(s.amountPaise)}', icon: Icons.lock_rounded, loading: _paying, onPressed: _paying ? null : _pay),
                    const SizedBox(height: AppSpacing.md),
                    if (!signedIn) AppButton.ghost(label: 'New here? Create a free account', expand: true, onPressed: () => context.go(Routes.welcome)),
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
