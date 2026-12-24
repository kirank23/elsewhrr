import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/enums/enums.dart';
import '../data/providers.dart';
import '../domain/discovery/ranking.dart';
import '../features/account/account_settings_screen.dart';
import '../features/account/blocked_people_screen.dart';
import '../features/account/currency_screen.dart';
import '../features/account/data_privacy_screen.dart';
import '../features/account/delete_account_screen.dart';
import '../features/account/edit_profile_screen.dart';
import '../features/account/emergency_contacts_screen.dart';
import '../features/account/language_screen.dart';
import '../features/account/legal_document_screen.dart';
import '../features/account/profile_screen.dart';
import '../features/account/terms_policies_screen.dart';
import '../features/admin/admin_analytics_screen.dart';
import '../features/admin/admin_audit_screen.dart';
import '../features/admin/admin_booking_detail_screen.dart';
import '../features/admin/admin_bookings_screen.dart';
import '../features/admin/admin_commission_screen.dart';
import '../features/admin/admin_content_screen.dart';
import '../features/admin/admin_home_ranking_screen.dart';
import '../features/admin/admin_host_applications_screen.dart';
import '../features/admin/admin_images_screen.dart';
import '../features/admin/admin_listing_review_detail_screen.dart';
import '../features/admin/admin_listing_reviews_screen.dart';
import '../features/admin/admin_overview_screen.dart';
import '../features/admin/admin_payment_issues_screen.dart';
import '../features/admin/admin_payouts_screen.dart';
import '../features/admin/admin_promos_screen.dart';
import '../features/admin/admin_quest_builder_screen.dart';
import '../features/admin/admin_support_inbox_screen.dart';
import '../features/admin/admin_ticket_screen.dart';
import '../features/admin/admin_weekend_drop_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/profile_setup_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/booking/booking_confirmed_screen.dart';
import '../features/booking/checkout_screen.dart';
import '../features/booking/friend_pay_screen.dart';
import '../features/booking/payment_status_screen.dart';
import '../features/booking/pick_date_screen.dart';
import '../features/booking/split_waiting_screen.dart';
import '../features/common/gamification_providers.dart';
import '../features/common/payment_flow.dart';
import '../features/demo/demo_controls_screen.dart';
import '../features/demo/design_system_screen.dart';
import '../features/discover/experience_details_screen.dart';
import '../features/discover/home_screen.dart';
import '../features/discover/last_minute_deals_screen.dart';
import '../features/discover/mystery_screen.dart';
import '../features/discover/plan_weekend_screen.dart';
import '../features/discover/search_results_screen.dart';
import '../features/discover/search_screen.dart';
import '../features/discover/see_all_screen.dart';
import '../features/discover/wishlist_screen.dart';
import '../features/help/faq_article_screen.dart';
import '../features/help/help_center_screen.dart';
import '../features/help/support_chat_screen.dart';
import '../features/host/become_host_screen.dart';
import '../features/host/calendar_slots_screen.dart';
import '../features/host/cancel_session_screen.dart';
import '../features/host/commission_fees_screen.dart';
import '../features/host/earnings_screen.dart';
import '../features/host/fill_empty_seats_screen.dart';
import '../features/host/guest_check_in_screen.dart';
import '../features/host/host_chat_screen.dart';
import '../features/host/host_dashboard_screen.dart';
import '../features/host/host_messages_screen.dart';
import '../features/host/host_next_steps_screen.dart';
import '../features/host/host_reviews_screen.dart';
import '../features/host/listing_flow_screen.dart';
import '../features/host/listings_screen.dart';
import '../features/host/payout_setup_screen.dart';
import '../features/host/star_host_screen.dart';
import '../features/messages/guest_chat_screen.dart';
import '../features/messages/inbox_screen.dart';
import '../features/money/credits_screen.dart';
import '../features/money/payment_methods_screen.dart';
import '../features/money/payments_invoices_screen.dart';
import '../features/money/promo_codes_screen.dart';
import '../features/passport/levels_streak_screen.dart';
import '../features/passport/ui/area_quests_screen.dart';
import '../features/passport/ui/passport_screen.dart';
import '../features/passport/ui/stamps_screen.dart';
import '../features/passport/ui/tier_up.dart';
import '../features/reviews/experience_reviews_screen.dart';
import '../features/reviews/my_reviews_screen.dart';
import '../features/reviews/write_review_screen.dart';
import '../features/safety/report_screen.dart';
import '../features/safety/sos_screen.dart';
import '../features/social/add_friends_screen.dart';
import '../features/social/friend_profile_screen.dart';
import '../features/social/friends_screen.dart';
import '../domain/commission/host_link.dart';
import '../features/social/invite_screen.dart';
import '../features/social/notifications_screen.dart';
import '../features/social/squad_screen.dart';
import '../features/states/force_update_screen.dart';
import '../features/states/maintenance_screen.dart';
import '../features/states/not_found_screen.dart';
import '../features/trips/booking_cancelled_screen.dart';
import '../features/trips/manage_booking_screen.dart';
import '../features/trips/my_trips_screen.dart';
import '../features/trips/reschedule_screen.dart';
import '../features/trips/trip_day_screen.dart';
import '../features/trips/trip_trivia_screen.dart';
import '../theme/theme.dart';
import 'routes.dart';
import 'shells.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Re-runs redirects when the session or demo fault settings change.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    _subs.add(
      ref
          .read(authRepositoryProvider)
          .watchSession()
          .listen((_) => _onSession()),
    );
    _subs.add(
      ref
          .read(demoRepositoryProvider)
          .watchFaults()
          .listen((_) => notifyListeners()),
    );
  }

  final List<StreamSubscription<Object?>> _subs =
      <StreamSubscription<Object?>>[];

  /// The page at the bottom of the stack, set once the router exists.
  String Function()? basePath;

  /// Browsable pages stay put when someone signs in or out. Refreshing them
  /// would restore the sign-in screens that are being closed on top.
  void _onSession() {
    final path = basePath?.call();
    if (path == null || !Routes.isBrowsable(path)) notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    super.dispose();
  }
}

