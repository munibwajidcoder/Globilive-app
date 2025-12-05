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
  Player? _player;
  VideoController? _videoController;
  bool _isOpened = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _initPlayer();
    }
  }

  Future<void> _initPlayer() async {
    _disposePlayer(); // ensure clean
    _hasError = false;
    _isOpened = false;
    setState(() {});
    _player = Player();
    _videoController = VideoController(_player!);
    try {
      // await open to know when media is ready
      await _player!.open(Media(widget.url));

      // make sure audio is enabled (setVolume exists; setMuted doesn't in this version)
      try {
        _player!.setVolume(1.0); // full volume
      } catch (_) {}

      // debug: confirm media opened
      // ignore: avoid_print
      print('ReelVideoPlayer: opened media ${widget.url}');
      _isOpened = true;
      if (widget.isActive) {
        _player!.play();
      } else {
        _player!.pause();
      }
    } catch (e, s) {
      // log and mark error
      // ignore: avoid_print
      print('ReelVideoPlayer: open error $e\n$s');
      _hasError = true;
    }
    if (mounted) setState(() {});
  }

  void _disposePlayer() {
    try {
      _player?.dispose();
    } catch (_) {}
    _player = null;
    _videoController = null;
    _isOpened = false;
    _hasError = false;
  }

  @override
  void didUpdateWidget(covariant ReelVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    // URL changed while active -> reinit
    if (oldWidget.url != widget.url && widget.isActive) {
      _initPlayer();
      return;
    }

    // Became active -> init (lazy)
    if (!oldWidget.isActive && widget.isActive) {
      _initPlayer();
      return;
    }

    // Became inactive -> pause (and dispose to save resources)
    if (oldWidget.isActive && !widget.isActive) {
      _player?.pause();
      // dispose to free resources (optional delay can be added)
      _disposePlayer();
      setState(() {});
      return;
    }
  }

  @override
  void dispose() {
    _disposePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return SizedBox.expand(
        child: Image.network(
          widget.fallbackImage,
          fit: widget.fit,
          errorBuilder: (_, __, ___) =>
              const Center(child: Icon(Icons.broken_image)),
        ),
      );
    }

    // If not initialized show thumbnail (cheap) to avoid creating many players
    if (_player == null || !_isOpened) {
      return SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.fallbackImage,
              fit: widget.fit,
              errorBuilder: (_, __, ___) => const DecoratedBox(
                decoration: BoxDecoration(color: Colors.black),
              ),
            ),
            if (_player != null && !_isOpened)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    // ready to render video
    return SizedBox.expand(
      child: Video(controller: _videoController!, fit: widget.fit),
    );
  }
}
