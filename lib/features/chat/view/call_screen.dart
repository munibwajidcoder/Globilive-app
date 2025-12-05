// lib/features/call/call_screen.dart
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:globilive/firebase_services/providers/agora_call_provider.dart';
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
      if (widget.isInitiator) {
        // Outgoing call - already started by provider
      } else {
        // Incoming call - need to accept
        _setupIncomingCall();
      }
    });
  }

  void _setupIncomingCall() {}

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
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Decline button
          FloatingActionButton(
            backgroundColor: Colors.red,
            onPressed: () {
              callProvider.rejectIncomingCall();
              Navigator.pop(context);
            },
            child: const Icon(Icons.call_end, size: 30),
          ),
          const SizedBox(width: 40),
          // Accept button (for incoming calls)
          if (!widget.isInitiator)
            FloatingActionButton(
              backgroundColor: Colors.green,
              onPressed: () async {
                await callProvider.acceptIncomingCall(
                  call: callProvider.incomingCall!,
                  context: context,
                  token: widget.token,
                );
              },
              child: const Icon(Icons.call, size: 30),
            ),
        ],
      );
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