/// Fade + slight rise, 350 ms; instant when animations are disabled.
Page<void> _page(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppDurations.page,
      reverseTransitionDuration: AppDurations.page,
      transitionsBuilder: (context, animation, secondary, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppDurations.enter,
          reverseCurve: AppDurations.exit,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );

GoRoute _route(
  String path,
  Widget Function(GoRouterState s) build, {
  List<RouteBase> routes = const <RouteBase>[],
}) => GoRoute(
  path: path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (context, s) => _page(s, build(s)),
  routes: routes,
);

GoRoute _tab(String path, Widget child) => _tabOf(path, (_) => child);

GoRoute _tabOf(String path, Widget Function(GoRouterState s) build) => GoRoute(
  path: path,
  pageBuilder: (context, s) =>
      NoTransitionPage<void>(key: s.pageKey, child: build(s)),
);

SignInReason _reasonFor(String path) {
  if (path == Routes.squad) return SignInReason.squad;
  if (path.startsWith(Routes.messages) || path.startsWith('/help/chat/'))
    return SignInReason.message;
  if (path.startsWith('/checkout/')) return SignInReason.book;
  if (path.startsWith(Routes.wishlist)) return SignInReason.save;
  if (path == Routes.hostApply) return SignInReason.host;
  if (path.startsWith('/invite/')) return SignInReason.invite;
  return SignInReason.account;
}

/// Where a signed-in user lands.
String homeFor(AppSession s) {
  if (s.hostMode && s.isHost) return Routes.host;
  if (s.isAdmin) return Routes.admin;
  return Routes.explore;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);
  final auth = ref.read(authRepositoryProvider);
  final demo = ref.read(demoRepositoryProvider);

  String? redirect(BuildContext context, GoRouterState state) {
    final uri = state.uri;
    if (uri.scheme == 'elsewhrr' || uri.scheme == 'https')
      return Routes.fromDeepLink(uri.toString());
    final path = uri.path;
    final faults = demo.faults;
    if (path != Routes.demo) {
      if (faults.maintenance)
        return path == Routes.maintenance ? null : Routes.maintenance;
      if (faults.forceUpdate)
        return path == Routes.forceUpdate ? null : Routes.forceUpdate;
    }
    final s = auth.currentSession;
    if ((path == Routes.maintenance && !faults.maintenance) ||
        (path == Routes.forceUpdate && !faults.forceUpdate)) {
      return s == null ? Routes.welcome : homeFor(s);
    }
    if (s == null) {
      if (path == Routes.root || path == Routes.setup) return Routes.welcome;
      return Routes.isPublic(path)
          ? null
          : Routes.signIn(reason: _reasonFor(path), from: uri.toString());
    }
    // `from` is the page that asked for sign-in.
    final from = path == Routes.login || path == Routes.setup
        ? uri.queryParameters['from']
        : null;
    final isEntry =
        path == Routes.root ||
        path == Routes.welcome ||
        path == Routes.login ||
        path == Routes.otpPath;
    if (s.needsProfileSetup) {
      if (path == Routes.setup || path == Routes.demo) return null;
      if (isEntry) return Routes.setupThen(from);
      // Still browsing: requireSignIn opens Profile setup when it's needed.
      return Routes.isPublic(path) ? null : Routes.setupThen(uri.toString());
    }
    // Already a host: nothing to apply for.
    if (from == Routes.hostApply && s.isHost) return Routes.host;
    if (isEntry || path == Routes.setup) return from ?? homeFor(s);
    if (path.startsWith(Routes.admin) && !s.isAdmin) return homeFor(s);
    if (path.startsWith(Routes.host) &&
        path != Routes.hostApply &&
        path != Routes.hostNextSteps &&
        !s.isHost)
      return Routes.hostApply;
    return null;
  }

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.root,
    refreshListenable: refresh,
    redirect: redirect,
    errorPageBuilder: (context, s) => _page(s, const NotFoundScreen()),
    routes: <RouteBase>[
      GoRoute(path: Routes.root, redirect: (context, s) => Routes.explore),

      // ---------------------------------------------------------- auth
      _route(Routes.welcome, (s) => const WelcomeScreen()),
      _route(
        Routes.login,
        (s) => LoginScreen(
          reason: SignInReason.values.asNameMap()[s.uri.queryParameters['why']],
          from: s.uri.queryParameters['from'],
        ),
      ),
      _route(
        Routes.otpPath,
        (s) => OtpScreen(
          phone: s.uri.queryParameters['phone'],
          returning: s.uri.queryParameters['returning'] == '1',
          reason: SignInReason.values.asNameMap()[s.uri.queryParameters['why']],
        ),
      ),
      _route(
        Routes.setup,
        (s) => ProfileSetupScreen(
          from: s.uri.queryParameters['from'],
          booking:
              s.uri.queryParameters['why'] == SignInReason.book.name ||
              (s.uri.queryParameters['from'] ?? '').startsWith('/checkout/'),
        ),
      ),

      // ------------------------------------------------ customer tabs
      StatefulShellRoute.indexedStack(
        builder: (context, s, shell) => CustomerShell(shell: shell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[_tab(Routes.explore, const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[_tab(Routes.plan, const PlanWeekendScreen())],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              _tabOf(
                Routes.passport,
                (s) => PassportScreen(area: s.uri.queryParameters['area']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[_tab(Routes.trips, const MyTripsScreen())],
          ),
        ],
      ),

      // -------------------------------------------- discover and book
      _route(
        Routes.searchPath,
        (s) => SearchScreen(query: s.uri.queryParameters['q'] ?? ''),
      ),
      _route(
        Routes.searchResultsPath,
        (s) => SearchResultsScreen(params: s.uri.queryParameters),
      ),
      _route(
        '/see-all/:rail',
        (s) => SeeAllScreen(
          rail:
              DiscoverRail.values.asNameMap()[s.pathParameters['rail']] ??
              DiscoverRail.forYou,
          area: s.uri.queryParameters['area'],
        ),
      ),
      _route(
        '/experience/:slug',
        (s) => ExperienceDetailsScreen(
          slug: s.pathParameters['slug']!,
          heroScope: s.extra is String ? s.extra! as String : '',
          fromHostLink: s.uri.queryParameters[HostLink.key] == HostLink.value,
        ),
        routes: <RouteBase>[
          _route(
            'reviews',
            (s) => ExperienceReviewsScreen(slug: s.pathParameters['slug']!),
          ),
          _route(
            'dates',
            (s) => PickDateScreen(
              slug: s.pathParameters['slug']!,
              slotId: s.uri.queryParameters['slot'],
            ),
          ),
        ],
      ),
      _route(Routes.deals, (s) => const LastMinuteDealsScreen()),
      _route(Routes.mystery, (s) => const MysteryScreen()),
      _route(Routes.wishlist, (s) => const WishlistScreen()),
      _route(
        '/wishlist/:group',
        (s) => WishlistGroupScreen(group: s.pathParameters['group']!),
      ),
      _route(
        '/checkout/:slotId',
        (s) => CheckoutScreen(
          slotId: s.pathParameters['slotId']!,
          guests: int.tryParse(s.uri.queryParameters['guests'] ?? ''),
        ),
      ),
      _route(
        '/payment/:orderId',
        (s) => PaymentStatusScreen(
          orderId: s.pathParameters['orderId']!,
          hint: s.extra is PaymentHint
              ? s.extra! as PaymentHint
              : const PaymentHint(),
        ),
      ),
      _route(
        '/booking/:code',
        (s) => ManageBookingScreen(code: s.pathParameters['code']!),
        routes: <RouteBase>[
          _route(
            'confirmed',
            (s) => BookingConfirmedScreen(code: s.pathParameters['code']!),
          ),
          _route(
            'waiting',
            (s) => SplitWaitingScreen(code: s.pathParameters['code']!),
          ),
          _route(
            'change-date',
            (s) => RescheduleScreen(code: s.pathParameters['code']!),
          ),
          _route(
            'cancelled',
            (s) => BookingCancelledScreen(code: s.pathParameters['code']!),
          ),
          _route(
            'trip-day',
            (s) => TripDayScreen(code: s.pathParameters['code']!),
          ),
          _route('sos', (s) => SosScreen(code: s.pathParameters['code']!)),
          _route(
            'review',
            (s) => WriteReviewScreen(code: s.pathParameters['code']!),
          ),
          _route(
            'trivia',
            (s) => GameGate(
              game: LaterGame.trivia,
              child: TripTriviaScreen(code: s.pathParameters['code']!),
            ),
          ),
        ],
      ),
      _route(
        '/pay/:token',
        (s) => FriendPayScreen(token: s.pathParameters['token']!),
      ),

      // ------------------------------------------- passport and games
      _route(
        '/passport/area/:area',
        (s) => AreaQuestsScreen(areaId: s.pathParameters['area']!),
      ),
      _route(
        '/passport/gold/:area',
        (s) => GoldStampScreen(areaId: s.pathParameters['area']!),
      ),
      _route(Routes.stamps, (s) => const StampsScreen()),
      _route(
        Routes.levels,
        (s) => const GameGate(
          game: LaterGame.streaks,
          or: LaterGame.xpLevels,
          child: LevelsStreakScreen(),
        ),
      ),

      // ----------------------------------------- profile and account
      _route(Routes.profile, (s) => const ProfileScreen()),
      _route(Routes.editProfile, (s) => const EditProfileScreen()),
      _route(Routes.accountSettings, (s) => const AccountSettingsScreen()),
      _route(Routes.privacy, (s) => const DataPrivacyScreen()),
      _route(Routes.blockedPeople, (s) => const BlockedPeopleScreen()),
      _route(Routes.language, (s) => const LanguageScreen()),
      _route(Routes.currency, (s) => const CurrencyScreen()),
      _route(Routes.deleteAccount, (s) => const DeleteAccountScreen()),
      _route(
        Routes.legal,
        (s) => const TermsPoliciesScreen(),
        routes: <RouteBase>[
          _route(
            ':type',
            (s) => LegalDocumentScreen(type: s.pathParameters['type']!),
          ),
        ],
      ),
      _route(Routes.emergencyContacts, (s) => const EmergencyContactsScreen()),
      _route(Routes.paymentMethods, (s) => const PaymentMethodsScreen()),
      _route(Routes.promoCodes, (s) => const PromoCodesScreen()),
      _route(Routes.credits, (s) => const CreditsScreen()),
      _route(Routes.payments, (s) => const PaymentsInvoicesScreen()),
      _route(Routes.myReviews, (s) => const MyReviewsScreen()),

      // ----------------------------------------------------------- help
      _route(
        Routes.help,
        (s) => const HelpCenterScreen(),
        routes: <RouteBase>[
          _route(
            'article/:id',
            (s) => FaqArticleScreen(articleId: s.pathParameters['id']!),
          ),
          _route(
            'chat/:ticketId',
            (s) => SupportChatScreen(ticketId: s.pathParameters['ticketId']!),
          ),
        ],
      ),

      // --------------------------------------------------------- social
      _route(Routes.notifications, (s) => const NotificationsScreen()),
      _route(
        Routes.friendsPath,
        (s) => FriendsScreen(tab: s.uri.queryParameters['tab']),
      ),
      _route(Routes.addFriends, (s) => const AddFriendsScreen()),
      _route(Routes.invite, (s) => InviteScreen(code: s.uri.queryParameters['code'])),
      GoRoute(path: Routes.inviteLink, redirect: (context, s) => Routes.inviteWith(s.pathParameters['code']!.toUpperCase())),
      _route(
        Routes.squad,
        (s) => const GameGate(game: LaterGame.squads, child: SquadScreen()),
      ),
      _route(
        '/friend/:username',
        (s) => FriendProfileScreen(username: s.pathParameters['username']!),
      ),
      _route(
        Routes.messages,
        (s) => const InboxScreen(),
        routes: <RouteBase>[
          _route(
            ':id',
            (s) => GuestChatScreen(conversationId: s.pathParameters['id']!),
          ),
        ],
      ),

      _route(
        '/report/:target/:targetId',
        (s) => ReportScreen(
          type:
              ReportTarget.values.asNameMap()[s.pathParameters['target']] ??
              ReportTarget.user,
          id: s.pathParameters['targetId']!,
        ),
      ),

      // ----------------------------------------------------------- host
      StatefulShellRoute.indexedStack(
        builder: (context, s, shell) => HostShell(shell: shell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[_tab(Routes.host, const HostDashboardScreen())],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              _tab(Routes.hostCalendar, const CalendarSlotsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              _tab(Routes.hostMessages, const HostMessagesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              _tab(Routes.hostEarnings, const EarningsScreen()),
            ],
          ),
        ],
      ),
      _route(Routes.hostListings, (s) => const ListingsScreen()),
      _route(Routes.hostProfile, (s) => const ProfileScreen()),
      _route(Routes.hostApply, (s) => const BecomeHostScreen()),
      _route(Routes.hostNextSteps, (s) => const HostNextStepsScreen()),
      _route(Routes.newListing, (s) => const ListingFlowScreen()),
      _route(
        '/host/listing/:id/edit',
        (s) => ListingFlowScreen(
          experienceId: s.pathParameters['id'],
          step: int.tryParse(s.uri.queryParameters['step'] ?? ''),
        ),
      ),
      _route(Routes.hostReviews, (s) => const HostReviewsScreen()),
      _route(Routes.hostPayout, (s) => const PayoutSetupScreen()),
      _route(
        '/host/session/:slotId/cancel',
        (s) => CancelSessionScreen(slotId: s.pathParameters['slotId']!),
      ),
      _route(
        '/host/listing/:id/calendar',
        (s) => CalendarSlotsScreen(experienceId: s.pathParameters['id']!),
      ),
      _route(Routes.fillSeats, (s) => const FillEmptySeatsScreen()),
      _route(
        '/host/check-in/:slotId',
        (s) => GuestCheckInScreen(slotId: s.pathParameters['slotId']!),
      ),
      _route(Routes.hostCommission, (s) => const CommissionFeesScreen()),
      _route(
        '/host/messages/:id',
        (s) => HostChatScreen(conversationId: s.pathParameters['id']!),
      ),
      _route(Routes.starHost, (s) => const StarHostScreen()),

      // ---------------------------------------------------------- admin
      ShellRoute(
        builder: (context, s, child) =>
            AdminShell(location: s.uri.path, child: child),
        routes: <RouteBase>[
          _adminRoute(Routes.admin, (s) => const AdminOverviewScreen()),
          _adminRoute(
            Routes.adminListings,
            (s) => const AdminListingReviewsScreen(),
          ),
          _adminRoute(
            '/admin/listings/:id',
            (s) => AdminListingReviewDetailScreen(
              reviewId: s.pathParameters['id']!,
            ),
          ),
          _adminRoute(
            Routes.adminApplications,
            (s) => const AdminHostApplicationsScreen(),
          ),
          _adminRoute(
            Routes.adminQuests,
            (s) => const AdminQuestBuilderScreen(),
          ),
          _adminRoute(Routes.adminBookings, (s) => const AdminBookingsScreen()),
          _adminRoute(
            '/admin/bookings/:id',
            (s) => AdminBookingDetailScreen(bookingId: s.pathParameters['id']!),
          ),
          _adminRoute(Routes.adminPayouts, (s) => const AdminPayoutsScreen()),
          _adminRoute(
            Routes.adminCommission,
            (s) => const AdminCommissionScreen(),
          ),
          _adminRoute(Routes.adminPromos, (s) => const AdminPromosScreen()),
          _adminRoute(Routes.adminImages, (s) => const AdminImagesScreen()),
          _adminRoute(
            Routes.adminSupport,
            (s) => const AdminSupportInboxScreen(),
          ),
          _adminRoute(
            '/admin/support/:id',
            (s) => AdminTicketScreen(ticketId: s.pathParameters['id']!),
          ),
          _adminRoute(Routes.adminContent, (s) => const AdminContentScreen()),
          _adminRoute(
            Routes.adminWeekendDrop,
            (s) => const AdminWeekendDropScreen(),
          ),
          _adminRoute(
            Routes.adminPayments,
            (s) => const AdminPaymentIssuesScreen(),
          ),
          _adminRoute(
            Routes.adminRanking,
            (s) => const AdminHomeRankingScreen(),
          ),
          _adminRoute(
            Routes.adminAnalytics,
            (s) => const AdminAnalyticsScreen(),
          ),
          _adminRoute(Routes.adminAudit, (s) => const AdminAuditScreen()),
        ],
      ),

      // ------------------------------------------------ states and demo
      _route(Routes.demo, (s) => const DemoControlsScreen()),
      if (kDebugMode)
        _route(Routes.designSystem, (s) => const DesignSystemScreen()),
      _route(Routes.maintenance, (s) => const MaintenanceScreen()),
      _route(Routes.forceUpdate, (s) => const ForceUpdateScreen()),
    ],
  );
  refresh.basePath = () => router.routerDelegate.currentConfiguration.uri.path;
  return router;
});

GoRoute _adminRoute(String path, Widget Function(GoRouterState s) build) =>
    GoRoute(
      path: path,
      pageBuilder: (context, s) =>
          NoTransitionPage<void>(key: s.pageKey, child: build(s)),
    );
