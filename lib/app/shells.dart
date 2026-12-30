import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/common/admin_providers.dart';
import '../features/tour/product_tour.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'routes.dart';

const List<PillNavItem> _customerTabs = <PillNavItem>[
  PillNavItem(label: 'Explore', icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded, motion: TabMotion.spin),
  PillNavItem(label: 'Plan', icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome, motion: TabMotion.twinkle),
  PillNavItem(label: 'Sidequests', icon: Icons.workspace_premium_outlined, activeIcon: Icons.workspace_premium, motion: TabMotion.turn),
  PillNavItem(label: 'Bookings', icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number, motion: TabMotion.wave),
];

const List<PillNavItem> _hostTabs = <PillNavItem>[
  PillNavItem(label: 'Today', icon: Icons.today_outlined, activeIcon: Icons.today),
  PillNavItem(label: 'Calendar', icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month),
  PillNavItem(label: 'Inbox', icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded),
  PillNavItem(label: 'Earnings', icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet),
];

/// Customer tabs: Explore, Plan, Passport, Bookings.
class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _PillShell(shell: shell, items: _customerTabs, tour: shell.currentIndex == 0 && (ref.watch(tourDueProvider).value ?? false));
}

/// Host tabs: Today, Calendar, Inbox, Earnings.
class HostShell extends StatelessWidget {
  const HostShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => _PillShell(shell: shell, items: _hostTabs, host: true);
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
    host: true,
    index: -1,
    onTap: (i) => context.go(const <String>[Routes.host, Routes.hostCalendar, Routes.hostMessages, Routes.hostEarnings][i]),
  );
}

class _PillShell extends StatefulWidget {
  const _PillShell({required this.shell, required this.items, this.host = false, this.tour = false});

  final StatefulNavigationShell shell;
  final List<PillNavItem> items;
  final bool host;

  /// Shows the product tour on top.
  final bool tour;

  @override
  State<_PillShell> createState() => _PillShellState();
}

class _PillShellState extends State<_PillShell> {
  final NavScroll _scroll = NavScroll();
  late final List<GlobalKey> _tabKeys = <GlobalKey>[for (final i in widget.items) GlobalKey(debugLabel: i.label)];

  @override
  void didUpdateWidget(_PillShell old) {
    super.didUpdateWidget(old);
    // Another tab starts with the nav in view.
    if (old.shell.currentIndex != widget.shell.currentIndex || (widget.tour && !old.tour)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _scroll.show() : null);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _PillShell(:shell, :items, :host, :tour) = widget;
    final page = Scaffold(
      backgroundColor: AppColors.bg,
      extendBody: true,
      body: NotificationListener<Notification>(onNotification: _scroll.onNotification, child: shell),
      bottomNavigationBar: HideOnScroll(
        scroll: _scroll,
        child: FloatingPillNav(
          items: items,
          itemKeys: _tabKeys,
          host: host,
          index: shell.currentIndex,
          onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
    );
    return Stack(
      children: <Widget>[
        page,
        if (tour) Positioned.fill(child: ProductTour(tabKeys: _tabKeys)),
      ],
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

  /// The shared admin menu, in the order of the brief.
  static const List<_AdminDestination> _main = <_AdminDestination>[
    _AdminDestination('Overview', Icons.insights_outlined, Routes.admin),
    _AdminDestination('Payment issues', Icons.report_gmailerrorred_outlined, Routes.adminPayments),
    _AdminDestination('Host applications', Icons.how_to_reg_outlined, Routes.adminApplications),
    _AdminDestination('Listing reviews', Icons.fact_check_outlined, Routes.adminListings),
    _AdminDestination('Bookings and users', Icons.manage_search, Routes.adminBookings),
    _AdminDestination('Payouts', Icons.payments_outlined, Routes.adminPayouts),
    _AdminDestination('Commission and fees', Icons.percent, Routes.adminCommission),
    _AdminDestination('Quests', Icons.flag_outlined, Routes.adminQuests),
    _AdminDestination('Home and ranking', Icons.tune_rounded, Routes.adminRanking),
    _AdminDestination('Weekend drop broadcast', Icons.campaign_outlined, Routes.adminWeekendDrop),
  ];

  /// Pages that already existed, kept under "More".
  static const List<_AdminDestination> _more = <_AdminDestination>[
    _AdminDestination('Offers and promo codes', Icons.local_offer_outlined, Routes.adminPromos),
    _AdminDestination('App images', Icons.photo_library_outlined, Routes.adminImages),
    _AdminDestination('Support inbox', Icons.support_agent, Routes.adminSupport),
    _AdminDestination('FAQs and legal', Icons.article_outlined, Routes.adminContent),
    _AdminDestination('Analytics', Icons.bar_chart, Routes.adminAnalytics),
    _AdminDestination('Audit log', Icons.history, Routes.adminAudit),
  ];

  static List<_AdminDestination> get _items => <_AdminDestination>[..._main, ..._more];

  int _selected() {
    var best = 0;
    final items = _items;
    for (int i = 0; i < items.length; i++) {
      final r = items[i].route;
      if (location == r || (r != Routes.admin && location.startsWith(r))) best = i;
    }
    return best;
  }

  Widget _nav(BuildContext context, {required bool inDrawer}) {
    final selected = _items[_selected()].route;
    Widget item(_AdminDestination d, int count) {
      final on = d.route == selected;
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Ink(
          decoration: BoxDecoration(
            color: on ? AppColors.sun : Colors.transparent,
            borderRadius: AppRadii.pillR,
            boxShadow: on ? const <BoxShadow>[BoxShadow(color: AppColors.onInk, offset: Offset(0, 3))] : null,
          ),
          child: InkWell(
            borderRadius: AppRadii.pillR,
            onTap: () {
              if (inDrawer) Navigator.of(context).pop();
              context.go(d.route);
            },
            child: Semantics(
              selected: on,
              label: count > 0 ? '${d.label}, $count' : null,
              excludeSemantics: count > 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      AppIcon(d.icon, size: AppSizes.iconMd, color: on ? AppColors.ink : AppColors.mutedOnInk),
                      const SizedBox(width: AppSpacing.md),
                      Flexible(
                        child: Text(
                          d.label,
                          style: AppText.bodyStrong.copyWith(color: on ? AppColors.ink : AppColors.onInk),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (count > 0) ...<Widget>[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: on ? AppColors.ink : AppColors.sun, borderRadius: AppRadii.pillR),
                          child: Text(
                            '$count',
                            textAlign: TextAlign.center,
                            style: AppText.caption.copyWith(color: on ? AppColors.onInk : AppColors.ink, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: AppColors.ink,
      child: SizedBox(
        width: 264,
        child: SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final counts = ref.watch(adminMenuCountsProvider);
              return ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                    child: Row(
                      children: <Widget>[
                        const BrandLogo(BrandMark.wordmarkWhite, height: 26, semanticLabel: null),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Semantics(
                            label: 'Elsewhrr admin',
                            excludeSemantics: true,
                            child: Text('Admin', style: AppText.cardTitle.copyWith(color: AppColors.mutedOnInk)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final d in _main) item(d, counts[d.route] ?? 0),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                    child: Text('More', style: AppText.caption.copyWith(color: AppColors.mutedOnInk)),
                  ),
                  for (final d in _more) item(d, 0),
                  const Divider(color: AppColors.inkSoft),
                  ListTile(
                    leading: const AppIcon(Icons.logout, color: AppColors.mutedOnInk),
                    title: Text('Leave admin', style: AppText.body.copyWith(color: AppColors.onInk)),
                    onTap: () => context.go(Routes.profile),
                  ),
                ],
              );
            },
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
