import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:globilive/core/utils/share_preference_helper.dart';
import 'package:globilive/firebase_services/services/server_key.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseMessagingServices {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static final StreamController<Map<String, dynamic>> _incomingCallStream =
      StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get incomingCallStream =>
      _incomingCallStream.stream;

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

    await _localNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        final String? payload = details.payload;

        log("Notification pressed: actionId = ${details.actionId}");
        log("Payload = $payload");

        if (payload == null) return;

        final data = jsonDecode(payload);

        // ➤ DECLINE BUTTON
        if (details.actionId == 'reject') {
          log("Call rejected from notification");
          cancelCallNotification(data['callId']);
          return;
        }

        // ➤ ACCEPT BUTTON
        if (details.actionId == 'accept') {
          _incomingCallStream.add(data);
          log("Call accepted from notification");
          return;
        }
        log("Tapped on incoming call notification");
        _incomingCallStream.add(data);
      },
    );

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

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final data = message.data;
      log("Foreground message: $data");

      if (data['type'] == 'incoming_call') {
        _incomingCallStream.add(data);
        showIncomingCallNotification(
          callId: data['callId'],
          callerName: data['callerName'],
          callType: data['callType'],
          channelId: data['channelId'],
          callerId: data['callerId'],
          receiverId: data['receiverId'],
        );
      } else {
        _showLocalNotification(message);
      }
    });
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      final data = initialMessage.data;
      if (data['type'] == 'incoming_call') {
        _incomingCallStream.add(data);
      }
    }

    return isAllowed;
  }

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

      String url =
          "https://fcm.googleapis.com/v1/projects/global-4cf28/messages:send";

      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $serverKey',
      };

      Map<String, dynamic> message = {
        "message": {
          "token": fcmToken,
          "notification": {"title": title, "body": body},
          "data": data,
        },
      };

      log("Sending notification with payload: ${jsonEncode(message)}");

      final http.Response response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(message),
      );

      log("FCM Response: ${response.statusCode} - ${response.body}");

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

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      const androidDetails = AndroidNotificationDetails(
        'app_channel',
        'Globilive Notifications',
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
  /// SHOW INCOMING CALL NOTIFICATION
  static Future<void> showIncomingCallNotification({
    required String callId,
    required String callerName,
    required String callType,
    required String channelId,
    required String callerId,
    required String receiverId,
  }) async {
    try {
      final androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'incoming_call_channel',
        'Incoming Calls',
        channelDescription: 'Channel for incoming call notifications',
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.call,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('call_ringtone'),
        enableVibration: true,
        vibrationPattern: Int64List.fromList(const [0, 1000, 500, 1000]),
        autoCancel: true,
        colorized: true,
        color: Color(0xFF9C4BD4),
        timeoutAfter: 45000,
        actions: const [
          AndroidNotificationAction(
            'reject',
            'Decline',
            cancelNotification: true,
          ),
          AndroidNotificationAction('accept', 'Accept'),
        ],
      );

      final platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: 'default',
          categoryIdentifier: 'incomingCall',
        ),
      );

      await _localNotificationsPlugin.show(
        callId.hashCode,
        'Incoming ${callType == 'video' ? 'Video' : 'Audio'} Call',
        '$callerName is calling',
        platformChannelSpecifics,
        payload: jsonEncode({
          'callId': callId,
          'callerName': callerName,
          'callType': callType,
          'channelId': channelId,
          'callerId': callerId,
          'receiverId': receiverId,
          'type': 'incoming_call',
        }),
      );

      log("Full-screen call notification shown for $callId");
    } catch (e) {
      log("Error showing call notification: $e");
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

  static Future<void> cancelCallNotification(String callId) async {
    await _localNotificationsPlugin.cancel(callId.hashCode);
    log("Cancelled notification for call: $callId");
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
  /// SEND CALL NOTIFICATION
  static Future<void> sendCallNotification({
    required String receiverId,
    required String callId,
    required String callerName,
    required String callType,
    required String channelId,
    required String callerId,
    required String? callerImage,
  }) async {
    try {
      final doc = await _firestore
          .collection('globiliveUsers')
          .doc(receiverId)
          .get();
      if (!doc.exists) return;

      final userData = doc.data()!;
      final isNotificationOn = userData['isNotificationOn'] ?? true;
      final fcmToken = userData['userToken'];

      if (!isNotificationOn || fcmToken == null) {
        log("Notifications off or no FCM token for user $receiverId");
        return;
      }

      final serverKey = await ServerKey.getAccessToken();
      String url =
          "https://fcm.googleapis.com/v1/projects/global-4cf28/messages:send";

      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $serverKey',
      };

      Map<String, dynamic> message = {
        "message": {
          "token": fcmToken,

          "notification": {
            "title": "Incoming ${callType == 'video' ? 'Video' : 'Audio'} Call",
            "body": "$callerName is calling...",
          },
          "data": {
            "type": "incoming_call",
            "callId": callId,
            "callerName": callerName,
            "callType": callType,
            "channelId": channelId,
            "callerId": callerId,
            "receiverId": receiverId,
            "callerImage": callerImage ?? "",
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
          },

          "android": {
            "priority": "high",
            "notification": {
              "channel_id": "incoming_call_channel",
              "sound": "call_ringtone",
              "visibility": "public",
            },
          },
          "apns": {
            "payload": {
              "aps": {
                "sound": "default",
                "category": "incomingCall",
                "content-available": 1,
              },
            },
          },
        },
      };

      log("Sending call notification to $receiverId");
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(message),
      );

      log(
        "FCM Call Notification Response: ${response.statusCode} - ${response.body}",
      );
    } catch (e) {
      log("Error sending call notification: $e");
    }
  }

  static Future<void> toggleNotifications(String uid, bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    if (enable) {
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
      // Unsubscribe from FCM topics to stop receiving push notification
      await _messaging.unsubscribeFromTopic('allUsers');
      // You can also prevent
      // FirebaseMessaging.onMessage from showing notifications:
      FirebaseMessaging.onMessage.listen((message) async {
        // Do nothing if notifications are OFF
        bool isNotificationOn = prefs.getBool('isNotificationOn') ?? true;
        if (!isNotificationOn) return;
      });
    }
  }

  static void dispose() {
    _incomingCallStream.close();
  }
}
