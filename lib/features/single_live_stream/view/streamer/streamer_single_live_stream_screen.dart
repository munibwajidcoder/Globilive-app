import 'dart:async';
import 'dart:io';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:globilive/firebase_services/services/fetch_token.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/single_live_stream/widgets/pk_invite_bottomsheet.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:globilive/features/single_live_stream/widgets/streamer_single_live_stream_header.dart';
import 'package:globilive/widgets/live_comments_bottomsheet.dart';
import 'package:globilive/widgets/stream_countdown_widget.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import '../../../../widgets/heart_pop_animation_widget.dart';

import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:globilive/core/utils/agora_utils.dart';
import 'package:globilive/firebase_services/services/pk_invite_service.dart';

import 'package:provider/provider.dart';
import 'package:globilive/features/explore/models/stream_model.dart';

class StreamerSingleLiveStreamWrapper extends StatefulWidget {
  const StreamerSingleLiveStreamWrapper({super.key});
  @override
  State<StreamerSingleLiveStreamWrapper> createState() =>
      _StreamerSingleLiveStreamWrapperState();
}

class _StreamerSingleLiveStreamWrapperState
    extends State<StreamerSingleLiveStreamWrapper> {
  int countdown = 3;
  bool showMainScreen = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown == 1) {
        timer.cancel();
        _startLiveStream();
      } else {
        setState(() {
          countdown--;
        });
      }
    });
  }

  Future<void> _startLiveStream() async {
    try {
      final user = context.read<UserManager>().currentUser;
      await context.read<LiveStreamProvider>().startStream(
            title: "${user?.name ?? 'Host'}'s Live",
            type: StreamType.live,
          );
      if (mounted) {
        setState(() {
          showMainScreen = true;
        });
        showSnackbar(message: "Your live stream has been started");
      }
    } catch (e) {
      showSnackbar(message: "Error starting stream: $e", isError: true);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<LiveStreamProvider>().endMyStream();
        }
      },
      child: showMainScreen
          ? const StreamerSIngleLiveStreamScreen()
          : StreamCountdown(countdown: countdown),
    );
  }
}

class StreamerSIngleLiveStreamScreen extends StatefulWidget {
  const StreamerSIngleLiveStreamScreen({super.key});
  @override
  State<StreamerSIngleLiveStreamScreen> createState() =>
      _StreamerSIngleLiveStreamScreenState();
}

