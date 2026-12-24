import '../domain/commission/host_link.dart';
import '../data/enums/enums.dart';

/// Why we are asking someone to sign in (shown on the Login screen).
enum SignInReason {
  book('Sign in to book. Checkout is next.'),
  save('Sign in to save this. We’ll bring you straight back.'),
  message('Sign in to send a message. We’ll bring you straight back.'),
  squad('Sign in to join a squad. We’ll bring you straight back.'),
  host('Sign in to become a host. Your application is next.'),
  invite('Sign in to use your friend’s code.'),
  account('Sign in to carry on. We’ll bring you straight back.');

  const SignInReason(this.prompt);

  final String prompt;
}

/// Every route path in one place. Use the builders, never string literals,
/// so links stay correct ("typed routes" without extra code generation).
abstract final class Routes {
  // Account / auth

  /// Sends people to their first screen: Welcome, Profile setup or Home.
  static const String root = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';

  /// Login with a reason, and optionally the page to open afterwards.
  static String signIn({SignInReason reason = SignInReason.account, String? from}) =>
      Uri(path: login, queryParameters: <String, String>{'why': reason.name, 'from': ?from}).toString();

  /// [returning] hands the result back to Login instead of going to Home.
  static String otp(String phone, {bool returning = false, SignInReason? reason}) => Uri(
    path: otpPath,
    queryParameters: <String, String>{'phone': phone, if (returning) 'returning': '1', 'why': ?reason?.name},
  ).toString();
  static const String otpPath = '/otp';
  static const String setup = '/setup';

  /// Profile setup on the way to something. For a booking it only asks what's
  /// needed to pay.
  static String setupFor(SignInReason? reason) =>
      reason == null ? setup : Uri(path: setup, queryParameters: <String, String>{'why': reason.name}).toString();
  static String setupThen(String? from) => from == null ? setup : Uri(path: setup, queryParameters: <String, String>{'from': from}).toString();

  // Customer tabs
  static const String explore = '/explore';
  static const String plan = '/plan';
  static const String passport = '/passport';
  static const String trips = '/trips';

  // Discover and book

  /// Where, when and who. [query] starts the "What or where?" box typed in.
  static String search({String query = ''}) =>
      query.isEmpty ? searchPath : Uri(path: searchPath, queryParameters: <String, String>{'q': query}).toString();

  /// Listings for a search. [params] come from `ExploreSearch.toParams`.
  static String searchResults(Map<String, String> params) =>
      Uri(path: searchResultsPath, queryParameters: params.isEmpty ? null : params).toString();
  static const String searchResultsPath = '/search/results';

  /// A wishlist: "recent", a city id or a category id.
  static String wishlistGroup(String key) => '/wishlist/$key';

  static const String searchPath = '/search';

  /// A whole row from Home. [rail] is a `DiscoverRail` name.
  static String seeAll(String rail, {String? area}) =>
      Uri(path: '/see-all/$rail', queryParameters: area == null ? null : <String, String>{'area': area}).toString();
  static String experience(String slug) => '/experience/$slug';

  /// The link a host shares. See `HostLink` for what it does.
  static String hostLink(String slug) => 'https://elsewhrr.com/experience/$slug?${HostLink.key}=${HostLink.value}';
  static String pickDate(String slug, {String? slotId}) =>
      slotId == null ? '/experience/$slug/dates' : Uri(path: '/experience/$slug/dates', queryParameters: <String, String>{'slot': slotId}).toString();
  static String experienceReviews(String slug) => '/experience/$slug/reviews';
  static const String deals = '/deals';
  static const String mystery = '/mystery';
  static const String wishlist = '/wishlist';
  static String checkout(String slotId, {int? guests}) => '/checkout/$slotId${guests == null ? '' : '?guests=$guests'}';
  static String payment(String orderId) => '/payment/$orderId';
  static String booking(String code) => '/booking/$code';
  static String bookingConfirmed(String code) => '/booking/$code/confirmed';
  static String splitWaiting(String code) => '/booking/$code/waiting';
  static String changeDate(String code) => '/booking/$code/change-date';
  static String bookingCancelled(String code) => '/booking/$code/cancelled';
  static String tripDay(String code) => '/booking/$code/trip-day';
  static String sos(String code) => '/booking/$code/sos';
  static String writeReview(String code) => '/booking/$code/review';
  static String trivia(String code) => '/booking/$code/trivia';
  static String pay(String token) => '/pay/$token';

  // Passport and games

  /// The map with an area chosen.
  static String passportAt(String area) => '/passport?area=$area';
  static String area(String area) => '/passport/area/$area';
  static String goldStamp(String area) => '/passport/gold/$area';
  static const String stamps = '/passport/stamps';
  static const String levels = '/passport/levels';

