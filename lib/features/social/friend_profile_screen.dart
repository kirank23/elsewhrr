import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/result.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';

class FriendProfileScreen extends ConsumerStatefulWidget {
  const FriendProfileScreen({super.key, required this.username});

  final String username;

  @override
  ConsumerState<FriendProfileScreen> createState() => _FriendProfileScreenState();
}

enum _Menu { unfriend, block, report }

class _FriendProfileScreenState extends ConsumerState<FriendProfileScreen> {
  bool _busy = false;

  Future<void> _act(Future<AppResult<void>> Function() call, String done, {bool leave = false}) async {
    setState(() => _busy = true);
    final r = await call();
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) {
      Toast.show(context, done, kind: ToastKind.success);
      ref.invalidate(friendProfileProvider(widget.username));
      if (leave) context.canPop() ? context.pop() : context.go(Routes.friendsPath);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _menu(_Menu m, PersonVm p) async {
    final social = ref.read(socialRepositoryProvider);
    final first = p.profile.fullName.split(' ').first;
    switch (m) {
      case _Menu.unfriend:
        final ok = await ConfirmDialog.show(
          context,
          title: 'Remove $first?',
          message: 'You can add each other again later.',
          confirmLabel: 'Remove',
          destructive: true,
        );
        if (ok) await _act(() => social.unfriend(p.profile.id), 'Removed from friends');
      case _Menu.block:
        final ok = await ConfirmDialog.show(
          context,
          title: 'Block $first?',
          message: 'They won’t be able to find you, see your profile or send you requests. They aren’t told.',
          confirmLabel: 'Block',
          destructive: true,
        );
        if (ok) await _act(() => social.block(p.profile.id), '$first is blocked', leave: true);
      case _Menu.report:
        final blocked = await context.push<bool>(Routes.report(ReportTarget.user, p.profile.id));
        if ((blocked ?? false) && mounted) context.canPop() ? context.pop() : context.go(Routes.friendsPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(friendProfileProvider(widget.username));
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final p = vm.value?.person;
    return AppScaffold(
      topBar: TopBar(
        title: p == null ? '@${widget.username}' : p.profile.fullName,
        plain: true,
        fallbackRoute: Routes.friendsPath,
        actions: <Widget>[
          if (p != null && p.state != FriendState.me)
            PopupMenuButton<_Menu>(
              tooltip: 'More options',
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.ink),
              onSelected: (m) => _menu(m, p),
              itemBuilder: (_) => <PopupMenuEntry<_Menu>>[
                if (p.state == FriendState.friends) const PopupMenuItem<_Menu>(value: _Menu.unfriend, child: Text('Remove friend')),
                const PopupMenuItem<_Menu>(value: _Menu.block, child: Text('Block')),
                const PopupMenuItem<_Menu>(value: _Menu.report, child: Text('Report')),
              ],
            ),
        ],
      ),
      body: AsyncView<FriendProfileVm>(
        value: vm,
        onRetry: () => ref.invalidate(friendProfileProvider(widget.username)),
        skeleton: const SkeletonList(count: 4),
        builder: (context, v) {
          final person = v.person;
          final pr = person.profile;
          final first = pr.fullName.split(' ').first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: Avatar(name: pr.fullName, url: pr.avatarUrl, size: AppSizes.avatarXl, ring: true),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(pr.fullName, style: AppText.h2, textAlign: TextAlign.center),
                    Text('@${pr.username}', style: AppText.bodyMuted, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.sm),
                    if (gameOn(ref, LaterGame.xpLevels)) Center(child: Sticker(v.levelName, icon: Icons.bolt_rounded)),
                    if ((pr.about ?? '').isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Text(pr.about!, style: AppText.body, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: <Widget>[
                        if (gameOn(ref, LaterGame.xpLevels)) ...<Widget>[
                          Expanded(
                            child: StatTile(label: 'XP', value: Money.groupIndian(pr.xp)),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        if (gameOn(ref, LaterGame.badges)) ...<Widget>[
                          Expanded(
                            child: StatTile(label: 'Badges', value: '${v.badges.length}'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: StatTile(label: 'Trips together', value: '${v.sharedTrips}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (person.state != FriendState.me && person.state != FriendState.blocked) _FriendAction(person: person, busy: _busy, onAct: _act),
                    if (person.mutualCount > 0) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Text('${person.mutualCount} mutual friends', style: AppText.caption, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    if (v.goingNext.isNotEmpty) ...<Widget>[
                      const SectionHeader(
                        title: 'Going next',
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      ),
                      for (final (e, s) in v.goingNext.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: AppCard(
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(e.title, style: AppText.title),
                                      Text(s.startsAt.dayTime, style: AppText.caption),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                AppButton(
                                  label: 'Join',
                                  semanticLabel: 'Join ${e.title}',
                                  size: AppButtonSize.small,
                                  expand: false,
                                  onPressed: () => context.push(Routes.pickDate(e.slug, slotId: s.id)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (v.badges.isNotEmpty && gameOn(ref, LaterGame.badges)) ...<Widget>[
                      const SectionHeader(title: 'Badges', padding: EdgeInsets.zero),
                      SizedBox(
                        height: 136 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: v.badges.length,
                          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                          itemBuilder: (context, i) {
                            final b = v.badges[i];
                            return SizedBox(
                              width: 88,
                              child: Column(
                                children: <Widget>[
                                  BadgeMedal(category: b.category, tier: b.tier, label: b.name, size: 72),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(b.name, style: AppText.caption, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    const SectionHeader(
                      title: 'Recent trips',
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    ),
                    if (!v.tripsVisible)
                      EmptyState(compact: true, icon: Icons.lock_outline_rounded, title: 'Trips are private', message: '$first only shares trips with friends.')
                    else if (v.recentTrips.isEmpty)
                      EmptyState(compact: true, icon: Icons.luggage_outlined, title: 'No trips yet', message: '$first hasn’t been on a trip yet.')
                    else
                      SettingsGroup(
                        children: <Widget>[
                          for (final e in v.recentTrips)
                            SettingsRow(
                              title: e.title,
                              subtitle: categories.where((c) => c.id == e.categoryId).firstOrNull?.name,
                              icon: AppIcons.of(categories.where((c) => c.id == e.categoryId).firstOrNull?.icon ?? ''),
                              onTap: () => context.push(Routes.experience(e.slug)),
                            ),
                        ],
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

class _FriendAction extends ConsumerWidget {
  const _FriendAction({required this.person, required this.busy, required this.onAct});

  final PersonVm person;
  final bool busy;
  final Future<void> Function(Future<AppResult<void>> Function() call, String done, {bool leave}) onAct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final social = ref.read(socialRepositoryProvider);
    final first = person.profile.fullName.split(' ').first;
    return switch (person.state) {
      FriendState.none => AppButton(
        label: 'Add friend',
        icon: Icons.person_add_alt_1_rounded,
        loading: busy,
        onPressed: busy ? null : () => onAct(() => social.sendRequest(person.profile.id), 'Request sent to $first'),
      ),
      FriendState.requestSent => AppButton.secondary(
        label: 'Cancel request',
        loading: busy,
        onPressed: busy || person.requestId == null ? null : () => onAct(() => social.cancelRequest(person.requestId!), 'Request cancelled'),
      ),
      FriendState.requestReceived => Row(
        children: <Widget>[
          Expanded(
            child: AppButton.secondary(
              label: 'Decline',
              onPressed: busy ? null : () => onAct(() => social.respond(person.requestId!, accept: false), 'Request declined'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppButton(
              label: 'Accept',
              loading: busy,
              onPressed: busy ? null : () => onAct(() => social.respond(person.requestId!, accept: true), 'You and $first are now friends'),
            ),
          ),
        ],
      ),
      FriendState.friends => AppButton.secondary(label: 'Plan a trip together', icon: Icons.event_rounded, onPressed: () => context.go(Routes.plan)),
      FriendState.blocked || FriendState.me => const SizedBox.shrink(),
    };
  }
}
