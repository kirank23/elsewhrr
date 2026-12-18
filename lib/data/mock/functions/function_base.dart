import '../../../core/ids.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_backend.dart';
import '../mock_database.dart';

/// Base for mock "Edge Functions". Each subclass is named after the future
/// Supabase Edge Function and exposes one `call()`.
abstract class MockFunction {
  MockFunction(this.backend);

  final MockBackend backend;

  /// The Edge Function name, e.g. `quote-price`.
  String get name;

  MockDatabase get db => backend.db;
  DateTime get now => backend.now;

  /// Inserts a notification (the real backend would also push it).
  AppNotification notify(String userId, NotificationType type, String title, String body, String deepLink) {
    final n = AppNotification(id: Ids.uuid(), userId: userId, type: type, title: title, body: body, deepLink: deepLink, createdAt: now);
    db.notifications.put(n);
    return n;
  }

  /// A feature flag, off unless set.
  bool flag(String key) => db.featureFlags.get(key)?.enabled ?? false;

  void audit(String action, String targetType, String targetId, {Map<String, dynamic>? before, Map<String, dynamic>? after}) {
    db.adminAuditLog.put(
      AdminAuditLog(
        id: Ids.uuid(),
        adminId: backend.meId,
        action: action,
        targetType: targetType,
        targetId: targetId,
        before: before,
        after: after,
        createdAt: now,
      ),
    );
  }
}
