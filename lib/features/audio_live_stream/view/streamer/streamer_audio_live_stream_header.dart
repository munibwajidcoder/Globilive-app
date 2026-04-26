import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/audio_live_stream/widgets/streamer_seat_grid_widget.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/features/single_live_stream/widgets/live_goal_bottomsheet.dart';
import 'package:globilive/features/single_live_stream/view/streamer/stream_stats_screen.dart';
import 'package:globilive/features/audio_live_stream/widgets/stream_mode_switcher_sheet.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';

class StreamerAudioLiveStreamHeader extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final int seatCount;
  final GlobalKey<AudioSeatGridState> seatGridKey; // <-- Use the correct type
  final bool isHost;

  const StreamerAudioLiveStreamHeader({
    super.key,
    required this.scaffoldKey,
    required this.seatCount,
    required this.seatGridKey,
    required this.isHost,
  });

  @override
  Widget build(BuildContext context) {
    final user = UserManager().currentUser;
    final streamId = context.watch<LiveStreamProvider>().currentStreamId;
    final seatGridState = seatGridKey.currentState;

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
                                user?.name ?? 'Streamer',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                                  streamId == null
                                      ? Text(
                                          '0',
                                          style: textTheme(context).labelSmall?.copyWith(
                                            color: colorScheme(context).onPrimary,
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
                                            final viewers = snapshot.data?.data() != null 
                                                ? (snapshot.data!.data() as Map<String, dynamic>)['viewers'] ?? 0 
                                                : 0;
                                            return Text(
                                              '$viewers',
                                              style: textTheme(context).labelSmall?.copyWith(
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
                        child: user?.profilePicture != null && user!.profilePicture!.isNotEmpty
                            ? Image.network(user.profilePicture!, fit: BoxFit.cover)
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
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    builder: (ctx) => Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 18,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Container(
                              width: 38,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          Text(
                            "Actions",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Divider(thickness: 1, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.red.withOpacity(
                                      0.12,
                                    ),
                                    child: Icon(
                                      seatGridState != null &&
                                              seatGridState.hostMuted
                                          ? Icons.mic
                                          : Icons.mic_off,
                                      color: Colors.red,
                                    ),
                                  ),
                                  title: Text(
                                    seatGridState != null &&
                                            seatGridState.hostMuted
                                        ? 'Unmute'
                                        : 'Mute',
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    if (seatGridState != null) {
                                      if (seatGridState.hostMuted) {
                                        seatGridState.unmuteHost();
                                      } else {
                                        seatGridState.muteHost();
                                      }
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.red.withOpacity(
                                      0.12,
                                    ),
                                    child: Icon(
                                      seatGridState != null &&
                                              seatGridState.hostCameraOn
                                          ? Icons.videocam_off
                                          : Icons.videocam,
                                      color: Colors.red,
                                    ),
                                  ),
                                  title: Text(
                                    seatGridState != null &&
                                            seatGridState.hostCameraOn
                                        ? 'Turn Off Camera'
                                        : 'Turn On Camera',
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    if (seatGridState != null) {
                                      if (seatGridState.hostCameraOn) {
                                        seatGridState.turnOffHostCamera();
                                      } else {
                                        seatGridState.turnOnHostCamera();
                                      }
                                    }
                                  },
                                ),
                                if (isHost)
                                  ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.blue.withOpacity(0.12),
                                      child: const Icon(Icons.swap_horiz_rounded, color: Colors.blue),
                                    ),
                                    title: const Text('Switch Stream Mode'),
                                    subtitle: const Text('Switch between Audio & Video formats'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      showStreamModeSwitcher(
                                        context,
                                        currentMode: StreamMode.audio,
                                        seatCount: seatCount,
                                      );
                                    },
                                  ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: colorScheme(
                    context,
                  ).onSurface.withOpacity(0.3),
                  child: Icon(
                    Icons.menu,
                    size: 19,
                    color: colorScheme(context).surface.withOpacity(0.7),
                  ),
                ),
              ),
              const SizedBox(width: 10),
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
              const SizedBox(width: 10),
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
                          onPressed: () => Navigator.pop(context),
                          child: const Text("No"),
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
