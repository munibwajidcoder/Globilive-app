import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:globilive/app.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:media_kit/media_kit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
