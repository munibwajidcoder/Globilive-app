import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/audio_live_stream/model/seat_user_model.dart';
import 'package:globilive/features/audio_live_stream/view/streamer/streamer_audio_live_stream_header.dart';
import 'package:globilive/features/audio_live_stream/widgets/streamer_seat_grid_widget.dart';
import 'package:globilive/features/audio_live_stream/widgets/user_selection_bottom_sheet.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/widgets/heart_pop_animation_widget.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/live_comments_bottomsheet.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';

class StreamerAudioLiveStreamScreen extends StatefulWidget {
  final bool isHost;
  const StreamerAudioLiveStreamScreen({super.key, this.isHost = true});
  @override
  State<StreamerAudioLiveStreamScreen> createState() =>
      _StreamerAudioLiveStreamScreenState();
}

class _StreamerAudioLiveStreamScreenState
    extends State<StreamerAudioLiveStreamScreen> {
  late TextEditingController _messageController;
  bool showChatAndCircles = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<AudioSeatGridState> seatGridKey =
      GlobalKey<AudioSeatGridState>();
  final GlobalKey<HeartPopWidgetState> heartPopKey =
      GlobalKey<HeartPopWidgetState>();

  List<ChatMessage> chats = [
    ChatMessage(
      username: "Ramesh",
      message: "joined the LIVE",
      isSpecialEvent: true,
    ),
    ChatMessage(
      username: "Ankush",
      message: "joined the live",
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
  void initState() {
    super.initState();
    _messageController = TextEditingController();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final args = ModalRoute.of(context)!.settings.arguments as Map?;
    final int seatCount = args?["seats"] ?? 0;
    final Map<int, SeatUser> invitedUsers = {};
    void openBottomSheet(int index) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) {
          return UserSelectionBottomSheet(
            onUserSelected: (user) {
              setState(() {
                invitedUsers[index] = SeatUser(
                  id: '',
                  name: user.name,
                  image: user.image,
                  caption: user.bio,
                );
              });
            },
          );
        },
      );
    }

    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: const LiveViewerDrawer(),
        body: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: height,
              width: width,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(AppImages.audiolivebakground),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Column(
              children: [
                // header moved to be positioned above the stack later so it stays visible
                // Reserve explicit space for the header so the seat grid does not
                // overlap with it. Adjust this value if the header height changes.
                SizedBox(height: 135),
                if (showChatAndCircles)
                  SizedBox(
                    height: height * 0.45,
                    child: SingleChildScrollView(
                      child: SeatGrid(
                        key: seatGridKey,
                        seatCount: seatCount,
                        width: width,
                        height: height * 0.45,
                        hostName: "Mohsin",
                        hostImage: "https://i.pravatar.cc/150?img=10",
                        isHost: widget.isHost,
                      ),
                    ),
                  ),
                const Spacer(),
              ],
            ),
            if (showChatAndCircles)
              Positioned(
                bottom: 80,
                left: 20,
                right: 20,
                child: SizedBox(
                  height: 150,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final messages = chats[index];
                      final bool isNotif = messages.isSpecialEvent == true;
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
                          margin: const EdgeInsets.symmetric(vertical: 4),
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
                                  backgroundColor: colorScheme(context).surface,
                                  child: Icon(
                                    Icons.notifications_rounded,
                                    size: 14,
                                    color: colorScheme(context).onSurface,
                                  ),
                                )
                              else
                                CircleAvatar(
                                  radius: 11,
                                  backgroundImage: NetworkImage(
                                    'https://i.pravatar.cc/100?u=${messages.username}',
                                  ),
                                ),
                              const SizedBox(width: 6),
                              if (!isNotif)
                                Text(
                                  messages.username,
                                  style: textTheme(context).labelSmall
                                      ?.copyWith(
                                        color: AppColors.appYellow,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                ),
                              if (!isNotif) const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  messages.message,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme(context).labelSmall
                                      ?.copyWith(
                                        fontSize: 11,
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
                  ),
                ),
              ),
            Positioned(
              bottom: 10,
              right: 16,
              child: Align(
                alignment: Alignment.center,
                child: HeartPopWidget(key: heartPopKey),
              ),
            ),
            // Header placed last so it renders above the seat grid and other layers
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: StreamerAudioLiveStreamHeader(
                scaffoldKey: _scaffoldKey,
                seatCount: seatCount,
                seatGridKey: seatGridKey,
                isHost: widget.isHost,
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                        backgroundColor: AppColors.surfaceGrey.withOpacity(0.2),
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
                          vertical: 12,
                          horizontal: 12,
                        ),
                        backgroundColor: colorScheme(context).primary,
                      ),
                      onPressed: () {
                        openBottomSheet(2);
                      },
                      child: Text(
                        'Invite',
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
      ),
    );
  }
}
