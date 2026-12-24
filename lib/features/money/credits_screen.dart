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
                    _Balance(summary: s, now: now),
                    const SizedBox(height: AppSpacing.sm),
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
                    if (ledger.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      Semantics(header: true, child: const Text('History', style: AppText.h3)),
                      const SizedBox(height: AppSpacing.md),
                      ShowMore<CreditLedger>(
                          items: ledger,
                          builder: (context, shown) => AppCard(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                                child: Column(
                                  children: <Widget>[
                                    for (final (i, e) in shown.indexed) ...<Widget>[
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
                              )),
                    ],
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

/// What's in the wallet, what runs out soon, and one clear way to spend it.
class _Balance extends StatelessWidget {
  const _Balance({required this.summary, required this.now});

  final CreditSummary summary;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final days = s.nextExpiry?.difference(now).inDays.clamp(0, 999);
    return AppCard(
      color: AppColors.royal,
      pop: true,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('BALANCE', style: AppText.overline.copyWith(color: AppColors.onInk)),
                    const SizedBox(height: AppSpacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CountUp(value: s.balancePaise, style: AppText.hero.copyWith(color: AppColors.onInk), format: Money.format),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const IconTile(Icons.savings_rounded, size: 60),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (s.expiringSoonPaise > 0 && days != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Sticker(
                '${Money.format(s.expiringSoonPaise)} ${days == 0 ? 'expires today' : 'expires in $days ${days == 1 ? 'day' : 'days'}'}',
                color: AppColors.coral,
                icon: Icons.hourglass_bottom_rounded,
              ),
            )
          else
            Text(
              s.balancePaise > 0 ? 'Comes off your share at checkout.' : 'Earn some below, then spend them at checkout.',
              style: AppText.small.copyWith(color: AppColors.onInk),
            ),
          if (s.balancePaise > 0) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Use it', variant: AppButtonVariant.sun, onPressed: () => context.go(Routes.explore)),
          ],
        ],
      ),
    );
  }
}
