import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin
      flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future init() async {
    const AndroidInitializationSettings
    androidInitializationSettings =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings
    initializationSettings =
        InitializationSettings(
      android:
          androidInitializationSettings,
    );

    await flutterLocalNotificationsPlugin
        .initialize(
      initializationSettings,
    );
  }

  static Future showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails
    androidNotificationDetails =
        AndroidNotificationDetails(
      'refillscent_channel',
      'RefillScent Notification',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails
    notificationDetails =
        NotificationDetails(
      android:
          androidNotificationDetails,
    );

    await flutterLocalNotificationsPlugin
        .show(
      DateTime.now()
          .millisecondsSinceEpoch
          .remainder(100000),
      title,
      body,
      notificationDetails,
    );
  }
}