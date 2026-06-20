import '../../../core/utils/result.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/notification_model.dart';
import '../domain/notification_repository.dart';

/// Mock implementation of [NotificationRepository].
class MockNotificationRepository implements NotificationRepository {
  static const Duration _latency = Duration(milliseconds: 500);

  List<NotificationModel> _items = MockData.notifications();

  @override
  Future<Result<List<NotificationModel>>> getNotifications() async =>
      Future<Result<List<NotificationModel>>>.delayed(
        _latency,
        () => Success<List<NotificationModel>>(
            List<NotificationModel>.unmodifiable(_items)),
      );

  @override
  Future<Result<void>> markAsRead(String id) async {
    _items = _items
        .map((NotificationModel n) =>
            n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> markAllRead() async {
    _items =
        _items.map((NotificationModel n) => n.copyWith(isRead: true)).toList();
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> clearAll() async {
    _items = <NotificationModel>[];
    return const Success<void>(null);
  }
}
