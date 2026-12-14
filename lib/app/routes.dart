/// Every route path in one place. Use the builders, never string literals,
/// so links stay correct ("typed routes" without extra code generation).
abstract final class Routes {
  // Account / auth
  static const String welcome = '/welcome';
  static const String login = '/login';
  static String otp(String phone) => '/otp?phone=${Uri.encodeQueryComponent(phone)}';
  static const String otpPath = '/otp';
  static const String setup = '/setup';

  // Customer tabs
  static const String explore = '/explore';
  static const String plan = '/plan';
  static const String passport = '/passport';
  static const String trips = '/trips';

  // Discover and book
  static String search([String query = '', String? category]) {
    final params = <String, String>{if (query.isNotEmpty) 'q': query, 'cat': ?category};
    return params.isEmpty ? '/search' : Uri(path: '/search', queryParameters: params).toString();
  }

  static const String searchPath = '/search';
  static String experience(String slug) => '/experience/$slug';
  static String experienceReviews(String slug) => '/experience/$slug/reviews';
  static const String deals = '/deals';
  static const String mystery = '/mystery';
  static const String wishlist = '/wishlist';
  static String checkout(String slotId) => '/checkout/$slotId';
  static String booking(String code) => '/booking/$code';
  static String bookingConfirmed(String code) => '/booking/$code/confirmed';
  static String paymentPending(String code) => '/booking/$code/pending';
  static String tripDay(String code) => '/booking/$code/trip-day';
  static String writeReview(String code) => '/booking/$code/review';
  static String trivia(String code) => '/booking/$code/trivia';
  static String pay(String token) => '/pay/$token';

  // Passport and games
  static String quest(String id) => '/quest/$id';
  static String celebration(String badgeId) => '/celebration/$badgeId';
  static const String levels = '/passport/levels';
  static const String neighbourhoodMap = '/passport/map';
  static const String guessThePlace = '/passport/guess';
  static const String storyCards = '/passport/stories';

  // Profile, account, money
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String accountSettings = '/account/settings';
  static const String privacy = '/account/privacy';
  static const String language = '/account/language';
  static const String currency = '/account/currency';
  static const String deleteAccount = '/account/delete';
  static const String legal = '/account/legal';
  static String legalDocument(String type) => '/account/legal/$type';
  static const String emergencyContacts = '/account/emergency';
  static const String paymentMethods = '/account/payment-methods';
  static const String promoCodes = '/account/promos';
  static const String credits = '/account/credits';
  static const String payments = '/account/payments';
  static const String myReviews = '/account/reviews';

  // Help
  static const String help = '/help';
  static String faqArticle(String id) => '/help/article/$id';
  static String supportChat(String ticketId) => '/help/chat/$ticketId';

  // Social
  static const String notifications = '/notifications';
  static String friends({String? tab}) => tab == null ? '/social/friends' : '/social/friends?tab=$tab';
  static const String friendsPath = '/social/friends';
  static const String addFriends = '/social/add';
  static const String invite = '/social/invite';
  static const String squad = '/social/squad';
  static String friend(String username) => '/friend/$username';
  static const String messages = '/messages';
  static String thread(String conversationId) => '/messages/$conversationId';

  // Host
  static const String host = '/host';
  static const String hostListings = '/host/listings';
  static const String hostEarnings = '/host/earnings';
  static const String hostProfile = '/host/profile';
  static const String hostApply = '/host/apply';
  static const String hostNextSteps = '/host/next-steps';
  static const String newListing = '/host/listing/new';
  static String editListing(String id) => '/host/listing/$id/edit';
  static String calendar(String experienceId) => '/host/listing/$experienceId/calendar';
  static const String fillSeats = '/host/deals';
  static String checkIn(String slotId) => '/host/check-in/$slotId';
  static const String hostCommission = '/host/commission';
  static const String hostMessages = '/host/messages';
  static String hostThread(String conversationId) => '/host/messages/$conversationId';
  static const String starHost = '/host/star';

  // Admin
  static const String admin = '/admin';
  static const String adminListings = '/admin/listings';
  static String adminListingReview(String id) => '/admin/listings/$id';
  static const String adminApplications = '/admin/applications';
  static const String adminQuests = '/admin/quests';
  static const String adminBookings = '/admin/bookings';
  static String adminBooking(String id) => '/admin/bookings/$id';
  static const String adminPayouts = '/admin/payouts';
  static const String adminCommission = '/admin/commission';
  static const String adminPromos = '/admin/promos';
  static const String adminSupport = '/admin/support';
  static String adminTicket(String id) => '/admin/support/$id';
  static const String adminContent = '/admin/content';
  static const String adminBroadcast = '/admin/broadcast';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminAudit = '/admin/audit';

  // States and demo
  static const String demo = '/demo';
  static const String maintenance = '/maintenance';
  static const String forceUpdate = '/update';

  /// Routes reachable without signing in.
  static bool isPublic(String path) =>
      path == welcome ||
      path == login ||
      path == otpPath ||
      path == demo ||
      path == maintenance ||
      path == forceUpdate ||
      path.startsWith('/pay/') ||
      path.startsWith('/account/legal');

  /// Turns a stored deep link (`wanderture://experience/x`, `/booking/X`,
  /// `https://wanderture.in/pay/t`) into an in-app location.
  static String fromDeepLink(String link) {
    final uri = Uri.tryParse(link);
    if (uri == null) return explore;
    if (uri.scheme == 'wanderture') {
      final path = '/${uri.host}${uri.path}';
      return uri.hasQuery ? '$path?${uri.query}' : path;
    }
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      return uri.hasQuery ? '${uri.path}?${uri.query}' : (uri.path.isEmpty ? explore : uri.path);
    }
    return link.startsWith('/') ? link : '/$link';
  }
}
