import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';

class ServerKey {
  static Future<String> getAccessToken() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/serviceAccount.json',
      );
      final accountCredentials = ServiceAccountCredentials.fromJson(
        jsonDecode(jsonString),
      );

      final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

      final authClient = await clientViaServiceAccount(
        accountCredentials,
        scopes,
      );
      final accessToken = authClient.credentials.accessToken.data;

      authClient.close();
      return accessToken;
    } catch (e) {
      log("Error getting access token: $e");
      rethrow;
    }
  }
}
