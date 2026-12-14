import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../mock_ai.dart';
import '../mock_backend.dart';
import 'booking_functions.dart';
import 'gamification_functions.dart';
import 'platform_functions.dart';

export 'booking_functions.dart';
export 'gamification_functions.dart';
export 'platform_functions.dart';

/// SHA-256 of an E.164 phone number (what devices send for contact matching).
String hashPhone(String phoneE164) => sha256.convert(utf8.encode(phoneE164)).toString();

/// All mock Edge Functions, wired together.
class MockFunctions {
  MockFunctions(this.backend, {this.ai = const MockAi()}) {
    backend.onTick = tick;
  }

  final MockBackend backend;
  final MockAi ai;

  late final PaymentWebhookFn paymentWebhook = PaymentWebhookFn(backend);
  late final ValidatePromoFn validatePromo = ValidatePromoFn(backend);
  late final ApplyCreditsFn applyCredits = ApplyCreditsFn(backend);
  late final QuotePriceFn quotePrice = QuotePriceFn(backend, validatePromo);
  late final CreateSplitLinksFn createSplitLinks = CreateSplitLinksFn(backend);
  late final CreateOrderFn createOrder = CreateOrderFn(backend, quotePrice, applyCredits, createSplitLinks, paymentWebhook);
  late final VerifyPaymentFn verifyPayment = VerifyPaymentFn(backend, paymentWebhook);
  late final ExpireHoldsFn expireHolds = ExpireHoldsFn(backend, paymentWebhook);
  late final CancelBookingFn cancelBooking = CancelBookingFn(backend, paymentWebhook, validatePromo);
  late final HostCancelSessionFn hostCancelSession = HostCancelSessionFn(backend, paymentWebhook);
  late final AwardXpFn awardXp = AwardXpFn(backend);
  late final CheckInGuestFn checkInGuest = CheckInGuestFn(backend, awardXp);
  late final ReleasePayoutsFn releasePayouts = ReleasePayoutsFn(backend);
  late final SubmitTriviaFn submitTrivia = SubmitTriviaFn(backend, awardXp);
  late final SubmitGuessFn submitGuess = SubmitGuessFn(backend, awardXp);
  late final SubmitListingFn submitListing = SubmitListingFn(backend);
  late final AdminReviewListingFn adminReviewListing = AdminReviewListingFn(backend);
  late final CreateDealFn createDeal = CreateDealFn(backend);
  late final UpdateCommissionRuleFn updateCommissionRule = UpdateCommissionRuleFn(backend);
  late final SendFriendRequestFn sendFriendRequest = SendFriendRequestFn(backend);
  late final MatchContactsFn matchContacts = MatchContactsFn(backend, hashPhone);
  late final RequestDataExportFn requestDataExport = RequestDataExportFn(backend);
  late final RequestAccountDeletionFn requestAccountDeletion = RequestAccountDeletionFn(backend, cancelBooking);
  late final SupportAssistantReplyFn supportAssistantReply = SupportAssistantReplyFn(backend, ai);

  /// Background jobs (every 30 s in mock mode).
  Future<void> tick() async {
    await expireHolds();
    await backend.db.transaction(() => releasePayouts());
  }
}
