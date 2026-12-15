import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/app_info.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

/// Profile for customers and (as the Profile tab) for hosts.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _versionPresses = 0;
  bool _switching = false;

  void _onVersionLongPress() {
    _versionPresses++;
    if (_versionPresses >= 3) {
      _versionPresses = 0;
      context.push(Routes.demo);
    } else {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  Future<void> _setHostMode(bool on) async {
    setState(() => _switching = true);
    final r = await ref.read(authRepositoryProvider).setHostMode(on);
    if (!mounted) return;
    setState(() => _switching = false);
    r.fold((_) => context.go(on ? Routes.host : Routes.explore), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _logOut() async {
    final ok = await ConfirmDialog.show(context, title: 'Log out?', message: 'You can log back in with your phone number.', confirmLabel: 'Log out');
    if (!ok || !mounted) return;
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) context.go(Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(meProvider);
    final session = ref.watch(sessionProvider).value;
    final hostMode = session?.hostMode ?? false;
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: l.profileTitle,
        showBack: !hostMode && context.canPop(),
        actions: <Widget>[AppIconButton(icon: Icons.settings_rounded, label: l.accountSettings, onPressed: () => context.push(Routes.accountSettings))],
      ),
      body: AsyncView<MeVm?>(
        value: me,
        onRetry: () => ref.invalidate(meProvider),
        skeleton: const SkeletonList(count: 6),
        isEmpty: (m) => m == null,
        empty: EmptyState(
          icon: Icons.person_outline_rounded,
          title: 'You’re logged out',
          message: 'Log in to see your trips and passport.',
          actionLabel: 'Log in',
          onAction: () => context.go(Routes.login),
        ),
        builder: (context, m) {
          final p = m!.profile;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      onTap: () => context.push(Routes.editProfile),
                      semanticLabel: '${p.fullName}, @${p.username}. ${m.level.name}. Edit profile',
                      child: Row(
                        children: <Widget>[
                          Avatar(name: p.fullName, url: p.avatarUrl, size: AppSizes.avatarLg, ring: true),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(p.fullName, style: AppText.h3),
                                Text('@${p.username} · ${m.cityName}', style: AppText.caption),
                                const SizedBox(height: AppSpacing.xs),
                                StatusPill(label: m.level.name, icon: Icons.military_tech_rounded),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: StatTile(label: 'Trips', value: '${m.tripsCompleted}', onTap: () => context.go(Routes.trips)),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: StatTile(label: 'Badges', value: '${m.badgeCount}', onTap: () => context.go(Routes.passport)),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: StatTile(label: 'XP', value: Money.groupIndian(p.xp), onTap: () => context.push(Routes.levels)),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (session?.isHost ?? false)
                      AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
                        child: ToggleRow(
                          title: l.hostingMode,
                          subtitle: hostMode ? 'You’re managing your listings' : 'Switch to manage your listings',
                          icon: Icons.storefront_rounded,
                          value: hostMode,
                          onChanged: _switching ? null : _setHostMode,
                        ),
                      )
                    else
                      AppCard(
                        color: AppColors.sunLight,
                        shadow: false,
                        onTap: () => context.push(Routes.hostApply),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.storefront_rounded),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(l.becomeAHost, style: AppText.title),
                                  const Text('Share your neighbourhood and earn. We help you set up.', style: AppText.small),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    if (hostMode) ...<Widget>[
                      RowGroup(
                        title: l.sectionHosting,
                        children: <Widget>[
                          SettingsRow(title: 'Commission and fees', icon: Icons.percent_rounded, onTap: () => context.push(Routes.hostCommission)),
                          SettingsRow(title: 'Star Host progress', icon: Icons.star_rounded, onTap: () => context.push(Routes.starHost)),
                          SettingsRow(title: l.messages, icon: Icons.chat_bubble_outline_rounded, onTap: () => context.push(Routes.hostMessages)),
                          SettingsRow(title: 'Fill empty seats', icon: Icons.local_offer_rounded, onTap: () => context.push(Routes.fillSeats)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    RowGroup(
                      title: l.sectionAccount,
                      children: <Widget>[
                        SettingsRow(title: l.editProfile, icon: Icons.person_rounded, onTap: () => context.push(Routes.editProfile)),
                        SettingsRow(title: l.wishlist, icon: Icons.favorite_border_rounded, onTap: () => context.push(Routes.wishlist)),
                        SettingsRow(title: l.myReviews, icon: Icons.rate_review_outlined, onTap: () => context.push(Routes.myReviews)),
                        SettingsRow(title: l.notifications, icon: Icons.notifications_none_rounded, onTap: () => context.push(Routes.notifications)),
                        SettingsRow(title: l.emergencyContacts, icon: Icons.health_and_safety_outlined, onTap: () => context.push(Routes.emergencyContacts)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RowGroup(
                      title: l.sectionMoney,
                      children: <Widget>[
                        SettingsRow(title: l.paymentMethods, icon: Icons.account_balance_wallet_outlined, onTap: () => context.push(Routes.paymentMethods)),
                        SettingsRow(title: l.paymentsAndInvoices, icon: Icons.receipt_long_outlined, onTap: () => context.push(Routes.payments)),
                        SettingsRow(title: l.credits, icon: Icons.savings_outlined, onTap: () => context.push(Routes.credits)),
                        SettingsRow(title: l.promoCodes, icon: Icons.local_offer_outlined, onTap: () => context.push(Routes.promoCodes)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RowGroup(
                      title: l.sectionSocial,
                      children: <Widget>[
                        SettingsRow(title: l.friends, icon: Icons.people_outline_rounded, onTap: () => context.push(Routes.friends())),
                        SettingsRow(title: l.squad, icon: Icons.leaderboard_outlined, onTap: () => context.push(Routes.squad)),
                        SettingsRow(title: l.inviteFriends, icon: Icons.card_giftcard_rounded, onTap: () => context.push(Routes.invite)),
                        if (!hostMode) SettingsRow(title: l.messages, icon: Icons.chat_bubble_outline_rounded, onTap: () => context.push(Routes.messages)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RowGroup(
                      title: l.sectionSupport,
                      children: <Widget>[
                        SettingsRow(title: l.helpCenter, icon: Icons.support_agent_rounded, onTap: () => context.push(Routes.help)),
                        SettingsRow(title: l.termsAndPolicies, icon: Icons.gavel_rounded, onTap: () => context.push(Routes.legal)),
                        if (session?.isAdmin ?? false)
                          SettingsRow(title: 'Admin panel', icon: Icons.admin_panel_settings_outlined, onTap: () => context.go(Routes.admin)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton.secondary(label: l.logOut, icon: Icons.logout_rounded, onPressed: _logOut),
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: Semantics(
                        button: true,
                        label: 'App version ${AppInfo.version}. Long-press three times for demo controls',
                        child: GestureDetector(
                          onLongPress: _onVersionLongPress,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(l.appVersion('${AppInfo.version} (${AppInfo.build})'), style: AppText.caption),
                          ),
                        ),
                      ),
                    ),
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
