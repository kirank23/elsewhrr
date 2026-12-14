import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../repositories/auth_repository.dart';

/// Persists the mock session in secure storage (as the real app will store
/// the Supabase session). Falls back to memory where unavailable (tests).
class SessionStore {
  SessionStore({FlutterSecureStorage? storage, this.useSecureStorage = true}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final bool useSecureStorage;
  String? _memory;
  static const String _key = 'wanderture_mock_session';

  Future<AppSession?> read() async {
    String? raw;
    if (useSecureStorage) {
      try {
        raw = await _storage.read(key: _key);
      } on Object {
        raw = _memory;
      }
    } else {
      raw = _memory;
    }
    if (raw == null) return null;
    try {
      return AppSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> write(AppSession? session) async {
    final raw = session == null ? null : jsonEncode(session.toJson());
    _memory = raw;
    if (!useSecureStorage) return;
    try {
      if (raw == null) {
        await _storage.delete(key: _key);
      } else {
        await _storage.write(key: _key, value: raw);
      }
    } on Object {
      // Memory fallback already set.
    }
  }
}
