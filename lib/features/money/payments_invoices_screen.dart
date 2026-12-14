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
import 'invoice_pdf.dart';

class PaymentsInvoicesScreen extends ConsumerStatefulWidget {
  const PaymentsInvoicesScreen({super.key});

  @override
  ConsumerState<PaymentsInvoicesScreen> createState() => _PaymentsInvoicesScreenState();
}

class _PaymentsInvoicesScreenState extends ConsumerState<PaymentsInvoicesScreen> {
  String? _opening;

  Future<void> _invoice(String bookingId) async {
    setState(() => _opening = bookingId);
    final r = await ref.read(bookingRepositoryProvider).invoice(bookingId);
    if (!mounted) return;
    final inv = r.valueOrNull;
    if (inv == null) {
      setState(() => _opening = null);
      Toast.show(context, r.failureOrNull!.message, kind: ToastKind.error);
      return;
    }
    try {
      await InvoicePdf.share(inv);
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t open the invoice on this device.', kind: ToastKind.error);
    }
    if (mounted) setState(() => _opening = null);
  }

  static (String, Color) _status(PaymentStatus s) => switch (s) {
    PaymentStatus.captured => ('Paid', AppColors.success),
    PaymentStatus.created => ('Pending', AppColors.muted),
    PaymentStatus.failed => ('Failed', AppColors.danger),
    PaymentStatus.refunded => ('Refunded', AppColors.link),
    PaymentStatus.partiallyRefunded => ('Part refunded', AppColors.link),
  };

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(paymentHistoryProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Payments and invoices'),
      body: AsyncView<List<PaymentHistoryVm>>(
        value: history,
        onRetry: () => ref.invalidate(paymentHistoryProvider),
        skeleton: const SkeletonList(count: 5),
        isEmpty: (l) => l.isEmpty,
        empty: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No payments yet',
          message: 'Your payments, refunds and invoices will show here.',
          actionLabel: 'Explore',
          onAction: () => context.go(Routes.explore),
        ),
        builder: (context, list) {
          final sorted = [...list]..sort((a, b) => b.payment.createdAt.compareTo(a.payment.createdAt));
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) {
              final h = sorted[i];
              final p = h.payment;
              final (label, color) = _status(p.status);
              return StaggerIn(
                index: i,
                child: ContentWidth(
                  child: AppCard(
                    onTap: () => context.push(Routes.booking(h.bookingCode)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(h.experienceTitle, style: AppText.bodyStrong),
                                  Text('${p.createdAt.longDate} · ${h.bookingCode}${p.method == null ? '' : ' · ${p.method}'}', style: AppText.caption),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                Text(Money.format(p.amountPaise), style: AppText.bodyStrong),
                                Text(
                                  label,
                                  style: AppText.caption.copyWith(color: color, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ],
                        ),
                        for (final r in h.refunds)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: KeyValueRow(
                              label: 'Refund · ${r.status == RefundStatus.processed ? 'processed' : 'on its way'}',
                              value: '−${Money.format(r.amountPaise + r.creditsReturnedPaise)}',
                              valueColor: AppColors.success,
                            ),
                          ),
                        if (p.status == PaymentStatus.captured || p.status == PaymentStatus.refunded || p.status == PaymentStatus.partiallyRefunded)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AppButton.ghost(
                              label: 'Invoice (PDF)',
                              icon: Icons.picture_as_pdf_rounded,
                              size: AppButtonSize.small,
                              loading: _opening == h.bookingId,
                              onPressed: _opening == null ? () => _invoice(h.bookingId) : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
