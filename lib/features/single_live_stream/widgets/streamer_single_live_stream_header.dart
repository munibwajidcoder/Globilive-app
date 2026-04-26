import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'live_goal_bottomsheet.dart';
import 'package:globilive/features/single_live_stream/view/streamer/stream_stats_screen.dart';

class StreamerSIngleLiveStreamHeader extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  const StreamerSIngleLiveStreamHeader({super.key, required this.scaffoldKey});

  @override
  Widget build(BuildContext context) {
    final user = UserManager().currentUser;
    final streamId = context.select<LiveStreamProvider, String?>((p) => p.currentStreamId);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    height: 36,
                    width: 135,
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
                                user?.name ?? 'Streamer',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  letterSpacing: 0,
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontSize: 10,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  streamId == null
                                      ? Text(
                                          '0',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onPrimary,
                                            letterSpacing: 0,
                                            fontSize: 9,
                                          ),
                                        )
                                      : StreamBuilder<DocumentSnapshot>(
                                          stream: FirebaseFirestore.instance
                                              .collection('globiliveActiveStreams')
                                              .doc(streamId)
                                              .snapshots(),
                                          builder: (context, snapshot) {
                                            final data = snapshot.data?.data() as Map<String, dynamic>?;
                                            final viewers = data?['viewers'] ?? 0;
                                            final likes = data?['likes'] ?? 0;
                                            
                                            return Row(
                                              children: [
                                                Icon(
                                                  Icons.person,
                                                  size: 9,
                                                  color: Theme.of(context).colorScheme.onPrimary,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  '$viewers',
                                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                    color: Theme.of(context).colorScheme.onPrimary,
                                                    letterSpacing: 0,
                                                    fontSize: 9,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Icon(
                                                  Icons.favorite,
                                                  size: 9,
                                                  color: Colors.red,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  '$likes',
                                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                    color: Theme.of(context).colorScheme.onPrimary,
                                                    letterSpacing: 0,
                                                    fontSize: 9,
                                                  ),
                                                ),
                                              ],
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
                    foregroundImage: const AssetImage(AppImages.goldlevel),
                    radius: 20,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: user?.profilePicture != null && user!.profilePicture!.isNotEmpty
                            ? Image.network(user.profilePicture!, fit: BoxFit.cover)
                            : Image.asset(AppImages.allPopularScreen, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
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
              GestureDetector(
                behavior: HitTestBehavior.opaque,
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
                          onPressed: () async {
                            await context.read<LiveStreamProvider>().endMyStream();
                            if (context.mounted) {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRouteNames.bottomNavScreen,
                                arguments: 0,
                              );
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
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const LiveGoalBottomSheet(),
                    );
                  },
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
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StreamStatsScreen(),
                      ),
                    );
                  },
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
