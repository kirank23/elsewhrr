import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/responsive.dart';
import '../../core/result.dart';
import '../../data/providers.dart';
import '../../domain/gamification/squad_rules.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

const List<String> _emojis = <String>['🧭', '🌊', '⛰️', '🍜', '🚲', '🎨', '🌙', '🎉'];

/// Name and emoji of a squad, and who to start it with when it's new.
class SquadFormSheet extends ConsumerStatefulWidget {
  const SquadFormSheet({super.key, this.squad});

  /// Null for a new squad.
  final SquadVm? squad;

  static Future<bool?> show(BuildContext context, [SquadVm? squad]) => BottomSheetX.show<bool>(
    context,
    title: squad == null ? 'Start a squad' : 'Edit squad',
    overNav: true,
    builder: (_) => SquadFormSheet(squad: squad),
  );

  @override
  ConsumerState<SquadFormSheet> createState() => _SquadFormSheetState();
}

class _SquadFormSheetState extends ConsumerState<SquadFormSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.squad?.squad.name);
  late String _emoji = widget.squad?.squad.emoji ?? _emojis.first;
  final Set<String> _picked = <String>{};
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(gamificationRepositoryProvider);
    final r = widget.squad == null
        ? await repo.createSquad(name: _name.text, emoji: _emoji, friendIds: _picked)
        : await repo.editSquad(name: _name.text, emoji: _emoji);
    if (!mounted) return;
    if (r.failureOrNull case final f?) {
      setState(() {
        _busy = false;
        _error = f.message;
      });
      return;
    }
    ref.invalidate(squadProvider);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: 'Squad name',
            controller: _name,
            hint: 'e.g. Sunday Wanderers',
            maxLength: SquadRules.maxName,
            textCapitalization: TextCapitalization.words,
            errorText: _error,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[for (final e in _emojis) AppChip(label: e, selected: _emoji == e, onTap: () => setState(() => _emoji = e))],
          ),
          if (widget.squad == null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            const Text('Who’s in?', style: AppText.title),
            const SizedBox(height: AppSpacing.sm),
            _FriendPicker(picked: _picked, room: SquadRules.maxMembers - 1, onChanged: () => setState(() {})),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: widget.squad == null ? 'Start the squad' : 'Save', variant: AppButtonVariant.sun, loading: _busy, onPressed: _busy ? null : _save),
        ],
      ),
    );
  }
}

/// Adds friends to the squad you own.
class AddToSquadSheet extends ConsumerStatefulWidget {
  const AddToSquadSheet({super.key, required this.squad});

  final SquadVm squad;

  static Future<bool?> show(BuildContext context, SquadVm squad) => BottomSheetX.show<bool>(
    context,
    title: 'Add friends to ${squad.squad.name}',
    overNav: true,
    builder: (_) => AddToSquadSheet(squad: squad),
  );

  @override
  ConsumerState<AddToSquadSheet> createState() => _AddToSquadSheetState();
}

class _AddToSquadSheetState extends ConsumerState<AddToSquadSheet> {
  final Set<String> _picked = <String>{};
  bool _busy = false;
  String? _error;

  Future<void> _add() async {
    setState(() => _busy = true);
    final r = await ref.read(gamificationRepositoryProvider).addToSquad(_picked);
    if (!mounted) return;
    if (r.failureOrNull case final f?) {
      setState(() {
        _busy = false;
        _error = f.message;
      });
      return;
    }
    ref.invalidate(squadProvider);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final members = <String>{for (final m in widget.squad.members) m.id};
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _FriendPicker(picked: _picked, hidden: members, room: SquadRules.maxMembers - members.length, onChanged: () => setState(() {})),
          if (_error != null) ...<Widget>[const SizedBox(height: AppSpacing.md), Text(_error!, style: AppText.small.copyWith(color: AppColors.danger))],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: _picked.isEmpty ? 'Add to squad' : 'Add ${_picked.length} to squad',
            variant: AppButtonVariant.sun,
            loading: _busy,
            onPressed: _busy || _picked.isEmpty ? null : _add,
          ),
        ],
      ),
    );
  }
}

class _FriendPicker extends ConsumerWidget {
  const _FriendPicker({required this.picked, required this.room, required this.onChanged, this.hidden = const <String>{}});

  final Set<String> picked;
  final Set<String> hidden;

