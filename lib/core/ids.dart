import 'dart:math';

import 'package:uuid/uuid.dart';

/// ID helpers. Seed data uses deterministic v5 UUIDs so ids (and deep links)
/// stay stable across re-seeds; runtime rows use random v4 UUIDs.
abstract final class Ids {
  static const Uuid _uuid = Uuid();
  static final Random _random = Random.secure();
  static const String _namespace = '6ba7b811-9dad-11d1-80b4-00c04fd430c8'; // URL namespace

  /// Random UUID v4.
  static String uuid() => _uuid.v4();

  /// Stable UUID v5 for a seed name, e.g. `Ids.seed('experience:koli-walk')`.
  static String seed(String name) => _uuid.v5(_namespace, 'wanderture:$name');

  static const String _codeAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  /// Human booking code, e.g. `WT-7K2P9`.
  static String bookingCode([Random? random]) => 'WT-${_chars(5, random)}';

  /// Opaque token for QR tickets and pay links.
  static String token([int length = 20, Random? random]) {
    const alphabet = 'abcdefghijkmnopqrstuvwxyz23456789';
    final r = random ?? _random;
    return List.generate(length, (_) => alphabet[r.nextInt(alphabet.length)]).join();
  }

  /// Gateway-style ids: `order_mock_…`, `pay_mock_…`, `rfnd_mock_…`, `tok_mock_…`.
  static String gateway(String prefix) => '${prefix}_mock_${token(14)}';

  static String _chars(int n, [Random? random]) {
    final r = random ?? _random;
    return List.generate(n, (_) => _codeAlphabet[r.nextInt(_codeAlphabet.length)]).join();
  }
}
