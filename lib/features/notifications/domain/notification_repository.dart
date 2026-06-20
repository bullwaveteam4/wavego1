import '../../../core/utils/result.dart';
import '../../../shared/models/notification_model.dart';

/// Contract for the notification center.
abstract interface class NotificationRepository {
  Future<Result<List<NotificationModel>>> getNotifications();

  Future<Result<void>> markAsRead(String id);

  Future<Result<void>> markAllRead();

  Future<Result<void>> clearAll();
}
