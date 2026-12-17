import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'routes.dart';

const List<PillNavItem> _customerTabs = <PillNavItem>[
  PillNavItem(label: 'Explore', icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded),
  PillNavItem(label: 'Plan', icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome),
  PillNavItem(label: 'Passport', icon: Icons.workspace_premium_outlined, activeIcon: Icons.workspace_premium),
  PillNavItem(label: 'Trips', icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number),
];

const List<PillNavItem> _hostTabs = <PillNavItem>[
  PillNavItem(label: 'Today', icon: Icons.today_outlined, activeIcon: Icons.today),
  PillNavItem(label: 'Calendar', icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month),
  PillNavItem(label: 'Inbox', icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded),
  PillNavItem(label: 'Earnings', icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet),
];

/// Customer tabs: Explore, Plan, Passport, Trips.
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => _PillShell(shell: shell, items: _customerTabs, mode: NavMode.customer);
}

/// Host tabs: Today, Calendar, Inbox, Earnings.
class HostShell extends StatelessWidget {
  const HostShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => _PillShell(shell: shell, items: _hostTabs, mode: NavMode.host);
}

/// Which customer tab a pushed page belongs to; [none] highlights nothing.
enum CustomerTab { explore, plan, passport, trips, none }

/// The customer nav on a pushed page (search, squad, friends…).
class CustomerNav extends StatelessWidget {
  const CustomerNav(this.active, {super.key});

  final CustomerTab active;

  @override
  Widget build(BuildContext context) => FloatingPillNav(
    items: _customerTabs,
    index: active == CustomerTab.none ? -1 : active.index,
    onTap: (i) => context.go(const <String>[Routes.explore, Routes.plan, Routes.passport, Routes.trips][i]),
  );
}

/// The host nav on a pushed page that belongs to no tab.
class HostNav extends StatelessWidget {
  const HostNav({super.key});

  @override
  Widget build(BuildContext context) => FloatingPillNav(
    items: _hostTabs,
    index: -1,
    mode: NavMode.host,
    onTap: (i) => context.go(const <String>[Routes.host, Routes.hostCalendar, Routes.hostMessages, Routes.hostEarnings][i]),
  );
}

class _PillShell extends StatelessWidget {
  const _PillShell({required this.shell, required this.items, required this.mode});

  final StatefulNavigationShell shell;
  final List<PillNavItem> items;
  final NavMode mode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBody: true,
      body: shell,
      bottomNavigationBar: FloatingPillNav(
        items: items,
        mode: mode,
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
      color: AppColors.ink,
      child: SizedBox(
        width: 264,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.explore_rounded, color: AppColors.sun),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text('Elsewhrr admin', style: AppText.cardTitle.copyWith(color: AppColors.onInk)),
                    ),
                  ],
                ),
              ),
              for (int i = 0; i < _items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: i == selected ? AppColors.sun : Colors.transparent,
                      borderRadius: AppRadii.pillR,
                      boxShadow: i == selected ? const <BoxShadow>[BoxShadow(color: AppColors.onInk, offset: Offset(0, 3))] : null,
                    ),
                    child: InkWell(
                      borderRadius: AppRadii.pillR,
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
                              Icon(_items[i].icon, size: AppSizes.iconMd, color: i == selected ? AppColors.ink : AppColors.mutedOnInk),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  _items[i].label,
                                  style: AppText.bodyStrong.copyWith(color: i == selected ? AppColors.ink : AppColors.onInk),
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
              const Divider(color: AppColors.inkSoft),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.mutedOnInk),
                title: Text('Leave admin', style: AppText.body.copyWith(color: AppColors.onInk)),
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
        backgroundColor: AppColors.bg,
        body: Row(
          children: <Widget>[
            _nav(context, inDrawer: false),
            const VerticalDivider(width: 1, color: AppColors.divider),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.bg,
      drawer: Drawer(backgroundColor: AppColors.ink, child: _nav(context, inDrawer: true)),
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
