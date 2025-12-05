import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/widgets/animated_disk.dart';
import 'package:globilive/features/short_video/widgets/comment_bottomsheet.dart';
import 'package:globilive/features/short_video/widgets/like_button.dart';
import 'package:globilive/features/short_video/widgets/share_bottomsheet.dart';
import 'package:globilive/features/short_video/widgets/user_avatar.dart';
import 'package:globilive/features/short_video/widgets/video_detail.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';
import '../viewmodel/for_you_provider.dart';
import '../widgets/reel_video_player.dart';

class ForYouScreen extends StatefulWidget {
  final PageController pageController;
  const ForYouScreen({super.key, required this.pageController});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {
  bool isFavorite = false;
  int favoriteCount = 14700;
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ForYouProvider>(
      builder: (context, forYouProvider, child) {
        final reels = forYouProvider.reels;
        final double width = MediaQuery.of(context).size.width;
        return PageView.builder(
          controller: widget.pageController,
          scrollDirection: Axis.vertical,
          onPageChanged: (index) {
            Provider.of<ForYouProvider>(
              context,
              listen: false,
            ).onVideoChanged(index);
          },
          itemCount: forYouProvider.reels.length,
          itemBuilder: (context, index) {
            final reel = forYouProvider.reels[index];
            final isActive = forYouProvider.currentIndex == index;

            return Stack(
              children: [
                ReelVideoPlayer(
                  url: reel.videoUrl,
                  fallbackImage: reel.imageUrl,
                  isActive: isActive,
                  fit: BoxFit.cover,
                ),
                  Positioned(
            right: 8,
            bottom: 120,
            top: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Spacer(),
                UserAvatar(isforyou: true, profileUrl: reel.avatarUrl),
                const SizedBox(height: 8),
                LikeButton(index: index, scope: 'forYou'),
                const SizedBox(height: 8),
                const CommentButton(),
                const SizedBox(height: 8),
                Column(
                  children: [
                    IconButton(
                      icon: Icon(
                        isFavorite
                            ? Icons.bookmark_outlined
                            : Icons.bookmark_outline,
                        color: isFavorite ? Colors.amber : Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        setState(() {
                          isFavorite = !isFavorite;
                          favoriteCount += isFavorite ? 1 : -1;
                        });

                        showSnackbar(
                          message: isFavorite
                              ? 'Added to favorites!'
                              : 'Removed from favorites!',
                          isError: false,
                        );
                      },
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${(favoriteCount / 1000).toStringAsFixed(1)}K',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const ShareButton(),
              ],
            ),
          ),
          Positioned(right: 8, bottom: 50, child: const AnimatedDisc()),

          // Username, caption, music (bottom left)
          Positioned(
            width: width * 0.7,
            left: 10,
            bottom: 50,
            child: VideoDetailSection(
              username: reel.username,
              videoCaption: reel.videoCaption,
              musicName: reel.musicName,
              width: width,
            ),
          ),

          // Search bar at bottom
          // Positioned(
          //   left: 10,
          //   right: 10,
          //   bottom: 10,
          //   child: Container(
          //     height: 38,
          //     decoration: BoxDecoration(
          //       color: Colors.black.withOpacity(0.18),
          //       borderRadius: BorderRadius.circular(18),
          //       border: Border.all(color: Colors.white24, width: 1),
          //     ),
          //     child: Row(
          //       children: [
          //         const SizedBox(width: 12),
          //         const Icon(Icons.search, color: Colors.white70, size: 20),
          //         const SizedBox(width: 8),
          //         Expanded(
          //           child: Text(
          //             'Search · ${reel.username} 1 by khaby lame',
          //             style: const TextStyle(
          //               color: Colors.white70,
          //               fontSize: 15,
          //               fontWeight: FontWeight.w400,
          //             ),
          //             overflow: TextOverflow.ellipsis,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
              ],
            );
          },
        );
      },
    );
  }
}
