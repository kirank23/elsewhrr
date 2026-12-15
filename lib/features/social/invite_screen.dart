import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

/// Referral code, share, and the status of everyone you've invited.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key});

  static (String, Color) _status(String s) => switch (s) {
    'rewarded' => ('Reward earned', AppColors.success),
    'joined' => ('Joined · reward after first trip', AppColors.link),
    _ => ('Invited', AppColors.muted),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invite = ref.watch(inviteProvider);
    final now = ref.watch(clockProvider).now();
    return AppScaffold(
      topBar: const TopBar(title: 'Invite friends', fallbackRoute: Routes.profile),
      body: AsyncView<InviteVm?>(
        value: invite,
        onRetry: () => ref.invalidate(inviteProvider),
        skeleton: const SkeletonList(count: 4),
        isEmpty: (v) => v == null,
        empty: const EmptyState(icon: Icons.card_giftcard_rounded, title: 'Log in to invite', message: 'Your invite code appears once you’re signed in.'),
        builder: (context, v) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppCard(
                    color: AppColors.sunLight,
                    shadow: false,
                    child: Column(
                      children: <Widget>[
                        const Icon(Icons.card_giftcard_rounded, size: 48),
                        const SizedBox(height: AppSpacing.md),
                        Text('Give ${Money.format(v!.rewardPaise)}, get ${Money.format(v.rewardPaise)}', style: AppText.h2, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Friends get ${Money.format(v.rewardPaise)} off their first experience. You get ${Money.format(v.rewardPaise)} in credits when they finish it.',
                          style: AppText.body,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Semantics(
                          button: true,
                          label: 'Invite code ${v.code}. Tap to copy',
                          excludeSemantics: true,
                          child: InkWell(
                            borderRadius: AppRadii.mdR,
                            onTap: () async {
                              await Clipboard.setData(ClipboardData(text: v.code));
                              if (context.mounted) Toast.show(context, 'Code copied', kind: ToastKind.success);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppRadii.mdR,
                                border: Border.all(color: AppColors.ink, width: 1.5),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(v.code, style: AppText.h2.copyWith(letterSpacing: 2)),
                                  const SizedBox(width: AppSpacing.md),
                                  const Icon(Icons.copy_rounded, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: 'Share invite',
                          icon: Icons.ios_share_rounded,
                          onPressed: () => SharePlus.instance.share(ShareParams(text: v.shareText, subject: 'Join me on Wanderture')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StatTile(label: 'Invited', value: '${v.referrals.length}'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: StatTile(label: 'Earned', value: Money.format(v.earnedPaise)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Your invites',
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  ),
                  if (v.referrals.isEmpty)
                    const EmptyState(compact: true, icon: Icons.outgoing_mail, title: 'No invites yet', message: 'Share your code to get started.'),
                  for (final r in v.referrals)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        child: Row(
                          children: <Widget>[
                            Avatar(name: r.name),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(r.name, style: AppText.bodyStrong),
                                  Text(_status(r.referral.status).$1, style: AppText.caption.copyWith(color: _status(r.referral.status).$2)),
                                ],
                              ),
                            ),
                            if (r.referral.status == 'invited')
                              _RemindButton(
                                referralId: r.referral.id,
                                remindedRecently: r.referral.remindedAt != null && now.difference(r.referral.remindedAt!).inHours < 24,
                              )
                            else if (r.referral.status == 'rewarded')
                              Text('+${Money.format(r.referral.rewardPaise)}', style: AppText.bodyStrong.copyWith(color: AppColors.success))
                            else
                              Text(r.referral.createdAt.dayMonth, style: AppText.caption),
                          ],
                        ),
                      ),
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

class _RemindButton extends ConsumerStatefulWidget {
  const _RemindButton({required this.referralId, required this.remindedRecently});

  final String referralId;
  final bool remindedRecently;

  @override
  ConsumerState<_RemindButton> createState() => _RemindButtonState();
}

class _RemindButtonState extends ConsumerState<_RemindButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    if (widget.remindedRecently) return const Text('Reminded', style: AppText.caption);
    return AppButton.secondary(
      label: 'Remind',
      size: AppButtonSize.small,
      expand: false,
      loading: _busy,
      onPressed: _busy
          ? null
          : () async {
              setState(() => _busy = true);
              final r = await ref.read(socialRepositoryProvider).remindReferral(widget.referralId);
              if (!context.mounted) return;
              setState(() => _busy = false);
              r.fold((_) => Toast.show(context, 'Reminder sent', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
            },
    );
  }
}
