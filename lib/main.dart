import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'app/app.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel highImportanceChannel =
    AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  debugPrint("==== BG MESSAGE RECEIVED ====");
  debugPrint("BG messageId: ${message.messageId}");
  debugPrint("BG title: ${message.notification?.title}");
  debugPrint("BG body: ${message.notification?.body}");
  debugPrint("BG data: ${message.data}");
}

Future<void> setupFlutterNotifications() async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosSettings = DarwinInitializationSettings();

  const initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(
    settings: initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      debugPrint("==== LOCAL NOTIFICATION CLICKED ====");
      debugPrint("Payload: ${response.payload}");
    },
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(highImportanceChannel);
}

Future<void> showLocalNotification(RemoteMessage message) async {
  final notification = message.notification;
  if (notification == null) return;

  await flutterLocalNotificationsPlugin.show(
    id: notification.hashCode,
    title: notification.title,
    body: notification.body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        highImportanceChannel.id,
        highImportanceChannel.name,
        channelDescription: highImportanceChannel.description,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(),
    ),
    payload: jsonEncode(message.data),
  );
}

Future<void> initFCM() async {
  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  final NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
    provisional: false,
  );

  debugPrint("==== FCM PERMISSION STATUS ====");
  debugPrint("Authorization: ${settings.authorizationStatus}");

  await messaging.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  if (Platform.isIOS) {
    String? apnsToken;
    int retry = 0;

    while (apnsToken == null && retry < 10) {
      await Future.delayed(const Duration(seconds: 1));
      apnsToken = await messaging.getAPNSToken();
      debugPrint("APNS Token attempt ${retry + 1}: ${apnsToken ?? 'null'}");
      retry++;
    }

    if (apnsToken == null) {
      debugPrint(
        "APNS token not available yet. Skipping FCM token fetch for now.",
      );
    } else {
      final String? token = await messaging.getToken();
      debugPrint("==== FCM TOKEN ====");
      debugPrint(token ?? "FCM token is null");
    }
  } else {
    final String? token = await messaging.getToken();
    debugPrint("==== FCM TOKEN ====");
    debugPrint(token ?? "FCM token is null");
  }

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    debugPrint("==== FCM TOKEN REFRESHED ====");
    debugPrint(newToken);
  });

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    debugPrint("==== FOREGROUND MESSAGE RECEIVED ====");
    debugPrint("messageId: ${message.messageId}");
    debugPrint("title: ${message.notification?.title}");
    debugPrint("body: ${message.notification?.body}");
    debugPrint("data: ${message.data}");

    await showLocalNotification(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint("==== NOTIFICATION OPENED FROM BACKGROUND ====");
    debugPrint("messageId: ${message.messageId}");
    debugPrint("title: ${message.notification?.title}");
    debugPrint("body: ${message.notification?.body}");
    debugPrint("data: ${message.data}");
  });

  final RemoteMessage? initialMessage = await messaging.getInitialMessage();
  if (initialMessage != null) {
    debugPrint("==== APP OPENED FROM TERMINATED STATE ====");
    debugPrint("messageId: ${initialMessage.messageId}");
    debugPrint("title: ${initialMessage.notification?.title}");
    debugPrint("body: ${initialMessage.notification?.body}");
    debugPrint("data: ${initialMessage.data}");
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = _DevHttpOverrides();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await setupFlutterNotifications();
  await initFCM();

  runApp(const PrideOneApp());
}

class _DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return client;
  }
}
