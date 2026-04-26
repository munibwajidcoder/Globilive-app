import 'package:flutter/foundation.dart';

class AgoraUtils {
  static int getDeterministicUid(String userId) {
    if (userId.isEmpty) return 0;
    int hash = 5381;
    for (int i = 0; i < userId.length; i++) {
      hash = ((hash << 5) + hash) + userId.codeUnitAt(i);
    }
    // Return a 32-bit positive integer (Agora requirement)
    return hash.abs() % 1000000;
  }
}
