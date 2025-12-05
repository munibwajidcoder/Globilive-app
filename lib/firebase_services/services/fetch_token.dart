// lib/firebase_services/services/fetch_token.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:globilive/firebase_services/services/agora_token_generator.dart';

class FetchToken {
  Future<String> fetchAgoraToken(
    String channelId,
    String uid, {
    bool isVideoCall = true,
  }) async {
    try {
      await dotenv.load(fileName: "agora_token_server/.env");
      final appId = dotenv.env['APP_ID'] ?? '';
      final appCertificate = dotenv.env['APP_CERTIFICATE'] ?? '';

      if (appId.isEmpty || appCertificate.isEmpty) {
        throw Exception('Agora credentials not configured');
      }

      return AgoraTokenGenerator.generateDynamicKey(
        appId: appId,
        appCertificate: appCertificate,
        channelName: channelId,
        uid: uid,
        expireTimeInSeconds: 3600,
      );
    } catch (e) {
      print('Error generating token: $e');
      rethrow;
    }
  }
}
