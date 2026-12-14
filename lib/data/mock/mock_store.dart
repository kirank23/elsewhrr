import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Where the mock DB JSON lives.
abstract class MockStore {
  Future<String?> read();
  Future<void> write(String contents);
  Future<void> clear();
}

/// `<app documents>/wanderture_mock_db.json`.
class FileMockStore implements MockStore {
  FileMockStore({this.fileName = 'wanderture_mock_db.json'});

  final String fileName;
  File? _file;

  Future<File> _resolve() async {
    if (_file != null) return _file!;
    final dir = await getApplicationDocumentsDirectory();
    return _file = File('${dir.path}/$fileName');
  }

  @override
  Future<String?> read() async {
    final f = await _resolve();
    if (!f.existsSync()) return null;
    return f.readAsString();
  }

  @override
  Future<void> write(String contents) async {
    final f = await _resolve();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(contents, flush: true);
    await tmp.rename(f.path);
  }

  @override
  Future<void> clear() async {
    final f = await _resolve();
    if (f.existsSync()) await f.delete();
  }
}

/// In-memory store (web and tests).
class MemoryMockStore implements MockStore {
  String? contents;

  @override
  Future<String?> read() async => contents;

  @override
  Future<void> write(String c) async => contents = c;

  @override
  Future<void> clear() async => contents = null;
}

MockStore defaultMockStore() => kIsWeb ? MemoryMockStore() : FileMockStore();
