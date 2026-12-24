import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Host applications: checklist, schedule trial visit, approve or reject.
class AdminHostApplicationsScreen extends ConsumerStatefulWidget {
  const AdminHostApplicationsScreen({super.key});

  @override
  ConsumerState<AdminHostApplicationsScreen> createState() => _AdminHostApplicationsScreenState();
}

class _AdminHostApplicationsScreenState extends ConsumerState<AdminHostApplicationsScreen> {
  bool _open = true;

  static (String, Color) _status(HostApplicationStatus s) => switch (s) {
        HostApplicationStatus.submitted => ('New', AppColors.skyLight),
        HostApplicationStatus.trialScheduled => ('Trial scheduled', AppColors.sunLight),
        HostApplicationStatus.approved => ('Approved', AppColors.greenLight),
        HostApplicationStatus.rejected => ('Rejected', AppColors.dangerLight),
      };

  Future<void> _trial(HostApplicationVm a) async {
    final now = ref.read(clockProvider).now().ist;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 2)),
      firstDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
      lastDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 60)),
      helpText: 'Trial visit date',
    );
    if (date == null || !mounted) return;
    await adminAction(
      context,
      () => ref.read(adminRepositoryProvider).scheduleTrial(a.application.id, fromIst(date.year, date.month, date.day, 10)),
      'Trial visit scheduled for ${date.day}/${date.month}, 10:00 am',
    );
  }

  Future<void> _decide(HostApplicationVm a, bool approve) async {
    String? note;
    if (!approve) {
      note = await BottomSheetX.show<String>(context, title: 'Reason for the applicant', builder: (_) => const _NoteSheet());
      if (note == null) return;
    } else {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Approve ${a.application.businessName}?',
        message: 'They become a host, get a host profile and can publish listings.',
        confirmLabel: 'Approve',
      );
      if (!ok) return;
    }
    if (!mounted) return;
    await adminAction(
      context,
      () => ref.read(adminRepositoryProvider).decideApplication(a.application.id, approve: approve, note: note),
      approve ? 'Approved. They’ve been notified.' : 'Application rejected',
    );
  }

  @override
  Widget build(BuildContext context) {
    final apps = ref.watch(hostApplicationsProvider);
    return AdminPage(
      title: 'Host applications',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChipRow(
            children: <Widget>[
              AppChip(label: 'Open', selected: _open, onTap: () => setState(() => _open = true)),
              AppChip(label: 'Decided', selected: !_open, onTap: () => setState(() => _open = false)),
            ],
          ),
          Expanded(
            child: AsyncView<List<HostApplicationVm>>(
              value: apps,
              onRetry: () => ref.invalidate(hostApplicationsProvider),
              skeleton: const SkeletonList(count: 4),
              builder: (context, all) {
                bool isOpen(HostApplicationVm a) =>
                    a.application.status == HostApplicationStatus.submitted || a.application.status == HostApplicationStatus.trialScheduled;
                final list = all.where((a) => isOpen(a) == _open).toList();
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.how_to_reg_outlined,
                    title: _open ? 'No open applications' : 'Nothing decided yet',
                    message: 'New applications appear here.',
                  );
                }
                return AdminBody(
                  children: <Widget>[
                    ShowMore<HostApplicationVm>(
                        items: list,
                        resetKey: _open,
                        builder: (context, shown) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                              for (final a in shown)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                  child: AppCard(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Avatar(name: a.applicantName, size: AppSizes.avatarMd),
                                            const SizedBox(width: AppSpacing.md),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(a.application.businessName, style: AppText.title),
                                                  Text(
                                                    '${a.applicantName} · ${a.cityName} · ${a.application.yearsRunning} yrs · applied ${a.application.createdAt.longDate}',
                                                    style: AppText.caption,
                                                  ),
                                                  const SizedBox(height: AppSpacing.xs),
                                                  StatusPill(label: _status(a.application.status).$1, color: _status(a.application.status).$2),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                        Text(a.application.about, style: AppText.body),
                                        if (a.application.instagramUrl != null || a.application.websiteUrl != null) ...<Widget>[
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(<String?>[a.application.instagramUrl, a.application.websiteUrl].whereType<String>().join(' · '),
                                              style: AppText.caption),
                                        ],
                                        if (a.application.trialVisitAt != null) ...<Widget>[
                                          const SizedBox(height: AppSpacing.xs),
                                          Text('Trial visit: ${a.application.trialVisitAt!.dayTime}',
                                              style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                                        ],
                                        if (a.application.adminNote != null) Text('Note: ${a.application.adminNote}', style: AppText.caption),
                                        const SizedBox(height: AppSpacing.md),
                                        Wrap(
                                          spacing: AppSpacing.md,
                                          runSpacing: AppSpacing.xs,
                                          children: <Widget>[
                                            for (final e in a.checklist.entries)
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  AppIcon(
                                                    e.value ? Icons.check_circle_rounded : Icons.cancel_outlined,
                                                    size: 16,
                                                    color: e.value ? AppColors.green : AppColors.muted,
                                                  ),
                                                  const SizedBox(width: AppSpacing.xs),
                                                  Flexible(child: Text(e.key, style: AppText.small)),
                                                ],
                                              ),
                                          ],
                                        ),
                                        if (isOpen(a)) ...<Widget>[
                                          const SizedBox(height: AppSpacing.md),
                                          Wrap(
                                            spacing: AppSpacing.sm,
                                            runSpacing: AppSpacing.sm,
                                            children: <Widget>[
                                              if (a.application.status == HostApplicationStatus.submitted)
                                                AppButton.secondary(
                                                  label: 'Schedule trial',
                                                  icon: Icons.event_rounded,
                                                  expand: false,
                                                  onPressed: () => _trial(a),
                                                ),
                                              AppButton(label: 'Approve', expand: false, onPressed: () => _decide(a, true)),
                                              AppButton.ghost(label: 'Reject', onPressed: () => _decide(a, false)),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                )
                            ])),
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

class _NoteSheet extends StatefulWidget {
  const _NoteSheet();

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(label: 'Reason', controller: _c, maxLines: 4, minLines: 2, autofocus: true, onChanged: (_) => setState(() {})),
            const SizedBox(height: AppSpacing.md),
            AppButton.danger(label: 'Reject application', onPressed: _c.text.trim().length < 5 ? null : () => Navigator.of(context).pop(_c.text.trim())),
          ],
        ),
      ),
    );
  }
}
