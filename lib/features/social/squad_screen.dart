import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/money.dart';
import '../../core/responsive.dart';
import '../../core/result.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/gamification_providers.dart';
import 'squad_sheets.dart';

/// Your squad and its shared goal, and leaderboards while XP is on.
class SquadScreen extends ConsumerStatefulWidget {
  const SquadScreen({super.key});

  @override
  ConsumerState<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends ConsumerState<SquadScreen> {
  bool _neighbourhood = false;

  @override
  Widget build(BuildContext context) {
    final squad = ref.watch(squadProvider);
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.passport),
      topBar: const TopBar(title: 'Your squad', fallbackRoute: Routes.passport),
      body: squad.error is AppFailure && (squad.error! as AppFailure).kind == FailureKind.notFound
          ? EmptyState(
              icon: Icons.groups_outlined,
              title: 'No squad yet',
              message: 'Start one with your friends, or ask a friend to add you to theirs.',
              actionLabel: 'Start a squad',
              onAction: () => SquadFormSheet.show(context),
            )
          : AsyncView<SquadVm>(
              value: squad,
              onRetry: () => ref.invalidate(squadProvider),
              skeleton: const SkeletonList(count: 6),
              builder: (context, v) {
                final board = _neighbourhood ? v.neighbourhoodBoard : v.friendsBoard;
                final done = v.tripsDone >= v.tripsTarget;
                final large = AppResponsive.stacks(context);
                final faces = AvatarStack(names: <String>[for (final m in v.members) m.fullName], urls: <String?>[for (final m in v.members) m.avatarUrl]);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
                  children: <Widget>[
                    ContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AppCard(
                            pop: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Text(v.squad.emoji ?? '🧭', style: const TextStyle(fontSize: 32)),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(v.squad.name, style: AppText.h3),
                                          Text('${v.members.length} ${v.members.length == 1 ? 'member' : 'members'}', style: AppText.caption),
                                        ],
                                      ),
                                    ),
                                    if (!large) ...<Widget>[const SizedBox(width: AppSpacing.sm), faces],
                                  ],
                                ),
                                if (large) Align(alignment: Alignment.centerLeft, child: faces),
                                const SizedBox(height: AppSpacing.lg),
                                Text('Squad goal: ${v.tripsTarget} trips together', style: AppText.bodyStrong),
                                const SizedBox(height: AppSpacing.sm),
                                ExcludeSemantics(
                                  child: Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.sm,
                                    children: <Widget>[for (int i = 0; i < v.tripsTarget.clamp(0, 8); i++) _OutingTile(done: i < v.tripsDone)],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                ProgressBar(
                                  value: v.tripsTarget == 0 ? 0 : (v.tripsDone / v.tripsTarget).clamp(0, 1).toDouble(),
                                  semanticLabel: '${v.tripsDone} of ${v.tripsTarget} squad trips',
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  done ? 'Goal reached! Where to next?' : '${v.tripsDone} of ${v.tripsTarget} done · book together to count',
                                  style: AppText.caption,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                AppButton.secondary(label: 'Plan the next one', icon: Icons.event_rounded, onPressed: () => context.go(Routes.plan)),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SquadMembersCard(squad: v),
                          if (gameOn(ref, LaterGame.xpLevels)) ...<Widget>[
                            const SizedBox(height: AppSpacing.xl),
                            Semantics(header: true, child: const Text('This week', style: AppText.h3)),
                            const SizedBox(height: AppSpacing.sm),
                            SegmentedTabs<bool>(
                              selected: _neighbourhood,
                              onChanged: (v) => setState(() => _neighbourhood = v),
                              tabs: const <(bool, String)>[(false, 'Friends'), (true, 'Neighbourhood')],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (board.isEmpty)
                              EmptyState(
                                compact: true,
                                icon: Icons.leaderboard_outlined,
                                title: 'No one on the board yet',
                                message: 'Earn XP on trips, trivia and quests to show up here.',
                                actionLabel: 'Add friends',
                                onAction: () => context.push(Routes.addFriends),
                              )
                            else
                              AppCard(
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                                child: Column(children: <Widget>[for (final e in board) _BoardRow(entry: e)]),
                              ),
                            const SizedBox(height: AppSpacing.md),
                            const Text(
                              'XP only comes from experiences you actually go to. Only people who show themselves on leaderboards appear. Change yours in Data and privacy.',
                              style: AppText.caption,
                              textAlign: TextAlign.center,
                            ),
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

/// One squad outing: green with a tick when done, dashed "?" when not.
class _OutingTile extends StatelessWidget {
  const _OutingTile({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    if (!done) {
      return const SizedBox(
        width: 48,
        height: 48,
        child: DashedBox(
          radius: AppRadii.sm,
          padding: EdgeInsets.zero,
          child: Center(child: Text('?', style: AppText.h3)),
        ),
      );
    }
    return const IconTile(Icons.check_rounded, size: 48, color: AppColors.greenLight, iconColor: AppColors.green);
  }
}

class _BoardRow extends StatelessWidget {
  const _BoardRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final medal = switch (entry.rank) {
      1 => AppColors.gold,
      2 => AppColors.silver,
      3 => AppColors.bronze,
      _ => null,
    };
    return Semantics(
      label: 'Rank ${entry.rank}, ${entry.isMe ? 'you' : entry.profile.fullName}, ${entry.xp} XP',
      excludeSemantics: true,
      child: InkWell(
        onTap: entry.isMe ? null : () => context.push(Routes.friend(entry.profile.username)),
        child: Container(
          color: entry.isMe ? AppColors.sun : null,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 32,
                child: medal == null
                    ? Text('${entry.rank}', style: AppText.bodyStrong, textAlign: TextAlign.center)
                    : AppIcon(Icons.emoji_events_rounded, color: medal),
              ),
              const SizedBox(width: AppSpacing.sm),
              Avatar(name: entry.profile.fullName, url: entry.profile.avatarUrl, size: AppSizes.avatarSm),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  entry.isMe ? 'You' : entry.profile.fullName,
                  style: AppText.bodyStrong,
                  maxLines: AppResponsive.lines(context, 1),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('${Money.groupIndian(entry.xp)} XP', style: AppText.bodyStrong),
            ],
          ),
        ),
      ),
    );
  }
}
