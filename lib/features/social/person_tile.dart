import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/responsive.dart';
import '../../core/result.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// A person row with the right action for the friendship state.
class PersonTile extends ConsumerStatefulWidget {
  const PersonTile({super.key, required this.person, this.onChanged});

  final PersonVm person;
  final VoidCallback? onChanged;

  @override
  ConsumerState<PersonTile> createState() => _PersonTileState();
}

class _PersonTileState extends ConsumerState<PersonTile> {
  bool _busy = false;
  FriendState? _override;

  Future<void> _do(Future<AppResult<void>> Function() call, FriendState next, String done) async {
    setState(() => _busy = true);
    final r = await call();
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) {
      setState(() => _override = next);
      Toast.show(context, done, kind: ToastKind.success);
      widget.onChanged?.call();
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final social = ref.read(socialRepositoryProvider);
    final state = _override ?? p.state;
    final first = p.profile.fullName.split(' ').first;
    final sub = <String>['@${p.profile.username}', if (p.mutualCount > 0) '${p.mutualCount} mutual', ?p.context].join(' · ');
    Widget action;
    switch (state) {
      case FriendState.none:
        action = AppButton(
          label: 'Add',
          expand: false,
          loading: _busy,
          onPressed: _busy ? null : () => _do(() => social.sendRequest(p.profile.id), FriendState.requestSent, 'Request sent to $first'),
        );
      case FriendState.requestSent:
        action = AppButton.secondary(
          label: 'Requested',
          expand: false,
          loading: _busy,
          onPressed: p.requestId == null || _busy ? null : () => _do(() => social.cancelRequest(p.requestId!), FriendState.none, 'Request cancelled'),
        );
      case FriendState.requestReceived:
        action = Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIconButton(
              icon: Icons.close_rounded,
              label: 'Decline $first',
              onPressed: _busy ? null : () => _do(() => social.respond(p.requestId!, accept: false), FriendState.none, 'Request declined'),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppButton(
              variant: AppButtonVariant.sun,
              label: 'Accept',
              expand: false,
              loading: _busy,
              onPressed: _busy ? null : () => _do(() => social.respond(p.requestId!, accept: true), FriendState.friends, 'You and $first are now friends'),
            ),
          ],
        );
      case FriendState.friends:
        action = const StatusPill(label: 'Friends', icon: Icons.check_rounded);
      case FriendState.blocked:
        action = const StatusPill(label: 'Blocked');
      case FriendState.me:
        action = const StatusPill(label: 'You');
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: state == FriendState.me ? null : () => context.push(Routes.friend(p.profile.username)),
        semanticLabel: '${p.profile.fullName}, $sub',
        child: _beside(
          context,
          action,
          Row(
            children: <Widget>[
              Avatar(name: p.profile.fullName, url: p.profile.avatarUrl),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(p.profile.fullName, style: AppText.bodyStrong, maxLines: AppResponsive.lines(context, 1), overflow: TextOverflow.ellipsis),
                    Text(sub, style: AppText.caption, maxLines: AppResponsive.lines(context, 2), overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// [action] after [person], or under them when text is large.
  static Widget _beside(BuildContext context, Widget action, Widget person) => AppResponsive.stacks(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            person,
            const SizedBox(height: AppSpacing.sm),
            Align(alignment: Alignment.centerRight, child: action),
          ],
        )
      : Row(
          children: <Widget>[
            Expanded(child: person),
            const SizedBox(width: AppSpacing.sm),
            action,
          ],
        );
}
