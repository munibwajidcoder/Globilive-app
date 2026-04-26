import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/features/pk_battle_stream/models/match_model.dart';
import 'package:globilive/features/pk_battle_stream/view/viewer/viewer_pk_match_screen.dart';
import 'package:globilive/features/pk_battle_stream/widgets/group_battle_selector_widget.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/live_comments_bottomsheet.dart';
import 'package:globilive/features/pk_battle_stream/view/streamer/streamer_pk_battle_match_header.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/pk_match_screen_provider.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'dart:math';
import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:globilive/firebase_services/services/fetch_token.dart';
import 'package:globilive/core/utils/agora_utils.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:globilive/firebase_services/services/pk_invite_service.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:globilive/widgets/custom_snackbar.dart';


class StreamerPkMatchWrapper extends StatefulWidget {
  const StreamerPkMatchWrapper({super.key});

  @override
  State<StreamerPkMatchWrapper> createState() => _StreamerPkMatchWrapperState();
}

class _StreamerPkMatchWrapperState extends State<StreamerPkMatchWrapper> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _startStream();
  }

  Future<void> _startStream() async {
    final provider = context.read<LiveStreamProvider>();
    if (provider.currentStreamId == null) {
      await provider.startStream(
        title: "${context.read<UserManager>().currentUser?.name ?? 'Host'}'s PK Battle",
        type: StreamType.pk,
      );
    }
    if (mounted) {
      setState(() {
        _initialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return const StreamerPkMatchScreen();
  }
}

class StreamerPkMatchScreen extends StatefulWidget {
  const StreamerPkMatchScreen({super.key});

  @override
  State<StreamerPkMatchScreen> createState() => StreamerPkMatchScreenState();
}

class StreamerPkMatchScreenState extends State<StreamerPkMatchScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int endTime;
  // Removed dummy _messages – chat is driven by Firestore StreamBuilder
  final ScrollController _commentScrollController = ScrollController();
  bool isGroupBattle = false;

  // Nullable slots: null = empty (shows Invite button), non-null = filled
  BattleUserModel? _mySlot0;   // host (me)
  BattleUserModel? _mySlot1;   // my invited guest
  BattleUserModel? _oppSlot0;  // opponent anchor
  BattleUserModel? _oppSlot1;  // opponent's guest

  MatchModal? matchup;
  RtcEngine? _engine;
  bool _isEngineInitialized = false;
  int? _remoteUid;
  List<int> _remoteUids = [];
  String? _joinedChannelId;
  Timer? _heartbeatTimer;
  StreamSubscription? _inviteSubscription;
  StreamSubscription? _sentInviteSubscription;
  StreamSubscription? _streamSubscription;
  final PkInviteService _inviteService = PkInviteService();
  bool _isWaitingForAcceptance = false;

  @override
  void initState() {
    super.initState();
    endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 60 * 10;
    _initAgora();
    _loadHostProfile();
  }

  void _listenForSentInviteResult(String inviteId, BattleUserModel invitedUser) {
    _sentInviteSubscription?.cancel();
    _sentInviteSubscription = _inviteService.listenToInvite(inviteId).listen((invite) async {
      if (invite == null || !mounted) return;
      if (invite.status == PkInviteStatus.accepted) {
        setState(() {
          _isWaitingForAcceptance = false;
          _oppSlot0 = invitedUser;
          matchup = MatchModal(
            leftUserImage: _mySlot0?.avatar ?? '',
            rightUserImage: invitedUser.avatar,
            leftUserName: _mySlot0?.name ?? 'Me',
            rightUserName: invitedUser.name,
            leftUserVotes: matchup?.leftUserVotes ?? 0,
            rightUserVotes: matchup?.rightUserVotes ?? 0,
          );
        });
        await context.read<LiveStreamProvider>().linkStreamToPk(
          pkChannelId: context.read<LiveStreamProvider>().currentStreamId ?? '',
          opponentName: invitedUser.name,
          opponentImage: invitedUser.avatar,
          opponentId: invitedUser.uid,
        );
        if (mounted) {
          showSnackbar(message: "${invitedUser.name} accepted your PK invite");
        }
        await _sentInviteSubscription?.cancel();
      } else if (invite.status == PkInviteStatus.declined) {
        if (mounted) {
          setState(() {
            _isWaitingForAcceptance = false;
            _oppSlot0 = null;
          });
          showSnackbar(message: "${invitedUser.name} declined your invite", isError: true);
        }
        await _sentInviteSubscription?.cancel();
      }
    });
  }


  Future<void> _joinInviterChannel(PkInvite invite) async {
    // If we are already in a channel, leave it
    await _engine?.leaveChannel();
    
    final numericUid = AgoraUtils.getDeterministicUid(context.read<UserManager>().currentUser?.userId ?? '');
    final token = await FetchToken().fetchAgoraToken(invite.channelId, numericUid.toString());

    await _engine!.joinChannel(
      token: token,
      channelId: invite.channelId,
      uid: numericUid,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
      ),
    );
    
    if (mounted) {
      setState(() {
        isGroupBattle = false;
        _oppSlot0 = BattleUserModel(
          name: invite.inviterName,
          avatar: invite.inviterAvatar,
          uid: invite.inviterId,
        );
        
        matchup = MatchModal(
          leftUserImage: _mySlot0?.avatar ?? '',
          rightUserImage: invite.inviterAvatar,
          leftUserName: _mySlot0?.name ?? 'Me',
          rightUserName: invite.inviterName,
          leftUserVotes: 0,
          rightUserVotes: 0,
        );
      });
    }
  }

  /// Load the current user's real Firestore profile for mySlot0.
  Future<void> _loadHostProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .doc(uid)
          .get();
      final data = doc.data();
      if (data != null && mounted) {
        setState(() {
          _mySlot0 = BattleUserModel(
            name: data['name'] ?? data['displayName'] ?? 'Me',
            avatar: data['profilePicture'] ?? '',
            uid: uid,
          );
        });
      }
    } catch (_) {}
  }

  Future<void> _initAgora() async {
    debugPrint("🛠️ PK: Initializing Agora for PK battle...");
    try {
      // Small delay to ensure the previous engine is fully released
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Request permissions
      final permissions = await [Permission.camera, Permission.microphone].request();
      final cameraGranted = permissions[Permission.camera]?.isGranted ?? false;
      final micGranted = permissions[Permission.microphone]?.isGranted ?? false;
      if (!cameraGranted || !micGranted) {
        debugPrint("❌ PK permissions denied. camera=$cameraGranted mic=$micGranted");
        return;
      }

      final streamId = context.read<LiveStreamProvider>().currentStreamId;
      if (streamId == null) {
        debugPrint("No stream ID found for PK battle");
        return;
      }

      await dotenv.load(fileName: "agora_token_server/.env");
      final appId = dotenv.env['APP_ID'] ?? '';
      if (appId.isEmpty) {
        debugPrint("❌ APP_ID missing for PK stream");
        return;
      }
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onConnectionStateChanged: (connection, state, reason) {
            debugPrint("🔌 PK connection state: $state reason: $reason channel: ${connection.channelId}");
          },
          onError: (err, msg) {
            debugPrint("❌ PK Agora error: $err, $msg");
          },
          onJoinChannelSuccess: (connection, elapsed) {
            debugPrint("Successfully joined Agora channel: ${connection.channelId}");
          },
          onUserJoined: (connection, uid, elapsed) {
            debugPrint("Remote user joined: $uid");
            if (mounted) {
              setState(() {
                if (!_remoteUids.contains(uid)) {
                  _remoteUids.add(uid);
                }
                
                // If we know our opponent's UID, only set _remoteUid if it matches
                if (_oppSlot0 != null && _oppSlot0!.uid.isNotEmpty) {
                  final deterministicUid = AgoraUtils.getDeterministicUid(_oppSlot0!.uid);
                  if (uid == deterministicUid) {
                    _remoteUid = uid;
                    debugPrint("🎯 Confirmed opponent joined: $uid");
                  }
                } else {
                  // Fallback for when opponent data isn't loaded yet
                  if (_remoteUid == null) _remoteUid = uid;
                }
              });
            }
          },
          onRemoteVideoStateChanged: (connection, remoteUid, state, reason, elapsed) {
            debugPrint("📹 PK remote video state: uid=$remoteUid state=$state reason=$reason");
            if (state == RemoteVideoState.remoteVideoStateDecoding && mounted) {
              setState(() {
                if (!_remoteUids.contains(remoteUid)) {
                  _remoteUids.add(remoteUid);
                }
                _remoteUid ??= remoteUid;
              });
            }
          },
          onUserOffline: (connection, uid, reason) {
            debugPrint("Remote user offline: $uid");
            if (mounted) {
              setState(() {
                _remoteUids.remove(uid);
                if (_remoteUid == uid) {
                  _remoteUid = _remoteUids.isNotEmpty ? _remoteUids.first : null;
                }
              });
            }
          },
        ),
      );

      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      await _engine!.enableVideo();
      await _engine!.enableAudio();
      await _engine!.enableLocalVideo(true);
      await _engine!.enableLocalAudio(true);
      try {
        // Some devices/ROMs return Agora -3 for speakerphone toggle in live mode.
        // Do not fail PK initialization because of this non-critical call.
        await _engine!.setEnableSpeakerphone(true);
      } catch (e) {
        debugPrint("⚠️ PK speakerphone toggle skipped: $e");
      }
      await _engine!.startPreview();
      debugPrint("✅ PK: Engine initialized and preview started");
      if (mounted) {
        setState(() {
          _isEngineInitialized = true;
        });
      }

      final user = context.read<UserManager>().currentUser;
      final numericUid = AgoraUtils.getDeterministicUid(user?.userId ?? '');
      
      // Fetch the latest stream data to see if we should join a PK channel
      String channelId = streamId;
      try {
        final streamDoc = await FirebaseFirestore.instance
            .collection('globiliveActiveStreams')
            .doc(streamId)
            .get();
        if (streamDoc.exists) {
          final data = streamDoc.data();
          if (data != null && data['pkChannelId'] != null) {
            channelId = data['pkChannelId'];
            debugPrint("🔗 Joining PK channel: $channelId (Original: $streamId)");
            _syncOpponentFromStreamData(data);
          }
        }
      } catch (e) {
        debugPrint("Error fetching PK channel info: $e");
      }

      final token = await FetchToken().fetchAgoraToken(channelId, numericUid.toString());

      await _engine!.joinChannel(
        token: token,
        channelId: channelId,
        uid: numericUid,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
        ),
      );
      debugPrint("🚀 PK: Joined channel: $channelId as $numericUid");

      if (mounted) {
        setState(() {
          _joinedChannelId = channelId;
        });

        _listenToStreamUpdates(streamId);
        _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
          if (mounted) {
            context.read<LiveStreamProvider>().updateHeartbeat(streamId);
          }
        });
      }
    } catch (e) {
      debugPrint("❌ PK: Error initializing Agora for PK: $e");
    }
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _inviteSubscription?.cancel();
    _sentInviteSubscription?.cancel();
    _streamSubscription?.cancel();
    _engine?.leaveChannel();
    _engine?.release();
    super.dispose();
  }

  void _syncOpponentFromStreamData(Map<String, dynamic> data) {
    final opponentName = (data['opponentName'] ?? '').toString();
    final opponentImage = (data['opponentImage'] ?? '').toString();
    final opponentId = (data['opponentId'] ?? '').toString();

    if (opponentName.isEmpty && opponentImage.isEmpty && opponentId.isEmpty) {
      return;
    }

    if (!mounted) return;
    setState(() {
      _oppSlot0 = BattleUserModel(
        name: opponentName.isNotEmpty ? opponentName : 'Opponent',
        avatar: opponentImage,
        uid: opponentId,
      );
      matchup = MatchModal(
        leftUserImage: _mySlot0?.avatar ?? '',
        rightUserImage: opponentImage,
        leftUserName: _mySlot0?.name ?? 'Me',
        rightUserName: opponentName.isNotEmpty ? opponentName : 'Opponent',
        leftUserVotes: matchup?.leftUserVotes ?? 0,
        rightUserVotes: matchup?.rightUserVotes ?? 0,
      );
    });
  }

  void _listenToStreamUpdates(String streamId) {
    _streamSubscription?.cancel();
    _streamSubscription = FirebaseFirestore.instance
        .collection('globiliveActiveStreams')
        .doc(streamId)
        .snapshots()
        .listen((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return;
      _syncOpponentFromStreamData(data);
    });
  }

  Widget _buildPkUserGrid(
    BuildContext context, {
    required String imageUrl,
    required String userName,
    required bool isLeft,
  }) {
    final theme = Theme.of(context);
    final double gridWidth = MediaQuery.of(context).size.width / 2;
    final double gridHeight = 300;
    final Color borderColor = isLeft
        ? AppColors.lightYellow
        : Colors.lightBlueAccent;

    if (!isLeft &&
        _oppSlot0 == null &&
        (userName.isEmpty || userName == 'Waiting...')) {
      return GestureDetector(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => GroupBattleSelector(
              onSelected: (selected) async {
                final me = context.read<UserManager>().currentUser;
                final channelId = context.read<LiveStreamProvider>().currentStreamId;
                
                if (me == null || channelId == null) {
                  showSnackbar(message: "Stream not initialized", isError: true);
                  return;
                }

                try {
                  setState(() {
                    _isWaitingForAcceptance = true;
                    _oppSlot0 = selected; // Shows profile picture immediately
                    matchup = MatchModal(
                      leftUserImage: _mySlot0?.avatar ?? "",
                      rightUserImage: selected.avatar,
                      leftUserName: _mySlot0?.name ?? "Me",
                      rightUserName: selected.name,
                      leftUserVotes: 0,
                      rightUserVotes: 0,
                    );
                  });

                  final inviteId = await _inviteService.sendInvite(
                    inviterId: me.userId!,
                    inviterName: me.name ?? 'Host',
                    inviterAvatar: me.profilePicture ?? '',
                    inviteeId: selected.uid,
                    inviteeName: selected.name,
                    inviteeAvatar: selected.avatar,
                    channelId: channelId,
                  );

                  _listenForSentInviteResult(inviteId, selected);
                  showSnackbar(message: "Invite sent to ${selected.name}");
                } catch (e) {
                  showSnackbar(message: "Failed to send invite: $e", isError: true);
                  setState(() {
                    _isWaitingForAcceptance = false;
                    _oppSlot0 = null;
                  });
                }
              },
            ),
          );
        },
        child: Container(
          width: gridWidth,
          height: gridHeight,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 2),
            color: Colors.black.withOpacity(0.35),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: borderColor.withOpacity(0.3),
                  child: Icon(Icons.person_add, color: borderColor, size: 22),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: borderColor.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Invite',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: gridWidth,
      height: gridHeight,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Stack(
        children: [
          if (isLeft && _isEngineInitialized && _engine != null)
            Builder(builder: (context) {
              debugPrint("📹 PK: Rendering local video grid (isLeft=true)");
              return Positioned.fill(
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine!,
                    canvas: const VideoCanvas(
                      uid: 0,
                      renderMode: RenderModeType.renderModeHidden,
                    ),
                  ),
                ),
              );
            })
          else if (!isLeft && _isEngineInitialized && _engine != null)
            Builder(builder: (context) {
              // Try to find the specific UID for the opponent
              int? opponentUid = _remoteUid;
              if (_oppSlot0 != null && _oppSlot0!.uid.isNotEmpty) {
                final deterministicUid = AgoraUtils.getDeterministicUid(_oppSlot0!.uid);
                if (_remoteUids.contains(deterministicUid)) {
                  opponentUid = deterministicUid;
                }
              }
              opponentUid ??= _remoteUids.isNotEmpty ? _remoteUids.first : null;
              debugPrint("📹 PK: Rendering remote video grid (opponentUid=$opponentUid)");

              if (opponentUid != null) {
                return Positioned.fill(
                  child: AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: _engine!,
                      canvas: VideoCanvas(
                        uid: opponentUid,
                        renderMode: RenderModeType.renderModeHidden,
                      ),
                      connection: RtcConnection(channelId: _joinedChannelId ?? context.read<LiveStreamProvider>().currentStreamId),
                    ),
                  ),
                );
              }
              
              // Fallback to thumbnail
              return Positioned.fill(
                child: imageUrl.isNotEmpty 
                    ? Image.network(imageUrl, fit: BoxFit.cover)
                    : Container(color: Colors.grey[800], child: const Icon(Icons.person, color: Colors.white, size: 50)),
              );
            })
          else
            Builder(builder: (context) {
              debugPrint("⚠️ PK: Falling back to static image/placeholder (isLeft=$isLeft, initialized=$_isEngineInitialized, engine=${_engine != null})");
              return Positioned.fill(
                child: imageUrl.isNotEmpty 
                    ? Image.network(imageUrl, fit: BoxFit.cover)
                    : Container(color: Colors.grey[800], child: const Icon(Icons.person, color: Colors.white, size: 50)),
              );
            }),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                userName,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Group battle slot builder ────────────────────────────────────────────
  /// Builds a single slot cell. If [user] is null the slot shows an Invite
  /// button; otherwise shows the user's avatar/camera feed + name tag.
  Widget _buildGroupSlot({
    required BuildContext context,
    required bool isMyTeam,
    required int slotIndex,
    required BattleUserModel? user,
    required double slotHeight,
  }) {
    final borderColor = isMyTeam ? AppColors.lightYellow : Colors.lightBlueAccent;

    if (user == null) {
      // Empty slot → Invite button
      return GestureDetector(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => GroupBattleSelector(
              onSelected: (selected) async {
                final me = context.read<UserManager>().currentUser;
                final channelId = context.read<LiveStreamProvider>().currentStreamId;
                
                if (me == null || channelId == null) {
                  showSnackbar(message: "Stream not initialized", isError: true);
                  return;
                }

                try {
                  setState(() {
                    if (isMyTeam) {
                      _mySlot1 = selected;
                    } else {
                      _oppSlot1 = selected;
                    }
                  });

                  final inviteId = await _inviteService.sendInvite(
                    inviterId: me.userId!,
                    inviterName: me.name ?? 'Host',
                    inviterAvatar: me.profilePicture ?? '',
                    inviteeId: selected.uid,
                    inviteeName: selected.name,
                    inviteeAvatar: selected.avatar,
                    channelId: channelId,
                  );
                  
                  // For group slots, you might want to track these separately
                  showSnackbar(message: "Invite sent to ${selected.name}");
                } catch (e) {
                  showSnackbar(message: "Failed to send invite: $e", isError: true);
                }
              },
            ),
          );
        },
        child: Container(
          height: slotHeight,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 2),
            color: Colors.black.withOpacity(0.35),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: borderColor.withOpacity(0.3),
                  child: Icon(Icons.person_add, color: borderColor, size: 22),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: borderColor.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Invite',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Filled slot → show user content
    final isHost = isMyTeam && slotIndex == 0;
    return Container(
      height: slotHeight,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Stack(
        children: [
          if (isHost && _isEngineInitialized && _engine != null)
            Positioned.fill(
              child: AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine: _engine!,
                  canvas: const VideoCanvas(
                    uid: 0,
                    renderMode: RenderModeType.renderModeFit,
                  ),
                ),
              ),
            )
          else if (!isHost && user != null && _isEngineInitialized && _engine != null)
            // For group slots, we might need a more sophisticated mapping of uid to slot
            Builder(builder: (context) {
              final numericUid = AgoraUtils.getDeterministicUid(user.uid);
              final isRemoteJoined = _remoteUids.contains(numericUid);
              
              if (isRemoteJoined) {
                return Stack(
                  children: [
                    Positioned.fill(
                      child: AgoraVideoView(
                        controller: VideoViewController.remote(
                          rtcEngine: _engine!,
                          canvas: VideoCanvas(uid: numericUid),
                          connection: RtcConnection(channelId: _joinedChannelId ?? context.read<LiveStreamProvider>().currentStreamId),
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return Stack(
                  children: [
                    Positioned.fill(
                      child: (user.avatar.isNotEmpty)
                          ? Image.network(user.avatar, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderAvatar(user.name))
                          : _placeholderAvatar(user.name),
                    ),
                    if (isMyTeam && slotIndex == 1 && _isWaitingForAcceptance)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black54,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(color: Colors.white),
                                const SizedBox(height: 8),
                                Text(
                                  "Waiting...",
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }
            })
          else
            Positioned.fill(
              child: user?.avatar.isNotEmpty == true
                  ? Image.network(
                      user!.avatar,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderAvatar(user.name),
                    )
                  : _placeholderAvatar(user?.name ?? ''),
            ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.name,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderAvatar(String name) => Container(
        color: Colors.grey[800],
        child: Center(
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
          ),
        ),
      );

  Widget _buildPkProgressBar(
    BuildContext context, {
    required double value,
    required bool isLeft,
  }) {
    final double barWidth = MediaQuery.of(context).size.width / 2;
    final Color barColor = isLeft
        ? AppColors.lightgreenslider
        : AppColors.appPurple;
    final Color lightBarColor = isLeft
        ? AppColors.lightYellow.withOpacity(0.88)
        : Colors.lightBlueAccent.withOpacity(0.88);

    return Stack(
      children: [
        Container(
          width: barWidth,
          height: 18,
          decoration: BoxDecoration(
            color: lightBarColor,
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          width: barWidth * value,
          height: 18,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(9),
          ),
        ),

        Positioned(
          left: isLeft ? (barWidth * value) - 9 : null,
          right: isLeft ? null : (barWidth * value) - 9,
          top: 3,
          child: value > 0
              ? AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: barColor, width: 2),
                  ),
                )
              : SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildPkPointsTag(
    BuildContext context, {
    required int points,
    required bool isLeft,
  }) {
    final Color tagColor = isLeft
        ? AppColors.lightYellow
        : Colors.lightBlueAccent;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.85),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            points.toString(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<PkMatchProvider>(context, listen: true);
    final match = matchup ?? MatchModal(
      leftUserImage: "",
      rightUserImage: "",
      leftUserName: "Me",
      rightUserName: "",
      leftUserVotes: 0,
      rightUserVotes: 0,
    );
    final double leftProgress = Provider.of<PkMatchProvider>(
      context,
    ).leftProgress;
    final double rightProgress = Provider.of<PkMatchProvider>(
      context,
    ).rightProgress;
    final double gridHeight = 260;
    // Increased gridTop to leave space for header, Add now and Stats button
    final double gridTop = 160;
    final int myTeamPoints = match.leftUserVotes;
    final int otherTeamPoints = match.rightUserVotes;
    
    final streamId = context.watch<LiveStreamProvider>().currentStreamId;

    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        endDrawer: LiveViewerDrawer(),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                AppImages.audiolivebakground,
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.18)),
            ),
            // header intentionally moved to the end of the Stack so it paints above
            // the video/grid layers. See below where it's re-inserted.
            Positioned(
              top: gridTop,
              left: 0,
              right: 0,
              child: SizedBox(
                height: gridHeight + 40,
                child: Stack(
                  children: [
                    if (isGroupBattle)
                      Row(
                        children: [
                          // ── My Team (left side) ───────────────────────
                          Expanded(
                            child: Column(
                              children: [
                                _buildGroupSlot(
                                  context: context,
                                  isMyTeam: true,
                                  slotIndex: 0,
                                  user: _mySlot0,
                                  slotHeight: (gridHeight + 40) / 2,
                                ),
                                _buildGroupSlot(
                                  context: context,
                                  isMyTeam: true,
                                  slotIndex: 1,
                                  user: _mySlot1,
                                  slotHeight: (gridHeight + 40) / 2,
                                ),
                              ],
                            ),
                          ),
                          // ── Opponent Team (right side) ────────────────
                          Expanded(
                            child: Column(
                              children: [
                                _buildGroupSlot(
                                  context: context,
                                  isMyTeam: false,
                                  slotIndex: 0,
                                  user: _oppSlot0,
                                  slotHeight: (gridHeight + 40) / 2,
                                ),
                                _buildGroupSlot(
                                  context: context,
                                  isMyTeam: false,
                                  slotIndex: 1,
                                  user: _oppSlot1,
                                  slotHeight: (gridHeight + 40) / 2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          _buildPkUserGrid(
                            context,
                            imageUrl: match.leftUserImage,
                            userName: match.leftUserName,
                            isLeft: true,
                          ),
                          _buildPkUserGrid(
                            context,
                            imageUrl: match.rightUserImage,
                            userName: match.rightUserName,
                            isLeft: false,
                          ),
                        ],
                      ),
                    Positioned(
                      left: MediaQuery.of(context).size.width / 2 - 50,
                      bottom: 0,
                      child: ClipPath(
                        clipper: PkTimerClipper(),
                        child: Container(
                          width: 100,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.lightYellow.withOpacity(0.85),
                                Colors.lightBlueAccent.withOpacity(0.85),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: MMSSCountdownTimer(
                              endTime: endTime,
                              endWidget: Text(
                                'Match Ended',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: gridTop + gridHeight + 40,
              left: 0,
              right: 0,
              child: Row(
                children: [
                  Expanded(
                    child: _buildPkProgressBar(
                      context,
                      value: leftProgress,
                      isLeft: true,
                    ),
                  ),
                  Expanded(
                    child: _buildPkProgressBar(
                      context,
                      value: rightProgress,
                      isLeft: false,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: gridTop + gridHeight + 58,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPkPointsTag(
                    context,
                    points: myTeamPoints,
                    isLeft: true,
                  ),
                  _buildPkPointsTag(
                    context,
                    points: otherTeamPoints,
                    isLeft: false,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 70,
              child: SizedBox(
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
                      controller: _commentScrollController,
                      shrinkWrap: true,
                      reverse: true, // Display latest at the bottom
                      padding: const EdgeInsets.only(bottom: 8),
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
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: bubbleColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isNotif)
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    child: Icon(
                                      Icons.notifications_rounded,
                                      size: 14,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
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
                                    style: Theme.of(context).textTheme.labelSmall
                                        ?.copyWith(
                                          color: AppColors.appYellow,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 10,
                                          letterSpacing: 0,
                                        ),
                                  ),
                                if (!isNotif) const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    message,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.labelSmall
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
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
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
                          backgroundColor: AppColors.surfaceGrey.withOpacity(
                            0.2,
                          ),
                        ),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const LiveCommentsBottomSheet(),
                          );
                        },
                        child: Text(
                          'All Comments',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onPrimary,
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
                                    
                                    // Pop the dialog immediately
                                    navigator.pop();
                                    
                                    showSnackbar(message: "Ending stream...");
                                    
                                    try {
                                      await liveProvider.endMyStream();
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
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Header placed last so it renders above the grids and other layers
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: StreamerPKBattleMatchHeaderWidget(
                scaffoldKey: _scaffoldKey,
                onGroupBattleInvite: (selectedUser) async {
                  final currentUser = context.read<UserManager>().currentUser;
                  final streamId = context.read<LiveStreamProvider>().currentStreamId;
                  
                  if (currentUser != null && streamId != null) {
                    setState(() {
                      _isWaitingForAcceptance = true;
                      _mySlot1 = selectedUser;
                    });
                    
                    final inviteId = await _inviteService.sendInvite(
                      inviterId: currentUser.userId!,
                      inviterName: currentUser.name ?? 'Host',
                      inviterAvatar: currentUser.profilePicture ?? '',
                      inviteeId: selectedUser.uid,
                      inviteeName: selectedUser.name,
                      inviteeAvatar: selectedUser.avatar,
                      channelId: streamId,
                    );
                    if (!mounted) return;
                    _listenForSentInviteResult(inviteId, selectedUser);
                    
                    // Show a snackbar or small timer
                    if (mounted) {
                      showSnackbar(message: "Invite sent to ${selectedUser.name}. Waiting for acceptance...");
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
