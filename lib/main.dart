import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:globilive/app.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:media_kit/media_kit.dart';
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log('Handling a background message: ${message.messageId}');
  final data = message.data;
  if (data['type'] == 'incoming_call') {
    log('Background incoming call received: ${data['callId']}');
    await FirebaseMessagingServices.showIncomingCallNotification(
      callId: data['callId'] ?? '',
      callerName: data['callerName'] ?? '',
      callType: data['callType'] ?? 'video',
      channelId: data['channelId'] ?? '',
      callerId: data['callerId'] ?? '',
      receiverId: data['receiverId'] ?? '',
    );
  }  
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  MediaKit.ensureInitialized();
  UserManager().initialize();
  await dotenv.load(fileName: "agora_token_server/.env");
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    await UserManager().refreshUser();
    log("🔐 Logged in as $user");
    await FirebaseMessagingServices.init(user.uid);
    await FirebaseMessagingServices.updateUserToken(user.uid);
    FirebaseMessagingServices.listenTokenRefresh(user.uid);
  } else {
    log("⚠️ No authenticated user found");
  }
  runApp(const MyApp());
}
