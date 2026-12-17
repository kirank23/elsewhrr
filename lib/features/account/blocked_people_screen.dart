import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

class BlockedPeopleScreen extends ConsumerStatefulWidget {
  const BlockedPeopleScreen({super.key});

  @override
  ConsumerState<BlockedPeopleScreen> createState() => _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends ConsumerState<BlockedPeopleScreen> {
  final Set<String> _busy = <String>{};

  Future<void> _unblock(BlockedPersonVm p) async {
    setState(() => _busy.add(p.userId));
    final r = await ref.read(socialRepositoryProvider).unblock(p.userId);
    if (!mounted) return;
    setState(() => _busy.remove(p.userId));
    r.fold((_) {
      ref
        ..invalidate(experienceReviewsProvider)
        ..invalidate(squadProvider);
      Toast.show(context, '${p.name} is unblocked', kind: ToastKind.success);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  static String _from(ReportTarget? t) => switch (t) {
    ReportTarget.review => ' · from a review',
    ReportTarget.message => ' · from a chat',
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: const TopBar(
        kicker: 'Settings',
        title: 'Blocked people',
        subtitle: 'They can’t message you, see your profile or trips, or join your squads. They’re not told.',
        fallbackRoute: Routes.accountSettings,
      ),
      body: AsyncView<List<BlockedPersonVm>>(
        value: ref.watch(blockedPeopleProvider),
        onRetry: () => ref.invalidate(blockedPeopleProvider),
        skeleton: const SkeletonList(count: 2),
        isEmpty: (l) => l.isEmpty,
        empty: const EmptyState(icon: Icons.block_rounded, title: 'Nobody blocked', message: 'You can block someone from their profile, a chat or a review.'),
        builder: (context, people) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: SettingsGroup(
                children: <Widget>[
                  for (final p in people)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: <Widget>[
                          Avatar(name: p.name),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(p.name, style: AppText.bodyStrong),
                                Text('Blocked ${p.blockedAt.longDate}${_from(p.from)}', style: AppText.caption),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          AppButton.secondary(
                            label: 'Unblock',
                            semanticLabel: 'Unblock ${p.name}',
                            size: AppButtonSize.small,
                            expand: false,
                            loading: _busy.contains(p.userId),
                            onPressed: _busy.contains(p.userId) ? null : () => _unblock(p),
                          ),
                        ],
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
