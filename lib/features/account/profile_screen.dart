import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/app_info.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';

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
    r.fold(
      (_) => context.go(on ? Routes.host : Routes.explore),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  Future<void> _logOut() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Log out?',
      message: 'You can log back in with your phone number.',
      confirmLabel: 'Log out',
    );
    if (!ok || !mounted) return;
    // Signing out can close this screen, so hold on to the router.
    final router = GoRouter.of(context);
    await ref.read(authRepositoryProvider).signOut();
    router.go(Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(meProvider);
    final session = ref.watch(sessionProvider).value;
    final hostMode = session?.hostMode ?? false;
    return AppScaffold(
      nav: hostMode ? const HostNav() : const CustomerNav(CustomerTab.none),
      topBar: TopBar(
        title: l.profileTitle,
        fallbackRoute: hostMode ? Routes.host : Routes.explore,
        actions: <Widget>[
          AppIconButton(
            icon: Icons.settings_rounded,
            label: l.accountSettings,
            filled: true,
            onPressed: () => context.push(Routes.accountSettings),
          ),
        ],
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
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.navClearance,
            ),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      pop: true,
                      onTap: () => context.push(Routes.editProfile),
                      semanticLabel:
                          '${p.fullName}, @${p.username}. ${m.level.name}. Edit profile',
                      child: Row(
                        children: <Widget>[
                          Avatar(
                            name: p.fullName,
                            url: p.avatarUrl,
                            size: AppSizes.avatarLg,
                            ring: true,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(p.fullName, style: AppText.h3),
                                Text(
                                  '@${p.username} · ${m.cityName}',
                                  style: AppText.caption,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                if (gameOn(ref, LaterGame.xpLevels))
                                  StatusPill(
                                    label: m.level.name,
                                    icon: Icons.military_tech_rounded,
                                  ),
                              ],
                            ),
                          ),
                          const AppIcon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: StatTile(
                            label: 'Trips',
                            value: '${m.tripsCompleted}',
                            onTap: () => context.go(Routes.trips),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (gameOn(ref, LaterGame.streaks))
                          Expanded(
                            child: StatTile(
                              label: 'Month streak',
                              value: '${m.streakMonths}',
                              onTap: () => context.push(Routes.levels),
                            ),
                          )
                        else
                          Expanded(
                            child: StatTile(
                              label: 'Gold stamps',
                              value: '${m.goldCount}',
                              onTap: () => context.push(Routes.stamps),
                            ),
                          ),
                        if (gameOn(ref, LaterGame.xpLevels)) ...<Widget>[
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: StatTile(
                              label: 'XP',
                              value: Money.groupIndian(p.xp),
                              onTap: () => context.push(Routes.levels),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SettingsGroup(
                      children: <Widget>[
                        SettingsRow(
                          title: 'Stamps',
                          subtitle: m.goldCount == 0
                              ? 'Finish an area to earn one.'
                              : '${m.goldCount} gold',
                          icon: Icons.approval_rounded,
                          onTap: () => context.push(Routes.stamps),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ShortcutGrid(
                      items: <Shortcut>[
                        Shortcut(
                          label: l.wishlist,
                          icon: Icons.favorite_rounded,
                          onTap: () => context.push(Routes.wishlist),
                          color: AppColors.coral,
                        ),
                        Shortcut(
                          label: l.friends,
                          icon: Icons.people_rounded,
                          onTap: () => context.push(Routes.friends()),
                          color: AppColors.sky,
                        ),
                        Shortcut(
                          label: l.credits,
                          icon: Icons.savings_rounded,
                          onTap: () => context.push(Routes.credits),
                          color: AppColors.sun,
                        ),
                        Shortcut(
                          label: l.myReviews,
                          icon: Icons.rate_review_rounded,
                          onTap: () => context.push(Routes.myReviews),
                          color: AppColors.violetLight,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (session?.isHost ?? false)
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xs,
                        ),
                        child: ToggleRow(
                          title: l.hostingMode,
                          subtitle: hostMode
                              ? 'You’re managing your listings.'
                              : 'Switch to manage your listings.',
                          icon: Icons.storefront_rounded,
                          value: hostMode,
                          onChanged: _switching ? null : _setHostMode,
                        ),
                      )
                    else
                      _BecomeHostCard(
                        title: l.becomeAHost,
                        onTap: () => context.push(Routes.hostApply),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    if (hostMode) ...<Widget>[
                      SettingsGroup(
                        title: l.sectionHosting,
                        children: <Widget>[
                          SettingsRow(
                            title: 'Commission and fees',
                            icon: Icons.percent_rounded,
                            onTap: () => context.push(Routes.hostCommission),
                          ),
                          SettingsRow(
                            title: 'Star Host progress',
                            icon: Icons.stars_rounded,
                            onTap: () => context.push(Routes.starHost),
                          ),
                          SettingsRow(
                            title: l.messages,
                            icon: Icons.chat_bubble_outline_rounded,
                            onTap: () => context.go(Routes.hostMessages),
                          ),
                          SettingsRow(
                            title: 'Fill empty seats',
                            icon: Icons.event_seat_rounded,
                            onTap: () => context.push(Routes.fillSeats),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    SettingsGroup(
                      title: l.sectionAccount,
                      children: <Widget>[
                        SettingsRow(
                          title: l.editProfile,
                          icon: Icons.person_rounded,
                          onTap: () => context.push(Routes.editProfile),
                        ),
                        SettingsRow(
                          title: l.wishlist,
                          icon: Icons.favorite_border_rounded,
                          onTap: () => context.push(Routes.wishlist),
                        ),
                        SettingsRow(
                          title: l.myReviews,
                          icon: Icons.rate_review_outlined,
                          onTap: () => context.push(Routes.myReviews),
                        ),
                        SettingsRow(
                          title: l.notifications,
                          icon: Icons.notifications_none_rounded,
                          onTap: () => context.push(Routes.notifications),
                        ),
                        SettingsRow(
                          title: l.emergencyContacts,
                          icon: Icons.contact_emergency_rounded,
                          onTap: () => context.push(Routes.emergencyContacts),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SettingsGroup(
                      title: l.sectionMoney,
                      children: <Widget>[
                        SettingsRow(
                          title: l.paymentMethods,
                          icon: Icons.account_balance_wallet_outlined,
                          onTap: () => context.push(Routes.paymentMethods),
                        ),
                        SettingsRow(
                          title: l.paymentsAndInvoices,
                          icon: Icons.receipt_long_outlined,
                          onTap: () => context.push(Routes.payments),
                        ),
                        SettingsRow(
                          title: l.credits,
                          icon: Icons.savings_outlined,
                          onTap: () => context.push(Routes.credits),
                        ),
                        SettingsRow(
                          title: l.promoCodes,
                          icon: Icons.local_offer_outlined,
                          onTap: () => context.push(Routes.promoCodes),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SettingsGroup(
                      title: l.sectionSocial,
                      children: <Widget>[
                        SettingsRow(
                          title: l.friends,
                          icon: Icons.people_outline_rounded,
                          onTap: () => context.push(Routes.friends()),
                        ),
                        if (gameOn(ref, LaterGame.squads))
                          SettingsRow(
                            title: l.squad,
                            icon: Icons.leaderboard_outlined,
                            onTap: () => context.push(Routes.squad),
                          ),
                        SettingsRow(
                          title: l.inviteFriends,
                          icon: Icons.card_giftcard_rounded,
                          onTap: () => context.push(Routes.invite),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SettingsGroup(
                      title: l.sectionSupport,
                      children: <Widget>[
                        SettingsRow(
                          title: l.helpCenter,
                          icon: Icons.support_agent_rounded,
                          onTap: () => context.push(Routes.help),
                        ),
                        if (!hostMode)
                          SettingsRow(
                            title: l.messages,
                            subtitle: 'Hosts and trip groups',
                            icon: Icons.chat_bubble_outline_rounded,
                            onTap: () => context.push(Routes.messages),
                          ),
                        SettingsRow(
                          title: l.termsAndPolicies,
                          icon: Icons.gavel_rounded,
                          onTap: () => context.push(Routes.legal),
                        ),
                        if (session?.isAdmin ?? false)
                          SettingsRow(
                            title: 'Admin panel',
                            icon: Icons.admin_panel_settings_outlined,
                            onTap: () => context.go(Routes.admin),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l.logOut,
                      variant: AppButtonVariant.danger,
                      leading: const MovingIcon(
                        Icons.logout_rounded,
                        color: AppColors.danger,
                      ),
                      onPressed: _logOut,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: Semantics(
                        button: true,
                        label:
                            'App version ${AppInfo.version}. Long-press three times for demo controls',
                        child: GestureDetector(
                          onLongPress: _onVersionLongPress,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(
                              l.appVersion(
                                '${AppInfo.version} (${AppInfo.build})',
                              ),
                              style: AppText.caption,
                            ),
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

/// The invitation to host, with a moving street stall.
class _BecomeHostCard extends StatelessWidget {
  const _BecomeHostCard({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const line = 'Share your neighbourhood and earn. We help you set up.';
    return AppCard(
      color: AppColors.royal,
      pop: true,
      onTap: onTap,
      semanticLabel: '$title. $line',
      child: Row(
        children: <Widget>[
          Container(
            width: 92,
            height: 101,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(borderRadius: AppRadii.mdR),
            foregroundDecoration: BoxDecoration(
              borderRadius: AppRadii.mdR,
              border: Border.all(width: AppSizes.outline),
            ),
            child: SceneClock(
              builder: (_, clock) => ScenePicture(WelcomeScene.stall, clock),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Sticker('Now open'),
                const SizedBox(height: AppSpacing.sm),
                Text(title, style: AppText.h3.copyWith(color: AppColors.onInk)),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  line,
                  style: AppText.small.copyWith(color: AppColors.onInk),
                ),
              ],
            ),
          ),
          const AppIcon(Icons.chevron_right_rounded, color: AppColors.onInk),
        ],
      ),
    );
  }
}
