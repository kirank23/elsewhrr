import '../../core/result.dart';
import '../models/models.dart';

abstract interface class NotificationRepository {
  Stream<List<AppNotification>> watchAll();
  Stream<int> watchUnreadCount();
  Future<AppResult<void>> markRead(String id);
  Future<AppResult<void>> markAllRead();
}
