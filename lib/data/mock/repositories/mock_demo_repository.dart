import 'dart:async';

import '../../../core/clock.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/demo_repository.dart';
import '../mock_database.dart';
import '../seed/seed_builder.dart';
import 'mock_repo.dart';

class MockDemoRepository extends MockRepo implements DemoRepository {
  MockDemoRepository(super.backend, super.fns);

  @override
  Stream<FaultSettings> watchFaults() async* {
    yield backend.fault.settings;
    yield* backend.fault.stream;
  }

  @override
  FaultSettings get faults => backend.fault.settings;

  @override
  Future<void> setFaults(FaultSettings settings) async {
    backend.fault.update(settings);
    backend.saveDemoState();
    db.notify(<String>{'faults'});
  }

  @override
  List<DemoAccount> get accounts => <DemoAccount>[
    DemoAccount(userId: SeedIds.rohan, name: 'Rohan Mehta', role: 'Customer', phone: SeedIds.rohanPhone),
    DemoAccount(userId: SeedIds.ravi, name: 'Ravi Tandel', role: 'Host', phone: SeedIds.raviPhone),
    DemoAccount(userId: SeedIds.asha, name: 'Asha Menon', role: 'Admin · finance', phone: SeedIds.ashaPhone),
    DemoAccount(userId: SeedIds.farah, name: 'Farah Shaikh', role: 'Admin · finance (second approver)', phone: SeedIds.farahPhone),
    DemoAccount(userId: SeedIds.kabir, name: 'Kabir Singh', role: 'New user', phone: SeedIds.kabirPhone),
  ];

  TimeTravel? get _clock => backend.clock is TimeTravel ? backend.clock as TimeTravel : null;

  @override
  Duration get clockOffset => _clock?.offset ?? Duration.zero;

  @override
  Future<void> travel(Duration by) async {
    _clock?.travel(by);
    backend.clockChanged();
    await backend.onTick?.call();
  }

  @override
  Future<AppResult<DateTime>> travelToNextExperienceMorning() => run(() async {
    final userId = backend.meIdOrNull ?? SeedIds.rohan;
    final upcoming =
        db.bookings
            .where((b) => b.userId == userId && (b.status == BookingStatus.confirmed || b.status == BookingStatus.awaitingFriends))
            .map((b) => db.slots.require(b.slotId))
            .where((s) => s.startsAt.isAfter(now))
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    if (upcoming.isEmpty) throw const AppFailure.notFound('No upcoming booking to travel to.');
    final target = upcoming.first.startsAt.subtract(const Duration(minutes: 15));
    _clock?.setTo(target);
    backend.clockChanged();
    return target;
  }, latency: false);

  @override
  Future<void> resetClock() async {
    _clock?.reset();
    backend.clockChanged();
  }

  @override
  Future<void> setFlag(String key, bool on) => db.transaction(() async {
    final f = db.featureFlags.get(key);
    if (f != null) db.featureFlags.put(f.copyWith(enabled: on));
  });

  @override
  Future<void> resetData() => backend.resetData();

  @override
  Future<AppResult<String>> trigger(DemoEvent event) => run(() async {
    switch (event) {
      case DemoEvent.friendPays:
        return _friendsPay(all: false);
      case DemoEvent.allFriendsPay:
        return _friendsPay(all: true);
      case DemoEvent.splitHoldExpires:
        return _expireSplit();
      case DemoEvent.hostChecksInRohan:
        return _checkInRohan();
      case DemoEvent.hostCancelsSession:
        return _hostCancels();
      case DemoEvent.newDealOnWishlist:
        return _wishlistDeal();
      case DemoEvent.listingApproved:
        return _approveListing();
      case DemoEvent.supportReply:
        return _supportReply();
    }
  }, latency: false);

