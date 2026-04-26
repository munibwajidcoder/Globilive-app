import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/viewmodel/for_you_provider.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';

class ReelVideoPlayer extends StatelessWidget {
  final int index;
  final BoxFit fit;
  final String fallbackImage;

  const ReelVideoPlayer({
    super.key,
    required this.index,
    this.fit = BoxFit.cover,
    required this.fallbackImage,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ForYouProvider>(
      builder: (context, provider, child) {
        final controller = provider.getController(index);
        final player = provider.getPlayer(index);

        if (controller == null || player == null) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.network(fallbackImage, fit: BoxFit.cover),
              const Center(child: CircularProgressIndicator(color: Colors.white70)),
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
