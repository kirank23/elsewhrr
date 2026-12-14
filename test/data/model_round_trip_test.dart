import 'dart:convert';

import 'package:experiences/data/mock/mock_database.dart';
import 'package:experiences/data/mock/mock_store.dart';
import 'package:experiences/data/mock/table_registry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

/// Every model must survive the JSON shape Supabase returns (snake_case,
/// ISO-8601), using real seeded rows.
void main() {
  late MockDatabase db;

  setUpAll(() async {
    final (b, _, _) = await testBackend();
    db = b.db;
  });

  for (final spec in allTableSpecs) {
    test('${spec.name} round-trips through JSON', () {
      final rows = db.table<dynamic>(spec.name).all;
      expect(spec.name, isNotEmpty);
      for (final row in rows) {
        final json = spec.encode(row);
        final wire = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
        final back = spec.fromJson(wire);
        expect(spec.encode(back), equals(json), reason: '${spec.name} ${spec.key(row)}');
        expect(spec.key(back), spec.key(row));
        for (final k in wire.keys) {
          expect(k, matches(RegExp(r'^[a-z0-9_]+$')), reason: '${spec.name}.$k must be snake_case');
        }
      }
    });
  }

  test('whole database round-trips through persistence JSON', () async {
    final store = MemoryMockStore()..contents = jsonEncode(db.toJson());
    final copy = MockDatabase(store: store);
    expect(await copy.load(), isTrue);
    expect(jsonEncode(copy.toJson()['tables']), jsonEncode(db.toJson()['tables']));
  });
}
