import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/core/ids.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_auth.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_platform_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_social_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/repositories.dart';
import 'package:elsewhrr/domain/trip_group_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

void main() {
  late MockBackend b;
  late MockFunctions fns;
  late FixedClock clock;
  late MockMessagingRepository chats;
  late MockSocialRepository social;
  late MockSafetyRepository safety;

  T ok<T>(AppResult<T> r) => r.fold((v) => v, (f) => throw f);
  String fail<T>(AppResult<T> r) => r.fold((_) => fail0(), (f) => f.message);

  /// Rohan's Koli walk tomorrow at 6 am, with everyone paid.
  Booking koli() => b.db.bookings.require(b.db.conversations.require(Ids.seed('conv:rohan-ravi')).bookingId!);

  setUp(() async {
    final (backend, f, c) = await testBackend();
    b = backend;
    fns = f;
    clock = c;
    chats = MockMessagingRepository(b, fns);
    social = MockSocialRepository(b, fns);
    safety = MockSafetyRepository(b, fns);
    await signIn(b, SeedIds.rohan);
    b.db.bookings.put(koli().copyWith(status: BookingStatus.confirmed));
  });

  group('trip groups', () {
    test('open at 6 pm IST the evening before, close a day after the trip', () {
      final start = fromIst(2025, 12, 12, 6);
      final end = fromIst(2025, 12, 12, 9);
      bool open(DateTime at) => TripGroupRules.isOpen(startsAt: start, endsAt: end, now: at);
      expect(open(fromIst(2025, 12, 11, 17, 59)), isFalse);
      expect(open(fromIst(2025, 12, 11, 18)), isTrue);
      expect(open(fromIst(2025, 12, 13, 8, 59)), isTrue);
      expect(open(fromIst(2025, 12, 13, 9)), isFalse);
      // A trip just after midnight IST still opens the evening before.
      expect(TripGroupRules.opensAt(fromIst(2025, 12, 12, 0, 30)), fromIst(2025, 12, 11, 18));
    });

    Future<List<ConversationVm>> groups() async =>
        (await chats.watchConversations().first).where((c) => c.conversation.kind == ConversationKind.tripGroup).toList();

    test('appear in the inbox only from 6 pm', () async {
      await fns.tick();
      expect(await groups(), isEmpty);
      expect(fail(await chats.groupForBooking(koli().id)), contains('6:00 pm'));
      clock.advance(const Duration(hours: 8));
      await fns.tick();
      final g = (await groups()).single;
      expect(g.conversation.slotId, koli().slotId);
      expect(g.unread, 1, reason: 'the host said hello');
      await chats.markRead(g.conversation.id);
      expect((await groups()).single.unread, 0);
      // Running the job again adds nothing.
      await fns.tick();
      expect(await groups(), hasLength(1));
      expect(ok(await chats.groupForBooking(koli().id)), g.conversation.id);
    });

    test('each member has their own unread count; closed groups are read-only', () async {
      clock.advance(const Duration(hours: 8));
      await fns.tick();
      final id = ok(await chats.groupForBooking(koli().id));
      await chats.markRead(id);
      clock.advance(const Duration(minutes: 1));
      await signIn(b, SeedIds.user('arjun'));
      ok(await chats.send(id, 'Anyone coming from Bandra?'));
      await signIn(b, SeedIds.rohan);
      expect((await groups()).single.unread, 1);
      expect((await groups()).single.lastSender, 'Arjun');
      clock.advance(const Duration(days: 3));
      expect((await chats.watchThread(id).first)!.closed, isTrue);
      expect(fail(await chats.send(id, 'Hello?')), contains('closed'));
    });

    test('someone without a booking can’t read, join or write', () async {
      clock.advance(const Duration(hours: 8));
      await fns.tick();
      final id = ok(await chats.groupForBooking(koli().id));
      await signIn(b, SeedIds.kabir);
      expect(await chats.watchThread(id).first, isNull);
      expect(fail(await chats.groupForBooking(koli().id)), contains('confirmed booking'));
      expect((await chats.send(id, 'Hi')).failureOrNull, isNotNull);
    });

    test('cancelling takes you out of the group', () async {
      clock.advance(const Duration(hours: 8));
      await fns.tick();
      b.db.bookings.put(koli().copyWith(status: BookingStatus.cancelledByUser));
      await fns.tick();
      expect(await groups(), isEmpty);
    });
  });

  test('the guest inbox has support chats, the host’s does not', () async {
    final mine = await chats.watchConversations().first;
    expect(mine.where((c) => c.conversation.kind == ConversationKind.support), isNotEmpty);
    await signIn(b, SeedIds.ravi);
    final hosts = await chats.watchConversations(asHost: true).first;
    expect(hosts, isNotEmpty);
    expect(hosts.where((c) => c.conversation.kind == ConversationKind.support), isEmpty);
  });

  test('a block stops the chat both ways, hides their messages, and unblocking restores it', () async {
    final id = ok(await chats.threadForBooking(koli().id));
    final before = (await chats.watchThread(id).first)!.messages.length;
    ok(await social.block(SeedIds.ravi));
    var t = (await chats.watchThread(id).first)!;
    expect(t.blocked, isTrue);
    expect(t.messages.length, lessThan(before));
    expect((await chats.send(id, 'Hi')).failureOrNull, isNotNull);
    await signIn(b, SeedIds.ravi);
    expect((await chats.send(id, 'Hi', asHost: true)).failureOrNull, isNotNull);
    await signIn(b, SeedIds.rohan);
    ok(await social.unblock(SeedIds.ravi));
    t = (await chats.watchThread(id).first)!;
    expect(t.blocked, isFalse);
    expect(t.messages, hasLength(before));
  });

  test('blocking ends a friendship and hides each from the other', () async {
    final aditi = SeedIds.user('aditi');
    ok(await social.block(aditi));
    expect((await social.watchFriends().first).map((p) => p.profile.id), isNot(contains(aditi)));
    expect(ok(await social.searchUsername('aditi')), isEmpty);
    await signIn(b, aditi);
    expect(ok(await social.searchUsername('rohan')).where((p) => p.profile.id == SeedIds.rohan), isEmpty);
  });

  test('reporting a review can also block its author, who shows where it came from', () async {
    final review = b.db.reviews.firstWhere((r) => r.userId != SeedIds.rohan)!;
    final reviews = MockReviewRepository(b, fns);
    ok(await social.report(ReportTarget.review, review.id, 'Spam, ads or a fake review', details: 'An ad', block: true));
    final saved = b.db.reports.firstWhere((r) => r.reporterId == SeedIds.rohan && r.targetId == review.id)!;
    expect((saved.targetType, saved.details, saved.status), (ReportTarget.review, 'An ad', 'open'));
    final blocked = (await social.watchBlocked().first).first;
    expect((blocked.userId, blocked.from), (review.userId, ReportTarget.review));
    expect(ok(await reviews.forExperience(review.experienceId)).reviews.where((r) => r.review.userId == review.userId), isEmpty);
    // Reporting the same thing twice keeps one open report.
    ok(await social.report(ReportTarget.review, review.id, 'Something else'));
    expect(b.db.reports.where((r) => r.reporterId == SeedIds.rohan && r.targetId == review.id), hasLength(1));
  });

  test('you can’t report a message from a chat you aren’t in', () async {
    final m = b.db.messages.firstWhere((m) => m.senderId == SeedIds.user('pooja'))!;
    expect((await social.reportSubject(ReportTarget.message, m.id)).failureOrNull, isNotNull);
  });

  group('SOS', () {
    const here = DevicePosition(lat: 19.01, lng: 72.82, accuracyM: 10);

    test('alerts only the people picked and opens a safety ticket', () async {
      final contacts = b.db.emergencyContacts.where((c) => c.userId == SeedIds.rohan);
      b.db.emergencyContacts.put(contacts.first.copyWith(id: 'second', name: 'Arjun'));
      final a = ok(await safety.raiseSos(bookingId: koli().id, position: here, contactIds: <String>{contacts.first.id}, notifyTeam: true));
      expect(a.contactIds, <String>[contacts.first.id]);
      expect(a.shareUntil, b.now.add(const Duration(hours: 2)));
      expect(b.db.supportTickets.require(a.ticketId!).priority, TicketPriority.safety);
    });

    test('location updates while open and stops once safe', () async {
      final a = ok(await safety.raiseSos(position: here, contactIds: const <String>{}, notifyTeam: true));
      ok(await safety.updateSosLocation(a.id, const DevicePosition(lat: 19.02, lng: 72.83)));
      expect(b.db.sosAlerts.require(a.id).lat, 19.02);
      ok(await safety.markSosSafe(a.id));
      expect(await safety.watchOpenAlert().first, isNull);
      expect(fail(await safety.updateSosLocation(a.id, here)), contains('closed'));
    });

    test('sharing ends by itself after 2 hours', () async {
      final a = ok(await safety.raiseSos(position: here, contactIds: const <String>{}, notifyTeam: true));
      clock.advance(const Duration(hours: 2));
      expect(await safety.watchOpenAlert().first, isNull);
      expect((await safety.updateSosLocation(a.id, here)).failureOrNull, isNotNull);
    });

    test('goes out without a location, but not to nobody, a 4th time, or for someone else’s booking', () async {
      expect((await safety.raiseSos(contactIds: const <String>{}, notifyTeam: false)).failureOrNull, isNotNull);
      for (var i = 0; i < 3; i++) {
        ok(await safety.raiseSos(contactIds: const <String>{}, notifyTeam: true));
      }
      expect(b.db.sosAlerts.where((a) => a.status == SosStatus.open), hasLength(1));
      expect(fail(await safety.raiseSos(contactIds: const <String>{}, notifyTeam: true)), contains('112'));
      await signIn(b, SeedIds.kabir);
      expect((await safety.raiseSos(bookingId: koli().id, contactIds: const <String>{}, notifyTeam: true)).failureOrNull, isNotNull);
    });
  });

  test('connected accounts: connect, disconnect, and never lose the last way in', () async {
    final auth = MockAuthRepository(b, fns);
    ok(await auth.link(SocialProvider.google));
    expect(await auth.watchLinked().first, <SocialProvider>{SocialProvider.google});
    await signIn(b, SeedIds.kabir);
    expect(fail(await auth.link(SocialProvider.google)), contains('another'));
    await signIn(b, SeedIds.rohan);
    b.db.profiles.update(SeedIds.rohan, (p) => p.copyWith(phoneE164: null));
    expect(fail(await auth.unlink(SocialProvider.google)), contains('phone number'));
    ok(await auth.link(SocialProvider.apple));
    ok(await auth.unlink(SocialProvider.google));
    expect(await auth.watchLinked().first, <SocialProvider>{SocialProvider.apple});
  });

  test('the data export holds my data and nobody else’s', () async {
    final privacy = MockPrivacyRepository(b, fns);
    final r = ok(await privacy.requestExport());
    expect((await privacy.exportFile(r.id)).failureOrNull, isNotNull, reason: 'still being made');
    await Future<void>.delayed(const Duration(milliseconds: 5500));
    final (name, json) = ok(await privacy.exportFile(r.id));
    expect(name, endsWith('.json'));
    expect(json, contains('rohan'));
    expect(json, isNot(contains(SeedIds.ravi)));
    await signIn(b, SeedIds.kabir);
    expect((await privacy.exportFile(r.id)).failureOrNull, isNotNull);
  });
}

Never fail0() => throw TestFailure('expected a failure');
