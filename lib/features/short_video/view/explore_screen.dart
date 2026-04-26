import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/viewmodel/explore_provider.dart';
import 'package:globilive/features/short_video/widgets/short_video_feed_widget.dart';

class ExploreScreen extends StatelessWidget {
  final PageController pageController;
  const ExploreScreen({super.key, required this.pageController});

  @override
  Widget build(BuildContext context) {
    return ShortVideoFeedWidget<ExploreProvider>(
      pageController: pageController,
      scope: 'explore',
    );
  }
}
