import '../../../core/phone_hash.dart';
import '../../../features/passport/data/mock_passport_engine.dart';
import '../mock_ai.dart';
import '../mock_backend.dart';
import 'admin_functions.dart';
import 'booking_functions.dart';
import 'date_change_functions.dart';
import 'gamification_functions.dart';
import 'platform_functions.dart';
import 'referral_functions.dart';
import 'reminder_functions.dart';
import 'safety_functions.dart';
import 'session_functions.dart';
import 'split_functions.dart';
import 'trip_group_functions.dart';

export '../../../core/phone_hash.dart' show hashPhone;
export 'booking_functions.dart';
export 'date_change_functions.dart';
export 'gamification_functions.dart';
export 'platform_functions.dart';
export 'referral_functions.dart';
export 'safety_functions.dart';
export 'session_functions.dart';
export 'split_functions.dart';
export 'trip_group_functions.dart';

/// All mock Edge Functions, wired together.
class MockFunctions {
  MockFunctions(this.backend, {this.ai = const MockAi()}) {
    backend.onTick = tick;
  }

  final MockBackend backend;
  final MockAi ai;

  late final MySessionStateFn mySessionState = MySessionStateFn(backend);
  late final PaymentWebhookFn paymentWebhook = PaymentWebhookFn(backend);
  late final ValidatePromoFn validatePromo = ValidatePromoFn(backend);
  late final ApplyCreditsFn applyCredits = ApplyCreditsFn(backend);
  late final QuotePriceFn quotePrice = QuotePriceFn(backend, validatePromo);
  late final CreateSplitLinksFn createSplitLinks = CreateSplitLinksFn(backend);
  late final CreateOrderFn createOrder = CreateOrderFn(backend, quotePrice, applyCredits, createSplitLinks, paymentWebhook);
  late final VerifyPaymentFn verifyPayment = VerifyPaymentFn(backend, paymentWebhook);
  late final ExpireHoldsFn expireHolds = ExpireHoldsFn(backend, paymentWebhook);
  late final CancelBookingFn cancelBooking = CancelBookingFn(backend, paymentWebhook, validatePromo);
  late final DropSplitSeatsFn dropSplitSeats = DropSplitSeatsFn(backend, paymentWebhook);
  late final DateChangeFn changeDate = DateChangeFn(backend, paymentWebhook);
  late final HostCancelSessionFn hostCancelSession = HostCancelSessionFn(backend, paymentWebhook);
  late final AwardXpFn awardXp = AwardXpFn(backend);
  late final MockPassportEngine passport = MockPassportEngine(backend, awardXp);
  late final ReferralFn referrals = ReferralFn(backend, awardXp);
  late final CheckInGuestFn checkInGuest = CheckInGuestFn(backend, awardXp, passport, referrals);
  late final ReleasePayoutsFn releasePayouts = ReleasePayoutsFn(backend);
  late final SubmitTriviaFn submitTrivia = SubmitTriviaFn(backend, awardXp);
  late final SubmitListingFn submitListing = SubmitListingFn(backend);
  late final AdminReviewListingFn adminReviewListing = AdminReviewListingFn(backend);
  late final CreateDealFn createDeal = CreateDealFn(backend);
  late final UpdateCommissionRuleFn updateCommissionRule = UpdateCommissionRuleFn(backend);
  late final SendFriendRequestFn sendFriendRequest = SendFriendRequestFn(backend);
  late final MatchContactsFn matchContacts = MatchContactsFn(backend, hashPhone);
  late final RequestDataExportFn requestDataExport = RequestDataExportFn(backend);
  late final RequestAccountDeletionFn requestAccountDeletion = RequestAccountDeletionFn(backend, cancelBooking);
  late final SupportAssistantReplyFn supportAssistantReply = SupportAssistantReplyFn(backend, ai);

  late final TripGroupFn tripGroups = TripGroupFn(backend);
  late final TripReminderFn tripReminders = TripReminderFn(backend);
  late final SosFn sos = SosFn(backend);
  late final WeekendDropFn weekendDrops = WeekendDropFn(backend);
  late final PaymentIssueFn paymentIssues = PaymentIssueFn(backend);

  /// Background jobs (every 30 s in mock mode).
  Future<void> tick() async {
    await expireHolds();
    await backend.db.transaction(() => releasePayouts());
    await backend.db.transaction(tripGroups.tick);
    await backend.db.transaction(tripReminders.tick);
    await backend.db.transaction(weekendDrops.tick);
  }
}
