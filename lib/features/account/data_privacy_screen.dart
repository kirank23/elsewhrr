import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';

class DataPrivacyScreen extends ConsumerWidget {
  const DataPrivacyScreen({super.key});

  static const Map<String, (String, String)> _labels = <String, (String, String)>{
    'personalised_recommendations': ('Personalised suggestions', 'Use my trips and interests to suggest experiences'),
    'analytics': ('Help improve Wanderture', 'Share anonymous usage data'),
    'marketing_whatsapp': ('WhatsApp offers', 'Occasional deals on WhatsApp'),
    'location_on_trip_day': ('Location on trip day', 'Only while a trip is happening, for SOS and the host'),
    'share_trips_with_emergency_contacts': ('Share trip plans', 'Emergency contacts get your meeting point and time'),
  };

  Future<void> _consent(BuildContext context, WidgetRef ref, String key, bool v) async {
    final r = await ref.read(privacyRepositoryProvider).setConsent(key, v);
    if (!context.mounted) return;
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  Future<void> _profileToggle(BuildContext context, WidgetRef ref, {bool? findable, bool? leaderboards, bool? trips}) async {
    final r = await ref.read(profileRepositoryProvider).update(findableByPhone: findable, showOnLeaderboards: leaderboards, friendsCanSeeTrips: trips);
    if (!context.mounted) return;
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final r = await ref.read(privacyRepositoryProvider).requestExport();
    if (!context.mounted) return;
    r.fold(
      (_) => Toast.show(context, 'We’re preparing your data. It’ll be ready here in a minute.', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consents = ref.watch(consentsProvider);
    final exports = ref.watch(exportsProvider).value ?? const <DataExportRequest>[];
    final profile = ref.watch(meProvider).value?.profile;
    return AppScaffold(
      topBar: const TopBar(title: 'Data and privacy', fallbackRoute: Routes.accountSettings),
      body: AsyncView<Map<String, bool>>(
        value: consents,
        onRetry: () => ref.invalidate(consentsProvider),
        skeleton: const SkeletonList(count: 6, withAvatar: false),
        builder: (context, c) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (profile != null)
                    RowGroup(
                      title: 'Who can find and see me',
                      children: <Widget>[
                        ToggleRow(
                          title: 'Friends can find me by phone',
                          subtitle: 'Only via scrambled (hashed) contact matching',
                          icon: Icons.contact_phone_outlined,
                          value: profile.findableByPhone,
                          onChanged: (v) => _profileToggle(context, ref, findable: v),
                        ),
                        ToggleRow(
                          title: 'Show me on leaderboards',
                          icon: Icons.leaderboard_outlined,
                          value: profile.showOnLeaderboards,
                          onChanged: (v) => _profileToggle(context, ref, leaderboards: v),
                        ),
                        ToggleRow(
                          title: 'Friends can see my trips',
                          icon: Icons.luggage_outlined,
                          value: profile.friendsCanSeeTrips,
                          onChanged: (v) => _profileToggle(context, ref, trips: v),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  RowGroup(
                    title: 'How we use your data',
                    children: <Widget>[
                      for (final e in c.entries)
                        ToggleRow(
                          title: _labels[e.key]?.$1 ?? e.key,
                          subtitle: _labels[e.key]?.$2,
                          value: e.value,
                          onChanged: (v) => _consent(context, ref, e.key, v),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Text('Download my data', style: AppText.title),
                        const SizedBox(height: AppSpacing.xs),
                        const Text('Profile, bookings, payments, reviews and messages, as a file.', style: AppText.smallMuted),
                        const SizedBox(height: AppSpacing.md),
                        for (final x in exports)
                          KeyValueRow(
                            label: 'Requested ${x.createdAt.longDate}',
                            value: switch (x.status) {
                              ExportStatus.requested || ExportStatus.processing => 'Preparing…',
                              ExportStatus.ready => 'Ready',
                              ExportStatus.failed => 'Failed',
                            },
                            valueColor: x.status == ExportStatus.ready ? AppColors.success : null,
                          ),
                        AppButton.secondary(
                          label: 'Request my data',
                          icon: Icons.download_rounded,
                          onPressed: exports.any((x) => x.status == ExportStatus.requested || x.status == ExportStatus.processing)
                              ? null
                              : () => _export(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  RowGroup(
                    children: <Widget>[
                      SettingsRow(title: 'Privacy policy', icon: Icons.policy_outlined, onTap: () => context.push(Routes.legalDocument('privacy'))),
                      SettingsRow(
                        title: 'Delete account',
                        icon: Icons.delete_outline_rounded,
                        destructive: true,
                        onTap: () => context.push(Routes.deleteAccount),
                      ),
                    ],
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
