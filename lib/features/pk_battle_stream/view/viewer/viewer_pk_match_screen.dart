import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/widgets/viewer_live_stream_header.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/features/pk_battle_stream/models/matchmodal.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/pk_match_screen_provider.dart';
import 'package:globilive/widgets/heart_pop_animation_widget.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:provider/provider.dart';
import '../../widgets/pkmatch_bottombar.dart';

class ViewerPkMatchScreen extends StatefulWidget {
  final int index;
  const ViewerPkMatchScreen({super.key, required this.index});

  @override
  State<ViewerPkMatchScreen> createState() => ViewerPkMatchScreenState();
}

class ViewerPkMatchScreenState extends State<ViewerPkMatchScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int endTime;
  final List<ChatMessage> _messages = [
    ChatMessage(
      username: "Ramesh",
      message: "joined the LIVE",
      isSpecialEvent: true,
    ),
    ChatMessage(username: "Ankush", message: 'joined the live'),
    ChatMessage(username: "chahat fateh", message: "Joined the live"),
    ChatMessage(
      username: "Sumit",
      message: "the broadcaster invites you to join the live",
      isSpecialEvent: true,
    ),
  ];

  final ScrollController _commentScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 60 * 10;
  }

  void _addMessage(ChatMessage msg) {
    setState(() {
      _messages.add(msg);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_commentScrollController.hasClients) {
        _commentScrollController.animateTo(
          _commentScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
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
    final double gridHeight = 290;
    final Color borderColor = isLeft
        ? AppColors.lightYellow
        : Colors.lightBlueAccent;

    return Container(
      width: gridWidth,
      height: gridHeight,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: Image.network(imageUrl, fit: BoxFit.cover)),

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
    final GlobalKey<HeartPopWidgetState> heartPopKey =
        GlobalKey<HeartPopWidgetState>();
    Provider.of<PkMatchProvider>(context, listen: true);
    final matchup = matchups[widget.index];
    final double leftProgress = Provider.of<PkMatchProvider>(
      context,
    ).leftProgress;
    final double rightProgress = Provider.of<PkMatchProvider>(
      context,
    ).rightProgress;
    final double gridHeight = 260;
    final double gridTop = 80;

    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        endDrawer: LiveViewerDrawer(),
        body: Stack(
          children: [
            // Background image and overlay
            Positioned.fill(
              child: Image.asset(
                AppImages.audiolivebakground,
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.18)),
            ),
            // Use your header widget here
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ViewerLiveStreamHeaderwidget(scaffoldKey: _scaffoldKey),
            ),
            Positioned(
              top: gridTop,
              left: 0,
              right: 0,
              child: SizedBox(
                height: gridHeight + 40,
                child: Stack(
                  children: [
                    Row(
                      children: [
                        _buildPkUserGrid(
                          context,
                          imageUrl: matchup.leftUserImage,
                          userName: matchup.leftUserName,
                          isLeft: true,
                        ),
                        _buildPkUserGrid(
                          context,
                          imageUrl: matchup.rightUserImage,
                          userName: matchup.rightUserName,
                          isLeft: false,
                        ),
                      ],
                    ),
                    Positioned(
                      left: MediaQuery.of(context).size.width / 2 - 50,
                      bottom: 10,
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
                                style: textTheme(context).labelSmall?.copyWith(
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
              top: gridTop + gridHeight + 30,
              left: 0,
              right: 0,

              child: Row(
                children: [
                  _buildPkProgressBar(
                    context,
                    value: leftProgress,
                    isLeft: true,
                  ),
                  _buildPkProgressBar(
                    context,
                    value: rightProgress,
                    isLeft: false,
                  ),
                ],
              ),
            ),
            Positioned(
              top: gridTop + gridHeight + 52,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPkPointsTag(
                    context,
                    points: matchup.leftUserVotes.toInt(),
                    isLeft: true,
                  ),
                  _buildPkPointsTag(
                    context,
                    points: matchup.rightUserVotes.toInt(),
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
                child: ListView.builder(
                  controller: _commentScrollController,
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final bool isNotif = msg.isSpecialEvent == true;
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
                                  'https://i.pravatar.cc/100?u=${msg.username}',
                                ),
                              ),
                            const SizedBox(width: 6),
                            if (!isNotif)
                              Text(
                                msg.username,
                                style: textTheme(context).labelSmall?.copyWith(
                                  color: AppColors.appYellow,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                  letterSpacing: 0,
                                ),
                              ),
                            if (!isNotif) const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                msg.message,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme(context).labelSmall?.copyWith(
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
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PkMatchBottomBar(
                heartpopkey: heartPopKey,
                onSendMessage: _addMessage,
              ),
            ),
            Positioned(
              right: -30,
              bottom: 30,
              child: IgnorePointer(child: HeartPopWidget(key: heartPopKey)),
            ),
          ],
        ),
      ),
    );
  }
}

class PkTimerClipper2 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.moveTo(16, 0);
    path.lineTo(size.width - 16, 0);
    path.quadraticBezierTo(size.width, 0, size.width, 16);
    path.lineTo(size.width, size.height - 16);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width - 16,
      size.height,
    );
    path.lineTo(16, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - 16);
    path.lineTo(0, 16);
    path.quadraticBezierTo(0, 0, 16, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class MMSSCountdownTimer extends StatelessWidget {
  final int endTime;
  final TextStyle? textStyle;
  final Widget? endWidget;
  final VoidCallback? onEnd;

  const MMSSCountdownTimer({
    super.key,
    required this.endTime,
    this.textStyle,
    this.endWidget,
    this.onEnd,
  });

  String _formatDuration(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return CountdownTimer(
      endTime: endTime,
      widgetBuilder: (_, CurrentRemainingTime? time) {
        if (time == null) {
          if (onEnd != null) onEnd!();
          return endWidget ?? const SizedBox.shrink();
        }
        final duration = Duration(
          minutes: time.min ?? 0,
          seconds: time.sec ?? 0,
        );
        return Text(_formatDuration(duration), style: textStyle);
      },
    );
  }
}

class PkTimerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.moveTo(16, 0);
    path.lineTo(size.width - 16, 0);
    path.quadraticBezierTo(size.width, 0, size.width, 16);
    path.lineTo(size.width, size.height - 16);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width - 16,
      size.height,
    );
    path.lineTo(16, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - 16);
    path.lineTo(0, 16);
    path.quadraticBezierTo(0, 0, 16, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
