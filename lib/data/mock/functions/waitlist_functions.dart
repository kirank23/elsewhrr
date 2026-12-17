import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/booking_repository.dart';
import '../mock_database.dart';
import 'function_base.dart';

/// `waitlist-offers`: when seats free up, offers them in order of joining and
/// holds them for 30 minutes.
class WaitlistFn extends MockFunction {
  WaitlistFn(super.backend);

  static const Duration offerFor = Duration(minutes: 30);

  @override
  String get name => 'waitlist-offers';

  bool _expired(Waitlist w) => w.status == WaitlistStatus.offered && !w.offerExpiresAt!.isAfter(now);

  bool get hasExpired => db.waitlist.firstWhere(_expired) != null;

  void _release(Waitlist w) {
    final slot = db.slots.require(w.slotId);
    db.slots.put(slot.copyWith(seatsHeld: (slot.seatsHeld - w.seats).clamp(0, slot.capacity)));
  }

  /// Ends offers nobody took and passes the seats on.
  void expire() {
    final over = db.waitlist.where(_expired);
    for (final w in over) {
      _release(w);
      db.waitlist.put(w.copyWith(status: WaitlistStatus.expired));
    }
    over.map((w) => w.slotId).toSet().forEach(offer);
  }

  void offer(String slotId) {
    final slot = db.slots.require(slotId);
    if (!slot.startsAt.isAfter(now) || (slot.status != SlotStatus.open && slot.status != SlotStatus.full)) return;
    var free = slot.capacity - slot.seatsBooked - slot.seatsHeld;
    final e = db.experiences.require(slot.experienceId);
    final queue = db.waitlist.where((w) => w.slotId == slotId && w.status == WaitlistStatus.waiting).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final w in queue) {
      if (free <= 0) break;
      if (w.seats > free) continue;
      free -= w.seats;
      final until = now.add(offerFor);
      db.waitlist.put(w.copyWith(status: WaitlistStatus.offered, notifiedAt: now, offerExpiresAt: until));
      final s = db.slots.require(slotId);
      db.slots.put(s.copyWith(seatsHeld: s.seatsHeld + w.seats));
      notify(
        w.userId,
        NotificationType.trip,
        w.seats == 1 ? 'A seat opened up' : '${w.seats} seats opened up',
        '${e.title}, ${slot.startsAt.dayTime}. We’re holding ${w.seats == 1 ? 'it' : 'them'} for you until ${until.time}.',
        '/experience/${e.slug}/dates?slot=$slotId',
      );
    }
  }

  void join(String userId, String slotId, int seats) {
    if (seats < 1 || seats > CheckoutRequest.maxGuests) throw const AppFailure.validation('Choose between 1 and ${CheckoutRequest.maxGuests} seats.');
    final slot = db.slots.require(slotId);
    if (!slot.startsAt.isAfter(now) || slot.status == SlotStatus.cancelled) throw const AppFailure.conflict('This session is closed.');
    if (seats > slot.capacity) throw AppFailure.validation('This session only has ${slot.capacity} seats.');
    if (slot.capacity - slot.seatsBooked - slot.seatsHeld >= seats) throw const AppFailure.conflict('Seats just opened up. You can book them now.');
    final w = db.waitlist.firstWhere((w) => w.slotId == slotId && w.userId == userId);
    if (w != null && w.status == WaitlistStatus.offered) throw const AppFailure.conflict('We’re already holding seats for you. Book them now.');
    db.waitlist.put(
      w != null && w.status == WaitlistStatus.waiting
          ? w.copyWith(seats: seats)
          : Waitlist(id: w?.id ?? Ids.uuid(), slotId: slotId, userId: userId, seats: seats, createdAt: now),
    );
  }

  void leave(String userId, String slotId) {
    final w = db.waitlist.firstWhere((w) => w.slotId == slotId && w.userId == userId);
    if (w == null) return;
    if (w.status == WaitlistStatus.offered) _release(w);
    db.waitlist.put(w.copyWith(status: WaitlistStatus.left, offerExpiresAt: null));
    offer(slotId);
  }

  /// They are booking: their held seats move to the booking.
  void useOffer(String userId, String slotId) {
    final w = backend.waitlistOffer(userId, slotId);
    if (w != null) _release(w);
    final mine = db.waitlist.firstWhere((w) => w.slotId == slotId && w.userId == userId);
    if (mine != null) db.waitlist.put(mine.copyWith(status: WaitlistStatus.booked, offerExpiresAt: null));
  }
}
