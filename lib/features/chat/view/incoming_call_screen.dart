import 'dart:async';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/firebase_services/providers/call_provider.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class IncomingCallScreen extends StatefulWidget {
  final Map<String, dynamic> callData;

  const IncomingCallScreen({super.key, required this.callData});

  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen> {
  Timer? _ringTimer;
  int _ringDuration = 0;
  bool _isHandlingCall = false;

  @override
  void initState() {
    super.initState();
    _startRingTimer();
    // _playRingtone(); // Uncomment when you implement audio
  }

  void _startRingTimer() {
    _ringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _ringDuration++;
      });

      // Auto decline after 45 seconds
      if (_ringDuration >= 45) {
        _declineCall(autoMissed: true);
      }
    });
  }

  Future<void> _acceptCall() async {
    if (_isHandlingCall) return;
    _isHandlingCall = true;

    try {
      _ringTimer?.cancel();

      // Cancel notification
      await FirebaseMessagingServices.cancelCallNotification(
        widget.callData['callId'],
      );

      // Navigate to call screen
      Navigator.pushReplacementNamed(
        context,
        AppRouteNames.callScreen,
        arguments: {
          'channelId': widget.callData['channelId'],
          'token': '', // TODO: Generate token here
          'isVideo': widget.callData['callType'] == 'video',
          'receiverID': widget.callData['callerId'],
          'receiverName': widget.callData['callerName'],
          'receiverProfileImage': widget.callData['callerImage'] ?? '',
          'isInitiator': false,
          'chatId': widget.callData['channelId'],
        },
      );
    } catch (e) {
      _isHandlingCall = false;
      Navigator.pop(context);
    }
  }

  Future<void> _declineCall({bool autoMissed = false}) async {
    if (_isHandlingCall) return;
    _isHandlingCall = true;

    try {
      _ringTimer?.cancel();

      // Cancel notification
      await FirebaseMessagingServices.cancelCallNotification(
        widget.callData['callId'],
      );

      // Update call status in Firestore
      final callProvider = context.read<CallProvider>();
      await callProvider.rejectIncomingCall();

      if (!autoMissed) {
        showSnackbar(message: 'Call declined');
      }

      Navigator.pop(context);
    } catch (e) {
      _isHandlingCall = false;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVideoCall = widget.callData['callType'] == 'video';

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.black87,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage:
                              widget.callData['callerImage'] != null
                              ? NetworkImage(widget.callData['callerImage']!)
                              : null,
                          child: widget.callData['callerImage'] == null
                              ? const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        widget.callData['callerName'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isVideoCall ? 'Video Call' : 'Audio Call',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Ringing... ${_ringDuration}s',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 50),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildControlButton(
                      icon: Icons.call_end,
                      backgroundColor: Colors.red,
                      label: 'Decline',
                      onPressed: () => _declineCall(),
                    ),
                    _buildControlButton(
                      icon: isVideoCall ? Icons.videocam : Icons.call,
                      backgroundColor: Colors.green,
                      label: 'Accept',
                      onPressed: () => _acceptCall(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color backgroundColor,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: backgroundColor.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(icon, size: 30, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }

  @override
  void dispose() {
    _ringTimer?.cancel();
    super.dispose();
  }
}
