import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/result.dart';
import '../enums/enums.dart';
import '../models/models.dart';

/// Where the saved tickets are kept.
abstract class TicketVault {
  Future<String?> read();

  /// Null removes everything.
  Future<void> write(String? contents);
}

/// Memory only (tests and web).
class MemoryTicketVault implements TicketVault {
  String? contents;

  @override
  Future<String?> read() async => contents;

  @override
  Future<void> write(String? c) async => contents = c;
}

/// The phone's encrypted storage: a ticket's QR code lets someone in.
class SecureTicketVault implements TicketVault {
  const SecureTicketVault([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const String _key = 'elsewhrr_saved_tickets';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String? c) => c == null ? _storage.delete(key: _key) : _storage.write(key: _key, value: c);
}

/// Upcoming confirmed tickets kept on the phone, so they open with no signal
/// after a restart: the QR code, time, meeting point and host. They belong to
/// one person, and go when that person logs out.
class SavedTickets {
  SavedTickets(this._vault);

  final TicketVault _vault;

  /// Writes happen in the order asked, so nothing is saved after a log-out.
  Future<void> _last = Future<void>.value();
  String? _written;

  Future<void> _then(Future<void> Function() op) => _last = _last.then((_) => op()).catchError((Object _) {
    // Saving is a convenience: never let a full or locked store break the app.
    _written = null;
  });

  static bool _keep(BookingDetailVm t, DateTime now) =>
      t.booking.status == BookingStatus.confirmed && t.offer == null && t.slot.endsAt.isAfter(now);

  Future<void> save(String userId, List<BookingDetailVm> trips, DateTime now) => _then(() async {
    final raw = jsonEncode(<String, dynamic>{
      'user': userId,
      'tickets': <Map<String, dynamic>>[
        for (final t in trips)
          if (_keep(t, now)) _toJson(t, userId),
      ],
    });
    if (raw == _written) return;
    await _vault.write(raw);
    _written = raw;
  });

  Future<void> clear() => _then(() async {
    await _vault.write(null);
    _written = null;
  });

  /// What was saved for [userId]; nothing for anyone else.
  Future<List<BookingDetailVm>> of(String userId, DateTime now) async {
    try {
      await _last;
      final raw = await _vault.read();
      if (raw == null) return const <BookingDetailVm>[];
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['user'] != userId) return const <BookingDetailVm>[];
      return <BookingDetailVm>[
        for (final t in json['tickets'] as List<dynamic>) _fromJson(t as Map<String, dynamic>),
      ].where((t) => _keep(t, now)).toList();
    } on Object {
      // Written by another version of the app, or unreadable.
      return const <BookingDetailVm>[];
    }
  }

  static Map<String, dynamic> _toJson(BookingDetailVm t, String userId) => <String, dynamic>{
    'booking': t.booking.toJson(),
    'experience': t.experience.toJson(),
    'slot': t.slot.toJson(),
    'host': t.host.toJson(),
    // Never the host's own number or email: calls use a masked number.
    'host_profile': t.hostProfile.copyWith(phoneE164: null, email: null).toJson(),
    'cover': t.coverImage,
    // A friend's own code stays on the friend's phone.
    'guests': <Map<String, dynamic>>[
      for (final g in t.guests) (g.userId == userId || g.isOrganiser ? g : g.copyWith(qrToken: '')).toJson(),
    ],
    'shares': <Map<String, dynamic>>[for (final s in t.shares) s.toJson()],
    'payments': <Map<String, dynamic>>[for (final p in t.payments) p.toJson()],
    'refunds': <Map<String, dynamic>>[for (final r in t.refunds) r.toJson()],
    'promo': t.promoCode,
  };

  static BookingDetailVm _fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) of) => <T>[
      for (final x in j[key] as List<dynamic>) of(x as Map<String, dynamic>),
    ];
    Map<String, dynamic> one(String key) => j[key] as Map<String, dynamic>;
    return BookingDetailVm(
      booking: Booking.fromJson(one('booking')),
      experience: Experience.fromJson(one('experience')),
      slot: Slot.fromJson(one('slot')),
      host: Host.fromJson(one('host')),
      hostProfile: Profile.fromJson(one('host_profile')),
      coverImage: j['cover'] as String,
      guests: list('guests', BookingGuest.fromJson),
      shares: list('shares', PaymentShare.fromJson),
      payments: list('payments', Payment.fromJson),
      refunds: list('refunds', Refund.fromJson),
      promoCode: j['promo'] as String?,
    );
  }
}

/// [live], with [saved] standing in while there's no signal: when [live] fails
/// as offline, or has said nothing after [wait] and the phone [isOffline].
/// Live data always replaces saved data. No saved copy: the failure shows.
Stream<T> orSaved<T extends Object?>(
  Stream<T> live, {
  required Future<T?> Function() saved,
  required bool Function() isOffline,
  Duration wait = const Duration(seconds: 2),
}) {
  late final StreamController<T> out;
  StreamSubscription<T>? sub;
  Timer? timer;
  var answered = false;

  Future<void> useSaved([Object? error, StackTrace? stack]) async {
    final s = answered ? null : await saved();
    if (out.isClosed) return;
    if (s != null && !answered) out.add(s);
    if (error != null) out.addError(error, stack);
  }

  out = StreamController<T>(
    onListen: () {
      timer = Timer(wait, () {
        if (!answered && isOffline()) unawaited(useSaved());
      });
      sub = live.listen(
        (v) {
          answered = true;
          timer?.cancel();
          out.add(v);
        },
        onError: (Object e, StackTrace st) {
          timer?.cancel();
          if (e is AppFailure && e.isOffline) {
            unawaited(useSaved(e, st));
          } else {
            out.addError(e, st);
          }
        },
      );
    },
    onCancel: () async {
      timer?.cancel();
      await sub?.cancel();
      unawaited(out.close());
    },
  );
  return out.stream;
}
