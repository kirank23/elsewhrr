import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});

  static String reasonLabel(CreditReason r) => switch (r) {
    CreditReason.referral => 'Friend joined with your code',
    CreditReason.hostCancellation => 'Host cancelled: sorry credit',
    CreditReason.prize => 'Quest prize',
    CreditReason.refundReturn => 'Credits returned from a refund',
    CreditReason.bookingUse => 'Used on a booking',
    CreditReason.expiry => 'Expired',
    CreditReason.adminAdjustment => 'Adjustment from support',
    CreditReason.welcome => 'Welcome gift',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(creditSummaryProvider);
    final now = ref.read(clockProvider).now();
    return AppScaffold(
      topBar: const TopBar(title: 'Credits'),
      body: AsyncView<CreditSummary>(
        value: summary,
        onRetry: () => ref.invalidate(creditSummaryProvider),
        skeleton: const SkeletonList(count: 5),
        builder: (context, s) {
          final ledger = <CreditLedger>[...s.ledger]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Transform.rotate(
                      angle: AppTilt.radians(AppTilt.highlight),
                      child: AppCard(
                        color: AppColors.sun,
                        pop: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text('BALANCE', style: AppText.overline),
                            const SizedBox(height: AppSpacing.xs),
                            CountUp(value: s.balancePaise, style: AppText.hero, format: Money.format),
                            const SizedBox(height: AppSpacing.sm),
                            const Text('Use credits on your share at checkout.', style: AppText.small),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (s.expiringSoonPaise > 0 && s.nextExpiry != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Sticker(
                            '${Money.format(s.expiringSoonPaise)} expiring in ${s.nextExpiry!.difference(now).inDays.clamp(0, 999)} days',
                            color: AppColors.coral,
                            icon: Icons.hourglass_bottom_rounded,
                          ),
                          AppButton.ghost(label: 'Use it', size: AppButtonSize.small, onPressed: () => context.go(Routes.explore)),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Semantics(header: true, child: const Text('Earn more', style: AppText.h3)),
                    const SizedBox(height: AppSpacing.sm),
                    SettingsGroup(
                      children: <Widget>[
                        SettingsRow(
                          title: 'Invite friends',
                          subtitle: 'You get credits when they finish their first trip.',
                          icon: Icons.card_giftcard_rounded,
                          onTap: () => context.push(Routes.invite),
                        ),
                        SettingsRow(
                          title: 'Add a friend’s code',
                          subtitle: 'For new guests, before their first booking.',
                          icon: Icons.redeem_rounded,
                          onTap: () => context.push(Routes.invite),
                        ),
                        SettingsRow(
                          title: 'Finish a quest',
                          subtitle: 'Some quests pay out in credits.',
                          icon: Icons.emoji_events_rounded,
                          onTap: () => context.go(Routes.passport),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Semantics(header: true, child: const Text('History', style: AppText.h3)),
                    const SizedBox(height: AppSpacing.md),
                    if (ledger.isEmpty)
                      const EmptyState(
                        compact: true,
                        icon: Icons.savings_outlined,
                        title: 'No credits yet',
                        message: 'Invite friends or complete quests to earn some.',
                      )
                    else
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                        child: Column(
                          children: <Widget>[
                            for (final (i, e) in ledger.indexed) ...<Widget>[
                              if (i > 0) const Divider(color: AppColors.divider, height: 1),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(e.note ?? reasonLabel(e.reason), style: AppText.body),
                                          Text(
                                            <String>[
                                              e.createdAt.longDate,
                                              if (e.expiresAt != null && e.amountPaise > 0)
                                                e.expiresAt!.isAfter(now) ? 'expires ${e.expiresAt!.longDate}' : 'expired',
                                            ].join(' · '),
                                            style: AppText.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      Money.format(e.amountPaise, showPlus: true),
                                      style: AppText.bodyStrong.copyWith(color: e.amountPaise > 0 ? AppColors.green : AppColors.ink),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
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
