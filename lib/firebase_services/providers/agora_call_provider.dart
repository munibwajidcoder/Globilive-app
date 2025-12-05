import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/model/conversation_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class CallProvider extends ChangeNotifier {
  late final RtcEngine _engine;
  int? _remoteUid;
  bool _joined = false;
  bool _muted = false;

  int? get remoteUid => _remoteUid;
  bool get joined => _joined;
  bool get muted => _muted;
  RtcEngine get engine => _engine;

  Future<void> initAgora({required String appId, required bool isVideo}) async {
    _engine = createAgoraRtcEngine();
    await _engine.initialize(RtcEngineContext(appId: appId));

    if (isVideo) await _engine.enableVideo();

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          _joined = true;
          notifyListeners();
        },
        onUserJoined: (connection, uid, elapsed) {
          _remoteUid = uid;
          notifyListeners();
        },
        onUserOffline: (connection, uid, reason) {
          _remoteUid = null;
          notifyListeners();
        },
      ),
    );
  }

  Future<void> joinChannel({
    required String token,
    required String channelId,
    required BuildContext context,
    required bool isVideoCall,
    required String receiverID,
    required String receiverName,
    String? receiverProfileImage,
  }) async {
    try {
      await _engine.joinChannel(
        token: token,
        channelId: channelId,
        uid: 0,
        options: const ChannelMediaOptions(),
      );

      await _sendCallMessage(
        chatroomId: channelId,
        context: context,
        messageText: isVideoCall ? 'Video Call Started' : 'Audio Call Started',
        type: 'call_start',
        receiverID: receiverID,
        receiverName: receiverName,
        receiverProfileImage: receiverProfileImage,
      );
    } catch (e) {
      debugPrint("Error joining channel: $e");
    }
  }

  Future<void> leaveChannel({
    required String channelId,
    required BuildContext context,
    required bool isVideoCall,
    required String receiverID,
    required String receiverName,
    String? receiverProfileImage,
  }) async {
    try {
      await _engine.leaveChannel();
      await _engine.release();
      _joined = false;
      _remoteUid = null;

      await _sendCallMessage(
        chatroomId: channelId,
        context: context,
        messageText: isVideoCall ? 'Video Call Ended' : 'Audio Call Ended',
        type: 'call_end',
        receiverID: receiverID,
        receiverName: receiverName,
        receiverProfileImage: receiverProfileImage,
      );
    } catch (e) {
      debugPrint("Error leaving channel: $e");
    } finally {
      notifyListeners();
    }
  }

  Future<void> _sendCallMessage({
    required String chatroomId,
    required BuildContext context,
    required String messageText,
    required String type,
    required String receiverID,
    required String receiverName,
    String? receiverProfileImage,
  }) async {
    final userManager = context.read<UserManager>();
    final currentUser = userManager.currentUser!;
    final chatRef = FirebaseFirestore.instance
        .collection('globiliveChatroom')
        .doc(chatroomId)
        .collection('globiliveChats');

    // Add call message
    await chatRef.add({
      "sendBy": currentUser.name,
      "message": messageText,
      "time": FieldValue.serverTimestamp(),
      "type": type,
      "senderId": currentUser.userId,
      "deletedFor": [],
    });

    // Update or create conversations (same as ChatProvider)
    final conversationsRef = FirebaseFirestore.instance.collection(
      "globiliveConversations",
    );
    final snapshot = await conversationsRef
        .where("chatId", isEqualTo: chatroomId)
        .get();
    final uid = Uuid();

    if (snapshot.docs.isEmpty) {
      final userConversation = ConversationModel(
        chatId: chatroomId,
        friendId: receiverID,
        friendName: receiverName,
        friendProfileImage: receiverProfileImage,
        lastmessage: messageText,
        lastmessagetype: type,
        time: DateTime.now(),
        userId: currentUser.userId,
        id: uid.v4(),
        unreadCount: 0,
      );

      final receiverConversation = ConversationModel(
        chatId: chatroomId,
        friendId: currentUser.userId,
        friendName: currentUser.name,
        friendProfileImage: currentUser.profilePicture,
        lastmessage: messageText,
        lastmessagetype: type,
        time: DateTime.now(),
        userId: receiverID,
        id: uid.v4(),
        unreadCount: 1,
      );

      await conversationsRef
          .doc(userConversation.id)
          .set(userConversation.toMap());
      await conversationsRef
          .doc(receiverConversation.id)
          .set(receiverConversation.toMap());
    } else {
      for (var doc in snapshot.docs) {
        final data = doc.data();
        bool isReceiver = data['userId'] != currentUser.userId;
        await conversationsRef.doc(doc.id).update({
          'lastmessage': messageText,
          'lastmessagetype': type,
          'time': FieldValue.serverTimestamp(),
          'unreadCount': isReceiver ? (data['unreadCount'] ?? 0) + 1 : 0,
        });
      }
    }
  }

  void toggleMute() {
    _muted = !_muted;
    _engine.muteLocalAudioStream(_muted);
    notifyListeners();
  }

  void switchCamera() {
    _engine.switchCamera();
  }
}
