import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

class AgoraTokenGenerator {
  static const String _version = '006';
  static const String _privilegeJoinChannel = '1';
  static const String _privilegePublishAudioStream = '2';
  static const String _privilegePublishVideoStream = '3';
  static const String _privilegePublishDataStream = '4';

  static String generate({
    required String appId,
    required String appCertificate,
    required String channelName,
    required String uid,
    int expireTimestamp = 0,
  }) {
    // Generate salt
    final random = Random();
    final salt = random.nextInt(99999999);
    
    // Calculate privileges
    final expireTime = expireTimestamp == 0
        ? (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600 * 24
        : expireTimestamp;
    
    // Build message
    final message = <String>[
      _privilegeJoinChannel,
      expireTime.toString(),
      _privilegePublishAudioStream,
      expireTime.toString(),
      _privilegePublishVideoStream,
      expireTime.toString(),
      _privilegePublishDataStream,
      expireTime.toString(),
    ].join('');
    
    // Calculate signature
    final signatureVersion = _version;
    final signature = _hmacSha256(
      appCertificate,
      uid + channelName + salt.toString() + message,
    );
    
    // Build token
    final tokenParts = <String>[
      signatureVersion,
      appId,
      channelName,
      uid,
      salt.toString(),
      message,
    ];
    
    return base64.encode(utf8.encode(tokenParts.join(':')));
  }

  static String _hmacSha256(String key, String data) {
    final hmac = Hmac(sha256, utf8.encode(key));
    final digest = hmac.convert(utf8.encode(data));
    return digest.toString();
  }

  static String generateDynamicKey({
    required String appId,
    required String appCertificate,
    required String channelName,
    required String uid,
    int expireTimeInSeconds = 3600,
  }) {
    // Generate random uid if not provided
    final userId = uid.isEmpty ? const Uuid().v4() : uid;
    
    final currentTimestamp =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).ceil();
    const privilegeExpiredTs = 0;
    
    final token = AccessToken(
      appId: appId,
      appCertificate: appCertificate,
      channelName: channelName,
      uid: userId,
    );
    
    token.addPrivilege(Privilege.kJoinChannel, currentTimestamp + expireTimeInSeconds);
    token.addPrivilege(Privilege.kPublishAudioStream, currentTimestamp + expireTimeInSeconds);
    token.addPrivilege(Privilege.kPublishVideoStream, currentTimestamp + expireTimeInSeconds);
    token.addPrivilege(Privilege.kPublishDataStream, currentTimestamp + expireTimeInSeconds);
    
    return token.build();
  }
}

class AccessToken {
  static const String version = "006";
  static const int privilegeExpiredTs = 0;
  
  late String appId;
  late String appCertificate;
  late String channelName;
  late String uid;
  late int ts;
  late int salt;
  late Map<int, int> messages;
  
  AccessToken({
    required this.appId,
    required this.appCertificate,
    required this.channelName,
    required this.uid,
  }) {
    ts = (DateTime.now().millisecondsSinceEpoch ~/ 1000).ceil();
    salt = Random().nextInt(0xFFFFFFFF);
    messages = {};
  }
  
  void addPrivilege(int privilege, int expireTimestamp) {
    messages[privilege] = expireTimestamp;
  }
  
  String build() {
    final m = StringBuffer();
    messages.forEach((key, value) {
      m.write('$key:$value:');
    });
    
    final content = <String>[
      version,
      appId,
      channelName,
      uid,
      ts.toString(),
      salt.toString(),
      m.toString(),
    ].join(':');
    
    final signature = _hmacSha256(appCertificate, utf8.encode(content));
    
    final crc = content.split(':');
    crc[6] = signature;
    
    return base64.encode(utf8.encode(crc.join(':')));
  }
  
  String _hmacSha256(String key, List<int> data) {
    final hmac = Hmac(sha256, utf8.encode(key));
    final digest = hmac.convert(data);
    return digest.toString();
  }
}

class Privilege {
  static const int kJoinChannel = 1;
  static const int kPublishAudioStream = 2;
  static const int kPublishVideoStream = 3;
  static const int kPublishDataStream = 4;
}