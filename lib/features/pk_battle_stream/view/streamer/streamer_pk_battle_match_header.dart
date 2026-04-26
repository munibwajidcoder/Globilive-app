import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/pk_battle_stream/widgets/group_battle_selector_widget.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/features/single_live_stream/widgets/live_goal_bottomsheet.dart';
import 'package:globilive/features/single_live_stream/view/streamer/stream_stats_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';

class StreamerPKBattleMatchHeaderWidget extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final Function(BattleUserModel)? onGroupBattleInvite;
  const StreamerPKBattleMatchHeaderWidget({
    super.key,
    required this.scaffoldKey,
    this.onGroupBattleInvite,
  });

  @override
  Widget build(BuildContext context) {
    final streamId = context.watch<LiveStreamProvider>().currentStreamId;
    final currentUser = FirebaseAuth.instance.currentUser;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      color: Colors.transparent,
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    height: 36,
                    width: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: AppColors.surfaceGrey.withOpacity(0.2),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const SizedBox(width: 40),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                currentUser?.displayName ?? 'Streamer',
                                style: textTheme(context).labelSmall?.copyWith(
                                  letterSpacing: 0,
                                  color: colorScheme(context).onPrimary,
                                  fontSize: 10,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person,
                                    size: 9,
                                    color: colorScheme(context).onPrimary,
                                  ),
                                  const SizedBox(width: 2),
                                  StreamBuilder<DocumentSnapshot>(
                                    stream: streamId != null
                                        ? FirebaseFirestore.instance
                                            .collection('globiliveActiveStreams')
                                            .doc(streamId)
                                            .snapshots()
                                        : null,
                                    builder: (context, snapshot) {
                                      int viewersCount = 0;
                                      if (snapshot.hasData && snapshot.data!.exists) {
                                        final data = snapshot.data!.data() as Map<String, dynamic>?;
                                        viewersCount = data?['viewersCount'] ?? 0;
                                      }
                                      return Text(
                                        viewersCount.toString(),
                                        style: textTheme(context).labelSmall
                                            ?.copyWith(
                                              color: colorScheme(context).onPrimary,
                                              letterSpacing: 0,
                                              fontSize: 9,
                                            ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Icon(
                            Icons.add_circle,
                            size: 18,
                            color: AppColors.textGrey,
                          ),
                        ],
                      ),
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.transparent,
                    foregroundImage: const AssetImage(AppImages.goldlevel1),
                    radius: 20,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: currentUser?.photoURL != null
                            ? Image.network(
                                currentUser!.photoURL!,
                                fit: BoxFit.cover,
                              )
                            : const Image(
                                image: AssetImage(AppImages.addTask),
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme(context).primary.withOpacity(0.18),
                          colorScheme(context).surface.withOpacity(0.18),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colorScheme(context).primary.withOpacity(0.35),
                        width: 1.2,
                      ),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: colorScheme(context).onPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          builder: (context) {
                            return GroupBattleSelector(
                              onSelected: (selectedUser) {
                                if (onGroupBattleInvite != null) {
                                  onGroupBattleInvite!(selectedUser);
                                }
                              },
                            );
                          },
                        );
                      },
                      child: const Text('Group Battle'),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
              InkWell(
                onTap: () {
                  scaffoldKey.currentState?.openEndDrawer();
                },
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: colorScheme(
                    context,
                  ).onSurface.withOpacity(0.3),
                  child: Icon(
                    Icons.remove_red_eye_outlined,
                    size: 19,
                    color: colorScheme(context).surface.withOpacity(0.7),
                  ),
                ),
              ),
              SizedBox(width: 10),
              InkWell(
                onTap: () {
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
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: colorScheme(
                    context,
                  ).onSurface.withOpacity(0.3),
                  child: Icon(
                    Icons.close,
                    size: 19,
                    color: colorScheme(context).surface.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Add now button - Below the top row
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.4),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.greyText, width: 1),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const LiveGoalBottomSheet(),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 18, color: AppColors.offWhite),
                        const SizedBox(width: 4),
                        Text(
                          'Add now',
                          style: textTheme(context).labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.offWhite,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Camera / Stats button - new row under Add now
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.4),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.greyText, width: 1),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StreamStatsScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.videocam,
                          size: 18,
                          color: AppColors.offWhite,
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_ios_outlined,
                          size: 14,
                          color: AppColors.offWhite,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
