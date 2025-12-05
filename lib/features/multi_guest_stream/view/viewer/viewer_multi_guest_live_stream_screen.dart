import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/multi_guest_stream/view/viewer/viewer_multi_guest_live_stream_header.dart';
import 'package:globilive/features/multi_guest_stream/widgets/viewer_seat_grid_widget.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/widgets/gifts_bottomsheet.dart';
import 'package:globilive/widgets/heart_pop_animation_widget.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';

class ViewerMultiGuestLiveStreamScreen extends StatefulWidget {
  const ViewerMultiGuestLiveStreamScreen({super.key});

  @override
  State<ViewerMultiGuestLiveStreamScreen> createState() =>
      _ViewerMultiGuestLiveStreamScreenState();
}

class _ViewerMultiGuestLiveStreamScreenState
    extends State<ViewerMultiGuestLiveStreamScreen> {
  late TextEditingController _messageController;
  final ScrollController _scrollController = ScrollController();

  bool showChatAndCircles = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<HeartPopWidgetState> heartPopKey =
      GlobalKey<HeartPopWidgetState>();

  List<ChatMessage> chats = [
    ChatMessage(
      username: "Ramesh",
      message: "Someone enetered in your live",
      isSpecialEvent: true,
    ),
    ChatMessage(username: "Ankush", message: "Hi Dude", isSpecialEvent: false),
    ChatMessage(
      username: "Chahat Fateh",
      message: "I love the energy!",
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
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      chats.add(
        ChatMessage(
          username: "You",
          message: _messageController.text.trim(),
          isSpecialEvent: false,
        ),
      );
      _messageController.clear();
    });

    // ✅ Scroll to the bottom after UI rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        endDrawer: const LiveViewerDrawer(),
        body: Stack(
          alignment: Alignment.center,
          children: [
            /// background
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

            /// main column
            Column(
              children: [
                ViewerMultiGuestLiveStreamHeader(scaffoldKey: _scaffoldKey),
                SizedBox(height: height * 0.04),
                if (showChatAndCircles)
                  SizedBox(
                    height: height * 0.45,
                    width: width,
                    child: MultiGuestViewerSeatGrid(
                      seatCount: 9,
                      width: width,
                      height: height * 0.45,
                      hostName: "Mohsin",
                      hostImage: "https://i.pravatar.cc/150?img=10",
                      // invitedUsers: live.invitedByIndex, // optional: live data
                      // mutedIndices: live.mutedSeatIndices, // optional: live data
                    ),
                  ),
                const Spacer(),
              ],
            ),

            /// chat section
            if (showChatAndCircles)
              Positioned(
                bottom: 80,
                left: 20,
                right: 20,
                child: SizedBox(
                  height: 150,
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final messages = chats[index];
                      final bool isNotif = messages.isSpecialEvent == true;
                      final Color bubbleColor = isNotif
                          ? AppColors.surfaceGrey.withOpacity(0.2)
                          : colorScheme(context).primary;
                      // CHANGE: notif text color should be surface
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
                              // CHANGE: notification icon in a surface-colored CircleAvatar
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

            /// hearts animation
            Positioned(
              bottom: 10,
              right: 16,
              child: HeartPopWidget(key: heartPopKey),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          textColor: colorScheme(context).onSurface,
                          controller: _messageController,
                          fillColor: colorScheme(context).surface,
                          borderColor: colorScheme(context).surface,
                          hintText: 'Enter comment here',
                          suffixIcon: IconButton(
                            onPressed: _sendMessage,
                            icon: Icon(
                              Icons.send_rounded,
                              color: AppColors.appPurple,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),

                      /// join button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 12,
                          ),
                          backgroundColor: colorScheme(context).primary,
                        ),
                        onPressed: () {
                          showSnackbar(
                            message: "Your invite is sent to the Host",
                          );
                        },
                        child: Text(
                          'Join',
                          style: textTheme(context).labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme(context).onPrimary,
                          ),
                        ),
                      ),

                      /// hearts
                      StartAnimationButton(
                        onPressed: () {
                          heartPopKey.currentState?.playAnimation();
                        },
                      ),

                      /// gifts
                      IconButton(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) {
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.7,
                                child: const GiftsBottomSheet(),
                              );
                            },
                          );
                        },
                        icon: SvgPicture.asset(AppIcon.giftScreenIcon),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