class _StreamerSIngleLiveStreamScreenState
    extends State<StreamerSIngleLiveStreamScreen> {
  final GlobalKey<HeartPopWidgetState> heartPopKey =
      GlobalKey<HeartPopWidgetState>();
  TextEditingController _messageController = TextEditingController();

  RtcEngine? _engine;
  bool _isEngineInitialized = false;
  StreamSubscription? _inviteSubscription;
  StreamSubscription? _streamStatusSubscription;
  final PkInviteService _inviteService = PkInviteService();
  final DateTime _screenInitTime = DateTime.now();
  bool _isInviteDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _initAgora();
    _listenToStreamStatus();
    _listenForInvites();
  }

  void _listenForInvites() {
    final user = context.read<UserManager>().currentUser;
    if (user == null || user.userId == null) return;

    debugPrint("📡 Listening for PK invites for user: ${user.userId}");
    _inviteSubscription?.cancel();
    _inviteSubscription = _inviteService.listenForInvites(user.userId!).listen((invites) {
      if (invites.isNotEmpty && mounted && !_isInviteDialogShowing) {
        // Show the most recent pending invite that was created after we opened the screen
        final invite = invites.first;
        if (invite.createdAt.isAfter(_screenInitTime.subtract(const Duration(seconds: 1)))) {
          _showPkInviteDialog(invite);
        }
      }
    });
  }

  void _showPkInviteDialog(PkInvite invite) {
    _isInviteDialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: invite.inviterAvatar.isNotEmpty
                  ? NetworkImage(invite.inviterAvatar)
                  : null,
              child: invite.inviterAvatar.isEmpty
                  ? Icon(Icons.person, size: 40, color: AppColors.primary)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              "PK Battle Invite",
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "${invite.inviterName} wants to battle with you!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      _isInviteDialogShowing = false;
                      Navigator.pop(context);
                      await _inviteService.updateInviteStatus(
                          invite.id, PkInviteStatus.declined);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      side: BorderSide(color: Colors.grey[300]!),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("Decline"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      _isInviteDialogShowing = false;
                      Navigator.pop(context);
                      final liveProvider = context.read<LiveStreamProvider>();
                      await liveProvider.handleAcceptedInvite(invite);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Accept",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _listenToStreamStatus() {
    final streamId = context.read<LiveStreamProvider>().currentStreamId;
    if (streamId == null) return;

    debugPrint("📡 Listening to stream status for auto-navigation: $streamId");
    _streamStatusSubscription = FirebaseFirestore.instance
        .collection('globiliveActiveStreams')
        .doc(streamId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        if (data != null && data['type'] == StreamType.pk.name && mounted) {
          debugPrint("🔄 Stream status changed to PK. Navigating to PK Match Screen...");
          Navigator.pushReplacementNamed(
            context,
            AppRouteNames.streamerPkMatchScreen,
          );
        }
      }
    });
  }



  Future<void> _initAgora() async {
    try {
      debugPrint("🛠️ Initializing Agora...");
      
      // Request permissions
      final status = await [Permission.camera, Permission.microphone].request();
      debugPrint("📜 Permission status: $status");

      final streamId = context.read<LiveStreamProvider>().currentStreamId;
      if (streamId == null) {
        debugPrint("❌ No streamId found");
        return;
      }
      
      await dotenv.load(fileName: "agora_token_server/.env");
      final appId = dotenv.env['APP_ID'] ?? '';
      if (appId.isEmpty) {
        debugPrint("❌ APP_ID is empty in .env");
        return;
      }

      _engine = createAgoraRtcEngine();
      await _engine!.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );
      debugPrint("✅ Engine initialized");

      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      await _engine!.enableVideo();
      await _engine!.enableAudio();
      await _engine!.startPreview();
      debugPrint("✅ Video/Audio enabled and Preview started");

      final user = context.read<UserManager>().currentUser;
      final numericUid = AgoraUtils.getDeterministicUid(user?.userId ?? '');
      final token = await FetchToken().fetchAgoraToken(streamId, numericUid.toString());
      debugPrint("🎫 Token fetched: ${token.substring(0, 10)}...");

      await _engine!.joinChannel(
        token: token,
        channelId: streamId,
        uid: numericUid,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
        ),
      );
      debugPrint("🚀 Joined channel: $streamId as $numericUid");

      _captureAndUploadThumbnail();
      _startHeartbeat();
      _listenToLikes();

      if (mounted) {
        setState(() {
          _isEngineInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("❌ Error initializing Agora: $e");
    }
  }

  Timer? _heartbeatTimer;
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      final streamId = context.read<LiveStreamProvider>().currentStreamId;
      if (streamId != null) {
        context.read<LiveStreamProvider>().updateHeartbeat(streamId);
      }
    });
  }

  StreamSubscription? _likesSubscription;
  void _listenToLikes() {
    final streamId = context.read<LiveStreamProvider>().currentStreamId;
    if (streamId == null) return;

    _likesSubscription?.cancel();
    _likesSubscription = FirebaseFirestore.instance
        .collection('globiliveActiveStreams')
        .doc(streamId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        if (data != null && data.containsKey('likes')) {
          // Play heart animation when likes count increases
          heartPopKey.currentState?.playAnimation();
        }
      }
    });
  }

  Future<void> _captureAndUploadThumbnail() async {
    try {
      final streamId = context.read<LiveStreamProvider>().currentStreamId;
      if (streamId == null || _engine == null) return;

      // Wait a bit for the camera to stabilize
      await Future.delayed(const Duration(seconds: 3));

      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/thumb_$streamId.jpg';

      await _engine!.takeSnapshot(uid: 0, filePath: filePath);

      final file = File(filePath);
      if (!await file.exists()) return;

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('stream_thumbnails')
          .child('$streamId.jpg');

      await storageRef.putFile(file);
      final downloadUrl = await storageRef.getDownloadURL();

      if (mounted) {
        await context
            .read<LiveStreamProvider>()
            .updateStreamThumbnail(streamId, downloadUrl);
      } 

    } catch (e) {
      debugPrint("Error capturing thumbnail: $e");
    }
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _likesSubscription?.cancel();
    _messageController.dispose();
    _inviteSubscription?.cancel();
    _streamStatusSubscription?.cancel();
    _engine?.leaveChannel();
    _engine?.stopPreview();
    _engine?.release();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      final user = context.read<UserManager>().currentUser;
      final streamId = context.read<LiveStreamProvider>().currentStreamId;
      if (user == null || streamId == null) return;
      
      final msg = _messageController.text;
      _messageController.clear();
      
      await FirebaseFirestore.instance
          .collection('globiliveActiveStreams')
          .doc(streamId)
          .collection('comments')
          .add({
        'username': user.name ?? 'Host',
        'message': msg,
        'userProfile': user.profilePicture ?? '',
        'isSpecialEvent': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final streamId = context.watch<LiveStreamProvider>().currentStreamId;
    
    return SafeArea(
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Colors.black,
        body: SizedBox(
          child: Center(
            child: Stack(
              children: [
                SizedBox(
                  height: double.infinity,
                  width: double.infinity,
                  child: _isEngineInitialized && _engine != null
                      ? AgoraVideoView(
                          controller: VideoViewController(
                            rtcEngine: _engine!,
                            canvas: const VideoCanvas(uid: 0),
                          ),
                        )
                      : const Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
                Column(
                  children: [
                    SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Expanded(
                            child: SizedBox(
                              width: double.infinity,
                              child: Stack(
                                children: [
                                  SizedBox(
                                    height: 160,
                                    child: streamId == null ? const SizedBox.shrink() : StreamBuilder<QuerySnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('globiliveActiveStreams')
                                          .doc(streamId)
                                          .collection('comments')
                                          .orderBy('createdAt', descending: true)
                                          .limit(50)
                                          .snapshots(),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) return const SizedBox.shrink();
                                        
                                        final comments = snapshot.data!.docs;
                                        return ListView.builder(
                                          shrinkWrap: true,
                                          reverse: true, // Display latest at the bottom
                                          itemCount: comments.length,
                                          itemBuilder: (context, index) {
                                            final data = comments[index].data() as Map<String, dynamic>;
                                            final isNotif = data['isSpecialEvent'] == true;
                                            final username = data['username'] ?? 'Unknown';
                                            final message = data['message'] ?? '';
                                            final profilePic = data['userProfile'] ?? '';
                                            
                                            final Color bubbleColor = isNotif
                                                ? AppColors.surfaceGrey.withOpacity(0.2)
                                                : Theme.of(context).colorScheme.primary;
                                            final Color textColor = isNotif
                                                ? Theme.of(context).colorScheme.surface
                                                : Theme.of(context).colorScheme.onPrimary;

                                            return Align(
                                              alignment: Alignment.centerLeft,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 6,
                                                ),
                                                margin: const EdgeInsets.symmetric(
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: bubbleColor,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    if (isNotif)
                                                      CircleAvatar(
                                                        radius: 12,
                                                        backgroundColor:
                                                            Theme.of(context).colorScheme.surface,
                                                        child: Icon(
                                                          Icons
                                                              .notifications_rounded,
                                                          size: 14,
                                                          color: Theme.of(context).colorScheme.onSurface,
                                                        ),
                                                      )
                                                    else
                                                      CircleAvatar(
                                                        radius: 11,
                                                        backgroundImage: profilePic.isNotEmpty 
                                                            ? NetworkImage(profilePic) 
                                                            : null,
                                                        child: profilePic.isEmpty 
                                                            ? const Icon(Icons.person, size: 12) 
                                                            : null,
                                                      ),
                                                    const SizedBox(width: 6),
                                                    if (!isNotif)
                                                      Text(
                                                        username,
                                                        style: Theme.of(context).textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: AppColors
                                                                  .appYellow,
                                                              fontWeight:
                                                                  FontWeight.w600,
                                                              fontSize: 10,
                                                              letterSpacing: 0,
                                                            ),
                                                      ),
                                                    if (!isNotif)
                                                      const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Text(
                                                        message,
                                                        overflow:
                                                            TextOverflow.ellipsis,
                                                        style: Theme.of(context).textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              fontSize: 10,
                                                              letterSpacing: 0,
                                                              color: textColor,
                                                            ),
                                                      ),
                                                    ),
                                                    if (isNotif)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              left: 6,
                                                            ),
                                                        child: Icon(
                                                          Icons
                                                              .arrow_forward_ios_rounded,
                                                          size: 14,
                                                          color: textColor,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      height: 60,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 12,
                                ),
                                backgroundColor: AppColors.surfaceGrey
                                    .withOpacity(0.2),
                              ),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) =>
                                      const LiveCommentsBottomSheet(),
                                );
                              },
                              child: Text(
                                'All Comments',
                                style: textTheme(context).labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme(context).onPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 12,
                                ),
                                backgroundColor: AppColors.appRed,
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: const Text(
                                      "End Stream",
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    content: const Text(
                                      "Are you sure you want to end the stream?",
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Text(
                                          "No",
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          final liveProvider = context.read<LiveStreamProvider>();
                                          final navigator = Navigator.of(context, rootNavigator: true);
                                          final overlayContext = context;
                                          
                                          // Pop the dialog immediately
                                          navigator.pop();
                                          
                                          showSnackbar(message: "Ending stream...");
                                          
                                          try {
                                            await liveProvider.endMyStream();
                                            // Use a fresh context for navigation if possible, 
                                            // or the root navigator to be safe
                                            if (mounted) {
                                              Navigator.pushReplacementNamed(
                                                context,
                                                AppRouteNames.bottomNavScreen,
                                                arguments: 0,
                                              );
                                            }
                                          } catch (e) {
                                            debugPrint("Error ending stream: $e");
                                            showSnackbar(message: "Failed to end stream properly", isError: true);
                                          }
                                        },
                                        child: const Text(
                                          "Yes",
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.red,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: Text(
                                'End',
                                style: textTheme(context).labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme(context).onPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 12,
                                ),
                                backgroundColor: AppColors.surfaceGrey
                                    .withOpacity(0.2),
                              ),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) =>
                                      const PkBattleInviteBottomSheet(),
                                );
                              },
                              child: Text(
                                'Pk Battle',
                                style: textTheme(context).labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme(context).onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Positioned(
                  right: 10,
                  bottom: 50,
                  child: IgnorePointer(child: HeartPopWidget(key: heartPopKey)),
                ),
                // place header last so it paints above the grid and overlays
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: StreamerSIngleLiveStreamHeader(
                    scaffoldKey: scaffoldKey,
                  ),
                ),
              ],
            ),
          ),
        ),
        endDrawer: const LiveViewerDrawer(),
      ),
    );
  }
}
