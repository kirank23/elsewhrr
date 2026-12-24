import 'dart:async';

import '../../../core/result.dart';
import '../functions/mock_functions.dart';
import '../mock_backend.dart';
import '../mock_database.dart';

/// Shared plumbing for mock repositories.
abstract class MockRepo {
  MockRepo(this.backend, this.fns);

  final MockBackend backend;
  final MockFunctions fns;

  MockDatabase get db => backend.db;
  DateTime get now => backend.now;
  String get me => backend.meId;

  Future<AppResult<T>> run<T>(FutureOr<T> Function() body, {bool latency = true}) => backend.run<T>(body, latency: latency);

  /// Runs [body] inside a DB transaction with latency and faults.
  Future<AppResult<T>> tx<T>(FutureOr<T> Function() body) => backend.run<T>(() => db.transaction<T>(body));

  Stream<T> watch<T>(Set<String> tables, T Function() compute) => backend.watch<T>(tables, compute);
}
