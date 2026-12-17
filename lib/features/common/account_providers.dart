import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import 'fetch.dart';

final notificationPrefsProvider = StreamProvider.autoDispose<NotificationPreference?>(
  (ref) => ref.watch(profileRepositoryProvider).watchNotificationPreferences(),
);

final emergencyContactsProvider = StreamProvider.autoDispose<List<EmergencyContact>>((ref) => ref.watch(profileRepositoryProvider).watchEmergencyContacts());

final consentsProvider = StreamProvider.autoDispose<Map<String, bool>>((ref) => ref.watch(privacyRepositoryProvider).watchConsents());

final exportsProvider = StreamProvider.autoDispose<List<DataExportRequest>>((ref) => ref.watch(privacyRepositoryProvider).watchExports());

final deletionProvider = StreamProvider.autoDispose<DeletionRequest?>((ref) => ref.watch(privacyRepositoryProvider).watchDeletion());

final deletionImpactProvider = FutureProvider.autoDispose<DeletionImpact>(
  (ref) => fetchCached(ref, 'deletion-impact', () => ref.read(privacyRepositoryProvider).deletionImpact()),
);

final legalDocsProvider = FutureProvider.autoDispose<List<LegalDocument>>((ref) => fetchCached(ref, 'legal', () => ref.read(legalRepositoryProvider).latest()));

final legalDocProvider = FutureProvider.autoDispose.family<LegalDocument, LegalDocType>(
  (ref, type) => fetchCached(ref, 'legal:${type.dbValue}', () => ref.read(legalRepositoryProvider).document(type)),
);

final exchangeRatesProvider = FutureProvider.autoDispose<Map<String, double>>(
  (ref) => fetchCached(ref, 'fx', () => ref.read(configRepositoryProvider).exchangeRates()),
);

final helpCenterProvider = FutureProvider.autoDispose<HelpCenterVm>((ref) => fetchCached(ref, 'help', () => ref.read(supportRepositoryProvider).helpCenter()));

final faqArticleProvider = FutureProvider.autoDispose.family<FaqArticleVm, String>(
  (ref, id) => fetchCached(ref, 'faq:$id', () => ref.read(supportRepositoryProvider).article(id)),
);

final supportChatProvider = StreamProvider.autoDispose.family<SupportChatVm?, String>((ref, id) => ref.watch(supportRepositoryProvider).watchChat(id));

final notificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) => ref.watch(notificationRepositoryProvider).watchAll());

final friendsProvider = StreamProvider.autoDispose<List<PersonVm>>((ref) => ref.watch(socialRepositoryProvider).watchFriends());
final incomingRequestsProvider = StreamProvider.autoDispose<List<PersonVm>>((ref) => ref.watch(socialRepositoryProvider).watchIncomingRequests());
final outgoingRequestsProvider = StreamProvider.autoDispose<List<PersonVm>>((ref) => ref.watch(socialRepositoryProvider).watchOutgoingRequests());

final blockedPeopleProvider = StreamProvider.autoDispose<List<BlockedPersonVm>>((ref) => ref.watch(socialRepositoryProvider).watchBlocked());

final linkedAccountsProvider = StreamProvider.autoDispose<Set<SocialProvider>>((ref) => ref.watch(authRepositoryProvider).watchLinked());

final peopleYouWentWithProvider = FutureProvider.autoDispose<List<PersonVm>>(
  (ref) => fetchCached(ref, 'went-with', () => ref.read(socialRepositoryProvider).peopleYouWentWith()),
);

final friendProfileProvider = FutureProvider.autoDispose.family<FriendProfileVm, String>(
  (ref, username) => fetchCached(ref, 'friend:$username', () => ref.read(socialRepositoryProvider).profile(username)),
);

final inviteProvider = StreamProvider.autoDispose<InviteVm?>((ref) => ref.watch(socialRepositoryProvider).watchInvite());

final squadProvider = FutureProvider.autoDispose<SquadVm>((ref) => fetchCached(ref, 'squad', () => ref.read(gamificationRepositoryProvider).squad()));

final experienceReviewsProvider = FutureProvider.autoDispose.family<ExperienceReviewsVm, (String, ReviewFilter)>(
  (ref, args) => fetchCached(ref, 'reviews:${args.$1}:${args.$2.name}', () => ref.read(reviewRepositoryProvider).forExperience(args.$1, filter: args.$2)),
);

final reviewsToWriteProvider = StreamProvider.autoDispose<List<ReviewToWriteVm>>((ref) => ref.watch(reviewRepositoryProvider).watchToWrite());
final myWrittenReviewsProvider = StreamProvider.autoDispose<List<MyReviewVm>>((ref) => ref.watch(reviewRepositoryProvider).watchWritten());

final conversationsProvider = StreamProvider.autoDispose.family<List<ConversationVm>, bool>(
  (ref, asHost) => ref.watch(messagingRepositoryProvider).watchConversations(asHost: asHost),
);

final threadProvider = StreamProvider.autoDispose.family<ThreadVm?, String>((ref, id) => ref.watch(messagingRepositoryProvider).watchThread(id));
