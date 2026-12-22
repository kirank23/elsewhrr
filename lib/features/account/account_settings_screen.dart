import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/motion/motion.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import 'app_languages.dart';

class AccountSettingsScreen extends ConsumerWidget {
  const AccountSettingsScreen({super.key});

  Future<void> _update(BuildContext context, WidgetRef ref, NotificationPreference p) async {
    final r = await ref.read(profileRepositoryProvider).updateNotificationPreferences(p);
    if (!context.mounted) return;
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final prefs = ref.watch(notificationPrefsProvider);
    final me = ref.watch(meProvider).value;
    final blocked = ref.watch(blockedPeopleProvider).value;
    final isHost = ref.watch(sessionProvider).value?.isHost ?? false;
    final languageName = AppLanguages.nameOf(me?.profile.languageCode);
    return AppScaffold(
      topBar: TopBar(title: l.accountSettings, fallbackRoute: Routes.profile),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SettingsGroup(
                  title: 'Preferences',
                  children: <Widget>[
                    SettingsRow(title: l.language, icon: Icons.translate_rounded, value: languageName, onTap: () => context.push(Routes.language)),
                    SettingsRow(
                      title: l.currency,
                      icon: Icons.currency_exchange_rounded,
                      value: me?.profile.displayCurrency ?? 'INR',
                      onTap: () => context.push(Routes.currency),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SettingsGroup(
                  title: 'Motion',
                  children: <Widget>[
                    ToggleRow(
                      title: 'Haptics',
                      subtitle: 'Small taps for presses and progress',
                      icon: Icons.vibration_rounded,
                      value: ref.watch(motionSettingsProvider).hapticsEnabled,
                      onChanged: ref.read(motionSettingsProvider.notifier).setHaptics,
                    ),
                    ToggleRow(
                      title: 'Reduce motion',
                      subtitle: 'Use fades instead of movement.',
                      icon: Icons.accessibility_new_rounded,
                      value: ref.watch(motionSettingsProvider).reduceMotion || MediaQuery.disableAnimationsOf(context),
                      onChanged: ref.read(motionSettingsProvider.notifier).setReduceMotion,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AsyncView<NotificationPreference?>(
                  value: prefs,
                  onRetry: () => ref.invalidate(notificationPrefsProvider),
                  skeleton: const SkeletonList(count: 4, withAvatar: false),
                  isEmpty: (p) => p == null,
                  empty: const SizedBox.shrink(),
                  builder: (context, p) => SettingsGroup(
                    title: l.notificationSettings,
                    children: <Widget>[
                      ToggleRow(
                        title: 'Trip reminders',
                        subtitle: 'Evening before, meeting point, check-in',
                        icon: Icons.event_note_rounded,
                        value: p!.tripReminders,
                        onChanged: (v) => _update(context, ref, p.copyWith(tripReminders: v)),
                      ),
                      ToggleRow(
                        title: 'Deals on saved experiences',
                        icon: Icons.local_offer_outlined,
                        value: p.deals,
                        onChanged: (v) => _update(context, ref, p.copyWith(deals: v)),
                      ),
                      ToggleRow(
                        title: 'Friend activity',
                        subtitle: 'Requests, split payments, squad',
                        icon: Icons.people_outline_rounded,
                        value: p.friendActivity,
                        onChanged: (v) => _update(context, ref, p.copyWith(friendActivity: v)),
                      ),
                      ToggleRow(
                        title: 'Quests',
                        icon: Icons.emoji_events_outlined,
                        value: p.questUpdates,
                        onChanged: (v) => _update(context, ref, p.copyWith(questUpdates: v)),
                      ),
                      ToggleRow(
                        title: 'Offers on WhatsApp',
                        icon: Icons.chat_outlined,
                        value: p.whatsappOffers,
                        onChanged: (v) => _update(context, ref, p.copyWith(whatsappOffers: v)),
                      ),
                      if (isHost)
                        ToggleRow(
                          title: 'Hosting updates',
                          subtitle: 'New bookings, reviews, payouts',
                          icon: Icons.storefront_outlined,
                          value: p.hostUpdates,
                          onChanged: (v) => _update(context, ref, p.copyWith(hostUpdates: v)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SettingsGroup(
                  title: 'Safety and privacy',
                  children: <Widget>[
                    SettingsRow(title: l.emergencyContacts, icon: Icons.contact_emergency_rounded, onTap: () => context.push(Routes.emergencyContacts)),
                    SettingsRow(
                      title: 'Blocked people',
                      icon: Icons.block_rounded,
                      value: blocked == null ? null : '${blocked.length}',
                      onTap: () => context.push(Routes.blockedPeople),
                    ),
                    SettingsRow(title: l.dataAndPrivacy, icon: Icons.privacy_tip_outlined, onTap: () => context.push(Routes.privacy)),
                    SettingsRow(title: l.termsAndPolicies, icon: Icons.gavel_rounded, onTap: () => context.push(Routes.legal)),
                    SettingsRow(
                      title: 'Open-source licences',
                      icon: Icons.description_outlined,
                      onTap: () => showLicensePage(context: context, applicationName: 'Elsewhrr', useRootNavigator: true),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SettingsGroup(
                  children: <Widget>[
                    SettingsRow(title: l.deleteAccount, icon: Icons.delete_outline_rounded, destructive: true, onTap: () => context.push(Routes.deleteAccount)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
