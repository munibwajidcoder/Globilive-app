import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/fetch_token.dart';
import 'package:globilive/widgets/gifts_bottomsheet.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:globilive/features/single_live_stream/widgets/viewer_single_live_stream_header.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:globilive/routes/app_routes_names.dart'; // Added
import 'package:provider/provider.dart';
import '../../../../widgets/heart_pop_animation_widget.dart';
import 'package:globilive/core/utils/agora_utils.dart';


class ViewerSIngleLiveStreamScreen extends StatefulWidget {
  final StreamModel stream;
  const ViewerSIngleLiveStreamScreen({super.key, required this.stream});

  @override
  State<ViewerSIngleLiveStreamScreen> createState() =>
      _ViewerSIngleLiveStreamScreenState();
}

class _ViewerSIngleLiveStreamScreenState
    extends State<ViewerSIngleLiveStreamScreen> {
  final GlobalKey<HeartPopWidgetState> heartPopKey =
      GlobalKey<HeartPopWidgetState>();
  
  late TextEditingController _messageController;
  
  RtcEngine? _engine;
  bool _isJoined = false;
  int? _remoteUid;
  late final int _expectedHostUid;
  
  StreamSubscription? _streamSubscription;
  
  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _expectedHostUid = AgoraUtils.getDeterministicUid(widget.stream.hostId);
    _initAgora();
    _listenToStream();
  }

  void _listenToStream() {
    _streamSubscription = FirebaseFirestore.instance
        .collection('globiliveActiveStreams')
        .doc(widget.stream.id)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final updatedStream = StreamModel.fromMap(snapshot.data()!);
        if (updatedStream.type == StreamType.pk && mounted) {
          // If the host starts a PK battle, redirect to PK screen
          Navigator.pushReplacementNamed(
            context,
            AppRouteNames.viewerPkMatchScreen,
            arguments: updatedStream,
          );
        }
      } else {
        // Stream ended
        if (mounted) Navigator.pop(context);
      }
    });
  }


  Future<void> _initAgora() async {
    try {
      debugPrint("🛠️ Initializing Viewer Agora...");
      final user = context.read<UserManager>().currentUser;
      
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
      debugPrint("✅ Viewer Engine initialized");

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onConnectionStateChanged: (connection, state, reason) {
            debugPrint(
              "🔌 Viewer connection state: $state, reason: $reason, channel: ${connection.channelId}",
            );
          },
          onJoinChannelSuccess: (connection, elapsed) {
            if (mounted) setState(() => _isJoined = true);
            debugPrint("✅ Viewer successfully joined channel: ${connection.channelId}");
          },
          onUserJoined: (connection, uid, elapsed) {
            debugPrint("👤 Remote user joined: $uid");
            if (mounted) {
              setState(() {
                _remoteUid = uid;
              });
            }
          },
          onRemoteVideoStateChanged: (connection, remoteUid, state, reason, elapsed) {
            debugPrint("📹 Remote video state changed for $remoteUid: $state");
            if (state == RemoteVideoState.remoteVideoStateDecoding) {
              if (mounted) {
                setState(() {
                  _remoteUid = remoteUid;
                });
              }
            }
          },
          onUserOffline: (connection, uid, reason) {
            debugPrint("👋 Remote user offline: $uid");
            if (uid == _remoteUid) {
              if (mounted) setState(() => _remoteUid = null);
            }
          },
        ),
      );

      await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);
      await _engine!.enableVideo();
      await _engine!.enableAudio();
      debugPrint("✅ Viewer Video/Audio enabled");

      final numericUid = AgoraUtils.getDeterministicUid(user?.userId ?? '');
      
      // Viewers in Single Stream screen should always join the host's streamId
      final channelId = widget.stream.id;
      final token = await FetchToken().fetchAgoraToken(channelId, numericUid.toString());
      debugPrint("🎫 Viewer Token fetched for channel: $channelId");

      await _engine!.joinChannel(
        token: token,
        channelId: channelId,
        uid: numericUid,
        options: const ChannelMediaOptions(
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
          clientRoleType: ClientRoleType.clientRoleAudience,
        ),
      );
      debugPrint("🚀 Viewer joined channel: $channelId");
    } catch (e) {
      debugPrint("❌ Error initializing Viewer Agora: $e");
    }
  }

  void _sendLike() async {
    await FirebaseFirestore.instance
        .collection('globiliveActiveStreams')
        .doc(widget.stream.id)
        .update({
      'likes': FieldValue.increment(1),
    });
    heartPopKey.currentState?.playAnimation();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _streamSubscription?.cancel();
    _engine?.leaveChannel();
    _engine?.release();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      final user = context.read<UserManager>().currentUser;
      if (user == null) return;
      
      final msg = _messageController.text;
      _messageController.clear();
      
      await FirebaseFirestore.instance
          .collection('globiliveActiveStreams')
          .doc(widget.stream.id)
          .collection('comments')
          .add({
        'username': user.name ?? 'Unknown',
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
                  child: _isJoined && _engine != null && (_remoteUid != null || _expectedHostUid != 0)
                      ? AgoraVideoView(
                          controller: VideoViewController.remote(
                            rtcEngine: _engine!,
                            canvas: VideoCanvas(uid: _remoteUid ?? _expectedHostUid),
                            connection: RtcConnection(
                              channelId: widget.stream.id,
                            ),
                          ),
                        )
                      : Container(
                          color: Colors.black,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(color: Colors.white),
                                const SizedBox(height: 16),
                                Text(
                                  "Waiting for host...",
                                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),

                Column(
                  children: [
                    ViewerSIngleLiveStreamHeader(
                      scaffoldKey: scaffoldKey,
                      stream: widget.stream,
                    ),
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
                                    child: StreamBuilder<QuerySnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('globiliveActiveStreams')
                                          .doc(widget.stream.id)
                                          .collection('comments')
                                          .orderBy('createdAt', descending: true)
                                          .limit(50)
                                          .snapshots(),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) return const SizedBox.shrink();
                                        
                                        final comments = snapshot.data!.docs;
                                        return ListView.builder(
                                          shrinkWrap: true,
                                          reverse: true,
                                          itemCount: comments.length,
                                          itemBuilder: (context, index) {
                                            final data = comments[index].data() as Map<String, dynamic>;
                                            final isNotif = data['isSpecialEvent'] == true;
                                            final username = data['username'] ?? 'Unknown';
                                            final message = data['message'] ?? '';
                                            final profilePic = data['userProfile'] ?? '';

                                            final Color bubbleColor = isNotif
                                                ? AppColors.surfaceGrey.withOpacity(0.2)
                                                : colorScheme(context).primary;
                                            final Color textColor = isNotif
                                                ? colorScheme(context).surface
                                                : colorScheme(context).onPrimary;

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
                                                            colorScheme(context).surface,
                                                        child: Icon(
                                                          Icons.notifications_rounded,
                                                          size: 14,
                                                          color: colorScheme(context).onSurface,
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
                                                        style: textTheme(context)
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: AppColors.appYellow,
                                                              fontWeight: FontWeight.w600,
                                                              fontSize: 10,
                                                              letterSpacing: 0,
                                                            ),
                                                      ),
                                                    if (!isNotif)
                                                      const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Text(
                                                        message,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: textTheme(context)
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
                                                        padding: const EdgeInsets.only(left: 6),
                                                        child: Icon(
                                                          Icons.arrow_forward_ios_rounded,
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
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      height: 60,
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              textColor: colorScheme(context).onSurface,
                              controller: _messageController,
                              fillColor: colorScheme(context).surface,
                              borderColor: colorScheme(context).surface,
                              keyboardType: TextInputType.text,
                              hintText: 'Enter Comment here',
                              suffixIcon: IconButton(
                                onPressed: _sendMessage,
                                icon: Icon(
                                  Icons.send_rounded,
                                  color: AppColors.appPurple,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StartAnimationButton(
                            onPressed: _sendLike,
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) {
                                    return SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.7,
                                      child: GiftsBottomSheet(
                                        streamId: widget.stream.id,
                                      ),
                                    );
                                },
                              );
                            },
                            icon: SvgPicture.asset(AppIcon.giftScreenIcon),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Positioned(
                  right: -50,
                  bottom: 40,
                  child: IgnorePointer(child: HeartPopWidget(key: heartPopKey)),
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
