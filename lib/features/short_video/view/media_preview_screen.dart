import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/firebase_services/providers/media_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:video_player/video_player.dart';
import 'package:globilive/features/short_video/viewmodel/tab_provider.dart';

class MediaPreviewScreen extends StatefulWidget {
  final File mediaFile;
  final bool isVideo;
  Map<String, dynamic>? musicData;

  MediaPreviewScreen({
    super.key,
    required this.mediaFile,
    required this.isVideo,
    this.musicData,
  });

  @override
  State<MediaPreviewScreen> createState() => _MediaPreviewScreenState();
}

class _MediaPreviewScreenState extends State<MediaPreviewScreen> {
  final TextEditingController descriptionController = TextEditingController();
  VideoPlayerController? _videoController;
  AudioPlayer? _audioPlayer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    log("AUdio Data: ${widget.musicData}");
    if (widget.isVideo) _initializeVideo();
    final audioData = widget.musicData?["audio"];
    final audioUrl = audioData?["url"] ?? "";

    if (audioUrl.isNotEmpty) {
      _playMusic(audioUrl);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  String trimAudioName(String name) {
    const maxLength = 15;
    if (name.length <= maxLength) return name;
    return '${name.substring(0, maxLength - 3)}...';
  }

  Future<void> _initializeVideo() async {
    try {
      if (!mounted) return;

      if (widget.mediaFile.path.startsWith('http')) {
        _videoController = VideoPlayerController.network(widget.mediaFile.path);
      } else {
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

  Future<void> _playMusic(String url) async {
    if (url.isEmpty) return;
    _audioPlayer = AudioPlayer();

    _audioPlayer!.onPlayerComplete.listen((event) {
      _audioPlayer!.seek(Duration.zero);
      _audioPlayer!.resume();
    });

    try {
      await _audioPlayer!.play(UrlSource(url));
    } catch (e) {
      debugPrint("Error playing audio: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MediaProvider>(
      builder: (context, mediaProvider, child) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    widget.isVideo ? _videoController?.dispose() : null;
                    Navigator.pop(context, false);
                  },
                ),
                title: widget.musicData != null
                    ? _buildSelectedAudio(widget.musicData!)
                    : null,
                centerTitle: true,
              ),
              body: Column(
                children: [
                  Expanded(
                    child: widget.isVideo
                        ? _buildVideoPreview()
                        : _buildImagePreview(),
                  ),
                  SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: CustomTextField(
                      controller: descriptionController,
                      backgroundColor: Colors.transparent,
                      borderColor: Colors.blue,
                      hintColor: AppColors.appPink,
                      textColor: Colors.white,
                      hintText: 'Add description...',
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _buildBottomBar(),
            ),
            mediaProvider.isLoading
                ? AbsorbPointer(
                    absorbing: true,
                    child: Container(
                      color: Colors.black.withOpacity(0.5),
                      child: const Center(
                        child: SpinKitFadingCircle(
                          color: Colors.white,
                          size: 50.0,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ],
        );
      },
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
              onPressed: () {
                widget.isVideo ? _videoController?.dispose() : null;
                Navigator.pop(context, false);
              },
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
            child: Consumer<MediaProvider>(
              builder: (context, mediaProvider, child) {
                return ElevatedButton(
                  onPressed: () {
                    _showUploadProgressDialog(context, mediaProvider);
                    mediaProvider
                        .uploadShort(
                      context,
                      description: descriptionController.text.trim(),
                      isVideo: widget.isVideo,
                      selectedAudio: widget.musicData,
                    )
                        .then((_) {
                      // Close progress dialog
                      Navigator.pop(context);

                      // Show success dialog
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: AppColors.primary,
                          title: const Text("Success",
                              style: TextStyle(color: Colors.white)),
                          content: const Text(
                              "Your video has been uploaded successfully!",
                              style: TextStyle(color: Colors.white70)),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _finishPosting();
                              },
                              child: const Text("OK",
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    }).catchError((e) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Upload failed: $e")),
                      );
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Post'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadProgressDialog(
      BuildContext context, MediaProvider mediaProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Consumer<MediaProvider>(
              builder: (context, provider, child) {
                return AlertDialog(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Uploading Video...",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      CircularProgressIndicator(
                        value: provider.uploadProgress,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.appPink),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "${(provider.uploadProgress * 100).toInt()}%",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _finishPosting() {
    // Set tab to For You (index 3) so user sees their new video
    context.read<TabProvider>().updateSelectedIndex(3);
    
    widget.mediaFile.delete();
    widget.isVideo ? _videoController?.dispose() : null;
    
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouteNames.bottomNavScreen,
      arguments: 0, // 0 is ShortVideoScreen in BottomNavigationScreen
      (route) => false,
    );
  }

  Widget _buildSelectedAudio(Map<String, dynamic> selectedAudio) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            trimAudioName(selectedAudio["name"] ?? "Unknown"),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
