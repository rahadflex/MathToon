import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  Future<void> initialize() async {
    const settings = InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'));
    await _plugin.initialize(settings);
  }
  Future<void> show(String title, String message) async {
    const details = NotificationDetails(android: AndroidNotificationDetails(
      'mathtoon_status', 'MathToon status', channelDescription: 'Video and upload updates',
      importance: Importance.defaultImportance, priority: Priority.defaultPriority));
    await _plugin.show(DateTime.now().millisecondsSinceEpoch ~/ 1000, title, message, details);
  }
}
