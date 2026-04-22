import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationServices {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    await _messaging.requestPermission();
    String? token = await _messaging.getToken();

    if (kDebugMode) {
      print("🔑 FCM Token: $token");
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await notificationsPlugin.initialize(settings: settings);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showNotification(message);
      }
    });
  }

  static AndroidNotificationDetails androidDetails =
      const AndroidNotificationDetails(
        'todo_channel',
        'Todo Notifications',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );

  // 🔹 Show local notification
  static Future<void> showNotification(RemoteMessage message) async {
    if (message.notification == null && message.data["title"] == null) {
      return;
    }

    try {
      if (Platform.isAndroid) {
        var platform = NotificationDetails(android: androidDetails);
        await notificationsPlugin.show(
          id: 1,
          title: message.notification?.title ?? message.data["title"],
          body: message.notification?.body ?? message.data["body"],
          notificationDetails: platform,
        );
      }
    } catch (error) {
      if (kDebugMode) {
        print("Notification Show Error: $error");
      }
    }
  }

  static Future<void> showMyNameNotification() async {
    const AndroidNotificationDetails specificAndroidDetails =
        AndroidNotificationDetails(
          'yassa_channel',
          'Yassa Notifications',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: specificAndroidDetails,
    );

    await notificationsPlugin.show(
      id: 100,
      title: 'Hello!',
      body: 'Welcome Yassa Andria',
      notificationDetails: platformDetails,
    );
  }
}
