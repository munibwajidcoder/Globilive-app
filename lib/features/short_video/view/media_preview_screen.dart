import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'dart:io';
import 'package:video_player/video_player.dart';

class MediaPreviewScreen extends StatefulWidget {
  final File mediaFile;
  final bool isVideo;

  const MediaPreviewScreen({
    super.key,
    required this.mediaFile,
    required this.isVideo,
  });

  @override
  State<MediaPreviewScreen> createState() => _MediaPreviewScreenState();
}

class _MediaPreviewScreenState extends State<MediaPreviewScreen> {
  bool _isSaving = false;

  VideoPlayerController? _videoController;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo) _initializeVideo();
  }

 Future<void> _initializeVideo() async {
  try {
    if (!mounted) return;

    if (widget.mediaFile.path.startsWith('http')) {
      // Network video
      _videoController = VideoPlayerController.network(widget.mediaFile.path);
    } else {
      // Local file
      _videoController = VideoPlayerController.file(widget.mediaFile);
    }

    await _videoController!.initialize();

    if (!mounted) return;

    _videoController!.setLooping(true);
    await _videoController!.play();

    setState(() => _isPlaying = true);
  } catch (e) {
    debugPrint("Video init error: $e");
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cannot play this video/audio.")),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: Center(
        child: widget.isVideo ? _buildVideoPreview() : _buildImagePreview(),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildImagePreview() {
    return InteractiveViewer(
      maxScale: 5.0,
      child: Image.file(widget.mediaFile, fit: BoxFit.contain),
    );
  }

  Widget _buildVideoPreview() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return const Center(
        child: SpinKitFadingCircle(color: Colors.white, size: 50.0),
      );
    }

    return GestureDetector(
      onTap: () {
        if (_videoController!.value.isPlaying) {
          _videoController!.pause();
          setState(() => _isPlaying = false);
        } else {
          _videoController!.play();
          setState(() => _isPlaying = true);
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio,
            child: VideoPlayer(_videoController!),
          ),
          if (!_isPlaying)
            const Icon(Icons.play_circle_fill, size: 80, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveMedia,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Post'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveMedia() async {
    setState(() => _isSaving = true);

    // Your save logic
  }
}
