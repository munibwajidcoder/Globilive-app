import 'dart:async';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/features/single_live_stream/widgets/pk_invite_bottomsheet.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:globilive/features/single_live_stream/widgets/streamer_single_live_stream_header.dart';
import 'package:globilive/widgets/live_comments_bottomsheet.dart';
import 'package:globilive/widgets/stream_countdown_widget.dart';
import '../../../../widgets/heart_pop_animation_widget.dart';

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
        setState(() {
          showMainScreen = true;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showSnackbar(message: "Your live stream has been started");
        });
      } else {
        setState(() {
          countdown--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return showMainScreen
        ? const StreamerSIngleLiveStreamScreen()
        : StreamCountdown(countdown: countdown);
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

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  List<ChatMessage> message = [
    ChatMessage(
      username: "Ramesh",
      message: "joined the LIVE",
      isSpecialEvent: true,
    ),
    ChatMessage(
      username: "Ankush",
      message: 'joined the live',
      isSpecialEvent: false,
    ),
    ChatMessage(
      username: "chahat fateh",
      message: "Joined the live",
      isSpecialEvent: false,
    ),
    ChatMessage(
      username: "Sumit",
      message: "the broadcaster invites you to join the live",
      isSpecialEvent: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return SafeArea(
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Colors.transparent,
        body: SizedBox(
          child: Center(
            child: Stack(
              children: [
                SizedBox(
                  height: double.infinity,
                  width: double.infinity,
                  child: Image.asset(
                    AppImages.singleLiveScreen,
                    fit: BoxFit.fill,
                  ),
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
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: message.length,
                                      itemBuilder: (context, index) {
                                        final msg = message[index];
                                        final bool isNotif =
                                            msg.isSpecialEvent == true;
                                        final Color bubbleColor = isNotif
                                            ? AppColors.surfaceGrey.withOpacity(
                                                0.2,
                                              )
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
                                                        colorScheme(
                                                          context,
                                                        ).surface,
                                                    child: Icon(
                                                      Icons
                                                          .notifications_rounded,
                                                      size: 14,
                                                      color: colorScheme(
                                                        context,
                                                      ).onSurface,
                                                    ),
                                                  )
                                                else
                                                  CircleAvatar(
                                                    radius: 11,
                                                    backgroundImage: NetworkImage(
                                                      'https://i.pravatar.cc/100?u=${msg.username}',
                                                    ),
                                                  ),
                                                const SizedBox(width: 6),
                                                if (!isNotif)
                                                  Text(
                                                    msg.username,
                                                    style: textTheme(context)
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
                                                    msg.message,
                                                    overflow:
                                                        TextOverflow.ellipsis,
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
                                        onPressed: () {
                                          Navigator.pushReplacementNamed(
                                            context,
                                            AppRouteNames.bottomNavScreen,
                                            arguments: 2,
                                          );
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
