import 'dart:convert';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';

class DataPrivacyScreen extends ConsumerWidget {
  const DataPrivacyScreen({super.key});

  static const Map<String, (String, String)> _labels =
      <String, (String, String)>{
        'personalised_recommendations': (
          'Personalised suggestions',
          'Use my trips and interests to suggest experiences',
        ),
        'analytics': ('Help improve Elsewhrr', 'Share anonymous usage data'),
        'marketing_whatsapp': (
          'WhatsApp offers',
          'Occasional deals on WhatsApp',
        ),
        'location_on_trip_day': (
          'Location on trip day',
          'Only while a trip is happening, for SOS and the host',
        ),
        'share_trips_with_emergency_contacts': (
          'Share trip plans',
          'Emergency contacts get your meeting point and time',
        ),
      };

  Future<void> _consent(
    BuildContext context,
    WidgetRef ref,
    String key,
    bool v,
  ) async {
    final r = await ref.read(privacyRepositoryProvider).setConsent(key, v);
    if (!context.mounted) return;
    final f = r.failureOrNull;
    if (f != null) return Toast.show(context, f.message, kind: ToastKind.error);
    if (key == 'personalised_recommendations') ref.invalidate(homeFeedProvider);
  }

  Future<void> _profileToggle(
    BuildContext context,
    WidgetRef ref, {
    bool? findable,
    bool? leaderboards,
    bool? trips,
  }) async {
    final r = await ref
        .read(profileRepositoryProvider)
        .update(
          findableByPhone: findable,
          showOnLeaderboards: leaderboards,
          friendsCanSeeTrips: trips,
        );
    if (!context.mounted) return;
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final r = await ref.read(privacyRepositoryProvider).requestExport();
    if (!context.mounted) return;
    r.fold(
      (_) => Toast.show(
        context,
        'We’re preparing your data. It’ll be ready here in a minute.',
        kind: ToastKind.success,
      ),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  Future<void> _saveExport(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final r = await ref.read(privacyRepositoryProvider).exportFile(id);
    if (!context.mounted) return;
    final file = r.valueOrNull;
    if (file == null)
      return Toast.show(
        context,
        r.failureOrNull!.message,
        kind: ToastKind.error,
      );
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[
            XFile.fromData(
              utf8.encode(file.$2),
              mimeType: 'application/json',
              name: file.$1,
            ),
          ],
          fileNameOverrides: <String>[file.$1],
        ),
      );
    } on Object {
      if (context.mounted)
        Toast.show(
          context,
          'Couldn’t open sharing on this device.',
          kind: ToastKind.error,
        );
    }
  }

  /// Only the phone's own settings can change a permission.
  Future<void> _permission(BuildContext context, AppSettingsType type) async {
    try {
      await AppSettings.openAppSettings(type: type);
    } on Object {
      if (context.mounted)
        Toast.show(
          context,
          'Open your phone’s settings, then Apps, then Elsewhrr.',
        );
    }
  }

  Future<void> _link(
    BuildContext context,
    WidgetRef ref,
    SocialProvider p,
    bool linked,
  ) async {
    final name = _name(p);
    final ok = await ConfirmDialog.show(
      context,
      title: linked ? 'Disconnect $name?' : 'Connect $name?',
      message: linked
          ? 'You won’t be able to log in with $name until you connect it again.'
          : 'You’ll be able to log in with $name as well as your phone number.',
      confirmLabel: linked ? 'Disconnect' : 'Connect',
      destructive: linked,
    );
    if (!ok || !context.mounted) return;
    final auth = ref.read(authRepositoryProvider);
    final r = await (linked ? auth.unlink(p) : auth.link(p));
    if (!context.mounted) return;
    r.fold(
      (_) => Toast.show(
        context,
        linked ? '$name disconnected' : '$name connected',
        kind: ToastKind.success,
      ),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  static String _name(SocialProvider p) => switch (p) {
    SocialProvider.google => 'Google',
    SocialProvider.apple => 'Apple',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final narrow =
        MediaQuery.textScalerOf(context).scale(1) > 1.15 ||
        MediaQuery.sizeOf(context).width < 360;
    final consents = ref.watch(consentsProvider);
    final exports =
        ref.watch(exportsProvider).value ?? const <DataExportRequest>[];
    final linked = ref.watch(linkedAccountsProvider).value;
    final profile = ref.watch(meProvider).value?.profile;
    return AppScaffold(
      topBar: const TopBar(
        title: 'Data and privacy',
        fallbackRoute: Routes.accountSettings,
      ),
      body: AsyncView<Map<String, bool>>(
        value: consents,
        onRetry: () => ref.invalidate(consentsProvider),
        skeleton: const SkeletonList(count: 6, withAvatar: false),
        builder: (context, c) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.huge,
          ),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppCard(
                    color: AppColors.ink,
                    shadow: false,
                    child: Row(
                      children: <Widget>[
                        const AppIcon(
                          Icons.lock_rounded,
                          color: AppColors.sun,
                          size: AppSizes.iconXl,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'We never sell your data',
                                style: AppText.h3.copyWith(
                                  color: AppColors.onInk,
                                ),
                              ),
                              Text(
                                'You choose what we use, and can change it here.',
                                style: AppText.small.copyWith(
                                  color: AppColors.mutedOnInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SettingsGroup(
                    title: 'What we hold',
                    children: <Widget>[
                      SettingsRow(
                        title: 'Profile and contact details',
                        onTap: () => context.push(Routes.editProfile),
                      ),
                      SettingsRow(
                        title: 'Bookings, payments and invoices',
                        onTap: () => context.push(Routes.payments),
                      ),
                      SettingsRow(
                        title: gameOn(ref, LaterGame.xpLevels)
                            ? 'Passport stamps and XP'
                            : 'Passport stamps',
                        onTap: () => context.go(Routes.passport),
                      ),
                      SettingsRow(
                        title: 'Messages with hosts and support',
                        onTap: () => context.push(Routes.messages),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Phone permissions',
                    children: <Widget>[
                      for (final (title, use, icon, type)
                          in const <
                            (String, String, IconData, AppSettingsType)
                          >[
                            (
                              'Location',
                              'For distances, and SOS on trip day',
                              Icons.place_outlined,
                              AppSettingsType.settings,
                            ),
                            (
                              'Contacts',
                              'To find friends',
                              Icons.people_outline_rounded,
                              AppSettingsType.settings,
                            ),
                            (
                              'Camera',
                              'For QR codes and photos',
                              Icons.photo_camera_outlined,
                              AppSettingsType.settings,
                            ),
                            (
                              'Notifications',
                              'Trip reminders and messages',
                              Icons.notifications_none_rounded,
                              AppSettingsType.notification,
                            ),
                          ])
                        SettingsRow(
                          title: title,
                          subtitle: use,
                          icon: icon,
                          onTap: () => _permission(context, type),
                          // The whole row is a button; the label only shows where it fits.
                          trailing: narrow
                              ? const AppIcon(
                                  Icons.open_in_new_rounded,
                                  size: AppSizes.iconMd,
                                  color: AppColors.muted,
                                )
                              : AppButton.secondary(
                                  label: 'Change',
                                  semanticLabel: 'Change $title permission',
                                  size: AppButtonSize.small,
                                  expand: false,
                                  onPressed: () => _permission(context, type),
                                ),
                        ),
                    ],
                  ),
                  if (profile != null)
                    SettingsGroup(
                      title: 'Who can find and see me',
                      children: <Widget>[
                        ToggleRow(
                          title: 'Friends can find me by phone',
                          subtitle:
                              'Only via scrambled (hashed) contact matching',
                          icon: Icons.contact_phone_outlined,
                          value: profile.findableByPhone,
                          onChanged: (v) =>
                              _profileToggle(context, ref, findable: v),
                        ),
                        if (gameOn(ref, LaterGame.squads))
                          ToggleRow(
                            title: 'Show me on leaderboards',
                            icon: Icons.leaderboard_outlined,
                            value: profile.showOnLeaderboards,
                            onChanged: (v) =>
                                _profileToggle(context, ref, leaderboards: v),
                          ),
                        ToggleRow(
                          title: 'Friends can see my trips',
                          icon: Icons.luggage_outlined,
                          value: profile.friendsCanSeeTrips,
                          onChanged: (v) =>
                              _profileToggle(context, ref, trips: v),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  SettingsGroup(
                    title: 'How we use your data',
                    children: <Widget>[
                      for (final e in c.entries.where(
                        (e) => _labels.containsKey(e.key),
                      ))
                        ToggleRow(
                          title: _labels[e.key]!.$1,
                          subtitle: _labels[e.key]!.$2,
                          value: e.value,
                          onChanged: (v) => _consent(context, ref, e.key, v),
                        ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Connected accounts',
                    children: <Widget>[
                      for (final p in SocialProvider.values)
                        SettingsRow(
                          title: _name(p),
                          subtitle: linked == null
                              ? null
                              : (linked.contains(p)
                                    ? 'Connected'
                                    : 'Not connected'),
                          onTap: linked == null
                              ? null
                              : () =>
                                    _link(context, ref, p, linked.contains(p)),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SettingsGroup(
                    children: <Widget>[
                      _exportRow(context, ref, exports.firstOrNull),
                      SettingsRow(
                        title: 'Privacy policy',
                        icon: Icons.policy_outlined,
                        onTap: () =>
                            context.push(Routes.legalDocument('privacy')),
                      ),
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

  /// Asks for the file, shows that it's being made, then hands it over.
  Widget _exportRow(
    BuildContext context,
    WidgetRef ref,
    DataExportRequest? last,
  ) {
    final (String sub, VoidCallback? tap) = switch (last?.status) {
      ExportStatus.requested ||
      ExportStatus.processing => ('Preparing your file…', null),
      // After a week the file is out of date, so a fresh one can be asked for.
      ExportStatus.ready
          when ref.read(clockProvider).now().difference(last!.completedAt!) <
              const Duration(days: 7) =>
        (
          'Ready · requested ${last.createdAt.longDate}. Tap to save it',
          () => _saveExport(context, ref, last.id),
        ),
      ExportStatus.failed => (
        'That didn’t work. Tap to try again',
        () => _export(context, ref),
      ),
      _ => (
        'Profile, bookings, payments, reviews and messages',
        () => _export(context, ref),
      ),
    };
    return SettingsRow(
      title: 'Download my data',
      subtitle: sub,
      icon: Icons.description_outlined,
      onTap: tap,
    );
  }
}
