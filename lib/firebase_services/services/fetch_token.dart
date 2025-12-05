import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class FetchToken {
  Future<String> fetchAgoraToken(String channelName, String uid) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      throw Exception("User not logged in");
    }

    final idToken = await firebaseUser.getIdToken();

    final response = await http.post(
      Uri.parse('https://your-server.com/generateToken'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'channelName': channelName,
        'uid': uid,
        'authToken': idToken,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'];
    } else {
      throw Exception('Failed to fetch Agora token');
    }
  }
}
