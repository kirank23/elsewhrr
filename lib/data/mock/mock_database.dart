import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'mock_store.dart';
import 'table_registry.dart';
import 'table_spec.dart';

export 'table_registry.dart' show MockTables, Tables;

/// In-memory tables keyed by primary key (composite keys joined with `|`),
/// persisted as JSON, with transactions and per-table change streams.
class MockDatabase {
  MockDatabase({MockStore? store, this.saveDebounce = const Duration(milliseconds: 400)})
      : store = store ?? MemoryMockStore() {
    for (final spec in allTableSpecs) {
      _specs[spec.name] = spec;
      _data[spec.name] = <String, Object?>{};
    }
  }

  /// Bump when the schema or seed shape changes; old files are re-seeded.
  static const int schemaVersion = 1;

  final MockStore store;
  final Duration saveDebounce;
  final Map<String, TableSpec<dynamic>> _specs = <String, TableSpec<dynamic>>{};
  final Map<String, Map<String, Object?>> _data = <String, Map<String, Object?>>{};
  final StreamController<Set<String>> _changes = StreamController<Set<String>>.broadcast(sync: false);

  /// Small persisted key/value area for demo state (clock offset, faults…).
  final Map<String, dynamic> meta = <String, dynamic>{};

  Set<String>? _txTouched;
  Timer? _saveTimer;
  bool _disposed = false;

  Iterable<String> get tableNames => _specs.keys;

  MockTable<M> table<M>(String name) {
    assert(_specs.containsKey(name), 'Unknown table $name');
    return MockTable<M>._(this, name);
  }

  /// Emits the set of table names changed by each committed write.
  Stream<Set<String>> get changes => _changes.stream;

  /// Emits whenever any of [tables] changes.
  Stream<void> changesOf(Set<String> tables) => changes.where((c) => c.any(tables.contains));

  // ---------------------------------------------------------------- writes

  void _touch(String name) {
    if (_txTouched != null) {
      _txTouched!.add(name);
    } else {
      _emit(<String>{name});
    }
  }

  void _emit(Set<String> names) {
    if (names.isEmpty || _disposed) return;
    _changes.add(names);
    _scheduleSave();
  }

  /// Runs [fn] atomically: if it throws, every table is restored and nothing
  /// is emitted. Nested calls join the outer transaction.
  Future<R> transaction<R>(FutureOr<R> Function() fn) async {
    if (_txTouched != null) return await fn();
    final snapshot = <String, Map<String, Object?>>{
      for (final e in _data.entries) e.key: Map<String, Object?>.of(e.value),
    };
    final metaSnapshot = Map<String, dynamic>.of(meta);
    _txTouched = <String>{};
    try {
      final result = await fn();
      final touched = _txTouched!;
      _txTouched = null;
      _emit(touched);
      return result;
    } catch (_) {
      _data
        ..clear()
        ..addAll(snapshot);
      meta
        ..clear()
        ..addAll(metaSnapshot);
      _txTouched = null;
      rethrow;
    }
  }

  // ----------------------------------------------------------- persistence

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(saveDebounce, () => unawaited(save()));
  }

  void markMetaChanged() => _scheduleSave();

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schemaVersion': schemaVersion,
        'meta': meta,
        'tables': <String, dynamic>{
          for (final e in _data.entries)
            e.key: <dynamic>[for (final row in e.value.values) _specs[e.key]!.encode(row)],
        },
      };

  Future<void> save() async {
    if (_disposed) return;
    try {
      await store.write(jsonEncode(toJson()));
    } on Object catch (e) {
      debugPrint('MockDatabase: save failed: $e');
    }
  }

  /// Loads from the store. Returns false (and leaves tables empty) when there
  /// is no file, the version differs, or the file is unreadable.
  Future<bool> load() async {
    try {
      final raw = await store.read();
      if (raw == null) return false;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['schemaVersion'] != schemaVersion) return false;
      final tables = json['tables'] as Map<String, dynamic>;
      clearAll(emit: false);
      for (final spec in allTableSpecs) {
        final rows = (tables[spec.name] as List<dynamic>?) ?? const <dynamic>[];
        final map = _data[spec.name]!;
        for (final r in rows) {
          final row = spec.fromJson(r as Map<String, dynamic>);
          map[spec.key(row)] = row;
        }
      }
      meta
        ..clear()
        ..addAll((json['meta'] as Map<String, dynamic>?) ?? const <String, dynamic>{});
      return true;
    } on Object catch (e) {
      debugPrint('MockDatabase: load failed, will re-seed: $e');
      clearAll(emit: false);
      return false;
    }
  }

  void clearAll({bool emit = true}) {
    for (final m in _data.values) {
      m.clear();
    }
    meta.clear();
    if (emit) _emit(_specs.keys.toSet());
  }

  /// Emits a change for non-table topics too (e.g. `session`, `clock`).
  void notify(Set<String> names) {
    if (names.isEmpty || _disposed) return;
    _changes.add(names);
  }

  /// Emits a change for every table (after a re-seed).
  void notifyAll() => _emit(_specs.keys.toSet());

  Future<void> flush() async {
    _saveTimer?.cancel();
    await save();
  }

  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    unawaited(_changes.close());
  }

  int get totalRows => _data.values.fold(0, (a, m) => a + m.length);
}

/// Typed view over one table.
class MockTable<M> {
  MockTable._(this._db, this.name);

  final MockDatabase _db;
  final String name;

  Map<String, Object?> get _rows => _db._data[name]!;
  TableSpec<dynamic> get _spec => _db._specs[name]!;

  List<M> get all => _rows.values.cast<M>().toList(growable: false);
  int get count => _rows.length;
  bool get isEmpty => _rows.isEmpty;

  M? get(String pk) => _rows[pk] as M?;

  M require(String pk) {
    final row = get(pk);
    if (row == null) throw StateError('$name row $pk not found');
    return row;
  }

  bool contains(String pk) => _rows.containsKey(pk);

  List<M> where(bool Function(M row) test) => _rows.values.cast<M>().where(test).toList(growable: false);

  M? firstWhere(bool Function(M row) test) {
    for (final r in _rows.values) {
      if (test(r as M)) return r;
    }
    return null;
  }

  /// Insert or replace.
  M put(M row) {
    _rows[_spec.key(row)] = row;
    _db._touch(name);
    return row;
  }

  void putAll(Iterable<M> rows) {
    for (final r in rows) {
      _rows[_spec.key(r)] = r;
    }
    _db._touch(name);
  }

  /// Applies [update] to an existing row; returns the new row.
  M update(String pk, M Function(M row) update) => put(update(require(pk)));

  void remove(String pk) {
    if (_rows.remove(pk) != null) _db._touch(name);
  }

  int removeWhere(bool Function(M row) test) {
    final keys = <String>[
      for (final e in _rows.entries)
        if (test(e.value as M)) e.key,
    ];
    for (final k in keys) {
      _rows.remove(k);
    }
    if (keys.isNotEmpty) _db._touch(name);
    return keys.length;
  }
}