  List<Booking> _splitBookings() {
    final userId = backend.meIdOrNull ?? SeedIds.rohan;
    return db.bookings
        .where((b) => b.userId == userId && b.isSplit && (b.status == BookingStatus.awaitingFriends || b.status == BookingStatus.pendingPayment))
        .toList()
      // Newest first: in a live demo "friend pays" should act on the booking
      // that was just made.
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<String> _friendsPay({required bool all}) async {
    final bookings = _splitBookings();
    for (final b in bookings) {
      final pending = db.paymentShares.where((s) => s.bookingId == b.id && s.status == ShareStatus.pending && s.paymentLinkUrl != null);
      if (pending.isEmpty) continue;
      final paying = all ? pending : pending.take(1).toList();
      for (final s in paying) {
        final p = Payment(
          id: Ids.uuid(),
          bookingId: b.id,
          shareId: s.id,
          gatewayOrderId: Ids.gateway('order'),
          gatewayPaymentId: Ids.gateway('pay'),
          method: PaymentMethodType.upiApp,
          amountPaise: s.amountPaise - s.creditsUsedPaise,
          createdAt: now,
        );
        db.payments.put(p);
        await fns.paymentWebhook.handle(eventId: 'evt_${p.gatewayPaymentId}', type: 'payment.captured', orderId: p.gatewayOrderId);
      }
      final names = paying.map((s) => s.payerName.split(' ').first).join(', ');
      return '$names paid for ${db.experiences.require(b.experienceId).title}.';
    }
    throw const AppFailure.notFound('No friend shares are waiting to be paid.');
  }

  Future<String> _expireSplit() async {
    final bookings = _splitBookings();
    if (bookings.isEmpty) throw const AppFailure.notFound('No split booking is on hold.');
    // The one with the earliest hold (NYE in the seed).
    bookings.sort((a, b) => a.holdExpiresAt!.compareTo(b.holdExpiresAt!));
    final b = bookings.first;
    final title = db.experiences.require(b.experienceId).title;
    if (b.status == BookingStatus.pendingPayment) {
      await db.transaction(() => fns.expireHolds.expire(b));
      return 'Hold ended for $title. Seats released.';
    }
    await fns.expireHolds.endSplit(b);
    return 'Time’s up for $title. Unpaid seats dropped, everyone who paid is going.';
  }

  Future<String> _checkInRohan() async {
    final rohan = SeedIds.rohan;
    final guests =
        db.bookingGuests.where((g) {
          if (g.userId != rohan || g.status != GuestStatus.booked) return false;
          final b = db.bookings.get(g.bookingId);
          return b != null && b.status == BookingStatus.confirmed;
        }).toList()..sort(
          (a, b) =>
              db.slots.require(db.bookings.require(a.bookingId).slotId).startsAt.compareTo(db.slots.require(db.bookings.require(b.bookingId).slotId).startsAt),
        );
    if (guests.isEmpty) throw const AppFailure.notFound('Rohan has no confirmed booking to check in. Pay all shares first.');
    final r = await fns.checkInGuest(guestId: guests.first.id, allowEarly: true);
    return 'Checked in Rohan: +${r.xpAwarded} XP${r.questName != null ? ', ${r.questName} ${r.questProgress}' : ''}.';
  }

  Future<String> _hostCancels() async {
    final rohan = SeedIds.rohan;
    final candidates =
        db.bookings
            .where(
              (b) =>
                  b.userId == rohan &&
                  b.status == BookingStatus.confirmed &&
                  db.bookingGuests.where((g) => g.bookingId == b.id && g.checkedInAt != null).isEmpty,
            )
            .map((b) => db.slots.require(b.slotId))
            .where((s) => s.startsAt.isAfter(now))
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final slot = candidates.isNotEmpty
        ? candidates.first
        : (db.slots
                  .where(
                    (s) =>
                        s.startsAt.isAfter(now) &&
                        s.seatsBooked > 0 &&
                        s.status != SlotStatus.cancelled &&
                        db.bookings
                            .where((b) => b.slotId == s.id && db.bookingGuests.where((g) => g.bookingId == b.id && g.checkedInAt != null).isNotEmpty)
                            .isEmpty,
                  )
                  .toList()
                ..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
              .firstOrNull;
    if (slot == null) throw const AppFailure.notFound('No upcoming session with bookings.');
    final n = await fns.hostCancelSession(slot.id, 'Heavy rain warning for the area');
    return 'Host cancelled ${db.experiences.require(slot.experienceId).title} (${slot.startsAt.dayTime}); $n booking${n == 1 ? '' : 's'} refunded.';
  }

  Future<String> _wishlistDeal() async {
    final userId = backend.meIdOrNull ?? SeedIds.rohan;
    for (final w in db.wishlists.where((w) => w.userId == userId)) {
      final slots = backend.upcomingSlots(w.experienceId).where((s) => !s.isFull && !s.hasDeal && s.slot.startsAt.difference(now).inHours < 72);
      for (final s in slots) {
        final check = fns.createDeal.check(s.slot.id, 25);
        if (!check.isOk) continue;
        final e = db.experiences.require(w.experienceId);
        await db.transaction(() {
          db.slotDiscounts.put(
            SlotDiscount(
              id: Ids.uuid(),
              slotId: s.slot.id,
              percentOff: 25,
              referencePricePaise: check.referencePricePaise,
              dealPricePaise: check.dealPricePaise,
              startsAt: now,
              endsAt: s.slot.startsAt,
              createdBy: db.hosts.require(e.hostId).userId,
            ),
          );
          fns.createDeal.notify(
            userId,
            NotificationType.deal,
            '25% off ${e.title}',
            '${s.slot.startsAt.dayTime} is now ${Money.format(check.dealPricePaise)} (was ${Money.format(check.referencePricePaise)}).',
            'elsewhrr://experience/${e.slug}',
          );
        });
        return 'New 25% deal on ${e.title} (${s.slot.startsAt.dayTime}).';
      }
    }
    throw const AppFailure.notFound('No wishlisted experience has an open session in the next 72 hours.');
  }

  Future<String> _approveListing() async {
    final pending = db.listingReviews.where((r) => r.status == ListingReviewStatus.pending).toList()..sort((a, b) => a.submittedAt.compareTo(b.submittedAt));
    if (pending.isEmpty) throw const AppFailure.notFound('No listings are waiting for review.');
    final ravi = db.hosts.firstWhere((h) => h.userId == SeedIds.ravi);
    final pick = pending.firstWhere((r) => db.experiences.get(r.experienceId)?.hostId == ravi?.id, orElse: () => pending.first);
    await fns.adminReviewListing(pick.id, ListingReviewStatus.approved);
    return '${db.experiences.require(pick.experienceId).title} approved and live.';
  }

  Future<String> _supportReply() async {
    final userId = backend.meIdOrNull ?? SeedIds.rohan;
    final tickets = db.supportTickets.where((t) => t.userId == userId && t.status != TicketStatus.resolved).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (tickets.isEmpty) throw const AppFailure.notFound('No open support chat.');
    final t = tickets.first;
    final convo = db.conversations.firstWhere((c) => c.ticketId == t.id);
    if (convo == null) throw const AppFailure.notFound('No open support chat.');
    await db.transaction(() {
      db.messages.put(
        Message(
          id: Ids.uuid(),
          conversationId: convo.id,
          senderType: MessageSenderType.agent,
          senderId: SeedIds.priya,
          body:
              'Hi ${backend.displayName(userId).split(' ').first}, Priya here from Elsewhrr support. I’ve checked this for you and it’s sorted. Anything else I can help with?',
          createdAt: now,
        ),
      );
      db.conversations.put(convo.copyWith(lastMessageAt: now));
      db.supportTickets.put(t.copyWith(status: TicketStatus.waitingOnUser, assignedTo: SeedIds.priya));
      fns.createDeal.notify(userId, NotificationType.system, 'Support replied', 'Priya from Elsewhrr support replied to your chat.', '/help/chat/${t.id}');
    });
    return 'Priya replied to “${t.topic}”.';
  }
}
