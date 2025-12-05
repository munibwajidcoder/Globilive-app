import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/chat/widgets/imagepicker_widget.dart';
import 'package:globilive/features/chat/widgets/imagepreview_widget.dart';
import 'package:globilive/firebase_services/providers/agora_call_provider.dart';
import 'package:globilive/firebase_services/providers/chat_provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/audio_player.dart';
import 'package:globilive/firebase_services/services/fetch_token.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ChatRoomScreen extends StatefulWidget {
  final String chatId;
  final String receiverId;
  final String receiverName;
  final String receiverProfileImage;
  const ChatRoomScreen({
    super.key,
    required this.chatId,
    required this.receiverId,
    required this.receiverName,
    required this.receiverProfileImage,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Stream<QuerySnapshot>? _messagesStream;

  @override
  void initState() {
    super.initState();
    _setupMessagesStream();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _markAsRead();
      }
    });
    final audio = Provider.of<AudioPlayerService>(context, listen: false);
    audio.initialize();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _setupMessagesStream() {
    _messagesStream = FirebaseFirestore.instance
        .collection('globiliveChatroom')
        .doc(widget.chatId)
        .collection('globiliveChats')
        .orderBy('time', descending: false)
        .snapshots();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  void _markAsRead() {
    final user = context.read<UserManager>().currentUser!;
    final chatProvider = context.read<ChatProvider>();

    chatProvider.markMessagesAsRead(widget.chatId, user.userId!);
  }

  Future<void> _initiateCall({required bool isVideo}) async {
    final callProvider = context.read<CallProvider>();
    final user = context.read<UserManager>().currentUser!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          Center(child: CircularProgressIndicator(color: Colors.transparent)),
    );

    try {
      // Use safe reinitialization instead of prepareForNewCall
      await callProvider.safeReinitializeEngine();

      final token = await FetchToken().fetchAgoraToken(
        widget.chatId,
        user.userId!,
        isVideoCall: isVideo,
      );

      await callProvider.startCall(
        context: context,
        receiverId: widget.receiverId,
        receiverName: widget.receiverName,
        receiverProfileImage: widget.receiverProfileImage,
        callType: isVideo ? CallType.video : CallType.audio,
        channelId: widget.chatId,
        token: token,
      );

      // Close loading dialog
      Navigator.pop(context);

      Navigator.pushNamed(
        context,
        AppRouteNames.callScreen,
        arguments: {
          'channelId': widget.chatId,
          'token': token,
          'isVideo': isVideo,
          'receiverID': widget.receiverId,
          'receiverName': widget.receiverName,
          'receiverProfileImage': widget.receiverProfileImage,
          'isInitiator': true,
        },
      );
    } catch (e) {
      // Close loading dialog if still showing
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      log('Error initiating call: $e');
      showSnackbar(
        message: e.toString().contains('ERR_JOIN_CHANNEL_REJECTED')
            ? 'Please wait a moment before making another call'
            : 'Failed to initiate call: ${e.toString()}',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final audio = Provider.of<AudioPlayerService>(context, listen: false);
        if (audio.isPlaying) {
          await audio.stop();
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF9C4BD4), Color(0xFF5701FF)],
              ),
            ),
          ),
          leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(
              Icons.arrow_back,
              size: 20,
              color: colorScheme(context).onPrimary,
            ),
          ),
          title: Text(
            widget.receiverName,
            style: textTheme(context).bodySmall?.copyWith(
              fontSize: 24,
              color: colorScheme(context).onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
          actionsPadding: EdgeInsets.only(right: 16),
          actions: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => _initiateCall(isVideo: false),
                  child: Icon(
                    Icons.phone,
                    size: 20,
                    color: colorScheme(context).onPrimary,
                  ),
                ),
                SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _initiateCall(isVideo: true),
                  child: Icon(
                    Icons.videocam_outlined,
                    size: 20,
                    color: colorScheme(context).onPrimary,
                  ),
                ),
              ],
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(20),
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('globiliveUsers')
                  .doc(widget.receiverId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox();
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;
                final bool isOnline = data['isOnline'] ?? false;
                final Timestamp? lastSeen = data['lastSeen'];

                String statusText = '';

                if (isOnline) {
                  statusText = "Online";
                } else if (lastSeen != null) {
                  final dt = lastSeen.toDate();
                  statusText = DateFormat('EEEE hh:mm a').format(dt);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    statusText,
                    style: textTheme(context).bodyMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightgrey,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        body: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(color: colorScheme(context).onPrimary),
          child: Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    StreamBuilder<QuerySnapshot>(
                      stream: _messagesStream,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return SizedBox();
                        }
                        if (snapshot.hasData) {
                          SchedulerBinding.instance.addPostFrameCallback((_) {
                            if (_scrollController.hasClients) {
                              _scrollController.animateTo(
                                _scrollController.position.maxScrollExtent,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              );
                            }
                          });
                        }

                        final messages = snapshot.data!.docs;
                        return ListView.builder(
                          padding: EdgeInsets.only(bottom: 20),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: _buildMessageBubble(msg, context, index),
                            );
                          },
                        );
                      },
                    ),
                    SizedBox(height: 65),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                left: 8,
                right: 8,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    color: colorScheme(context).onPrimary,
                  ),
                  child: _buildMessageInput(
                    chatRoomId: widget.chatId,
                    receiverId: widget.receiverId,
                    receiverName: widget.receiverName,
                    receiverProfileImage: widget.receiverProfileImage,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeletedMessageBubble(BuildContext context, bool isSent) {
    return Align(
      alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, size: 16, color: Colors.grey),
            SizedBox(width: 8),
            Text(
              "This message was deleted",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    DocumentSnapshot messageDoc,
    BuildContext context,
    int index,
  ) {
    final message = messageDoc.data() as Map<String, dynamic>;
    final messageId = messageDoc.id;
    final messageContent = message['message'];
    final senderId = message['senderId'];
    final deletedFor = List<String>.from(message['deletedFor'] ?? []);
    final user = context.read<UserManager>().currentUser!;

    if (deletedFor.contains(user.userId)) {
      return _buildDeletedMessageBubble(context, senderId == user.userId);
    }

    final messageType = message['type'] ?? 'text';
    final width = MediaQuery.of(context).size.width;

    // Voice message
    if (messageType == 'voice') {
      return _buildVoiceMessageBubble(
        message,
        messageId,
        senderId,
        context,
        index,
      );
    }

    // Call message
    if (messageType == 'audio' || messageType == 'video') {
      return _buildCallMessageBubble(
        messageContent,
        senderId,
        context,
        index,
        message['callDuration'] ?? 0, // Pass call duration
      );
    }

    // Text or image message
    Widget content;
    if (messageType == 'text') {
      content = Text(
        messageContent,
        style: TextStyle(
          color: senderId == user.userId
              ? Colors.white
              : colorScheme(context).onPrimary,
        ),
      );
    } else {
      content = _buildImageMessage(messageContent, context);
    }

    return Slidable(
      key: ValueKey(messageId),
      endActionPane: senderId == user.userId
          ? ActionPane(
              motion: const StretchMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) =>
                      _confirmDeleteMessage(context, messageId, true),
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  icon: Icons.delete,
                  label: 'Delete',
                ),
              ],
            )
          : ActionPane(
              motion: const StretchMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) =>
                      _confirmDeleteMessage(context, messageId, false),
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  icon: Icons.delete,
                  label: 'Delete for me',
                ),
              ],
            ),
      child: Align(
        alignment: senderId == user.userId
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: Container(
          width: messageType == 'text' ? width * 0.7 : null,
          padding: messageType == 'text'
              ? const EdgeInsets.all(12)
              : const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: senderId == user.userId
                ? AppColors.appPurple
                : colorScheme(context).primary,
            borderRadius: _getMessageBorderRadius(
              senderId == user.userId,
              messageType == 'text',
            ),
          ),
          child: content,
        ),
      ),
    );
  }

  Widget _buildCallMessageBubble(
    String messageContent,
    String senderId,
    BuildContext context,
    int index,
    int callDuration, // Add call duration parameter
  ) {
    final user = context.read<UserManager>().currentUser!;
    final isMyMessage = senderId == user.userId;

    // Determine if this is an incoming or outgoing call
    final isOutgoingCall = isMyMessage;

    // Parse the call message to get call type
    final isVideoCall = messageContent.toLowerCase().contains('video');
    final callIcon = isVideoCall ? Icons.videocam : Icons.phone;

    // Format duration if available
    String formattedDuration = '';
    if (callDuration > 0) {
      final minutes = callDuration ~/ 60;
      final seconds = callDuration % 60;
      formattedDuration =
          ' (${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')})';
    }

    return Align(
      alignment: Alignment.center, // Center the call message
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(callIcon, color: Colors.grey[600], size: 16),
            const SizedBox(width: 8),
            Text(
              '$messageContent$formattedDuration',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (!isOutgoingCall) ...[
              const SizedBox(width: 8),
              Text(
                '• Incoming',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceMessageBubble(
    Map<String, dynamic> message,
    String messageId,
    String senderId,
    BuildContext context,
    int index,
  ) {
    final messageContent = message['message'];
    final user = context.read<UserManager>().currentUser!;
    String? voiceUrl;
    double duration = 0.0;

    if (messageContent is Map) {
      voiceUrl = messageContent['voiceUrl'];
      duration = messageContent['duration'] as double? ?? 0;
    }

    return Consumer<AudioPlayerService>(
      builder: (context, audio, child) {
        final isThisPlaying = audio.isPlaying && audio.currentUrl == voiceUrl;
        final isThisPaused = audio.isPaused && audio.currentUrl == voiceUrl;

        double currentPosition = 0.0;
        if (audio.currentUrl == voiceUrl) {
          currentPosition = audio.position.inSeconds.toDouble();
        }

        double progress = 0.0;
        if (duration > 0) {
          progress = (currentPosition / duration).clamp(0.0, 1.0);
        }

        String displayTime = '';
        if (isThisPlaying || isThisPaused) {
          displayTime = '${currentPosition.toInt()}s';
        } else {
          displayTime = '${duration.toInt()}s';
        }

        final voiceContent = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.keyboard_voice,
              color: senderId == user.userId
                  ? Colors.white
                  : colorScheme(context).onPrimary,
              size: 20,
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (voiceUrl != null &&
                    audio.currentUrl == voiceUrl &&
                    duration > 0) {
                  final newPosition = Duration(
                    seconds: (progress * duration).toInt(),
                  );
                  audio.seek(newPosition);
                }
              },
              child: SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: senderId == user.userId
                      ? Colors.white.withOpacity(0.3)
                      : Colors.black.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    senderId == user.userId
                        ? Colors.white
                        : AppColors.appPurple,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
            Text(
              displayTime,
              style: TextStyle(
                color: senderId == user.userId
                    ? Colors.white
                    : colorScheme(context).onPrimary,
                fontSize: 12,
              ),
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: () async {
                if (voiceUrl != null) {
                  await audio.togglePlayPause(voiceUrl);
                }
              },
              child: Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: senderId == user.userId
                      ? Colors.white.withOpacity(.12)
                      : Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isThisPlaying ? Icons.pause : Icons.play_arrow,
                  size: 18,
                  color: senderId == user.userId
                      ? Colors.white
                      : colorScheme(context).primary,
                ),
              ),
            ),
          ],
        );

        return Slidable(
          key: ValueKey(messageId),
          endActionPane: senderId == user.userId
              ? ActionPane(
                  motion: const StretchMotion(),
                  children: [
                    SlidableAction(
                      onPressed: (context) =>
                          _confirmDeleteMessage(context, messageId, true),
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                      label: 'Delete',
                    ),
                  ],
                )
              : ActionPane(
                  motion: const StretchMotion(),
                  children: [
                    SlidableAction(
                      onPressed: (context) =>
                          _confirmDeleteMessage(context, messageId, false),
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                      label: 'Delete for me',
                    ),
                  ],
                ),
          child: Align(
            alignment: senderId == user.userId
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: senderId == user.userId
                    ? AppColors.appPurple
                    : colorScheme(context).primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: voiceContent,
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageMessage(String imageUrl, BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ImagePreviewFullScreen(image: imageUrl),
            ),
          );
        },
        child: Image.network(
          imageUrl,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              child: Icon(Icons.error, color: Colors.grey),
            );
          },
        ),
      ),
    );
  }

  BorderRadius _getMessageBorderRadius(bool isSent, bool isText) {
    if (!isText) {
      return BorderRadius.circular(12);
    }

    if (isSent) {
      return const BorderRadius.only(
        topLeft: Radius.circular(12),
        topRight: Radius.circular(12),
        bottomLeft: Radius.circular(12),
        bottomRight: Radius.circular(4),
      );
    } else {
      return const BorderRadius.only(
        topLeft: Radius.circular(12),
        topRight: Radius.circular(12),
        bottomLeft: Radius.circular(4),
        bottomRight: Radius.circular(12),
      );
    }
  }

  void _confirmDeleteMessage(
    BuildContext context,
    String messageId,
    bool isMyMessage,
  ) {
    final user = context.read<UserManager>().currentUser!;
    final chatProvider = context.read<ChatProvider>();

    if (isMyMessage) {
      // If it's my message, show options for both delete types
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Delete Message"),
            content: const Text(
              "Do you want to delete this message for everyone or just for you?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    await chatProvider.deleteMessageForMe(
                      chatroomId: widget.chatId,
                      messageId: messageId,
                      userId: user.userId!,
                    );
                  } catch (e) {
                    showSnackbar(
                      message: 'Failed to delete message: $e',
                      isError: true,
                    );
                  }
                },
                child: const Text("Delete for me"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _confirmDeleteForEveryone(context, messageId);
                },
                child: const Text(
                  "Delete for everyone",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );
    } else {
      // If it's not my message, only allow delete for me
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Delete Message"),
            content: const Text(
              "This message will be deleted only for you. The other user will still see it.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    await chatProvider.deleteMessageForMe(
                      chatroomId: widget.chatId,
                      messageId: messageId,
                      userId: user.userId!,
                    );
                  } catch (e) {
                    showSnackbar(
                      message: 'Failed to delete message: $e',
                      isError: true,
                    );
                  }
                },
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );
    }
  }

  void _confirmDeleteForEveryone(BuildContext context, String messageId) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Delete for Everyone"),
          content: const Text(
            "This will delete the message for all participants. This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  final chatProvider = context.read<ChatProvider>();

                  await chatProvider.deleteForEveryone(
                    chatroomId: widget.chatId,
                    messageId: messageId,
                  );
                } catch (e) {
                  showSnackbar(
                    message: 'Failed to delete message for everyone: $e',
                    isError: true,
                  );
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMessageInput({
    required String chatRoomId,
    required String receiverId,
    required String receiverName,
    required String receiverProfileImage,
  }) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.fromLTRB(30, 2, 10, 2),
                  decoration: BoxDecoration(
                    color: AppColors.lightgrey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        height: 45,
                        width: 120,
                        child: TextField(
                          controller: msgController,
                          decoration: InputDecoration(
                            hintText: "Type a message...",
                            hintStyle: textTheme(
                              context,
                            ).bodyMedium?.copyWith(color: AppColors.lightgrey),
                            border: InputBorder.none,
                          ),
                          maxLines: 5,
                          onTap: () {
                            Future.delayed(
                              const Duration(milliseconds: 100),
                              () {
                                _scrollToBottom();
                              },
                            );
                          },
                        ),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          builder: (context) {
                            return SizedBox(
                              height: 320,
                              width: double.infinity,
                              child: EmojiPicker(
                                onEmojiSelected: (category, emoji) {
                                  final currentText = msgController.text;
                                  final selection = msgController.selection;
                                  final int start = selection.start >= 0
                                      ? selection.start
                                      : currentText.length;
                                  final int end = selection.end >= 0
                                      ? selection.end
                                      : currentText.length;
                                  final newText = currentText.replaceRange(
                                    start,
                                    end,
                                    emoji.emoji,
                                  );
                                  msgController.text = newText;
                                  final newOffset = start + emoji.emoji.length;
                                  msgController.selection =
                                      TextSelection.collapsed(
                                        offset: newOffset,
                                      );
                                  // keep the sheet open so the user can add more emojis
                                },
                                textEditingController: msgController,
                                config: const Config(
                                  checkPlatformCompatibility: true,
                                ),
                              ),
                            );
                          },
                        ),
                        child: Icon(
                          Icons.emoji_emotions,
                          color: AppColors.lightgrey,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          CustomImagePickerSheet(
                            onImagePicked: (file, sheetContext) {
                              // Close only the bottom sheet
                              Navigator.pop(sheetContext);

                              Future.delayed(
                                const Duration(milliseconds: 150),
                                () {
                                  FocusScope.of(context).unfocus();

                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (BuildContext dialogContext) {
                                      return ImagePreviewSender(
                                        imageFile: file,
                                        onSend: (file) {
                                          chatProvider.sendImageMessage(
                                            chatroomId: chatRoomId,
                                            receiverID: receiverId,
                                            receiverName: receiverName,
                                            receiverProfileImage:
                                                receiverProfileImage,
                                            context: context,
                                            imageFile: file,
                                          );
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ).show(context);
                        },
                        child: Icon(
                          Icons.filter,
                          size: 25,
                          color: colorScheme(context).onSurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => showVoiceRecorderSheet(
                          context,
                          onRecorded: (File? voiceFile, double seconds) {
                            if (voiceFile != null && seconds > 0) {
                              chatProvider.sendVoiceMessage(
                                chatroomId: chatRoomId,
                                receiverID: receiverId,
                                receiverName: receiverName,
                                receiverProfileImage: receiverProfileImage,
                                context: context,
                                duration: seconds,
                                voiceFile: voiceFile,
                                voicePath: voiceFile.path,
                              );
                            }
                          },
                        ),
                        child: Icon(
                          Icons.mic_none_sharp,
                          size: 25,
                          color: colorScheme(context).onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme(context).primary,
                ),
                icon: Icon(
                  Icons.send,
                  color: colorScheme(context).onPrimary,
                  size: 25,
                ),
                onPressed: () {
                  chatProvider.sendMessage(
                    chatroomId: chatRoomId,
                    receiverID: receiverId,
                    receiverName: receiverName,
                    receiverProfileImage: receiverProfileImage,
                    context: context,
                    msgController: msgController,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

void showVoiceRecorderSheet(
  BuildContext sheetContext, {
  final Function(File? voiceFile, double duration)? onRecorded,
}) {
  showModalBottomSheet(
    context: sheetContext,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    backgroundColor: AppColors.offWhite,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final chatProvider = Provider.of<ChatProvider>(context);

          return WillPopScope(
            onWillPop: () async {
              chatProvider.cancelRecording();
              return true;
            },
            child: Padding(
              padding: const EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: 40,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatefulBuilder(
                    builder: (context, innerSetState) {
                      return Column(
                        children: [
                          Text(
                            chatProvider.isRecording
                                ? 'Recording...'
                                : 'Hold to Record',
                            key: const ValueKey('recorderLabel'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorScheme(
                                context,
                              ).onSurface.withOpacity(.5),
                            ),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onLongPressStart: (_) async {
                              try {
                                await chatProvider.startRecord();
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to start recording: $e',
                                    ),
                                  ),
                                );
                              }
                            },
                            onLongPressEnd: (_) async {
                              final int seconds =
                                  chatProvider.recordingDuration.inSeconds;
                              File? recordedFile;
                              try {
                                recordedFile = await chatProvider.stopRecord();
                                Navigator.of(context).pop(); // close the sheet
                                if (recordedFile != null) {
                                  onRecorded?.call(
                                    recordedFile,
                                    seconds.toDouble(),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to stop recording: $e',
                                    ),
                                  ),
                                );
                              }
                            },
                            child: AnimatedScale(
                              scale: chatProvider.isRecording ? 1.2 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Container(
                                height: 80,
                                width: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.appPurple.withOpacity(0.9),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.appPurple.withOpacity(
                                        0.4,
                                      ),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.mic,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // show timer only while holding/recording
                          // chatProvider.recordingTime > 0 && chatProvider.isRecording
                          Text(
                            '${chatProvider.recordingDuration.inSeconds}s',
                            style: TextStyle(
                              color: colorScheme(context).onSurface,
                              fontSize: 14,
                            ),
                          ),
                          // : const SizedBox.shrink(),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Press and hold to record your message",
                    style: TextStyle(color: AppColors.lightgrey, fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(() {
    final chatProvider = Provider.of<ChatProvider>(sheetContext, listen: false);
    chatProvider.cancelRecording();
  });
}

class ImagePreviewFullScreen extends StatelessWidget {
  final dynamic image; // File or String (url)

  const ImagePreviewFullScreen({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final availableHeight =
        media.size.height - kToolbarHeight - media.padding.top;
    final previewHeight = availableHeight * 0.75;

    Widget child;
    if (image is File) {
      child = Image.file(
        image,
        width: media.size.width,
        height: previewHeight,
        fit: BoxFit.fitWidth,
      );
    } else {
      child = Image.network(
        image,
        width: media.size.width,
        height: previewHeight,
        fit: BoxFit.fitWidth,
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),

      body: SafeArea(
        left: false,
        right: false,
        child: Center(
          child: SizedBox(
            height: previewHeight,
            width: media.size.width,
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 1.0,
              maxScale: 4.0,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
