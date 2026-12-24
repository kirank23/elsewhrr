// The ONLY place that binds repository interfaces to implementations.
// Swapping to Supabase + Razorpay means changing the bindings below to new
// repository classes; screens and controllers never change.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../features/passport/data/mock_passport_repository.dart';
import '../features/passport/data/passport_repository.dart';
import 'local/saved_tickets.dart';
import 'mock/functions/mock_functions.dart';
import 'mock/mock_auth.dart';
import 'mock/mock_backend.dart';
import 'mock/mock_database.dart' show MockTables;
import 'mock/mock_payment_gateway.dart';
import 'mock/repositories/mock_booking_repositories.dart';
import 'mock/repositories/mock_customer_repositories.dart';
import 'mock/repositories/mock_demo_repository.dart';
import 'mock/repositories/mock_host_repositories.dart';
import 'mock/repositories/mock_platform_repositories.dart';
import 'mock/repositories/mock_social_repositories.dart';
import 'mock/repositories/mock_stub_repository.dart';
import 'models/models.dart';
import 'repositories/repositories.dart';

export 'repositories/repositories.dart';

// ------------------------------------------------------------ mock wiring

/// The running mock backend. Overridden in `main()` (and in tests) with an
/// initialised instance.
final mockBackendProvider = Provider<MockBackend>((ref) => throw StateError('mockBackendProvider must be overridden in main()'));

/// Mock Edge Functions, wired to the backend's background tick.
final mockFunctionsProvider = Provider<MockFunctions>((ref) => MockFunctions(ref.watch(mockBackendProvider)));

/// Shorthand for the two things every mock repository needs.
(MockBackend, MockFunctions) _mock(Ref ref) => (ref.watch(mockBackendProvider), ref.watch(mockFunctionsProvider));

// ----------------------------------------------------------- repositories

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockAuthRepository(b, f);
});

final demoRepositoryProvider = Provider<DemoRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockDemoRepository(b, f);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockProfileRepository(b, f);
});

final cityRepositoryProvider = Provider<CityRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockCityRepository(b, f);
});

final experienceRepositoryProvider = Provider<ExperienceRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockExperienceRepository(b, f, ai: f.ai);
});

final slotRepositoryProvider = Provider<SlotRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockSlotRepository(b, f);
});

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockWishlistRepository(b, f);
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockBookingRepository(b, f);
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockPaymentRepository(b, f);
});

final paymentGatewayProvider = Provider<PaymentGateway>((ref) {
  final b = ref.watch(mockBackendProvider);
  return MockPaymentGateway(
    savedMethods: () {
      final id = b.meIdOrNull;
      return id == null ? const <PaymentMethod>[] : b.db.paymentMethods.where((m) => m.userId == id);
    },
  );
});

final promoRepositoryProvider = Provider<PromoRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockPromoRepository(b, f);
});

final creditRepositoryProvider = Provider<CreditRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockCreditRepository(b, f);
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockReviewRepository(b, f);
});

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockGamificationRepository(b, f);
});

final passportRepositoryProvider = Provider<PassportRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockPassportRepository(b, f);
});

final socialRepositoryProvider = Provider<SocialRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockSocialRepository(b, f);
});

final stubRepositoryProvider = Provider<StubRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockStubRepository(b, f);
});

final messagingRepositoryProvider = Provider<MessagingRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockMessagingRepository(b, f);
});

final safetyRepositoryProvider = Provider<SafetyRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockSafetyRepository(b, f);
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockLocationRepository(b, f);
});

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockContactsRepository(b, f);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockNotificationRepository(b, f);
});

final hostRepositoryProvider = Provider<HostRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockHostRepository(b, f, ai: f.ai);
});

final listingReviewRepositoryProvider = Provider<ListingReviewRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockListingReviewRepository(b, f);
});

final commissionRepositoryProvider = Provider<CommissionRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockCommissionRepository(b, f);
});

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockSupportRepository(b, f);
});

final legalRepositoryProvider = Provider<LegalRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockLegalRepository(b, f);
});

final privacyRepositoryProvider = Provider<PrivacyRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockPrivacyRepository(b, f);
});

final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockConfigRepository(b, f);
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final (b, f) = _mock(ref);
  return MockAdminRepository(b, f);
});

// ------------------------------------------------------- app-wide streams

/// The signed-in session (null when signed out).
final sessionProvider = StreamProvider<AppSession?>((ref) => ref.watch(authRepositoryProvider).watchSession());

/// Demo fault settings (latency, errors, offline, force update, maintenance).
final faultSettingsProvider = StreamProvider<FaultSettings>((ref) => ref.watch(demoRepositoryProvider).watchFaults());

/// Whether the phone is on a network. `main` connects it to the device; tests
/// and tools count as online.
final deviceOnlineProvider = StreamProvider<bool>((ref) => Stream<bool>.value(true));

/// Tickets kept on the phone. `main` gives it encrypted storage.
final savedTicketsProvider = Provider<SavedTickets>((ref) => SavedTickets(MemoryTicketVault()));

/// True with no network, or while "simulate offline" is on. Screens show
/// cached data + a banner.
final isOfflineProvider = Provider<bool>((ref) {
  final live = ref.watch(faultSettingsProvider).value;
  final simulated = live?.offline ?? ref.watch(demoRepositoryProvider).faults.offline;
  return simulated || ref.watch(deviceOnlineProvider).value == false;
});

/// Maintenance / force-update state.
final appStatusProvider = StreamProvider<AppStatus>((ref) => ref.watch(configRepositoryProvider).watchStatus());

/// Emits the demo clock's "now" whenever demo time travel happens, so
/// countdowns and "today" labels refresh.
final nowProvider = StreamProvider<DateTime>((ref) async* {
  final clock = ref.watch(clockProvider);
  yield clock.now();
  final db = ref.watch(mockBackendProvider).db;
  await for (final _ in db.changesOf(<String>{'clock'})) {
    yield clock.now();
  }
});

/// The city the customer is browsing.
final selectedCityProvider = StreamProvider<City?>((ref) => ref.watch(cityRepositoryProvider).watchSelectedCity());

/// Whether the app may look up where the person is, to show distances.
final usesLocationProvider = StreamProvider<bool>((ref) => ref.watch(cityRepositoryProvider).watchUsesLocation());

/// Unread notifications badge.
final unreadNotificationsProvider = StreamProvider<int>((ref) => ref.watch(notificationRepositoryProvider).watchUnreadCount());

/// Wishlisted experience ids (hearts on cards).
final wishlistIdsProvider = StreamProvider<Set<String>>((ref) => ref.watch(wishlistRepositoryProvider).watchIds());

/// Repository failures are shown to the user (error state + Try again), so
/// providers never retry by themselves.
Duration? noAutoRetry(int retryCount, Object error) => null;
