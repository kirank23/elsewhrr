import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/datetime_x.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Every admin action, newest first, with before/after JSON.
class AdminAuditScreen extends ConsumerStatefulWidget {
  const AdminAuditScreen({super.key});

  @override
  ConsumerState<AdminAuditScreen> createState() => _AdminAuditScreenState();
}

class _AdminAuditScreenState extends ConsumerState<AdminAuditScreen> {
  String? _area;

  static IconData _icon(String action) => switch (action.split('.').first) {
    'listing' => Icons.fact_check_outlined,
    'host_application' => Icons.how_to_reg_outlined,
    'commission' => Icons.percent_rounded,
    'promo' => Icons.local_offer_outlined,
    'payouts' => Icons.payments_outlined,
    'booking' => Icons.confirmation_number_outlined,
    'support' => Icons.support_agent_rounded,
    'broadcast' => Icons.campaign_outlined,
    'quest' => Icons.flag_outlined,
    'faq' || 'legal' => Icons.article_outlined,
    _ => Icons.history_rounded,
  };

  void _show(AuditVm a) {
    const enc = JsonEncoder.withIndent('  ');
    BottomSheetX.show<void>(
      context,
      title: a.entry.action,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              KeyValueRow(label: 'By', value: a.adminName),
              KeyValueRow(label: 'When', value: a.entry.createdAt.dayTime),
              KeyValueRow(
                label: 'Target',
                value: '${a.entry.targetType} ${a.entry.targetId.length > 12 ? a.entry.targetId.substring(0, 12) : a.entry.targetId}',
              ),
              for (final (label, data) in <(String, Map<String, dynamic>?)>[('Before', a.entry.before), ('After', a.entry.after)])
                if (data != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Text(label, style: AppText.overline),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(color: AppColors.bg, borderRadius: AppRadii.smR),
                    child: SelectableText(
                      enc.convert(data),
                      style: AppText.caption.copyWith(fontFamily: 'monospace', color: AppColors.ink),
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audit = ref.watch(auditProvider);
    final areas = <String>{for (final a in audit.value ?? const <AuditVm>[]) a.entry.action.split('.').first}.toList()..sort();
    return AdminPage(
      title: 'Audit log',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (areas.length > 1)
            ChipRow(
              children: <Widget>[
                AppChip(label: 'All', selected: _area == null, onTap: () => setState(() => _area = null)),
                for (final a in areas) AppChip(label: a.replaceAll('_', ' '), selected: _area == a, onTap: () => setState(() => _area = a)),
              ],
            ),
          Expanded(
            child: AsyncView<List<AuditVm>>(
              value: audit,
              onRetry: () => ref.invalidate(auditProvider),
              skeleton: const SkeletonList(count: 8),
              isEmpty: (l) => l.isEmpty,
              empty: const EmptyState(icon: Icons.history_rounded, title: 'No admin actions yet', message: 'Everything an admin changes is recorded here.'),
              builder: (context, all) {
                final list = _area == null ? all : all.where((a) => a.entry.action.startsWith('$_area.')).toList();
                return AdminBody(
                  children: <Widget>[
                    ShowMore<AuditVm>(
                      items: list,
                      resetKey: _area,
                      builder: (context, shown) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final a in shown)
                            AdminRow(
                              leading: AppIcon(_icon(a.entry.action)),
                              title: a.entry.action,
                              subtitle: '${a.adminName} · ${a.entry.createdAt.dayTime} · ${a.entry.targetType}',
                              onTap: () => _show(a),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
