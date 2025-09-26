import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import '../core/api_client.dart';

// Global navigator key for navigation from notifications
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'reserv_channel', // id
    'Reservations', // title
    description: 'Reservation notifications',
    importance: Importance.high,
  );

  Future<void> init() async {
    // 🔹 Firebase init (important if called before main app starts)
    await Firebase.initializeApp();

    // 🔹 Ask permissions (iOS & Android 13+)
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    // 🔹 Initialize local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
    );

    // 🔹 Create Android channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // 🔹 Foreground messages → display local notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });

    // 🔹 Background/terminated messages tapped → handle navigation
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageTap(message.data);
    });

    // 🔹 If app launched from terminated state via notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageTap(initialMessage.data);
    }

    // 🔹 Set background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  // 🔹 Local notification display
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'] ?? '';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    final data = message.data;

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
    );
    final iosDetails = DarwinNotificationDetails();
    final platformDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: data.isNotEmpty ? jsonEncode(data) : null,
    );
  }

  // 🔹 Handle notification taps
  void _handleMessageTap(Map<String, dynamic>? data) {
    if (data == null) return;

    final reservationId = data['reservationId'];
    if (reservationId != null) {
      // Delay navigation if navigator isn't ready
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamed(
          '/reservationsList',
          arguments: reservationId,
        );
      });
    }

    debugPrint('Notification tapped — data: $data');
  }

  // 🔹 Handle tap on local notification
  void _onDidReceiveNotificationResponse(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!);
      _handleMessageTap(data);
    }
  }

  // 🔹 Get FCM device token
  Future<String?> getDeviceToken() async => _messaging.getToken();

  // 🔹 Send token to backend
  Future<void> sendTokenToServer({
    required String backendAccessToken,
    required String baseUrl,
  }) async {
    final token = await getDeviceToken();
    if (token == null) return;

    final client = ApiClient(baseUrl: baseUrl);
    try {
      await client.patch(
        '/auth/save-fcm-token',
        headers: {
          'Authorization': 'Bearer $backendAccessToken',
          'Content-Type': 'application/json',
        },
        body: {'token': token},
      );
      debugPrint('FCM token sent to server ✅');
    } catch (e) {
      debugPrint('❌ Failed to send FCM token: $e');
    }
  }
  Future<void> showNotification({
  required String title,
  required String body,
  Map<String, dynamic>? data,
}) async {
  final androidDetails = AndroidNotificationDetails(
    _channel.id,
    _channel.name,
    channelDescription: _channel.description,
    importance: Importance.max,
    priority: Priority.high,
  );
  final iosDetails = DarwinNotificationDetails();
  final platformDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

  await _localNotifications.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title,
    body,
    platformDetails,
    payload: data != null ? jsonEncode(data) : null,
  );
}
}

// 🔹 Background handler (top-level)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  // Show local notification for background/terminated messages
  final notificationService = NotificationService();
  await notificationService._showLocalNotification(message);

  debugPrint('Background FCM message received: ${message.data}');
  
}
