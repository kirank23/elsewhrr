import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = LegalDocType.values.where((v) => v.dbValue == type).firstOrNull;
    if (t == null) {
      return const AppScaffold(
        topBar: TopBar(title: 'Not found', fallbackRoute: Routes.legal),
        body: EmptyState(icon: Icons.gavel_rounded, title: 'Document not found', message: 'Pick one from Terms and policies.'),
      );
    }
    final doc = ref.watch(legalDocProvider(t));
    return AppScaffold(
      topBar: TopBar(title: doc.value?.title ?? 'Policy', fallbackRoute: Routes.legal),
      body: AsyncView<LegalDocument>(
        value: doc,
        onRetry: () => ref.invalidate(legalDocProvider(t)),
        skeleton: const Padding(padding: EdgeInsets.all(AppSpacing.page), child: SkeletonText(lines: 12)),
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Version ${d.version} · effective ${d.publishedAt.longDate}', style: AppText.caption),
                  const SizedBox(height: AppSpacing.lg),
                  MarkdownText(d.bodyMd),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
