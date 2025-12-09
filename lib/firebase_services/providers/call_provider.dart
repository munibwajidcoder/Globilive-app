// lib/firebase_services/providers/agora_call_provider.dart
import 'dart:async';
import 'dart:developer';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:globilive/firebase_services/model/conversation_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

enum CallState { idle, calling, ringing, connected, ended, failed }

enum CallType { audio, video }

class CallModel {
  final String callId;
  final String channelId;
  final String callerId;
  final String callerName;
  final String? callerImage;
  final String receiverId;
  final String receiverName;
  final String? receiverImage;
  final CallType type;
  final DateTime timestamp;
  CallState state;
  bool isIncoming;

  CallModel({
    required this.callId,
    required this.channelId,
    required this.callerId,
    required this.callerName,
    this.callerImage,
    required this.receiverId,
    required this.receiverName,
    this.receiverImage,
    required this.type,
    required this.timestamp,
    this.state = CallState.idle,
    this.isIncoming = false,
  });
}

class CallProvider extends ChangeNotifier {
  RtcEngine? _engine;
  int? _remoteUid;
  bool _joined = false;
  bool _muted = false;
  bool _speakerOn = true;
  bool _isVideoEnabled = true;
  bool _isFrontCamera = true;
  DateTime? _lastCallEndTime;
  CallState _callState = CallState.idle;
  CallModel? _currentCall;
  StreamSubscription? _callSubscription;

  // For incoming call handling
  CallModel? _incomingCall;
  Timer? _callTimer;
  int _callDuration = 0;

  // Flag to track engine initialization
  bool _engineInitialized = false;
  bool _isEngineBusy = false;

  int? get remoteUid => _remoteUid;
  bool get joined => _joined;
  bool get muted => _muted;
  bool get speakerOn => _speakerOn;
  bool get isVideoEnabled => _isVideoEnabled;
  bool get isFrontCamera => _isFrontCamera;
  CallState get callState => _callState;
  CallModel? get currentCall => _currentCall;
  CallModel? get incomingCall => _incomingCall;
  int get callDuration => _callDuration;
  RtcEngine? get engine => _engine;
  bool get isEngineInitialized => _engineInitialized;
  bool get isEngineBusy => _isEngineBusy;

  CallProvider(BuildContext context) {
    // Don't initialize here, initialize when needed
  }
  Future<void> _withEngineLock(Future<void> Function() action) async {
    if (_isEngineBusy) return;
    _isEngineBusy = true;
    try {
      await action();
    } finally {
      _isEngineBusy = false;
    }
  }

  Future<void> initializeEngine() async {
    await _withEngineLock(() async {
      if (_engineInitialized && _engine != null) {
        return;
      }

      try {
        await dotenv.load(fileName: "agora_token_server/.env");

        // Release previous engine if exists
        await _releaseEngine();

        _engine = createAgoraRtcEngine();

        await _engine!.initialize(
          RtcEngineContext(
            appId: dotenv.env['APP_ID'] ?? '',
            channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          ),
        );

        _setupEventHandlers();
        await _engine!.enableAudio();
        await _engine!.setAudioProfile(
          profile: AudioProfileType.audioProfileDefault,
          scenario: AudioScenarioType.audioScenarioChatroom,
        );

        // Disable video by default (will be enabled for video calls)
        await _engine!.disableVideo();

        _engineInitialized = true;
        log('Agora engine initialized successfully');
      } catch (e) {
        log('Error initializing Agora engine: $e');
        _engineInitialized = false;
        rethrow;
      }
    });
  }

