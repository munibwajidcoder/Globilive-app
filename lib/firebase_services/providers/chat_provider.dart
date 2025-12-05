import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:globilive/firebase_services/model/conversation_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

enum RecordingState { stopped, recording }

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;
  RecordingState recordingState = RecordingState.stopped;
  bool _isSending = false;
  bool get isSending => _isSending;
  final FlutterSoundRecorder _voiceRecorder = FlutterSoundRecorder();
  String? recordFilePath;
  bool isRecording = false;
  String audioPath = "";
  String audioURL = "";
  Timer? recordingTime;
  Duration recordingDuration = Duration.zero;
  bool _recorderInitialized = false;

  ChatProvider() {
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    if (!_recorderInitialized) {
      try {
        await _voiceRecorder.openRecorder();
        _voiceRecorder.setSubscriptionDuration(
          const Duration(milliseconds: 500),
        );
        _recorderInitialized = true;
      } catch (e) {
        log("Error initializing recorder: $e");
      }
    }
  }

  Future<void> sendMessage({
    required String chatroomId,
    required String receiverID,
    required String receiverName,
    required String receiverProfileImage,
    required BuildContext context,
    required TextEditingController msgController,
  }) async {
    if (_isSending) return;

    final message = msgController.text.trim();
    if (message.isEmpty) {
      showSnackbar(message: "Please enter a message");
      return;
    }

    _isSending = true;
    notifyListeners();

    try {
      final user = context.read<UserManager>().currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      // Send the message
      await _sendMessageToChatroom(
        chatroomId,
        context.read<UserManager>(),
        message,
      );

      await FirebaseMessagingServices.sendPushNotificationToUser(
        uid: receiverID,
        title: user.name ?? "New Message",
        body: message,
      );

      // Update or create conversations
      await _updateConversations(
        chatroomId,
        receiverID,
        receiverName,
        receiverProfileImage,
        context.read<UserManager>(),
        message,
        'text',
      );
      msgController.clear();
    } catch (e) {
      log("Error sending message: $e");
      showSnackbar(message: "Failed to send message");
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<void> _sendMessageToChatroom(
    String chatroomId,
    UserManager user,
    String message,
  ) async {
    final messageData = {
      "sendBy": user.currentUser!.name,
      "message": message,
      "time": FieldValue.serverTimestamp(),
      'type': 'text',
      "senderId": user.currentUser!.userId,
      "deletedFor": [],
    };

    await firestore
        .collection('globiliveChatroom')
        .doc(chatroomId)
        .collection('globiliveChats')
        .add(messageData);
  }

  Future<void> _updateConversations(
    String chatroomId,
    String receiverID,
    String receiverName,
    String? receiverProfileImage,
    UserManager user,
    String message,
    String messageType,
  ) async {
    final conversationsRef = firestore.collection("globiliveConversations");

    final snapshot = await conversationsRef
        .where("chatId", isEqualTo: chatroomId)
        .get();

    if (snapshot.docs.isEmpty) {
      // Create new conversations for both users
      await _createNewConversations(
        chatroomId,
        receiverID,
        receiverName,
        receiverProfileImage,
        user,
        message,
        messageType,
      );
    } else {
      // Update existing conversations
      await _updateExistingConversations(snapshot, message, user, messageType);
    }
  }

  Future<void> _createNewConversations(
    String chatroomId,
    String receiverID,
    String receiverName,
    String? receiverProfileImage,
    UserManager user,
    String message,
    String messageType,
  ) async {
    final uid = const Uuid();
    final conversationsRef = firestore.collection("globiliveConversations");

    // Conversation for current user
    final userConversation = ConversationModel(
      chatId: chatroomId,
      friendId: receiverID,
      friendName: receiverName,
      id: uid.v4(),
      lastmessage: message,
      lastmessagetype: messageType,
      time: DateTime.now(),
      userId: user.currentUser!.userId,
      friendProfileImage: receiverProfileImage,
      unreadCount: 0,
    );

    // Conversation for receiver
    final receiverConversation = ConversationModel(
      chatId: chatroomId,
      friendId: user.currentUser!.userId,
      friendName: user.currentUser!.name,
      friendProfileImage: user.currentUser!.profilePicture,
      id: uid.v4(),
      lastmessage: message,
      lastmessagetype: messageType,
      time: DateTime.now(),
      userId: receiverID,
      unreadCount: 1,
    );

    // Save both conversations
    await Future.wait([
      conversationsRef.doc(userConversation.id).set(userConversation.toMap()),
      conversationsRef
          .doc(receiverConversation.id)
          .set(receiverConversation.toMap()),
    ]);
  }

  Future<void> _updateExistingConversations(
    QuerySnapshot snapshot,
    String message,
    UserManager userManager,
    String messageType,
  ) async {
    final conversationsRef = firestore.collection("globiliveConversations");

    final updates = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;

      bool isReceiver = data["userId"] != userManager.currentUser!.userId;

      return conversationsRef.doc(doc.id).update({
        "lastmessage": message,
        "time": FieldValue.serverTimestamp(),
        "lastmessagetype": messageType,
        "unreadCount": isReceiver ? (data["unreadCount"] ?? 0) + 1 : 0,
      });
    });

    await Future.wait(updates);
  }

  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      final conversationsRef = firestore.collection("globiliveConversations");

      final snapshot = await conversationsRef
          .where("chatId", isEqualTo: chatId)
          .where("userId", isEqualTo: userId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await conversationsRef.doc(snapshot.docs.first.id).update({
          'unreadCount': 0,
        });
      }
    } catch (e) {
      log("Error marking messages as read: $e");
    }
  }

  Future<void> deleteMessageForMe({
    required String chatroomId,
    required String messageId,
    required String userId,
  }) async {
    try {
      await firestore
          .collection('globiliveChatroom')
          .doc(chatroomId)
          .collection('globiliveChats')
          .doc(messageId)
          .update({
            'deletedFor': FieldValue.arrayUnion([userId]),
          });

      final conversationsRef = firestore.collection("globiliveConversations");
      final snapshot = await conversationsRef
          .where("chatId", isEqualTo: chatroomId)
          .where("userId", isEqualTo: userId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final data = doc.data();

        // If the deleted message is the last message, update it
        if (data["lastmessage"] != null && data["lastmessage"] != "") {
          await conversationsRef.doc(doc.id).update({
            "lastmessage": "This message was deleted",
            "lastmessagetype": "text",
            "time": FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      log("Error deleting message: $e");
      throw e;
    }
  }

  Future<void> deleteForEveryone({
    required String chatroomId,
    required String messageId,
  }) async {
    try {
      final chatRef = firestore
          .collection('globiliveChatroom')
          .doc(chatroomId)
          .collection('globiliveChats');

      final lastMessageSnapshot = await chatRef
          .orderBy('time', descending: true)
          .limit(1)
          .get();

      String? lastMessageId;
      if (lastMessageSnapshot.docs.isNotEmpty) {
        lastMessageId = lastMessageSnapshot.docs.first.id;
      }

      final messageDoc = await chatRef.doc(messageId).get();
      final messageData = messageDoc.data();

      // Delete associated files from Storage if message is image or voice
      if (messageData != null) {
        final messageType = messageData['type'];

        if (messageType == 'image' && messageData['message'] != null) {
          // Image URL is stored in 'message' field
          try {
            final imageUrl = messageData['message'] as String;
            final ref = FirebaseStorage.instance.refFromURL(imageUrl);
            await ref.delete();
            log("Deleted image from storage: $imageUrl");
          } catch (e) {
            log("Error deleting image from storage: $e");
          }
        } else if (messageType == 'voice' &&
            messageData['message'] is Map &&
            messageData['message']['voiceUrl'] != null) {
          // Voice message stored as map with voiceUrl
          try {
            final voiceUrl = messageData['message']['voiceUrl'];
            final ref = FirebaseStorage.instance.refFromURL(voiceUrl);
            await ref.delete();
            log("Deleted voice file from storage: $voiceUrl");
          } catch (e) {
            log("Error deleting voice file from storage: $e");
          }
        }
      }

      // Delete the Firestore message
      await chatRef.doc(messageId).delete();

      // Update conversations
      final conversationsRef = firestore.collection("globiliveConversations");
      final snapshot = await conversationsRef
          .where("chatId", isEqualTo: chatroomId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        for (var doc in snapshot.docs) {
          final data = doc.data();
          Map<String, dynamic> updateData = {
            "time": FieldValue.serverTimestamp(),
          };

          // Decrement unreadCount safely
          if (data["unreadCount"] != null && data["unreadCount"] > 0) {
            updateData["unreadCount"] = FieldValue.increment(-1);
          }

          // Update last message ONLY if deleted message was the last
          if (lastMessageId != null && lastMessageId == messageId) {
            updateData["lastmessage"] = "This message was deleted";
            updateData["lastmessagetype"] = "text";
          }

          await conversationsRef.doc(doc.id).update(updateData);
        }
      }
    } catch (e) {
      log("Error deleting message for everyone: $e");
      e;
    }
  }

  Future<void> sendImageMessage({
    required String chatroomId,
    required String receiverID,
    required String receiverName,
    required String? receiverProfileImage,
    required BuildContext context,
    required File imageFile, // Accept the image file as parameter
  }) async {
    if (_isSending) return;

    _isSending = true;
    notifyListeners();

    try {
      final user = context.read<UserManager>().currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      // Upload the image to Firebase Storage
      final uploadedImageUrl = await _uploadImageFile(imageFile, user.userId!);

      // Send the image message to chatroom
      await _sendImageToChatroom(
        chatroomId,
        context.read<UserManager>(),
        uploadedImageUrl,
      );

      await FirebaseMessagingServices.sendPushNotificationToUser(
        uid: receiverID,
        title: user.name ?? "New Message",
        body: '📷 Image',
      );

      // Update conversations
      await _updateConversations(
        chatroomId,
        receiverID,
        receiverName,
        receiverProfileImage,
        context.read<UserManager>(),
        'Image',
        'image',
      );

      log("Image message sent successfully!");
    } catch (e) {
      log("Error sending image message: $e");
      showSnackbar(message: "Failed to send image message");
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<void> _sendImageToChatroom(
    String chatroomId,
    UserManager user,
    String imageUrl,
  ) async {
    final messageData = {
      "sendBy": user.currentUser!.name,
      "message": imageUrl,
      "time": FieldValue.serverTimestamp(),
      'type': 'image',
      "senderId": user.currentUser!.userId,
      "deletedFor": [],
    };

    await firestore
        .collection('globiliveChatroom')
        .doc(chatroomId)
        .collection('globiliveChats')
        .add(messageData);
  }

  Future<String> _uploadImageFile(File imageFile, String userId) async {
    try {
      final ref = storage.ref(
        'globiliveChatImages/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask.whenComplete(() {});

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      log("Error uploading image: $e");
      throw e;
    }
  }

  Future<bool> checkPermission() async {
    if (!await Permission.microphone.isGranted) {
      PermissionStatus status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        showSnackbar(
          message: "Microphone permission is required to record audio",
        );
        return false;
      }
    }
    return true;
  }

  Future<String> getfilepath() async {
    Directory storageDirectory = await getApplicationDocumentsDirectory();
    String sdPath =
        '${storageDirectory.path}record/${DateTime.now().microsecondsSinceEpoch}';
    var d = Directory(sdPath);
    if (!d.existsSync()) {
      d.createSync(recursive: true);
    }
    return '$sdPath.m4a';
  }

  Future<void> startRecord() async {
    if (recordingState == RecordingState.recording) return;

    bool hasPermission = await checkPermission();
    if (!hasPermission) return;
    await _initRecorder();

    recordFilePath = await getfilepath();

    try {
      await _voiceRecorder.startRecorder(
        toFile: recordFilePath,
        codec: Codec.aacMP4,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      );

      recordingState = RecordingState.recording;
      isRecording = true;
      recordingDuration = Duration.zero;

      recordingTime = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordingDuration += const Duration(seconds: 1);
        notifyListeners();
      });

      notifyListeners();
    } catch (e) {
      log("Error starting recording: $e");
      recordingState = RecordingState.stopped;
      isRecording = false;
      notifyListeners();
    }
  }

  Future<File?> stopRecord() async {
    if (recordingState != RecordingState.recording) return null;

    try {
      recordingTime?.cancel();
      recordingState = RecordingState.stopped;
      isRecording = false;
      notifyListeners();

      final path = await _voiceRecorder.stopRecorder();
      recordingDuration = Duration.zero;

      if (path != null) {
        return File(path);
      }
      return null;
    } catch (e) {
      log("Error stopping recording: $e");
      return null;
    } finally {
      recordingDuration = Duration.zero;
      notifyListeners();
    }
  }

  Future<void> cancelRecording() async {
    try {
      if (recordingState != RecordingState.recording) return;

      recordingTime?.cancel();
      recordingState = RecordingState.stopped;
      isRecording = false;

      await stopRecord();
    } catch (e) {
      log("Error cancelling recording: $e");
    } finally {
      recordingDuration = Duration.zero;
      notifyListeners();
    }
  }

  Future<void> sendVoiceMessage({
    required String chatroomId,
    required String receiverID,
    required String receiverName,
    required String? receiverProfileImage,
    required BuildContext context,
    required File voiceFile,
    required double duration,
    required String voicePath,
  }) async {
    if (_isSending) return;

    _isSending = true;
    notifyListeners();

    try {
      final user = context.read<UserManager>().currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      // Upload voice file
      final uploadedVoiceUrl = await _uploadVoiceFile(voiceFile, user.userId!);

      await _sendVoiceToChatroom(
        chatroomId,
        context.read<UserManager>(),
        uploadedVoiceUrl,
        duration,
      );
      await FirebaseMessagingServices.sendPushNotificationToUser(
        uid: receiverID,
        title: user.name ?? "New Message",
        body: '🎤 Voice Message',
      );

      await _updateConversations(
        chatroomId,
        receiverID,
        receiverName,
        receiverProfileImage,
        context.read<UserManager>(),
        'Voice Message',
        'voice',
      );

      log("Voice message sent successfully!");
    } catch (e) {
      log("Error sending voice message: $e");
      showSnackbar(message: "Failed to send voice message");
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<String> _uploadVoiceFile(File voiceFile, String userId) async {
    try {
      final fileName =
          'voice_${userId}_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final ref = storage.ref('globiliveChatVoices/$fileName');

      final uploadTask = ref.putFile(
        voiceFile,
        SettableMetadata(contentType: 'audio/m4a'),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _sendVoiceToChatroom(
    String chatroomId,
    UserManager user,
    String voiceUrl,
    double duration,
  ) async {
    final messageData = {
      "sendBy": user.currentUser!.name,
      "message": {'voiceUrl': voiceUrl, 'duration': duration},
      "time": FieldValue.serverTimestamp(),
      'type': 'voice',
      "senderId": user.currentUser!.userId,
      "deletedFor": [],
    };

    await firestore
        .collection('globiliveChatroom')
        .doc(chatroomId)
        .collection('globiliveChats')
        .add(messageData);
  }
}
