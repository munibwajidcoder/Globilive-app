import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/viewmodel/stem_provider.dart';
import 'package:globilive/features/short_video/widgets/short_video_feed_widget.dart';

class StemScreen extends StatelessWidget {
  final PageController pageController;
  const StemScreen({super.key, required this.pageController});

  @override
  Widget build(BuildContext context) {
    return ShortVideoFeedWidget<StemProvider>(
      pageController: pageController,
      scope: 'stem',
    );
  }
}
