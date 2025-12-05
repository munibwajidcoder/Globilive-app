import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/features/pk_battle_stream/models/match_model.dart';
import 'package:globilive/features/pk_battle_stream/view/viewer/viewer_pk_match_screen.dart';
import 'package:globilive/features/pk_battle_stream/widgets/group_battle_selector_widget.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/live_comments_bottomsheet.dart';
import 'package:globilive/features/pk_battle_stream/view/streamer/streamer_pk_battle_match_header.dart';
import 'package:globilive/features/pk_battle_stream/models/chatmodal.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/pk_match_screen_provider.dart';
import 'package:globilive/widgets/live_viewers_drawer.dart';
import 'package:provider/provider.dart';

class StreamerPkMatchScreen extends StatefulWidget {
  const StreamerPkMatchScreen({super.key});

  @override
  State<StreamerPkMatchScreen> createState() => StreamerPkMatchScreenState();
}

class StreamerPkMatchScreenState extends State<StreamerPkMatchScreen> {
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
  bool isGroupBattle = false;
  List<BattleUserModel> myTeam = [];
  List<BattleUserModel> otherTeam = [];
  late List<MatchModal> matchups;
  final List<BattleUserModel> randomUsers = [
    BattleUserModel(name: "User A", avatar: "https://i.pravatar.cc/150?img=3"),
    BattleUserModel(name: "User B", avatar: "https://i.pravatar.cc/150?img=4"),
    BattleUserModel(name: "User C", avatar: "https://i.pravatar.cc/150?img=5"),
    BattleUserModel(name: "User D", avatar: "https://i.pravatar.cc/150?img=6"),
    BattleUserModel(name: "User E", avatar: "https://i.pravatar.cc/150?img=7"),
  ];

  @override
  void initState() {
    super.initState();
    endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 60 * 10;
    matchups = [
      MatchModal(
        leftUserImage: "https://i.pravatar.cc/150?img=1",
        rightUserImage: "https://i.pravatar.cc/150?img=2",
        leftUserName: "Streamer Left",
        rightUserName: "Streamer Right",
        leftUserVotes: 12345,
        rightUserVotes: 67890,
      ),
    ];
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
    Provider.of<PkMatchProvider>(context, listen: true);
    final matchup = matchups.isNotEmpty
        ? matchups[0]
        : MatchModal(
            leftUserImage: "https://i.pravatar.cc/150?img=1",
            rightUserImage: "https://i.pravatar.cc/150?img=2",
            leftUserName: "Streamer Left",
            rightUserName: "Streamer Right",
            leftUserVotes: 12345,
            rightUserVotes: 67890,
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
    final int myTeamPoints = matchup.leftUserVotes;
    final int otherTeamPoints = matchup.rightUserVotes;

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
                          Expanded(
                            child: Column(
                              children: List.generate(
                                2,
                                (i) => Container(
                                  height: (gridHeight + 40) / 2,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.lightYellow,
                                      width: 2,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Image.network(
                                          myTeam[i].avatar,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.85,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            myTeam[i].name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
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
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: List.generate(
                                2,
                                (i) => Container(
                                  height: (gridHeight + 40) / 2,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.lightBlueAccent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Image.network(
                                          otherTeam[i].avatar,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.85,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            otherTeam[i].name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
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
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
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
                                backgroundImage: NetworkImage(
                                  'https://i.pravatar.cc/100?u=${msg.username}',
                                ),
                              ),
                            const SizedBox(width: 6),
                            if (!isNotif)
                              Text(
                                msg.username,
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
                                msg.message,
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
                onGroupBattleInvite: (selectedUser) {
                  setState(() {
                    isGroupBattle = true;
                    myTeam = [
                      BattleUserModel(
                        name: matchup.leftUserName,
                        avatar: matchup.leftUserImage,
                      ),
                      selectedUser,
                    ];
                    final randomOpponent = (randomUsers..shuffle()).first;
                    otherTeam = [
                      BattleUserModel(
                        name: matchup.rightUserName,
                        avatar: matchup.rightUserImage,
                      ),
                      randomOpponent,
                    ];
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
