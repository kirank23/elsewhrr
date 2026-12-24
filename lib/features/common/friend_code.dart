import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// "Have a friend's code?": adds the reward to your credits. Once used it says
/// whose code it was; guests who have booked before see who codes are for.
class FriendCodeCard extends ConsumerStatefulWidget {
  const FriendCodeCard({super.key, required this.invite, this.code});

  final InviteVm invite;

  /// From an invite link, filled in and ready to add.
  final String? code;

  @override
  ConsumerState<FriendCodeCard> createState() => _FriendCodeCardState();
}

class _FriendCodeCardState extends ConsumerState<FriendCodeCard> {
  late final _code = TextEditingController(text: widget.code);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(socialRepositoryProvider).redeemFriendCode(_code.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = r.failureOrNull?.message;
    });
    if (r.valueOrNull case final used?) {
      Toast.show(context, '${Money.format(used.rewardPaise)} added to your credits', kind: ToastKind.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.invite;
    if (v.joinedWith case final used?) {
      return AppCard(
        color: AppColors.greenLight,
        child: Row(
          children: <Widget>[
            const AppIcon(Icons.check_circle_rounded, color: AppColors.green),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('You joined with ${used.name}’s code', style: AppText.title),
                  Text('${Money.format(used.rewardPaise)} went to your credits. Use it at checkout.', style: AppText.small),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: const Text('Have a friend’s code?', style: AppText.title)),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            v.canUseCode
                ? 'Add it before your first booking and get ${Money.format(v.rewardPaise)} in credits.'
                : 'Friend codes are for new guests, before their first booking. Share yours instead.',
            style: AppText.small,
          ),
          if (v.canUseCode) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    label: 'Friend’s code',
                    child: TextField(
                      controller: _code,
                      enabled: !_busy,
                      textCapitalization: TextCapitalization.characters,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _add(),
                      onChanged: (_) => _error == null ? null : setState(() => _error = null),
                      style: AppText.body.copyWith(color: AppColors.ink),
                      decoration: const InputDecoration(hintText: 'Enter code'),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppButton.secondary(label: 'Add', semanticLabel: 'Add friend’s code', expand: false, loading: _busy, onPressed: _busy ? null : _add),
              ],
            ),
            if (_error case final e?) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                liveRegion: true,
                child: Text(
                  e,
                  style: AppText.small.copyWith(color: AppColors.danger, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
