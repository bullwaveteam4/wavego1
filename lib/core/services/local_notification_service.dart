import 'dart:async';

import '../utils/app_logger.dart';

/// A lightweight local notification abstraction.
///
/// In this mock build it broadcasts in-app notifications through a [Stream]
/// (consumed by the notifications feature). The interface mirrors what a real
/// `flutter_local_notifications` integration would expose, so swapping in the
/// platform plugin later is a drop-in change.
class LocalNotificationService {
  final StreamController<AppNotificationPayload> _controller =
      StreamController<AppNotificationPayload>.broadcast();

  Stream<AppNotificationPayload> get stream => _controller.stream;

  Future<void> init() async {
    AppLogger.d('LocalNotificationService initialised (mock).');
  }

  Future<void> show({
    required String title,
    required String body,
    String channel = 'general',
    Map<String, dynamic>? data,
  }) async {
    _controller.add(
      AppNotificationPayload(
        title: title,
        body: body,
        channel: channel,
        data: data ?? <String, dynamic>{},
        receivedAt: DateTime.now(),
      ),
    );
  }

  void dispose() => _controller.close();
}

class AppNotificationPayload {
  const AppNotificationPayload({
    required this.title,
    required this.body,
    required this.channel,
    required this.data,
    required this.receivedAt,
  });

  final String title;
  final String body;
  final String channel;
  final Map<String, dynamic> data;
  final DateTime receivedAt;
}
