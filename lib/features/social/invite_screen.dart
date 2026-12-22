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
import '../common/friend_code.dart';

/// Referral code, share, and the status of everyone you've invited.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key, this.code});

  /// A friend's code from an invite link.
  final String? code;

  static (String, Color) _status(String s) => switch (s) {
    'rewarded' => ('Reward earned', AppColors.green),
    'joined' => ('Joined · reward after first trip', AppColors.royal),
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
                  Text('Give ${Money.format(v!.rewardPaise)}, get ${Money.format(v.rewardPaise)}', style: AppText.h2),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Friends get ${Money.format(v.rewardPaise)} in credits for their first experience. You get ${Money.format(v.rewardPaise)} in credits when they finish it.',
                    style: AppText.body,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CodeTicket(code: v.code),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Share invite',
                    variant: AppButtonVariant.sun,
                    icon: Icons.ios_share_rounded,
                    onPressed: () => SharePlus.instance.share(ShareParams(text: v.shareText, subject: 'Join me on Elsewhrr')),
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
                  const SizedBox(height: AppSpacing.lg),
                  FriendCodeCard(invite: v, code: code),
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
                              Text('+${Money.format(r.referral.rewardPaise)}', style: AppText.bodyStrong.copyWith(color: AppColors.green))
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

/// The code on a ticket, with a Copy stub that confirms once tapped.
class _CodeTicket extends StatefulWidget {
  const _CodeTicket({required this.code});

  final String code;

  @override
  State<_CodeTicket> createState() => _CodeTicketState();
}

class _CodeTicketState extends State<_CodeTicket> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    Toast.show(context, 'Code copied', kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Invite code ${widget.code}. Tap to copy',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.groupR,
        onTap: _copy,
        child: TicketCard(
          color: AppColors.sun,
          main: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('YOUR CODE', style: AppText.overline),
              const SizedBox(height: AppSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(widget.code, style: AppText.h1),
              ),
            ],
          ),
          stub: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_copied ? 'Copied!' : 'Copy', style: AppText.button),
          ),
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
      label: 'Nudge',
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