  void _setupEventHandlers() {
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          log('Joined channel successfully: ${connection.channelId}');
          _joined = true;
          _callState = CallState.connected;
          _startCallTimer();
          notifyListeners();
        },
        onUserJoined: (connection, uid, elapsed) {
          log('Remote user joined: $uid');
          _remoteUid = uid;
          notifyListeners();
        },
        onUserOffline: (connection, uid, reason) {
          log('Remote user offline: $uid, reason: $reason');
          _remoteUid = null;
          if (_callState == CallState.connected) {
            log('Call ended because remote user went offline');
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_currentCall != null) {
                endCall();
              }
            });
          }
          notifyListeners();
        },
        onConnectionLost: (connection) {
          log('Connection lost to channel');
          _callState = CallState.failed;
          notifyListeners();
        },
        onError: (errorCode, message) {
          log('Agora error: $errorCode, $message');
          _callState = CallState.failed;
          notifyListeners();
        },
        onLeaveChannel: (connection, stats) {
          log('Left channel: ${connection.channelId}');
          _joined = false;
          _remoteUid = null;
          _stopCallTimer();
          notifyListeners();
        },
        onConnectionStateChanged: (connection, state, reason) {
          log('Connection state changed: $state, reason: $reason');
        },
      ),
    );
  }

  Future<void> startCall({
    required BuildContext context,
    required String receiverId,
    required String receiverName,
    required String? receiverProfileImage,
    required CallType callType,
    required String channelId,
    required String token,
  }) async {
    if (_callState != CallState.idle) {
      log('Cannot start call: already in a call');
      return;
    }
    if (_incomingCall != null && _incomingCall!.state == CallState.ringing) {
      log('Cannot start call: incoming call is active');
      return;
    }

    // Generate consistent channel ID based on users
    final user = context.read<UserManager>().currentUser!;
    final channelId = [user.userId, receiverId].join("_");
    await _withEngineLock(() async {
      log('Starting call...');
      if (_lastCallEndTime != null &&
          DateTime.now().difference(_lastCallEndTime!).inSeconds < 2) {
        throw Exception('Please wait 2 seconds before making another call');
      }

      if (_isEngineBusy) {
        log('Engine is busy, please wait...');
        throw Exception('Engine is busy. Please wait a moment.');
      }

      _isEngineBusy = true;

      try {
        // Ensure engine is initialized
        if (!_engineInitialized || _engine == null) {
          await initializeEngine();
        }

        // Reset any previous state
        await _resetCallState();

        final user = context.read<UserManager>().currentUser!;

        // Set up the current call model
        _currentCall = CallModel(
          callId: const Uuid().v4(),
          channelId: channelId,
          callerId: user.userId!,
          callerName: user.name!,
          callerImage: user.profilePicture,
          receiverId: receiverId,
          receiverName: receiverName,
          receiverImage: receiverProfileImage,
          type: callType,
          timestamp: DateTime.now(),
          state: CallState.calling,
          isIncoming: false,
        );

        _callState = CallState.calling;
        notifyListeners();

        if (_joined && _engine != null) {
          log('Already in a channel, leaving...');
          await _engine!.leaveChannel();
          await Future.delayed(
            const Duration(milliseconds: 800),
          ); // wait for clean state
          _joined = false;
        }

        // Enable/disable video based on call type
        if (callType == CallType.video) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
          log('Video enabled and preview started');
        } else {
          await _engine!.disableVideo();
          log('Video disabled for audio call');
        }

        // Set client role
        await _engine!.setClientRole(
          role: ClientRoleType.clientRoleBroadcaster,
        );
        log('Client role set to broadcaster');

        // Ensure channel is completely reset before joining
        await Future.delayed(const Duration(milliseconds: 200));
        await _joinChannel(token, channelId, user.userId!);

        log('Join channel initiated');
        await _createCallDocument(context, user);
        log('Call document created');
      } catch (e) {
        log('Error starting call: $e');
        _callState = CallState.failed;
        _currentCall = null;
        _isEngineBusy = false;
        notifyListeners();
        rethrow;
      } finally {
        _isEngineBusy = false;
      }
    });
  }

  int _generateAgoraUid(String uid) {
    try {
      // Generate a consistent UID from the user ID
      final hash = uid.hashCode.abs();
      // Agora UID should be between 1 and 2^32-1
      return (hash % 100000) + 1; // Ensure it's positive
    } catch (e) {
      // Fallback to timestamp-based UID
      return DateTime.now().millisecondsSinceEpoch % 100000;
    }
  }

  Future<void> safeReinitializeEngine() async {
    log('Safely reinitializing engine...');

    try {
      // First, ensure we're completely cleaned up
      await disposeEngine();

      // Wait a bit for cleanup to complete
      await Future.delayed(const Duration(milliseconds: 200));

      await initializeEngine();

      log('Engine reinitialized successfully');
    } catch (e) {
      log('Error reinitializing engine: $e');
      rethrow;
    }
  }

  Future<void> _joinChannel(String token, String channelId, String uid) async {
    await _withEngineLock(() async {
      try {
        log('Joining channel: $channelId');

        if (_joined) {
          log('Already joined to a channel, forcing leave...');
          await _engine!.leaveChannel();
          await Future.delayed(const Duration(milliseconds: 1000));
          _joined = false;
        }

        int agoraUid = _generateAgoraUid(uid);
        log('Generated Agora UID: $agoraUid');

        // Join with proper state management
        await _engine!.joinChannel(
          token: token,
          channelId: channelId,
          uid: agoraUid,
          options: ChannelMediaOptions(
            channelProfile: ChannelProfileType.channelProfileCommunication,
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
          ),
        );

        log('Join channel request sent successfully');
      } catch (e) {
        log('Error joining channel: $e');
        // Reset state on error
        _joined = false;
        rethrow;
      }
    });
  }

  Future<void> _createCallDocument(
    BuildContext context,
    UserModel currentUser,
  ) async {
    if (_currentCall == null) return;

    final callDoc = FirebaseFirestore.instance
        .collection('globiliveCalls')
        .doc(_currentCall!.callId);

    await callDoc.set({
      'callId': _currentCall!.callId,
      'channelId': _currentCall!.channelId,
      'callerId': _currentCall!.callerId,
      'callerName': _currentCall!.callerName,
      'callerImage': _currentCall!.callerImage,
      'receiverId': _currentCall!.receiverId,
      'receiverName': _currentCall!.receiverName,
      'receiverImage': _currentCall!.receiverImage,
      'type': _currentCall!.type == CallType.audio
          ? 'audio_call'
          : 'video_call',
      'state': 'calling',
      'timestamp': FieldValue.serverTimestamp(),
      'isIncoming': true,
    }, SetOptions(merge: true));
    await sendCallNotification(
      receiverId: _currentCall!.receiverId,
      receiverName: _currentCall!.receiverName,
      receiverProfileImage: _currentCall!.receiverImage,
      callType: _currentCall!.type,
      channelId: _currentCall!.channelId,
      callerImage: _currentCall!.callerImage,
    );

    await _sendCallMessage();

    _callSubscription = callDoc.snapshots().listen((snapshot) {
      if (!snapshot.exists) return;

      final data = snapshot.data()!;
      final state = data['state'];

      log('Call state update from Firestore: $state');

      switch (state) {
        case 'accepted':
          log('Call accepted by receiver');
          break;
        case 'rejected':
          log('Call rejected by receiver');
          _rejectIncomingCall();
          break;
        case 'ended':
          log('Call ended from Firestore');
          endCall();
          break;
        case 'missed':
          log('Call missed (timeout)');
          _missCall();
          break;
      }
    });

    // Set timeout for unanswered call (45 seconds)
    Future.delayed(const Duration(seconds: 45), () {
      if (_callState == CallState.calling || _callState == CallState.ringing) {
        log('Call timeout after 45 seconds');
        _missCall();
      }
    });
  }

  Future<void> acceptIncomingCall({
    required BuildContext context,
    required CallModel call,
    required String token,
  }) async {
    await _withEngineLock(() async {
      log('Accepting incoming call...');

      // Ensure engine is initialized
      if (!_engineInitialized || _engine == null) {
        await initializeEngine();
      }

      // Reset any previous state
      await _resetCallState();

      _currentCall = call;
      _currentCall!.state = CallState.connected;
      _callState = CallState.connected;

      final user = context.read<UserManager>().currentUser!;

      try {
        // Enable video if video call
        if (call.type == CallType.video) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
          log('Video enabled for incoming video call');
        }

        await _engine!.setClientRole(
          role: ClientRoleType.clientRoleBroadcaster,
        );
        await _joinChannel(token, call.channelId, user.userId!);

        // Update call document
        await FirebaseFirestore.instance
            .collection('globiliveCalls')
            .doc(call.callId)
            .update({
              'state': 'accepted',
              'answeredAt': FieldValue.serverTimestamp(),
            });

        _startCallTimer();
        log('Incoming call accepted successfully');
      } catch (e) {
        log('Error accepting incoming call: $e');
        _callState = CallState.failed;
        _currentCall = null;
        rethrow;
      } finally {
        notifyListeners();
      }
    });
  }

  void _rejectIncomingCall() {
    log('Rejecting incoming call');
    _cleanupCall();
  }

  Future<void> _missCall() async {
    log('Marking call as missed');
    if (_currentCall != null) {
      try {
        await FirebaseFirestore.instance
            .collection('globiliveCalls')
            .doc(_currentCall!.callId)
            .update({
              'state': 'missed',
              'endedAt': FieldValue.serverTimestamp(),
            });
      } catch (e) {
        log('Error marking call as missed: $e');
      }
    }
    _cleanupCall();
  }

  Future<void> rejectIncomingCall() async {
    log('Rejecting incoming call from UI');
    if (_currentCall == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('globiliveCalls')
          .doc(_currentCall!.callId)
          .update({
            'state': 'rejected',
            'endedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      log('Error rejecting call: $e');
    }

    _cleanupCall();
  }

  Future<void> endCall() async {
    await _withEngineLock(() async {
      log('Ending call...');

      if (_currentCall == null && _callState == CallState.idle) {
        log('No active call to end');
        return;
      }

      try {
        // Stop call timer first
        _stopCallTimer();

        // Cancel Firestore subscription
        _callSubscription?.cancel();
        _callSubscription = null;

        // Update Firestore call document if we have a call
        if (_currentCall != null) {
          log('Updating Firestore call document...');
          await FirebaseFirestore.instance
              .collection('globiliveCalls')
              .doc(_currentCall!.callId)
              .update({
                'state': 'ended',
                'endedAt': FieldValue.serverTimestamp(),
                'duration': _callDuration,
              });
        }

        // Leave Agora channel if joined
        if (_joined && _engine != null) {
          log('Leaving Agora channel...');
          try {
            await _engine!.leaveChannel();
            await Future.delayed(
              const Duration(milliseconds: 300),
            ); // Wait for cleanup
          } catch (e) {
            log('Error leaving channel: $e');
          }
          _joined = false;
        }

        // Stop preview if video call
        if (_engine != null) {
          try {
            await _engine!.stopPreview();
          } catch (e) {
            log('Error stopping preview: $e');
          }
        }

        log('Call ended successfully');
      } catch (e) {
        log('Error ending call: $e');
      } finally {
        // Always cleanup local state
        _cleanupCall();
      }
    });
  }

  Future<void> _sendCallMessage() async {
    if (_currentCall == null) return;

    final callType = _currentCall!.type == CallType.audio
        ? 'Audio Call'
        : 'Video Call';
    final message = '$callType - ${_formatDuration(_callDuration)}';

    final chatRef = FirebaseFirestore.instance
        .collection('globiliveChatroom')
        .doc(_currentCall!.channelId)
        .collection('globiliveChats');

    await chatRef.add({
      'sendBy': _currentCall!.callerName,
      'message': message,
      'time': FieldValue.serverTimestamp(),
      'type': _currentCall!.type == CallType.audio ? 'audio' : 'video',
      'senderId': _currentCall!.callerId,
      'deletedFor': [],
      'callDuration': _callDuration,
    });

    // Update conversations
    await _updateConversations();
  }

  Future<void> _updateConversations() async {
    if (_currentCall == null) return;

    final conversationsRef = FirebaseFirestore.instance.collection(
      'globiliveConversations',
    );

    final callType = _currentCall!.type == CallType.audio
        ? 'Audio Call'
        : 'Video Call';
    final message = '$callType - ${_formatDuration(_callDuration)}';

    final snapshot = await conversationsRef
        .where('chatId', isEqualTo: _currentCall!.channelId)
        .get();

    if (snapshot.docs.isEmpty) {
      await _createConversationEntries();
    } else {
      // Update existing conversations
      for (var doc in snapshot.docs) {
        final data = doc.data();
        bool isReceiver = data['userId'] != _currentCall!.callerId;

        await conversationsRef.doc(doc.id).update({
          'lastmessage': message,
          'lastmessagetype': callType.toLowerCase(),
          'time': FieldValue.serverTimestamp(),
          'unreadCount': isReceiver ? (data['unreadCount'] ?? 0) + 1 : 0,
        });
      }
    }
  }

  Future<void> _createConversationEntries() async {
    final userManager = Provider.of<UserManager>(
      NavigationService.navigatorKey.currentContext!,
      listen: false,
    );

    final user = userManager.currentUser;
    if (user == null || _currentCall == null) return;

    final conversationsRef = FirebaseFirestore.instance.collection(
      'globiliveConversations',
    );
    final uid = Uuid();
    final callType = _currentCall!.type == CallType.audio
        ? 'Audio Call'
        : 'Video Call';

    // Conversation for caller
    final callerConversation = ConversationModel(
      chatId: _currentCall!.channelId,
      friendId: _currentCall!.receiverId,
      friendName: _currentCall!.receiverName,
      id: uid.v4(),
      lastmessage: '$callType - ${_formatDuration(_callDuration)}',
      lastmessagetype: callType.toLowerCase(),
      time: DateTime.now(),
      userId: user.userId!,
      friendProfileImage: _currentCall!.receiverImage,
      unreadCount: 0,
    );

    // Conversation for receiver
    final receiverConversation = ConversationModel(
      chatId: _currentCall!.channelId,
      friendId: user.userId!,
      friendName: user.name!,
      friendProfileImage: user.profilePicture,
      id: uid.v4(),
      lastmessage: '$callType - ${_formatDuration(_callDuration)}',
      lastmessagetype: callType.toLowerCase(),
      time: DateTime.now(),
      userId: _currentCall!.receiverId,
      unreadCount: 1,
    );

    await conversationsRef
        .doc(callerConversation.id)
        .set(callerConversation.toMap());
    await conversationsRef
        .doc(receiverConversation.id)
        .set(receiverConversation.toMap());
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _callDuration++;
      notifyListeners();
    });
  }

  void _stopCallTimer() {
    _callTimer?.cancel();
    _callTimer = null;
    _callDuration = 0;
  }

  Future<void> _releaseEngine() async {
    try {
      if (_engine != null) {
        if (_joined) {
          await _engine!.leaveChannel();
          _joined = false;
        }

        await _engine!.stopPreview();
        await _engine!.release();
        _engine = null;
        _engineInitialized = false;
      }
    } catch (e) {
      log('Error releasing engine: $e');
    }
  }

  Future<void> _resetCallState() async {
    log('Resetting call state...');

    // Cancel any pending operations
    _stopCallTimer();
    _callSubscription?.cancel();
    _callSubscription = null;

    // Reset state variables
    _currentCall = null;
    _incomingCall = null;
    _callState = CallState.idle;
    _remoteUid = null;
    _muted = false;
    _speakerOn = true;
    _isVideoEnabled = true;
    _isFrontCamera = true;
    _callDuration = 0;

    // Don't leave channel here - let endCall handle it
    // This prevents race conditions

    log('Call state reset completed');
  }

  void _cleanupCall() {
    log('Cleaning up call...');
    _stopCallTimer();

    _callSubscription?.cancel();
    _callSubscription = null;

    _currentCall = null;
    _incomingCall = null;
    _callState = CallState.idle;
    _joined = false;
    _remoteUid = null;
    _muted = false;
    _speakerOn = true;
    _isVideoEnabled = true;
    _isFrontCamera = true;
    _callDuration = 0;

    notifyListeners();
  }

  void toggleMute() {
    _muted = !_muted;
    _engine!.muteLocalAudioStream(_muted);
    notifyListeners();
  }

  void toggleSpeaker() {
    _speakerOn = !_speakerOn;
    _engine!.setEnableSpeakerphone(_speakerOn);
    notifyListeners();
  }

  void toggleVideo() {
    _isVideoEnabled = !_isVideoEnabled;
    _engine!.enableLocalVideo(_isVideoEnabled);
    notifyListeners();
  }

  void switchCamera() {
    _isFrontCamera = !_isFrontCamera;
    _engine!.switchCamera();
    notifyListeners();
  }

  Future<void> disposeEngine() async {
    log('Disposing Agora engine...');
    try {
      _stopCallTimer();

      _callSubscription?.cancel();
      _callSubscription = null;

      if (_engine != null) {
        if (_joined) {
          await _engine!.leaveChannel();
          _joined = false;
        }

        await _engine!.stopPreview();
        await _engine!.release();
        _engine = null;
      }

      _engineInitialized = false;

      _cleanupCall();

      log('Agora engine disposed successfully');
    } catch (e) {
      log('Error disposing Agora engine: $e');
    }
  }

  Future<void> sendCallNotification({
    required String receiverId,
    required String receiverName,
    required String? receiverProfileImage,
    required CallType callType,
    required String channelId,
    required String? callerImage,
  }) async {
    if (_currentCall == null) return;

    try {
      await FirebaseMessagingServices.sendCallNotification(
        receiverId: receiverId,
        callId: _currentCall!.callId,
        callerName: _currentCall!.callerName,
        callType: callType == CallType.video ? 'video' : 'audio',
        channelId: channelId,
        callerId: _currentCall!.callerId,
        callerImage: callerImage,
      );

      log('Call notification sent to $receiverId');
    } catch (e) {
      log('Error sending call notification: $e');
    }
  }

  void handleIncomingCall(Map<String, dynamic> callData) {
    log('Handling incoming call: ${callData['callId']}');

    _incomingCall = CallModel(
      callId: callData['callId'],
      channelId: callData['channelId'],
      callerId: callData['callerId'],
      callerName: callData['callerName'],
      callerImage: callData['callerImage'],
      receiverId: callData['receiverId'],
      receiverName: callData['receiverName'],
      receiverImage: callData['receiverImage'],
      type: callData['type'] == 'audio_call' ? CallType.audio : CallType.video,
      timestamp: DateTime.now(),
      state: CallState.ringing,
      isIncoming: true,
    );

    _callState = CallState.ringing;
    notifyListeners();
  }

  Future<void> prepareForNewCall() async {
    log('Preparing for new call...');

    if (_isEngineBusy) {
      log('Engine is busy, waiting...');
      await Future.delayed(const Duration(milliseconds: 500));
    }

    _isEngineBusy = true;

    try {
      // If in any call state, end it properly
      if (_callState != CallState.idle && _currentCall != null) {
        log('Ending previous call before new call');
        await endCall();
        await Future.delayed(
          const Duration(milliseconds: 1000),
        ); // Important delay
      }

      // Reset all state
      await _resetCallState();

      // Ensure engine is initialized
      if (!_engineInitialized) {
        log('Engine not initialized, initializing...');
        await initializeEngine();
      }

      // Leave channel if somehow still joined
      if (_joined && _engine != null) {
        log('Still joined to channel, leaving...');
        await _engine!.leaveChannel();
        await Future.delayed(const Duration(milliseconds: 500));
        _joined = false;
      }

      log('Preparation completed successfully');
    } catch (e) {
      log('Error in prepareForNewCall: $e');
      rethrow;
    } finally {
      _isEngineBusy = false;
    }
  }

  @override
  void dispose() {
    disposeEngine();
    super.dispose();
  }
}

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
}
