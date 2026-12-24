import 'dart:async';

import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_booking_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_customer_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_demo_repository.dart';
import 'package:elsewhrr/data/mock/repositories/mock_host_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_platform_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_social_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

/// Calls every read path of every repository as each demo user, so no
/// screen can hit an exception in the mock layer.
void main() {
  late MockBackend b;
  late MockFunctions f;

  setUp(() async {
    final (backend, fns, _) = await testBackend();
    b = backend;
    f = fns;
  });

  Future<T> ok<T>(Future<AppResult<T>> call) async {
    final r = await call;
    if (r is Err<T>) fail('Expected Ok, got ${r.failure.kind}: ${r.failure.message}');
    return (r as Ok<T>).value;
  }

  Future<T> first<T>(Stream<T> s) => s.first.timeout(const Duration(seconds: 2));

  test('customer reads (Rohan)', () async {
    await signIn(b, SeedIds.rohan);
    final exp = MockExperienceRepository(b, f);
    final cityRepo = MockCityRepository(b, f);
    final cities = await ok(cityRepo.cities());
    expect(cities.map((c) => c.name), <String>['Mumbai'], reason: 'only Mumbai is open for now');
    final city = cities.first;
    await cityRepo.selectCity(SeedIds.city('pune'));
    expect((await first(cityRepo.watchSelectedCity()))?.name, 'Mumbai', reason: 'a hidden city can’t stay selected');
    for (final w in b.db.wishlists.where((w) => w.userId == SeedIds.rohan)) {
      expect(b.db.experiences.require(w.experienceId).cityId, SeedIds.mumbai);
    }
    expect(await first(MockCityRepository(b, f).watchSelectedCity()), isNotNull);
    final feed = await ok(exp.homeFeed(city.id));
    expect(feed.weekend, isNotEmpty);
    expect(feed.picked, isNotEmpty);
    expect(feed.areaNudge, isNotNull);
    expect(await ok(exp.search(ExperienceQuery(cityId: city.id, text: 'koli'))), isNotEmpty);
    for (final s in ExperienceSort.values) {
      await ok(exp.search(ExperienceQuery(cityId: city.id, sort: s, dealsOnly: true)));
    }
    for (final w in DealWindow.values) {
      await ok(exp.deals(city.id, w));
    }
    final detail = await ok(exp.detail('koli-village-sunrise-walk'));
    expect(detail.slots, isNotEmpty);
    expect(await first(exp.watchDetail(detail.experience.id)), isNotNull);
    await ok(exp.mystery(city.id));
    await ok(exp.popularSearches(city.id));
    await ok(exp.categories());
    await ok(exp.cardsByIds(<String>[detail.experience.id]));
    final plans = await ok(exp.planWeekend(PlanRequest(cityId: city.id, budgetPaise: 500000)));
    expect(plans, isNotEmpty);
    for (final p in plans) {
      for (final i in p.items) {
        expect(i.slot.isFull, isFalse);
        expect(i.slot.slot.startsAt.isAfter(b.now), isTrue);
      }
    }

    expect(await first(MockProfileRepository(b, f).watchMe()), isNotNull);
    await first(MockProfileRepository(b, f).watchEmergencyContacts());
    await first(MockProfileRepository(b, f).watchNotificationPreferences());
    await first(MockSlotRepository(b, f).watchSlots(detail.experience.id));
    expect(await first(MockWishlistRepository(b, f).watchCards()), isNotEmpty);

    final booking = MockBookingRepository(b, f);
    final trips = await first(booking.watchMyTrips());
    expect(trips.length, greaterThanOrEqualTo(10));
    final completed = trips.firstWhere((t) => t.booking.status == BookingStatus.completed);
    await ok(booking.invoice(completed.booking.id));
    expect(await first(booking.watchBooking(completed.booking.code)), isNotNull);
    final upcoming = trips.firstWhere((t) => t.booking.status == BookingStatus.awaitingFriends);
    await ok(booking.refundQuote(upcoming.booking.id));
    final pending = upcoming.shares.firstWhere((s) => s.status == ShareStatus.pending);
    expect(await ok(booking.remindFriend(pending.id)), contains('elsewhrr.com/pay/'));

    final pay = MockPaymentRepository(b, f);
    expect(await first(pay.watchMethods()), isNotEmpty);
    expect(await first(pay.watchHistory()), isNotEmpty);
    final token = Uri.parse(pending.paymentLinkUrl!).pathSegments.last;
    expect((await first(pay.watchShare(token))).isOrganiser, isTrue);
    expect(await ok(MockPromoRepository(b, f).myCodes()), isNotEmpty);
    expect((await first(MockCreditRepository(b, f).watchSummary())).balancePaise, 60000);

    final reviews = MockReviewRepository(b, f);
    final rv = await ok(reviews.forExperience(detail.experience.id));
    expect(rv.reviews, isNotEmpty);
    for (final filter in ReviewFilter.values) {
      await ok(reviews.forExperience(detail.experience.id, filter: filter));
    }
    expect(await first(reviews.watchToWrite()), isNotEmpty, reason: 'kayaking review pending');
    expect(await first(reviews.watchWritten()), isNotEmpty);

    final g = MockGamificationRepository(b, f);
    final passport = await first(g.watchPassport());
    expect(passport!.streakMonths, 5);
    await first(g.watchLevels());
    await ok(g.trivia(completed.booking.code)).then((_) {}, onError: (_) {});
    final squad = await ok(g.squad());
    expect(squad.tripsDone, 2);

    final social = MockSocialRepository(b, f);
    expect((await first(social.watchFriends())).length, 3);
    expect((await first(social.watchIncomingRequests())).length, 2);
    await first(social.watchOutgoingRequests());
    expect(await ok(social.searchUsername('ad')), isNotEmpty);
    expect((await ok(social.peopleYouWentWith())).length, greaterThanOrEqualTo(6));
    await ok(social.profile('aditi.rao'));
    expect(await first(social.watchInvite()), isNotNull);
    expect(await ok(social.matchContacts(<String>[hashPhone(SeedIds.kabirPhone)])), isNotEmpty);

    final msgs = MockMessagingRepository(b, f);
    final convos = await first(msgs.watchConversations());
    expect(convos, isNotEmpty);
    expect(await first(msgs.watchThread(convos.first.conversation.id)), isNotNull);
    expect((await first(MockNotificationRepository(b, f).watchAll())).length, 19);
    await first(MockNotificationRepository(b, f).watchUnreadCount());

    final support = MockSupportRepository(b, f);
    final help = await ok(support.helpCenter());
    expect(help.topics.length, 6);
    await ok(support.article(help.popular.first.id));
    await ok(support.searchFaqs('refund'));
    final legal = MockLegalRepository(b, f);
    expect((await ok(legal.latest())).length, 4);
    await ok(legal.needsAcceptance());
    final privacy = MockPrivacyRepository(b, f);
    await first(privacy.watchConsents());
    await ok(privacy.deletionImpact());
    final config = MockConfigRepository(b, f);
    await first(config.watchStatus());
    await first(config.watchFlags());
    await ok(config.exchangeRates());
  });

  test('host reads (Ravi)', () async {
    await signIn(b, SeedIds.ravi, hostMode: true);
    final host = MockHostRepository(b, f);
    final dash = await first(host.watchDashboard());
    expect(dash, isNotNull);
    expect(dash!.currentRateBps, 1800);
    final listings = await first(host.watchListings());
    expect(listings, isNotEmpty);
    await ok(host.draftFor(listings.first.experience.id));
    await ok(host.draftFor(null));
    await first(host.watchCalendar(listings.first.experience.id));
    await ok(host.emptySeatSlots());
    await first(host.watchSessions());
    expect((await first(host.watchEarnings())).months, isNotEmpty);
    expect((await first(host.watchPayouts(const HostPayoutQuery()))).items, isNotEmpty);
    final star = await ok(host.starHost());
    expect((star.overall * 100).round(), 82);
    final suggestion = await ok(host.writeListing('Sunrise walk through the old fort with chai and stories. Meet at the gate. 2 hours, ₹600.'));
    expect(suggestion.title, isNotEmpty);
    final c = MockCommissionRepository(b, f);
    final vm = await ok(c.forMyHost());
    expect(vm.current.rateBps, 1800);
    expect(vm.scheduled?.rateBps, 1900);
    await first(c.watchNotices());
    expect(await first(MockMessagingRepository(b, f).watchConversations(asHost: true)), isNotEmpty);
  });

  test('admin reads (Asha)', () async {
    await signIn(b, SeedIds.asha);
    final a = MockAdminRepository(b, f);
    final o = await ok(a.overview());
    final today = b.clock.now().istDate;
    final sales = await ok(a.sales(SalesQuery(from: today.subtract(const Duration(days: 29)), to: today)));
    expect(sales.gmvPoints.fold<int>(0, (t, p) => t + p.value), sales.gmvPaise, reason: 'GMV tile matches its chart');
    expect(sales.bookingPoints.fold<int>(0, (t, p) => t + p.value), sales.bookings, reason: 'bookings tile matches its chart');
    expect(o.pendingReviews, 3);
    expect(sales.gmvPoints.length, 30);
    expect(await first(a.watchApplications()), isNotEmpty);
    expect((await ok(a.searchBookings(const BookingQuery(text: 'rohan')))).items, isNotEmpty);
    await first(a.watchDeletionRequests());
    await first(a.watchReports());
    for (final s in PayoutStatus.values) {
      await first(a.watchPayouts(PayoutQuery(status: s)));
    }
    expect(await first(a.watchPromos()), isNotEmpty);
    final an = await ok(a.analytics(AnalyticsQuery(from: today.subtract(const Duration(days: 29)), to: today)));
    expect(an.lossMaking, isNotEmpty, reason: 'golden split booking is loss-making');
    await first(a.watchAudit());
    final q = MockListingReviewRepository(b, f);
    for (final filter in ListingQueueFilter.values) {
      await first(q.watchReviews(ListingReviewQuery(filter: filter)));
    }
    expect((await first(q.watchReviews(const ListingReviewQuery()))).total, 3);
    await first(q.watchReviews(const ListingReviewQuery(decided: true)));
    expect(await first(MockSupportRepository(b, f).watchInbox()), isNotEmpty);
    expect(await first(MockCommissionRepository(b, f).watchRules()), isNotEmpty);
  });

  test('new user (Kabir) sees empty states, not errors', () async {
    await signIn(b, SeedIds.kabir);
    expect(await first(MockBookingRepository(b, f).watchMyTrips()), isEmpty);
    expect(await first(MockWishlistRepository(b, f).watchCards()), isEmpty);
    expect((await first(MockCreditRepository(b, f).watchSummary())).balancePaise, 0);
    final passport = await first(MockGamificationRepository(b, f).watchPassport());
    expect(passport!.streakMonths, 0);
    final squad = await MockGamificationRepository(b, f).squad();
    expect(squad, isA<Err<Object?>>());
    expect(await first(MockSocialRepository(b, f).watchFriends()), isEmpty);
  });

  test('demo events', () async {
    await signIn(b, SeedIds.rohan);
    final demo = MockDemoRepository(b, f);
    expect(demo.accounts.length, 5, reason: 'Farah is the second finance approver');
    await ok(demo.travelToNextExperienceMorning());
    await demo.resetClock();
    for (final e in <DemoEvent>[
      DemoEvent.friendPays,
      DemoEvent.allFriendsPay,
      DemoEvent.splitHoldExpires,
      DemoEvent.newDealOnWishlist,
      DemoEvent.supportReply,
      DemoEvent.listingApproved,
      DemoEvent.hostChecksInRohan,
      DemoEvent.hostCancelsSession,
    ]) {
      final r = await demo.trigger(e);
      expect(r, isA<Ok<String>>(), reason: '$e: ${r.failureOrNull?.message}');
    }
  });
}
