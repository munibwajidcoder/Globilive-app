import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/viewmodel/for_you_provider.dart';
import 'package:globilive/features/short_video/widgets/short_video_feed_widget.dart';

class ForYouScreen extends StatelessWidget {
  final PageController pageController;
  const ForYouScreen({super.key, required this.pageController});

  @override
  Widget build(BuildContext context) {
    return ShortVideoFeedWidget<ForYouProvider>(
      pageController: pageController,
      scope: 'forYou',
    );
  }
}
