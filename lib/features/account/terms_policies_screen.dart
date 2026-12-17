import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

class TermsPoliciesScreen extends ConsumerWidget {
  const TermsPoliciesScreen({super.key});

  static IconData iconFor(String type) => switch (type) {
    'terms' => Icons.gavel_rounded,
    'privacy' => Icons.policy_outlined,
    'cancellation' => Icons.event_busy_outlined,
    _ => Icons.groups_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(legalDocsProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Terms and policies', fallbackRoute: Routes.profile),
      body: AsyncView<List<LegalDocument>>(
        value: docs,
        onRetry: () => ref.invalidate(legalDocsProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        isEmpty: (l) => l.isEmpty,
        empty: const EmptyState(icon: Icons.gavel_rounded, title: 'No documents', message: 'Policies will appear here.'),
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: SettingsGroup(
                children: <Widget>[
                  for (final d in list)
                    SettingsRow(
                      title: d.title,
                      subtitle: 'Version ${d.version} · ${d.publishedAt.longDate}',
                      icon: iconFor(d.type.dbValue),
                      onTap: () => context.push(Routes.legalDocument(d.type.dbValue)),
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
