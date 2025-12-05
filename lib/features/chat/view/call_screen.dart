import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:globilive/firebase_services/providers/agora_call_provider.dart';
import 'package:provider/provider.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

class CallScreen extends StatefulWidget {
  final String chatId;
  final String token;
  final bool isVideo;
  final String receiverID;
  final String receiverName;
  final String? receiverProfileImage;

  const CallScreen({
    super.key,
    required this.chatId,
    required this.token,
    required this.isVideo,
    required this.receiverID,
    required this.receiverName,
    this.receiverProfileImage,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool _initialized = false;
  bool _callAccepted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      final callProvider = context.read<CallProvider>();
      callProvider
          .initAgora(appId: dotenv.env['APP_ID'] ?? '', isVideo: widget.isVideo)
          .then((_) {
            // For outgoing calls, auto-join
            if (!_callAccepted) return;
            callProvider.joinChannel(
              token: widget.token,
              channelId: widget.chatId,
              context: context,
              isVideoCall: widget.isVideo,
              receiverID: widget.receiverID,
              receiverName: widget.receiverName,
              receiverProfileImage: widget.receiverProfileImage,
            );
          });
      _initialized = true;
    }
  }

  @override
  void dispose() {
    final callProvider = context.read<CallProvider>();
    if (callProvider.joined) {
      callProvider.leaveChannel(
        channelId: widget.chatId,
        context: context,
        isVideoCall: widget.isVideo,
        receiverID: widget.receiverID,
        receiverName: widget.receiverName,
        receiverProfileImage: widget.receiverProfileImage,
      );
    }
    super.dispose();
  }

  void _acceptCall() {
    setState(() {
      _callAccepted = true;
    });
    final callProvider = context.read<CallProvider>();
    callProvider.joinChannel(
      token: widget.token,
      channelId: widget.chatId,
      context: context,
      isVideoCall: widget.isVideo,
      receiverID: widget.receiverID,
      receiverName: widget.receiverName,
      receiverProfileImage: widget.receiverProfileImage,
    );
  }

  void _declineCall() async {
    final callProvider = context.read<CallProvider>();
    if (callProvider.joined) {
      await callProvider.leaveChannel(
        channelId: widget.chatId,
        context: context,
        isVideoCall: widget.isVideo,
        receiverID: widget.receiverID,
        receiverName: widget.receiverName,
        receiverProfileImage: widget.receiverProfileImage,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, callProvider, _) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // Video view
              if (widget.isVideo)
                callProvider.remoteUid != null && _callAccepted
                    ? AgoraVideoView(
                        controller: VideoViewController.remote(
                          rtcEngine: callProvider.engine,
                          canvas: VideoCanvas(uid: callProvider.remoteUid),
                          connection: RtcConnection(channelId: widget.chatId),
                        ),
                      )
                    : const Center(
                        child: Text(
                          "Incoming Call...",
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      )
              else
                const Center(
                  child: Icon(Icons.call, size: 80, color: Colors.white),
                ),

              // Call controls
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _callAccepted || callProvider.joined
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Mute/unmute
                            IconButton(
                              icon: Icon(
                                callProvider.muted ? Icons.mic_off : Icons.mic,
                                color: Colors.white,
                              ),
                              onPressed: callProvider.toggleMute,
                            ),
                            const SizedBox(width: 20),
                            // End call
                            IconButton(
                              icon: const Icon(
                                Icons.call_end,
                                color: Colors.red,
                                size: 35,
                              ),
                              onPressed: _declineCall,
                            ),
                            if (widget.isVideo) ...[
                              const SizedBox(width: 20),
                              // Switch camera
                              IconButton(
                                icon: const Icon(
                                  Icons.switch_camera,
                                  color: Colors.white,
                                ),
                                onPressed: callProvider.switchCamera,
                              ),
                            ],
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Decline button
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                shape: const CircleBorder(),
                                padding: const EdgeInsets.all(20),
                              ),
                              onPressed: _declineCall,
                              child: const Icon(
                                Icons.call_end,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 40),
                            // Accept button
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: const CircleBorder(),
                                padding: const EdgeInsets.all(20),
                              ),
                              onPressed: _acceptCall,
                              child: const Icon(
                                Icons.call,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
