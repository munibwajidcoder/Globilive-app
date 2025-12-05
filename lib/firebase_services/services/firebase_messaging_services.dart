import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:globilive/core/utils/share_preference_helper.dart';
import 'package:globilive/firebase_services/services/server_key.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class FirebaseMessagingServices {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// ---------------------------------------------------------
  /// INITIALIZE NOTIFICATIONS
  static Future<bool> init(String uid) async {
    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    final iosSettings = DarwinInitializationSettings();
    final initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _localNotificationsPlugin.initialize(initSettings);

    // Request permission
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    bool isAllowed =
        settings.authorizationStatus == AuthorizationStatus.authorized;

    // Save permission status in Firestore
    await _firestore.collection('globiliveUsers').doc(uid).update({
      'isNotificationOn': isAllowed,
    });

    await SharePreferenceHelper.setNotificationsEnabled(isAllowed);
    await updateUserToken(uid);
    listenTokenRefresh(uid);
    FirebaseMessaging.onMessage.listen((message) {
      _showLocalNotification(message);
    });

    return isAllowed;
  }

  /// ---------------------------------------------------------
  /// SHOW LOCAL NOTIFICATION
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      const androidDetails = AndroidNotificationDetails(
        'chatapp_channel',
        'ChatApp Notifications',
        importance: Importance.max,
        priority: Priority.high,
      );
      const platformDetails = NotificationDetails(android: androidDetails);

      await _localNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        platformDetails,
      );
    }
  }

  /// ---------------------------------------------------------
  /// GET DEVICE TOKEN
  static Future<String?> getDeviceToken() async {
    try {
      String? token = await _messaging.getToken();
      log("📲 Device Token: $token");
      return token;
    } catch (e) {
      log("🔥 getDeviceToken Error: $e");
      return null;
    }
  }

  /// ---------------------------------------------------------
  /// UPDATE USER TOKEN IN FIRESTORE
  static Future<void> updateUserToken(String uid) async {
    try {
      String? token = await getDeviceToken();
      if (token == null) return;

      await _firestore.collection('globiliveUsers').doc(uid).update({
        'userToken': token,
      });

      log("✅ Token Updated in Firestore");
    } catch (e) {
      log("🔥 updateUserToken Error: $e");
    }
  }

  /// ---------------------------------------------------------
  /// LISTEN TOKEN REFRESH
  static void listenTokenRefresh(String uid) {
    _messaging.onTokenRefresh.listen((newToken) async {
      log("🔄 Token Refreshed: $newToken");

      await _firestore.collection('globiliveUsers').doc(uid).update({
        'userToken': newToken,
      });
    });
  }

  /// ---------------------------------------------------------
  /// TOGGLE NOTIFICATIONS (Settings)
  static Future<void> toggleNotifications(String uid, bool enable) async {
    final prefs = await SharedPreferences.getInstance();

    if (enable) {
      // Check system notification permission
      var status = await Permission.notification.status;

      if (status.isDenied || status.isPermanentlyDenied) {
        // Open app settings so user can enable notifications
        openAppSettings();

        // Keep in-app notifications OFF
        await prefs.setBool('isNotificationOn', false);
        await _firestore.collection('globiliveUsers').doc(uid).update({
          'isNotificationOn': false,
        });
        return;
      }

      // Request permission (for first-time users)
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      bool isAllowed =
          settings.authorizationStatus == AuthorizationStatus.authorized;

      await prefs.setBool('isNotificationOn', isAllowed);
      await _firestore.collection('globiliveUsers').doc(uid).update({
        'isNotificationOn': isAllowed,
      });
    } else {
      // Turn off notifications in-app
      await prefs.setBool('isNotificationOn', false);
      await _firestore.collection('globiliveUsers').doc(uid).update({
        'isNotificationOn': false,
      });

      // Cancel all scheduled local notifications
      await _localNotificationsPlugin.cancelAll();

      // Unsubscribe from FCM topics to stop receiving push notifications
      await _messaging.unsubscribeFromTopic('allUsers');

      // You can also prevent FirebaseMessaging.onMessage from showing notifications:
      FirebaseMessaging.onMessage.listen((message) async {
        // Do nothing if notifications are OFF
        bool isNotificationOn = prefs.getBool('isNotificationOn') ?? true;
        if (!isNotificationOn) return;
      });
    }
  }

  /// ---------------------------------------------------------
  /// SEND PUSH NOTIFICATION MANUALLY
  static Future<void> sendPushNotificationToUser({
    required String uid,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final doc = await _firestore.collection('globiliveUsers').doc(uid).get();

      if (!doc.exists) return;

      final userData = doc.data()!;
      final isNotificationOn = userData['isNotificationOn'] ?? true;
      final fcmToken = userData['userToken'];

      if (!isNotificationOn) return;

      if (fcmToken == null) {
        log("FCM Token not found for user $uid");
        return;
      }
      final serverKey = await ServerKey.getAccessToken();

      final url = Uri.parse('https://fcm.googleapis.com/fcm/send');

      final payload = {
        'to': fcmToken,
        'notification': {'title': title, 'body': body},
        'data': data ?? {},
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $serverKey',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        log("Notification sent to $uid successfully!");
      } else {
        log("Failed to send notification. Status: ${response.statusCode}");
        log("Response: ${response.body}");
      }
    } catch (e) {
      log("Error sending notification: $e");
    }
  }
}
