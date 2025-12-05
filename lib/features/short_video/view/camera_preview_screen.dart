import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:globilive/features/short_video/viewmodel/camera_provider.dart';
import 'package:globilive/features/short_video/view/media_preview_screen.dart';
import 'dart:io';
import 'dart:async';

class CameraPreviewScreen extends StatelessWidget {
  const CameraPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: const CameraPreviewBody(),
    );
  }
}

/// Extracted body widget so this UI can be embedded without an extra Scaffold
class CameraPreviewBody extends StatefulWidget {
  const CameraPreviewBody({super.key});

  @override
  State<CameraPreviewBody> createState() => _CameraPreviewBodyState();
}

class _CameraPreviewBodyState extends State<CameraPreviewBody> {
  String _selectedMode = '15s';
  bool _isRecording = false;
  bool _isFrontCamera = false;
  bool _isGridEnabled = false;
  String _selectedAspectRatio = '4:3';
  final ScrollController _scrollController = ScrollController();

  // Recording timer variables
  Timer? _recordingTimer;
  int _recordingSeconds = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CameraProvider>(context, listen: false).initializeCamera();
    });
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordingSeconds++;
      });

      // Auto-stop based on selected mode
      int maxDuration = _selectedMode == '15s'
          ? 15
          : _selectedMode == '30s'
          ? 30
          : 60;

      if (_recordingSeconds >= maxDuration) {
        _stopRecordingWithPreview();
      }
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
  }

  Future<void> _stopRecordingWithPreview() async {
    if (!_isRecording) return;

    final cameraProvider = Provider.of<CameraProvider>(context, listen: false);

    try {
      await cameraProvider.stopVideoRecording();
      _stopRecordingTimer();
      setState(() => _isRecording = false);

      // Get the captured video file
      final media = cameraProvider.selectedMedia;
      File? videoFile;

      if (media is File) {
        videoFile = media;
      } else if (media != null) {
        videoFile = File(media.path);
      }

      if (videoFile != null && mounted) {
        // Show preview screen
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) =>
                MediaPreviewScreen(mediaFile: videoFile!, isVideo: true),
          ),
        );

        // Handle user decision
        if (result == true) {
          // User pressed Save - navigate to bottomnav index 2
          if (mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        } else {
          // User pressed Cancel - delete the video and reinitialize camera
          await cameraProvider.clearSelectedMedia(reInitCamera: false);
          // Reinitialize camera after clearing media
          await cameraProvider.initializeCamera();
        }
      }
    } catch (e) {
      _stopRecordingTimer();
      setState(() => _isRecording = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  String _formatRecordingTime() {
    int minutes = _recordingSeconds ~/ 60;
    int seconds = _recordingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraProvider>(
      builder: (context, cameraProvider, child) {
        return Stack(
          children: [
            // Camera Preview - Full Screen
            _buildCameraView(cameraProvider),

            // Top Bar with Add Sound
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(child: _buildTopBar()),
            ),

            // Right Side Controls (Speed, Timer, Grid, Flip, Beauty, Aspect Ratio - All merged)
            Positioned(right: 12, bottom: 240, child: _buildRightControls()),

            // Bottom Controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomControls(cameraProvider),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.5),
            Colors.black.withOpacity(0.2),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Close button with animation
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 24),
            ),
          ),
          // Add Sound Button - TikTok style
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.35),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.music_note, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  const Text(
                    'Add sound',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Settings button
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.tune, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBeautifulControlButton(
          icon: Icons.speed,
          label: 'Speed',
          onTap: _showSpeedOptions,
        ),
        const SizedBox(height: 10),
        _buildBeautifulControlButton(
          icon: Icons.timer_outlined,
          label: 'Timer',
          onTap: _showTimerOptions,
        ),
        const SizedBox(height: 10),
        _buildBeautifulControlButton(
          icon: Icons.grid_on,
          label: 'Grid',
          isActive: _isGridEnabled,
          onTap: () => setState(() => _isGridEnabled = !_isGridEnabled),
        ),
        const SizedBox(height: 10),
        _buildBeautifulControlButton(
          icon: Icons.flip_camera_ios,
          label: 'Flip',
          onTap: () async {
            final cameraProvider = Provider.of<CameraProvider>(
              context,
              listen: false,
            );
            await cameraProvider.flipCamera();
            setState(() => _isFrontCamera = !_isFrontCamera);
          },
        ),
        const SizedBox(height: 10),
        _buildBeautifulControlButton(
          icon: Icons.face,
          label: 'Beauty',
          onTap: () {},
        ),
        const SizedBox(height: 10),
        _buildBeautifulControlButton(
          icon: Icons.aspect_ratio,
          label: _selectedAspectRatio,
          onTap: _showAspectRatioOptions,
        ),
      ],
    );
  }

  Widget _buildBeautifulControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      colors: [Colors.amber.shade400, Colors.amber.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.4),
                        Colors.black.withOpacity(0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? Colors.amber.withOpacity(0.4)
                      : Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.black : Colors.white,
              size: 22,
            ),
          ),
          // const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(CameraProvider cameraProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.95),
            Colors.black.withOpacity(0.85),
            Colors.black.withOpacity(0.6),
            Colors.black.withOpacity(0.3),
            Colors.transparent,
          ],
          stops: const [0, 0.2, 0.4, 0.7, 1],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 30),

          // Show Timer when recording, otherwise show mode selector
          _isRecording ? _buildRecordingTimer() : _buildSlideableModeSelector(),

          const SizedBox(height: 30),

          // Main controls row: Effects, Capture Button, Gallery
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Effects button on left
                _buildBottomActionButton(
                  icon: Icons.auto_awesome,
                  label: 'Effects',
                  onTap: () {},
                ),

                const SizedBox(width: 16),

                // Center Capture Button with red indicator and white border
                GestureDetector(
                  onTap: () async {
                    // Check if it's photo mode or video mode (15s, 30s, 1m, TEXT)
                    if (_selectedMode == 'PHOTO' || _selectedMode == 'TEXT') {
                      // Photo mode - take picture and show preview
                      try {
                        // Take picture but don't save yet
                        await cameraProvider.takePicture();

                        // Get the captured photo file
                        final media = cameraProvider.selectedMedia;
                        File? photoFile;

                        if (media is File) {
                          photoFile = media;
                        } else if (media != null) {
                          // If it's not a File, convert it
                          photoFile = File(media.path);
                        }

                        if (photoFile != null && mounted) {
                          // Show preview screen
                          final shouldSave = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MediaPreviewScreen(
                                mediaFile: photoFile!,
                                isVideo: false,
                              ),
                            ),
                          );

                          // Handle user decision
                          if (shouldSave == true) {
                            // User pressed Save - navigate to bottomnav index 2
                            if (mounted) {
                              Navigator.of(
                                context,
                              ).popUntil((route) => route.isFirst);
                              // The bottom navigation will handle showing index 2
                            }
                          } else {
                            // User pressed Cancel - delete the photo and stay on camera
                            await cameraProvider.clearSelectedMedia(
                              reInitCamera: false,
                            );
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Error: $e')));
                        }
                      }
                    } else if (['15s', '30s', '1m'].contains(_selectedMode)) {
                      // Video mode - toggle recording
                      if (_isRecording) {
                        // Stop recording and show preview
                        _stopRecordingWithPreview();
                      } else {
                        // Start recording
                        try {
                          await cameraProvider.startVideoRecording();
                          setState(() => _isRecording = true);
                          _startRecordingTimer();
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      }
                    }
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer white border circle
                      Container(
                        width: 80,
                        height: 80,
                        decoration: ShapeDecoration(
                          shape: CircleBorder(
                            side: BorderSide(color: Colors.white, width: 4),
                          ),
                          shadows: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.4),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      // Red indicator in center - changes shape and size when recording
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: _isRecording ? 21 : 64, // 1/3 of 64 ≈ 21
                        height: _isRecording ? 21 : 64,
                        decoration: ShapeDecoration(
                          color: Colors.red,
                          shape: _isRecording
                              ? RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                )
                              : const CircleBorder(),
                          shadows: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.6),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // Gallery button on right
                _buildBottomActionButton(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () async {
                    try {
                      // Pick media from gallery
                      await cameraProvider.pickMedia();

                      // Get the selected media
                      final media = cameraProvider.selectedMedia;

                      if (media != null && mounted) {
                        File? mediaFile;

                        if (media is File) {
                          mediaFile = media;
                        } else if (media != null) {
                          mediaFile = File(media.path);
                        }

                        if (mediaFile != null) {
                          // Determine if it's a video or photo
                          final isVideo =
                              mediaFile.path.toLowerCase().endsWith('.mp4') ||
                              mediaFile.path.toLowerCase().endsWith('.mov') ||
                              mediaFile.path.toLowerCase().endsWith('.avi');

                          // Show preview screen
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MediaPreviewScreen(
                                mediaFile: mediaFile!,
                                isVideo: isVideo,
                              ),
                            ),
                          );

                          // Handle user decision
                          if (result == true) {
                            // User pressed Save - navigate to bottomnav index 2
                            if (mounted) {
                              Navigator.of(
                                context,
                              ).popUntil((route) => route.isFirst);
                            }
                          } else {
                            // User pressed Cancel - delete the media and reinitialize camera
                            await cameraProvider.clearSelectedMedia(
                              reInitCamera: false,
                            );
                            // Reinitialize camera since pickMedia disposed it
                            await cameraProvider.initializeCamera();
                          }
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('Error: $e')));
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingTimer() {
    return Container(
      width: 120,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.5),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          _formatRecordingTime(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSlideableModeSelector() {
    final modes = ['15s', '30s', '1m', 'PHOTO', 'TEXT'];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: modes.length,
        padding: const EdgeInsets.symmetric(horizontal: 40),
        itemBuilder: (context, index) {
          final mode = modes[index];
          final isSelected = _selectedMode == mode;

          return GestureDetector(
            onTap: () {
              // Prevent mode change while recording
              if (_isRecording) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Stop recording before changing mode'),
                    duration: Duration(seconds: 1),
                  ),
                );
                return;
              }

              setState(() {
                _selectedMode = mode;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: isSelected
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 6)
                  : EdgeInsets.zero,
              decoration: isSelected
                  ? BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    )
                  : const BoxDecoration(),
              child: Center(
                child: Text(
                  mode,
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 15,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? backgroundColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.black.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraView(CameraProvider cameraProvider) {
    final ctrl = cameraProvider.cameraController;

    if (ctrl == null || !ctrl.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // Handle orientation and aspect ratio
    final previewSize = ctrl.value.previewSize!;
    final deviceRatio = MediaQuery.of(context).size.aspectRatio;
    final previewRatio = previewSize.height / previewSize.width; // note swap

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Transform.scale(
              scale: previewRatio / deviceRatio,
              child: AspectRatio(
                aspectRatio: previewRatio,
                child: CameraPreview(ctrl),
              ),
            ),
          ),
          if (_isGridEnabled) _buildGridOverlay(),
        ],
      ),
    );
  }

  Widget _buildGridOverlay() {
    return CustomPaint(size: Size.infinite, painter: GridPainter());
  }

  void _showSpeedOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Speed',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: ['0.3x', '0.5x', 'Normal', '2x', '3x']
                  .map(
                    (speed) => GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.25),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          speed,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showTimerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Timer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: ['Off', '3s', '10s']
                  .map(
                    (option) => GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.25),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          option,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showAspectRatioOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Aspect Ratio',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: ['4:3', '16:9', '1:1']
                  .map(
                    (ratio) => GestureDetector(
                      onTap: () {
                        setState(() => _selectedAspectRatio = ratio);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.25),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          ratio,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 1.0;

    // Draw vertical lines
    for (int i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Draw horizontal lines
    for (int i = 1; i < 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) => false;
}
