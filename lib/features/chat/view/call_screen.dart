// lib/features/call/call_screen.dart
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:globilive/firebase_services/providers/call_provider.dart';
import 'package:globilive/firebase_services/services/fetch_token.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:provider/provider.dart';

class CallScreen extends StatefulWidget {
  final String channelId;
  final String token;
  final bool isVideo;
  final String receiverID;
  final String receiverName;
  final String? receiverProfileImage;
  final bool isInitiator;
  final String chatId;

  const CallScreen({
    super.key,
    required this.channelId,
    required this.token,
    required this.isVideo,
    required this.receiverID,
    required this.receiverName,
    this.receiverProfileImage,
    this.isInitiator = false,
    required this.chatId,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final callProvider = context.read<CallProvider>();

      if (widget.isInitiator) {
        // Outgoing call - already started by provider
        log('Outgoing call screen opened for ${widget.channelId}');
      } else {
        // Incoming call - need to accept
        log('Incoming call screen opened for ${widget.channelId}');
        _setupIncomingCall();

        // Cancel any incoming call notification
        if (callProvider.incomingCall != null) {
          FirebaseMessagingServices.cancelCallNotification(
            callProvider.incomingCall!.callId,
          );
        }
      }
    });
  }

  void _setupIncomingCall() {
    final callProvider = context.read<CallProvider>();

    // Listen to incoming call from Firestore
    FirebaseFirestore.instance
        .collection('globiliveCalls')
        .where('channelId', isEqualTo: widget.channelId)
        .where('state', isEqualTo: 'calling')
        .snapshots()
        .listen((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            final callData = snapshot.docs.first.data();

            // Create call model for incoming call
            callProvider.handleIncomingCall(callData);

            // Auto-accept the call after 2 seconds (simulating user accepting)
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted && callProvider.callState == CallState.ringing) {
                _acceptIncomingCall(callProvider, callData);
              }
            });
          }
        });
  }

  Future<void> _acceptIncomingCall(
    CallProvider callProvider,
    Map<String, dynamic> callData,
  ) async {
    try {
      // Generate token for incoming call
      final token = await FetchToken().fetchAgoraToken(
        widget.channelId,
        widget.receiverID,
        isVideoCall: widget.isVideo,
      );

      // Create call model
      final call = CallModel(
        callId: callData['callId'],
        channelId: callData['channelId'],
        callerId: callData['callerId'],
        callerName: callData['callerName'],
        callerImage: callData['callerImage'],
        receiverId: callData['receiverId'],
        receiverName: callData['receiverName'],
        receiverImage: callData['receiverImage'],
        type: callData['type'] == 'audio_call'
            ? CallType.audio
            : CallType.video,
        timestamp: DateTime.now(),
        state: CallState.ringing,
        isIncoming: true,
      );

      // Accept the call
      await callProvider.acceptIncomingCall(
        context: context,
        call: call,
        token: token,
      );

      // Update Firestore call status
      await FirebaseFirestore.instance
          .collection('globiliveCalls')
          .doc(call.callId)
          .update({
            'state': 'accepted',
            'answeredAt': FieldValue.serverTimestamp(),
          });

      log('Incoming call accepted successfully');
    } catch (e) {
      log('Error accepting incoming call: $e');

      // Update call as failed
      if (callData['callId'] != null) {
        await FirebaseFirestore.instance
            .collection('globiliveCalls')
            .doc(callData['callId'])
            .update({
              'state': 'failed',
              'endedAt': FieldValue.serverTimestamp(),
            });
      }

      // Show error and go back
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept call: $e'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, callProvider, child) {
        return Scaffold(
          backgroundColor: Colors.blueGrey,
          body: SafeArea(
            child: Stack(
              children: [
                // Video views
                _buildVideoViews(callProvider),

                // User info
                if (callProvider.callState == CallState.connected)
                  Positioned(
                    top: 20,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: widget.receiverProfileImage != null
                              ? NetworkImage(widget.receiverProfileImage!)
                              : null,
                          child: widget.receiverProfileImage == null
                              ? Icon(Icons.person, size: 30)
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.receiverName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (callProvider.callDuration > 0)
                          Text(
                            _formatDuration(callProvider.callDuration),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                  ),

                // Call controls
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: _buildCallControls(callProvider, context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoViews(CallProvider callProvider) {
    if (!callProvider.joined) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: widget.receiverProfileImage != null
                  ? NetworkImage(widget.receiverProfileImage!)
                  : null,
              child: widget.receiverProfileImage == null
                  ? Icon(Icons.person, size: 50, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 20),
            Text(
              widget.receiverName,
              style: const TextStyle(color: Colors.white, fontSize: 24),
            ),
            const SizedBox(height: 10),
            const Text(
              'Calling...',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    }

    if (!widget.isVideo) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundImage: widget.receiverProfileImage != null
                  ? NetworkImage(widget.receiverProfileImage!)
                  : null,
              child: widget.receiverProfileImage == null
                  ? Icon(Icons.person, size: 60, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 30),
            Text(
              widget.receiverName,
              style: const TextStyle(color: Colors.white, fontSize: 28),
            ),
            const SizedBox(height: 10),
            Text(
              _formatDuration(callProvider.callDuration),
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              callProvider.muted ? 'Muted' : 'Unmuted',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        // Remote video
        if (callProvider.remoteUid != null)
          AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: callProvider.engine!,
              canvas: VideoCanvas(uid: callProvider.remoteUid),
              connection: RtcConnection(channelId: widget.channelId),
            ),
          )
        else
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: widget.receiverProfileImage != null
                      ? NetworkImage(widget.receiverProfileImage!)
                      : null,
                  child: widget.receiverProfileImage == null
                      ? Icon(Icons.person, size: 50, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 20),
                Text(
                  widget.receiverName,
                  style: const TextStyle(color: Colors.white, fontSize: 24),
                ),
                const SizedBox(height: 10),
                const CircularProgressIndicator(color: Colors.white),
              ],
            ),
          ),

        // Local video preview
        if (widget.isVideo && callProvider.isVideoEnabled)
          Positioned(
            bottom: 120,
            right: 20,
            child: Container(
              width: 120,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: callProvider.engine!,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCallControls(CallProvider callProvider, BuildContext context) {
    if (!callProvider.joined) {
      // If it's an incoming call and not yet joined, show accept/reject
      if (!widget.isInitiator && callProvider.callState == CallState.ringing) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Decline button
            FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: () async {
                await callProvider.rejectIncomingCall();
                Navigator.pop(context);
              },
              child: const Icon(Icons.call_end, size: 30),
            ),
            const SizedBox(width: 40),
            // Accept button
            FloatingActionButton(
              backgroundColor: Colors.green,
              onPressed: () async {
                // Get call data from provider or generate it
                if (callProvider.incomingCall != null) {
                  final call = callProvider.incomingCall!;
                  final token = await FetchToken().fetchAgoraToken(
                    call.channelId,
                    widget.receiverID,
                    isVideoCall: call.type == CallType.video,
                  );

                  await callProvider.acceptIncomingCall(
                    context: context,
                    call: call,
                    token: token,
                  );

                  // Update Firestore
                  await FirebaseFirestore.instance
                      .collection('globiliveCalls')
                      .doc(call.callId)
                      .update({
                        'state': 'accepted',
                        'answeredAt': FieldValue.serverTimestamp(),
                      });
                }
              },
              child: const Icon(Icons.call, size: 30),
            ),
          ],
        );
      } else {
        // Outgoing call - just show decline
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: () async {
                await callProvider.endCall();
                Navigator.pop(context);
              },
              child: const Icon(Icons.call_end, size: 30),
            ),
          ],
        );
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Mute button
        _buildControlButton(
          icon: callProvider.muted ? Icons.mic_off : Icons.mic,
          backgroundColor: callProvider.muted ? Colors.red : Colors.grey,
          onPressed: callProvider.toggleMute,
        ),

        // Speaker button
        _buildControlButton(
          icon: callProvider.speakerOn ? Icons.volume_up : Icons.volume_off,
          backgroundColor: callProvider.speakerOn ? Colors.blue : Colors.grey,
          onPressed: callProvider.toggleSpeaker,
        ),

        // End call button
        _buildControlButton(
          icon: Icons.call_end,
          backgroundColor: Colors.red,
          onPressed: () async {
            await callProvider.endCall();
            Navigator.pop(context);
          },
        ),

        if (widget.isVideo)
          _buildControlButton(
            icon: callProvider.isVideoEnabled
                ? Icons.videocam
                : Icons.videocam_off,
            backgroundColor: callProvider.isVideoEnabled
                ? Colors.green
                : Colors.red,
            onPressed: callProvider.toggleVideo,
          ),

        // Switch camera button (for video calls)
        if (widget.isVideo && callProvider.isVideoEnabled)
          _buildControlButton(
            icon: Icons.camera_front,
            backgroundColor: Colors.grey,
            onPressed: callProvider.switchCamera,
          ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: backgroundColor.withOpacity(0.8),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 24),
        onPressed: onPressed,
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    super.dispose();
  }
}