  /// How many more people fit.
  final int room;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<List<PersonVm>>(
      value: ref.watch(friendsProvider),
      onRetry: () => ref.invalidate(friendsProvider),
      skeleton: const SkeletonList(count: 3),
      builder: (context, all) {
        final friends = all.where((p) => !hidden.contains(p.profile.id)).toList();
        if (friends.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(all.isEmpty ? 'Squads are made of friends. Add one first.' : 'All your friends are in.', style: AppText.smallMuted),
              const SizedBox(height: AppSpacing.sm),
              AppButton.secondary(
                label: 'Find friends',
                icon: Icons.person_add_alt_1_rounded,
                expand: false,
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.push(Routes.addFriends);
                },
              ),
            ],
          );
        }
        return Column(
          children: <Widget>[
            for (final p in friends)
              CheckboxListTile(
                value: picked.contains(p.profile.id),
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.ink,
                secondary: Avatar(name: p.profile.fullName, url: p.profile.avatarUrl, size: AppSizes.avatarSm),
                title: Text(p.profile.fullName, style: AppText.bodyStrong),
                subtitle: Text('@${p.profile.username}', style: AppText.caption),
                onChanged: !picked.contains(p.profile.id) && picked.length >= room
                    ? null
                    : (v) {
                        (v ?? false) ? picked.add(p.profile.id) : picked.remove(p.profile.id);
                        onChanged();
                      },
              ),
            if (picked.length >= room) const Text('A squad holds ${SquadRules.maxMembers} people.', style: AppText.caption),
          ],
        );
      },
    );
  }
}

/// Who's in the squad, and what you can do about it.
class SquadMembersCard extends ConsumerWidget {
  const SquadMembersCard({super.key, required this.squad});

  final SquadVm squad;

  Future<void> _do(BuildContext context, WidgetRef ref, Future<AppResult<void>> Function(GamificationRepository r) call, String done) async {
    final r = await call(ref.read(gamificationRepositoryProvider));
    ref.invalidate(squadProvider);
    if (!context.mounted) return;
    final f = r.failureOrNull;
    Toast.show(context, f?.message ?? done, kind: f == null ? ToastKind.success : ToastKind.error);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, String id, String name) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Remove $name?',
      message: 'They won’t be told. You can add them again later.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (ok && context.mounted) await _do(context, ref, (r) => r.removeFromSquad(id), '$name was removed');
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final mine = squad.isOwner;
    final name = squad.squad.name;
    final ok = await ConfirmDialog.show(
      context,
      title: mine ? 'Delete $name?' : 'Leave $name?',
      message: mine ? 'It goes away for everyone in it. Your trips and stamps stay.' : 'You can come back if ${squad.ownerName} adds you again.',
      confirmLabel: mine ? 'Delete' : 'Leave',
      destructive: true,
    );
    if (ok && context.mounted) await _do(context, ref, (r) => r.leaveSquad(), mine ? '$name was deleted' : 'You left $name');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = squad;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: const Text('Who’s in', style: AppText.h3)),
          const SizedBox(height: AppSpacing.sm),
          for (final m in s.members)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: <Widget>[
                  Avatar(name: m.fullName, url: m.avatarUrl, size: AppSizes.avatarSm),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          m.id == s.meId ? 'You' : m.fullName,
                          style: AppText.bodyStrong,
                          maxLines: AppResponsive.lines(context, 1),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (m.id == s.squad.ownerId) const Text('Started the squad', style: AppText.caption),
                      ],
                    ),
                  ),
                  if (s.isOwner && m.id != s.squad.ownerId)
                    AppIconButton(
                      icon: Icons.close_rounded,
                      label: 'Remove ${m.fullName}',
                      onPressed: () => _remove(context, ref, m.id, m.fullName.split(' ').first),
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          if (s.isOwner) ...<Widget>[
            AppButton(
              label: 'Add friends',
              variant: AppButtonVariant.sun,
              leading: const MovingIcon(Icons.person_add_alt_1_rounded, motion: IconMotion.beat),
              onPressed: s.members.length >= SquadRules.maxMembers ? null : () => AddToSquadSheet.show(context, s),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton.secondary(label: 'Edit', onPressed: () => SquadFormSheet.show(context, s)),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton.danger(label: 'Delete squad', onPressed: () => _leave(context, ref)),
                ),
              ],
            ),
          ] else
            AppButton.danger(label: 'Leave squad', onPressed: () => _leave(context, ref)),
        ],
      ),
    );
  }
}