  // Profile, account, money
  static const String profile = '/profile';
  static const String stubs = '/profile/stubs';
  static String stubSwap(String sessionId) => Uri(path: '/stubs/swap', queryParameters: <String, String>{'session': sessionId}).toString();
  static const String editProfile = '/profile/edit';
  static const String accountSettings = '/account/settings';
  static const String privacy = '/account/privacy';
  static const String blockedPeople = '/account/blocked';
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

  /// The shared link, `https://elsewhrr.com/invite/CODE`.
  static const String inviteLink = '/invite/:code';

  /// The Invite page with a friend's code filled in.
  static String inviteWith(String code) => Uri(path: invite, queryParameters: <String, String>{'code': code}).toString();

  /// The friend's code in an invite link, if [link] is one.
  static String? inviteCodeIn(String? link) {
    final parts = Uri.tryParse(link ?? '')?.pathSegments ?? const <String>[];
    return parts.length == 2 && parts.first == 'invite' && parts.last.isNotEmpty ? parts.last.toUpperCase() : null;
  }
  static const String squad = '/social/squad';
  static String friend(String username) => '/friend/$username';
  static const String messages = '/messages';
  static String thread(String conversationId) => '/messages/$conversationId';
  static String report(ReportTarget target, String id) => '/report/${target.name}/$id';

  // Host
  static const String host = '/host';
  static const String hostCalendar = '/host/calendar';
  static const String hostListings = '/host/listings';
  static const String hostEarnings = '/host/earnings';
  static const String hostProfile = '/host/profile';
  static const String hostApply = '/host/apply';
  static const String hostNextSteps = '/host/next-steps';
  static const String newListing = '/host/listing/new';
  static String editListing(String id, {int? step}) => '/host/listing/$id/edit${step == null ? '' : '?step=$step'}';
  static String calendar(String experienceId) => '/host/listing/$experienceId/calendar';
  static const String fillSeats = '/host/deals';
  static String checkIn(String slotId) => '/host/check-in/$slotId';
  static const String hostCommission = '/host/commission';
  static const String hostMessages = '/host/messages';
  static String hostThread(String conversationId) => '/host/messages/$conversationId';
  static const String hostReviews = '/host/reviews';
  static const String hostPayout = '/host/payout';
  static String cancelSession(String slotId) => '/host/session/$slotId/cancel';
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
  static const String adminImages = '/admin/images';
  static const String adminSupport = '/admin/support';
  static String adminTicket(String id) => '/admin/support/$id';
  static const String adminContent = '/admin/content';
  static const String adminWeekendDrop = '/admin/weekend-drop';
  static const String adminPayments = '/admin/payments';
  static const String adminRanking = '/admin/ranking';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminAudit = '/admin/audit';

  // States and demo
  static const String demo = '/demo';

  /// Widget catalogue, debug builds only.
  static const String designSystem = '/design-system';
  static const String maintenance = '/maintenance';
  static const String forceUpdate = '/update';

  /// Screens a visitor can look around without an account. Passport and Trips
  /// are tabs, so they open and show their own "Log in" state.
  static bool isBrowsable(String path) =>
      path == explore ||
      path == plan ||
      path == passport ||
      path == trips ||
      path == searchPath ||
      path == searchResultsPath ||
      path == deals ||
      path == mystery ||
      path == help ||
      path.startsWith('/see-all/') ||
      path.startsWith('/experience/') ||
      path.startsWith('/passport/area/') ||
      path.startsWith('/help/article/');

  /// Routes reachable without signing in.
  static bool isPublic(String path) =>
      isBrowsable(path) ||
      path == welcome ||
      path == login ||
      path == otpPath ||
      path == demo ||
      path == designSystem ||
      path == maintenance ||
      path == forceUpdate ||
      path.startsWith('/pay/') ||
      path.startsWith('/payment/') ||
      path.startsWith('/account/legal');

  /// Turns a stored deep link (`elsewhrr://experience/x`, `/booking/X`,
  /// `https://elsewhrr.com/pay/t`) into an in-app location.
  static String fromDeepLink(String link) {
    final uri = Uri.tryParse(link);
    if (uri == null) return explore;
    if (uri.scheme == 'elsewhrr') {
      final path = '/${uri.host}${uri.path}';
      return uri.hasQuery ? '$path?${uri.query}' : path;
    }
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      return uri.hasQuery ? '${uri.path}?${uri.query}' : (uri.path.isEmpty ? explore : uri.path);
    }
    return link.startsWith('/') ? link : '/$link';
  }
}
