import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// ── Top-level background handler (must be outside class) ────────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] Background message: ${message.messageId}');
  // Background messages with a 'notification' payload are already shown by
  // the OS automatically on Android. No action needed here.
}

// ── Android notification channel ────────────────────────────────────────────
const AndroidNotificationChannel _bookingChannel = AndroidNotificationChannel(
  'scout_bookings',           // id
  'Booking Notifications',    // name
  description: 'Alerts when a new viewing is booked.',
  importance: Importance.max,
  playSound: true,
);

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // ── initialize ─────────────────────────────────────────────────────────────
  Future<void> initialize() async {
    // 1. Request OS permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

    // 2. Set foreground notification presentation options (iOS)
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // 3. Initialise flutter_local_notifications
    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );

    // 4. Create Android notification channel (required for Android 8+)
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_bookingChannel);

    // 5. Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 6. Handle foreground messages — show a local notification banner
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('[FCM] Foreground message: ${message.data}');
      _showLocalNotification(message);
    });
  }

  // ── Show a local notification banner in the foreground ────────────────────
  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title ?? 'Scout',
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _bookingChannel.id,
          _bookingChannel.name,
          channelDescription: _bookingChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['bookingId'],
    );
  }

  // ── FCM Token management ──────────────────────────────────────────────────
  Future<String?> getToken() async => _messaging.getToken();

  Future<void> saveTokenToDatabase(String token) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .update({'fcmToken': token});
    debugPrint('[FCM] Token saved for user $userId');
  }

  Future<void> setupToken() async {
    final token = await getToken();
    if (token != null) await saveTokenToDatabase(token);
    _messaging.onTokenRefresh.listen(saveTokenToDatabase);
  }
}
