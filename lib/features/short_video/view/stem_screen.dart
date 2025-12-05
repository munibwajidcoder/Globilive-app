import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/widgets/reel_video_player.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../model/reels_modal.dart';
import '../viewmodel/stem_provider.dart';
import '../widgets/animated_disk.dart';
import '../widgets/comment_bottomsheet.dart';
import '../widgets/like_button.dart';
import '../widgets/share_bottomsheet.dart';
import '../widgets/user_avatar.dart';
import '../widgets/video_detail.dart';

class StemScreen extends StatefulWidget {
  final PageController pageController;
  const StemScreen({super.key, required this.pageController});

  @override
  State<StemScreen> createState() => _StemScreenState();
}

class _StemScreenState extends State<StemScreen> {
  bool _isFavorite = false;
  int favoriteCount = 14700;

  @override
  Widget build(BuildContext context) {
    return Consumer<StemProvider>(
      builder: (context, stemProvider, child) {
        final reels = stemProvider.reels;
        final double width = MediaQuery.of(context).size.width;

        return PageView.builder(
          controller: widget.pageController,
          itemCount: reels.length,
          onPageChanged: (index) {
            stemProvider.onVideoChanged(index);
          },
          scrollDirection: Axis.vertical,
          itemBuilder: (context, index) {
            final reel = reels[index];
            final isActive = stemProvider.currentIndex == index;
            return _buildReelContent(reel, width, index, isActive);
          },
        );
      },
    );
  }

  Widget _buildReelContent(
    ReelModal reel,
    double width,
    int index,
    bool isActive,
  ) {
    return VisibilityDetector(
      key: Key('stem_image_$index'),
      onVisibilityChanged: (info) {},
      child: Stack(
        children: [
          ReelVideoPlayer(
            url: reel.videoUrl,
            fallbackImage: reel.imageUrl,
            isActive: isActive,
            fit: BoxFit.cover,
          ),

          // Right side column (profile, like, comment, favorite, share, small avatar, disc)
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
                LikeButton(index: index, scope: 'stem'),
                const SizedBox(height: 8),
                const CommentButton(),
                const SizedBox(height: 8),
                Column(
                  children: [
                    IconButton(
                      icon: Icon(
                        _isFavorite
                            ? Icons.bookmark_outlined
                            : Icons.bookmark_outline,
                        color: _isFavorite ? Colors.amber : Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        setState(() {
                          _isFavorite = !_isFavorite;
                          favoriteCount += _isFavorite ? 1 : -1;
                        });

                        showSnackbar(
                          message: _isFavorite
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
      ),
    );
  }
}
