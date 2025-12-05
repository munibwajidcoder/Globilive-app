import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/widgets/gifts_bottomsheet.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:globilive/features/single_live_stream/widgets/viewer_single_live_stream_header.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import '../../../../widgets/heart_pop_animation_widget.dart';

class ViewerSIngleLiveStreamScreen extends StatefulWidget {
  const ViewerSIngleLiveStreamScreen({super.key});

  @override
  State<ViewerSIngleLiveStreamScreen> createState() =>
      _ViewerSIngleLiveStreamScreenState();
}

class _ViewerSIngleLiveStreamScreenState
    extends State<ViewerSIngleLiveStreamScreen> {
  final GlobalKey<HeartPopWidgetState> heartPopKey =
      GlobalKey<HeartPopWidgetState>();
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

  TextEditingController _messageController = TextEditingController();

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      setState(() {
        message.add(
          ChatMessage(
            username: "You",
            message: _messageController.text.toString(),
            isSpecialEvent: false,
          ),
        );
        _messageController.clear();
      });
    }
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
      message: "the boradcaster invites you to join the live",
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
                    ViewerSIngleLiveStreamHeader(scaffoldKey: scaffoldKey),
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
                            onPressed: () {
                              heartPopKey.currentState?.playAnimation();
                            },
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
