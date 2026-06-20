import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/notification_model.dart';
import '../../domain/notification_repository.dart';

final notificationsProvider = AsyncNotifierProvider<NotificationsNotifier,
    List<NotificationModel>>(NotificationsNotifier.new);

class NotificationsNotifier extends AsyncNotifier<List<NotificationModel>> {
  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  @override
  Future<List<NotificationModel>> build() => _fetch();

  Future<List<NotificationModel>> _fetch() async {
    final Result<List<NotificationModel>> result =
        await _repo.getNotifications();
    return result.when(
      success: (List<NotificationModel> n) => n,
      failure: (Failure f) => throw f,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<NotificationModel>>();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> markAsRead(String id) async {
    await _repo.markAsRead(id);
    await refresh();
  }

  Future<void> markAllRead() async {
    await _repo.markAllRead();
    await refresh();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    await refresh();
  }
}

/// Count of unread notifications (used by badges).
final unreadCountProvider = Provider<int>((ref) {
  final AsyncValue<List<NotificationModel>> async =
      ref.watch(notificationsProvider);
  return async.maybeWhen(
    data: (List<NotificationModel> items) =>
        items.where((NotificationModel n) => !n.isRead).length,
    orElse: () => 0,
  );
});
