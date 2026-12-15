import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'routes.dart';

/// Customer tabs: Explore, Plan, Passport, Trips.
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const List<PillNavItem> items = <PillNavItem>[
    PillNavItem(label: 'Explore', icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded),
    PillNavItem(label: 'Plan', icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome),
    PillNavItem(label: 'Passport', icon: Icons.workspace_premium_outlined, activeIcon: Icons.workspace_premium),
    PillNavItem(label: 'Trips', icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number),
  ];

  @override
  Widget build(BuildContext context) => _PillShell(shell: shell, items: items);
}

/// Host tabs: Today, Listings, Earnings, Profile.
class HostShell extends StatelessWidget {
  const HostShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const List<PillNavItem> items = <PillNavItem>[
    PillNavItem(label: 'Today', icon: Icons.today_outlined, activeIcon: Icons.today),
    PillNavItem(label: 'Listings', icon: Icons.view_agenda_outlined, activeIcon: Icons.view_agenda),
    PillNavItem(label: 'Earnings', icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet),
    PillNavItem(label: 'Profile', icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) => _PillShell(shell: shell, items: items);
}

class _PillShell extends StatelessWidget {
  const _PillShell({required this.shell, required this.items});

  final StatefulNavigationShell shell;
  final List<PillNavItem> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: shell,
      bottomNavigationBar: FloatingPillNav(
        items: items,
        index: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}

class _AdminDestination {
  const _AdminDestination(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

/// Admin panel frame: sidebar ≥ 840 dp, drawer below.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  /// The shell's own Scaffold (the one with the drawer); admin pages have
  /// their own inner Scaffold, so `Scaffold.of` would find the wrong one.
  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>(debugLabel: 'admin-shell');

  static const List<_AdminDestination> _items = <_AdminDestination>[
    _AdminDestination('Overview', Icons.insights_outlined, Routes.admin),
    _AdminDestination('Listing reviews', Icons.fact_check_outlined, Routes.adminListings),
    _AdminDestination('Host applications', Icons.how_to_reg_outlined, Routes.adminApplications),
    _AdminDestination('Quest builder', Icons.flag_outlined, Routes.adminQuests),
    _AdminDestination('Bookings and users', Icons.manage_search, Routes.adminBookings),
    _AdminDestination('Payouts', Icons.payments_outlined, Routes.adminPayouts),
    _AdminDestination('Commission and fees', Icons.percent, Routes.adminCommission),
    _AdminDestination('Promo codes', Icons.local_offer_outlined, Routes.adminPromos),
    _AdminDestination('Support inbox', Icons.support_agent, Routes.adminSupport),
    _AdminDestination('FAQs and legal', Icons.article_outlined, Routes.adminContent),
    _AdminDestination('Broadcast', Icons.campaign_outlined, Routes.adminBroadcast),
    _AdminDestination('Analytics', Icons.bar_chart, Routes.adminAnalytics),
    _AdminDestination('Audit log', Icons.history, Routes.adminAudit),
  ];

  int _selected() {
    var best = 0;
    for (int i = 0; i < _items.length; i++) {
      final r = _items[i].route;
      if (location == r || (r != Routes.admin && location.startsWith(r))) best = i;
    }
    return best;
  }

  Widget _nav(BuildContext context, {required bool inDrawer}) {
    final selected = _selected();
    return Material(
      color: AppColors.surface,
      child: SizedBox(
        width: 264,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.explore_rounded, color: AppColors.ink),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text('Wanderture admin', style: AppText.title)),
                  ],
                ),
              ),
              for (int i = 0; i < _items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Material(
                    color: i == selected ? AppColors.ink : Colors.transparent,
                    borderRadius: AppRadii.mdR,
                    child: InkWell(
                      borderRadius: AppRadii.mdR,
                      onTap: () {
                        if (inDrawer) Navigator.of(context).pop();
                        context.go(_items[i].route);
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Row(
                            children: <Widget>[
                              Icon(_items[i].icon, size: AppSizes.iconMd, color: i == selected ? AppColors.onInk : AppColors.ink),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  _items[i].label,
                                  style: AppText.bodyStrong.copyWith(color: i == selected ? AppColors.onInk : AppColors.ink),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const Divider(color: AppColors.line),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.ink),
                title: const Text('Leave admin', style: AppText.body),
                onTap: () => context.go(Routes.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    if (wide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: <Widget>[
            _nav(context, inDrawer: false),
            const VerticalDivider(width: 1, color: AppColors.line),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Drawer(backgroundColor: AppColors.surface, child: _nav(context, inDrawer: true)),
      body: child,
    );
  }
}

/// Opens the admin drawer from an admin screen's top bar on narrow layouts.
class AdminMenuButton extends StatelessWidget {
  const AdminMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= Breakpoints.expanded) return const SizedBox.shrink();
    return AppIconButton(icon: Icons.menu, label: 'Open admin menu', onPressed: () => AdminShell.scaffoldKey.currentState?.openDrawer());
  }
}
