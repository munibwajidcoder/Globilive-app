import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class ReelVideoPlayer extends StatefulWidget {
  final String url;
  final bool isActive;
  final BoxFit fit;
  final String fallbackImage;

  const ReelVideoPlayer({
    super.key,
    required this.url,
    required this.isActive,
    this.fit = BoxFit.cover,
    required this.fallbackImage,
  });

  @override
  State<ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<ReelVideoPlayer> {
  late Player _player;
  late VideoController _videoController;
  bool _isOpened = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _videoController = VideoController(_player);
    _openVideo();
  }

  Future<void> _openVideo() async {
    _isOpened = false;
    _hasError = false;
    try {
      await _player.open(Media(widget.url));
      _player.setVolume(1.0);
      _isOpened = true;

      if (widget.isActive) {
        _player.play();
      } else {
        _player.pause();
      }
    } catch (e) {
      _hasError = true;
      // ignore: avoid_print
      print('Error opening video: $e');
    }
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant ReelVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _openVideo();
    }
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _player.play();
      } else {
        _player.pause();
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Image.network(widget.fallbackImage, fit: BoxFit.cover);
    }

    if (!_isOpened) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(widget.fallbackImage, fit: BoxFit.cover),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    return Video(controller: _videoController, fit: widget.fit);
  }
}
