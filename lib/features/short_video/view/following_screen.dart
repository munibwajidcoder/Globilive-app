import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/viewmodel/following_provider.dart';
import 'package:globilive/features/short_video/widgets/short_video_feed_widget.dart';

class FollowingScreen extends StatelessWidget {
  final PageController pageController;
  const FollowingScreen({super.key, required this.pageController});

  @override
  Widget build(BuildContext context) {
    return ShortVideoFeedWidget<FollowingProvider>(
      pageController: pageController,
      scope: 'following',
    );
  }
}
