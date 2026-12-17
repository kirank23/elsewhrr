import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import 'person_tile.dart';

/// Friends · Requests (incoming + sent).
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key, this.tab});

  final String? tab;

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  late int _tab = widget.tab == 'requests' ? 1 : 0;
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final friends = ref.watch(friendsProvider);
    final incoming = ref.watch(incomingRequestsProvider);
    final outgoing = ref.watch(outgoingRequestsProvider).value ?? const <PersonVm>[];
    final inCount = incoming.value?.length ?? 0;
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.none),
      topBar: TopBar(
        title: 'Friends',
        fallbackRoute: Routes.profile,
        actions: <Widget>[
          AppIconButton(icon: Icons.person_add_alt_1_rounded, label: 'Add friends', filled: true, onPressed: () => context.push(Routes.addFriends)),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: ContentWidth(
              child: SegmentedTabs<int>(
                selected: _tab,
                onChanged: (v) => setState(() => _tab = v),
                tabs: <(int, String)>[(0, 'Friends'), (1, inCount > 0 ? 'Requests · $inCount' : 'Requests')],
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: <Widget>[
                AsyncView<List<PersonVm>>(
                  value: friends,
                  onRetry: () => ref.invalidate(friendsProvider),
                  skeleton: const SkeletonList(count: 6),
                  isEmpty: (l) => l.isEmpty,
                  empty: EmptyState(
                    icon: Icons.people_outline_rounded,
                    title: 'No friends yet',
                    message: 'Trips are better together. Find people you know, or invite them for ₹200 off.',
                    actionLabel: 'Find friends',
                    onAction: () => context.push(Routes.addFriends),
                  ),
                  builder: (context, list) {
                    final q = _filter.toLowerCase();
                    final shown = q.isEmpty
                        ? list
                        : list.where((p) => p.profile.fullName.toLowerCase().contains(q) || p.profile.username.toLowerCase().contains(q)).toList();
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.navClearance),
                      children: <Widget>[
                        ContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              SearchField(hint: 'Search your ${list.length} friends', onChanged: (v) => setState(() => _filter = v)),
                              const SizedBox(height: AppSpacing.lg),
                              for (final (i, p) in shown.indexed)
                                StaggerIn(
                                  index: i,
                                  child: PersonTile(person: p),
                                ),
                              if (shown.isEmpty) Text('No friends match “$_filter”.', style: AppText.bodyMuted, textAlign: TextAlign.center),
                              const SizedBox(height: AppSpacing.md),
                              AppButton.secondary(
                                label: 'Invite friends · get ₹200',
                                icon: Icons.card_giftcard_rounded,
                                onPressed: () => context.push(Routes.invite),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                AsyncView<List<PersonVm>>(
                  value: incoming,
                  onRetry: () => ref.invalidate(incomingRequestsProvider),
                  skeleton: const SkeletonList(count: 3),
                  isEmpty: (l) => l.isEmpty && outgoing.isEmpty,
                  empty: EmptyState(
                    icon: Icons.mark_email_read_outlined,
                    title: 'No requests',
                    message: 'When someone adds you, it shows up here.',
                    actionLabel: 'Add friends',
                    onAction: () => context.push(Routes.addFriends),
                  ),
                  builder: (context, list) => ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.navClearance),
                    children: <Widget>[
                      ContentWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            if (list.isNotEmpty) ...<Widget>[
                              const SectionHeader(
                                title: 'Waiting for you',
                                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                              ),
                              for (final p in list) PersonTile(key: ValueKey<String>('in-${p.profile.id}'), person: p),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                            if (outgoing.isNotEmpty) ...<Widget>[
                              const SectionHeader(
                                title: 'Sent',
                                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                              ),
                              for (final p in outgoing) PersonTile(key: ValueKey<String>('out-${p.profile.id}'), person: p),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
