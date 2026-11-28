import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    // 1. Request permission (especially needed for iOS and Web)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // 2. Retrieve FCM Token
      // For Web, provide your VAPID key from Firebase Console -> Project Settings -> Cloud Messaging -> Web Push certificates
      String? token = await _fcm.getToken(
        // vapidKey: "YOUR_PUBLIC_VAPID_KEY_FOR_WEB",
      );

      debugPrint("FCM Token: $token");

      // 3. Send this token to your FastAPI backend to associate with this user
      if (token != null) {
        await _sendTokenToBackend(token);
      }

      // 4. Listen for token refreshes
      _fcm.onTokenRefresh.listen(_sendTokenToBackend);

      // 5. Foreground notification handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Got message in foreground: ${message.notification?.title}');
      });
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    // Call your FastAPI endpoint: POST /api/v1/notifications/register-token
  }
}