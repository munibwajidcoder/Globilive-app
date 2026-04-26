import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/short_video/viewmodel/short_video_base_provider.dart';
import 'package:globilive/features/short_video/widgets/animated_disk.dart';
import 'package:globilive/features/short_video/widgets/comment_bottomsheet.dart';
import 'package:globilive/features/short_video/widgets/like_button.dart';
import 'package:globilive/features/short_video/widgets/user_avatar.dart';
import 'package:globilive/features/short_video/widgets/video_detail.dart';
import 'package:globilive/firebase_services/model/short_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:globilive/firebase_services/providers/call_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Main Feed Widget
// ─────────────────────────────────────────────────────────────────────────────

class ShortVideoFeedWidget<T extends ShortVideoBaseProvider> extends StatefulWidget {
  final PageController pageController;
  final String scope;

  const ShortVideoFeedWidget({
    super.key,
    required this.pageController,
    required this.scope,
  });

  @override
  State<ShortVideoFeedWidget<T>> createState() => _ShortVideoFeedWidgetState<T>();
}

class _ShortVideoFeedWidgetState<T extends ShortVideoBaseProvider>
    extends State<ShortVideoFeedWidget<T>> with WidgetsBindingObserver, RouteAware {
  double _visibleFraction = 0.0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Register this screen with the route observer
      final route = ModalRoute.of(context);
      if (route is PageRoute) {
        NavigationService.routeObserver.subscribe(this, route);
      }

      final provider = context.read<T>();
      if (provider.reels.isEmpty) {
        provider.fetchMoreReels();
      } else {
        provider.ensurePlayersInitialized();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NavigationService.routeObserver.unsubscribe(this);
    
    // Release resources immediately to prevent background audio.
    try {
      context.read<T>().clearAllPlayers();
    } catch (e) {
      debugPrint("Error clearing players on dispose: $e");
    }
    
    super.dispose();
  }

  // RouteAware methods
  @override
  void didPushNext() {
    // Called when a new route has been pushed, and the current route is no longer visible.
    context.read<T>().pauseCurrentVideo();
  }

  @override
  void didPopNext() {
    // Called when the top route has been popped off, and the current route shows up.
    // We can resume here if we want, but VisibilityDetector will also handle it.
    context.read<T>().playCurrentVideo();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final provider = context.read<T>();
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      provider.pauseCurrentVideo();
    } else if (state == AppLifecycleState.resumed) {
      // Only resume if the widget is visible
      if (_visibleFraction >= 0.9) {
        provider.playCurrentVideo();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('feed_${widget.scope}'),
      onVisibilityChanged: (info) {
        if (!mounted) return;
        _visibleFraction = info.visibleFraction;
        final provider = context.read<T>();
        if (_visibleFraction <= 0.1) {
          // If mostly hidden, pause
          provider.pauseCurrentVideo();
        } else if (_visibleFraction >= 0.9) {
          // If mostly visible, play
          provider.playCurrentVideo();
        }
      },
      child: Selector<T, ({int count, bool isLoading})>(
        // Only rebuild when reel count or loading state changes — not on every
        // currentIndex update. This is the key to eliminating scroll lag.
        selector: (_, p) => (count: p.reels.length, isLoading: p.isLoading),
        builder: (context, data, child) {
          if (data.isLoading && data.count == 0) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (data.count == 0) {
            return const Center(
              child: Text(
                'No videos available',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final provider = context.read<T>();

          return RefreshIndicator(
            onRefresh: () async {
              provider.setReels([]); // Clear and reset
              await provider.fetchMoreReels();
            },
            child: PageView.builder(
              controller: widget.pageController,
              scrollDirection: Axis.vertical,
              onPageChanged: provider.onVideoChanged,
              itemCount: data.count,
              itemBuilder: (context, index) {
                final reel = provider.reels[index];
                // RepaintBoundary prevents adjacent pages from repainting
                // when the current page's state changes (likes, saves, etc.)
                return RepaintBoundary(
                  child: _ReelPageItem<T>(
                    key: ValueKey(reel.shortId),
                    index: index,
                    reel: reel,
                    scope: widget.scope,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual Reel Page  (keeps itself alive so it doesn't rebuild on scroll)
// ─────────────────────────────────────────────────────────────────────────────

class _ReelPageItem<T extends ShortVideoBaseProvider> extends StatefulWidget {
  final int index;
  final ShortModel reel;
  final String scope;

  const _ReelPageItem({
    super.key,
    required this.index,
    required this.reel,
    required this.scope,
  });

  @override
  State<_ReelPageItem<T>> createState() => _ReelPageItemState<T>();
}

class _ReelPageItemState<T extends ShortVideoBaseProvider>
    extends State<_ReelPageItem<T>> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // Prevents this page from being torn down

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final width = MediaQuery.of(context).size.width;
    // Removed context.watch<UserManager>() to prevent full page rebuilds on user state changes

    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Video player ────────────────────────────────────────────────────
        GestureDetector(
          onTap: () {
            context.read<T>().togglePlayPause();
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              _PooledVideoPlayer<T>(
                index: widget.index,
                fallbackImage: widget.reel.thumbnailUrl,
              ),
              // Play icon overlay when paused
              Selector<T, bool>(
                selector: (_, p) => p.isPaused && p.currentIndex == widget.index,
                builder: (context, isPaused, child) {
                  return isPaused
                      ? Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 64,
                            ),
                          ),
                        )
                      : const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),

        // ── Right-side action column ────────────────────────────────────────
        Positioned(
          right: 8,
          bottom: 120,
          top: 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Spacer(),
              UserAvatar(
                isforyou: true,
                profileUrl: widget.reel.uploaderProfileUrl,
              ),
              const SizedBox(height: 16),
              LikeButton(index: widget.index, scope: widget.scope),
              const SizedBox(height: 16),
              CommentButton(shortId: widget.reel.shortId),
              const SizedBox(height: 16),
              // Save / Bookmark
              _SaveButton<T>(index: widget.index, reel: widget.reel),
              const SizedBox(height: 16),
              // Share
              _ShareButton<T>(
                index: widget.index,
                shortId: widget.reel.shortId,
                mediaUrl: widget.reel.mediaUrl,
              ),
            ],
          ),
        ),

        // ── Music disc ──────────────────────────────────────────────────────
        const Positioned(
          right: 8,
          bottom: 50,
          child: AnimatedDisc(),
        ),

        // ── Caption / username / music ──────────────────────────────────────
        Positioned(
          width: width * 0.75,
          left: 10,
          bottom: 50,
          child: VideoDetailSection(
            username: widget.reel.uploaderUsername,
            videoCaption: widget.reel.description,
            musicName: widget.reel.musicId,
            width: width,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pooled video player  (reads controller from provider pool)
// ─────────────────────────────────────────────────────────────────────────────

class _PooledVideoPlayer<T extends ShortVideoBaseProvider> extends StatelessWidget {
  final int index;
  final String fallbackImage;
  final BoxFit fit;

  const _PooledVideoPlayer({
    super.key,
    required this.index,
    required this.fallbackImage,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // Use Selector so this widget only rebuilds when the player for THIS
    // index becomes available — not on every unrelated provider change.
    return Selector<T, VideoController?>(
      selector: (_, p) => p.getController(index),
      builder: (context, controller, child) {
        if (controller == null) {
          return Stack(
            fit: StackFit.expand,
            children: [
              if (fallbackImage.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: fallbackImage,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const ColoredBox(color: Colors.black),
                  errorWidget: (_, __, ___) =>
                      const ColoredBox(color: Colors.black),
                )
              else
                const ColoredBox(color: Colors.black),
              const Center(
                child: CircularProgressIndicator(color: Colors.white70),
              ),
            ],
          );
        }

        return Video(
          controller: controller,
          fit: fit,
          controls: NoVideoControls,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Save (Bookmark) button
// ─────────────────────────────────────────────────────────────────────────────

class _SaveButton<T extends ShortVideoBaseProvider> extends StatelessWidget {
  final int index;
  final ShortModel reel;

  const _SaveButton({super.key, required this.index, required this.reel});

  @override
  Widget build(BuildContext context) {
    return Selector<UserManager, String?>(
      selector: (_, um) => um.currentUser?.userId,
      builder: (context, userId, child) {
        final isSaved = userId != null && reel.savedByUserIds.contains(userId);

        return Column(
          children: [
            IconButton(
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_outline,
                color: isSaved ? Colors.amber : Colors.white,
                size: 36,
              ),
              onPressed: () {
                if (userId != null) {
                  context.read<T>().toggleSave(index, userId);
                } else {
                  showSnackbar(
                      message: 'Please login to save videos', isError: true);
                }
              },
            ),
            Text(
              reel.savedByUserIds.length.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Share button
// ─────────────────────────────────────────────────────────────────────────────

class _ShareButton<T extends ShortVideoBaseProvider> extends StatelessWidget {
  final int index;
  final String shortId;
  final String mediaUrl;

  const _ShareButton({
    super.key,
    required this.index,
    required this.shortId,
    required this.mediaUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Selector<T, int>(
      selector: (_, p) =>
          p.reels.length > index ? p.reels[index].sharedByUserIds.length : 0,
      builder: (context, shareCount, child) {
        return GestureDetector(
          onTap: () async {
            final user = context.read<UserManager>().currentUser;
            if (user != null) {
              await context.read<T>().trackShare(index, user.userId!);
            }
            Share.share('Check out this video on Globilive: $mediaUrl');
          },
          child: Column(
            children: [
              SvgPicture.asset(AppIcon.shareIcon1, height: 34),
              Text(
                'Share',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: colorScheme(context).onPrimary),
              ),
              Text(
                shareCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
