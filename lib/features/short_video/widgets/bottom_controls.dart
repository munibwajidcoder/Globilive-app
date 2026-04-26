import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/view/media_preview_screen.dart';
import 'package:globilive/features/short_video/widgets/sound_bottom_sheet.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:globilive/firebase_services/providers/recording_provider.dart';
import 'package:globilive/firebase_services/providers/media_provider.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class CameraBottomControls extends StatelessWidget {
  const CameraBottomControls({super.key});
  @override
  Widget build(BuildContext context) {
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
          const _ModeSelector(),
          const SizedBox(height: 30),
          const _RecordingTimer(),
          const SizedBox(height: 30),
          _MainControls(),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector();
  @override
  Widget build(BuildContext context) {
    final cameraProvider = Provider.of<CameraStateProvider>(context);
    final recordingProvider = Provider.of<RecordingProvider>(context);
    if (recordingProvider.isRecording) {
      return const SizedBox.shrink();
    }
    final modes = CameraMode.values;
    final modeLabels = {
      CameraMode.video15s: '15s',
      CameraMode.video30s: '30s',
      CameraMode.video60s: '60s',
      CameraMode.photo: 'PHOTO',
    };
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: modes.length,
        padding: const EdgeInsets.symmetric(horizontal: 40),
        itemBuilder: (context, index) {
          final mode = modes[index];
          final isSelected = cameraProvider.cameraMode == mode;
          return GestureDetector(
            onTap: () {
              if (recordingProvider.isRecording) {
                showSnackbar(message: 'Cannot change mode while recording');
                return;
              }
              cameraProvider.setCameraMode(mode);
              if (mode == CameraMode.video15s) {
                recordingProvider.setDurationIndex(0);
              } else if (mode == CameraMode.video30s) {
                recordingProvider.setDurationIndex(1);
              } else if (mode == CameraMode.video60s) {
                recordingProvider.setDurationIndex(2);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(25),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Text(
                  modeLabels[mode]!,
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white.withOpacity(0.7),
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                    fontSize: 14,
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
}

class _RecordingTimer extends StatelessWidget {
  const _RecordingTimer();
  @override
  Widget build(BuildContext context) {
    final recordingProvider = Provider.of<RecordingProvider>(context);
    if (!recordingProvider.isRecording) {
      return const SizedBox.shrink();
    }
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
          recordingProvider.formattedTime,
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
}

// ignore: must_be_immutable
class _MainControls extends StatelessWidget {
  bool _isProcessing = false;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildGalleryButton(context),
          SizedBox(width: 65),
          _buildCaptureButton(),
        ],
      ),
    );
  }

  // Widget _buildEffectsButton() {
  //   return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Container(
  //         padding: const EdgeInsets.all(12),
  //         decoration: BoxDecoration(
  //           color: Colors.black.withOpacity(0.4),
  //           borderRadius: BorderRadius.circular(12),
  //           border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.black.withOpacity(0.3),
  //               blurRadius: 8,
  //               offset: const Offset(0, 2),
  //             ),
  //           ],
  //         ),
  //         child: const Icon(Icons.auto_awesome, color: Colors.white, size: 26),
  //       ),
  //       const SizedBox(height: 6),
  //       const Text(
  //         'Effects',
  //         style: TextStyle(
  //           color: Colors.white,
  //           fontSize: 11,
  //           fontWeight: FontWeight.w600,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildGalleryButton(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _pickFromGallery(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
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
            child: const Icon(
              Icons.photo_library,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Gallery',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCaptureButton() {
    return Consumer2<CameraStateProvider, RecordingProvider>(
      builder: (context, cameraProvider, recordingProvider, child) {
        final isRecording = recordingProvider.isRecording;
        return GestureDetector(
          onTap: () =>
              _handleCapture(context, cameraProvider, recordingProvider),
          onLongPress: () =>
              _handleLongPress(context, cameraProvider, recordingProvider),
          child: Stack(
            alignment: Alignment.center,
            children: [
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
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isRecording ? 21 : 64,
                height: isRecording ? 21 : 64,
                decoration: ShapeDecoration(
                  color: Colors.red,
                  shape: isRecording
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
        );
      },
    );
  }

  Future<void> _pickFromGallery(BuildContext context) async {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);

    await mediaProvider.pickMedia();
    final file = mediaProvider.selectedMedia;
    final isVideo = mediaProvider.isVideo;

    if (file != null && context.mounted) {
      await _showPreview(context, file, isVideo: isVideo);
    }
  }

  Future<void> _handleCapture(
    BuildContext context,
    CameraStateProvider cameraProvider,
    RecordingProvider recordingProvider,
  ) async {
    final mode = cameraProvider.cameraMode;
    log('=== CAPTURE HANDLER ===');
    log('Mode: $mode');
    log('Is Recording: ${recordingProvider.isRecording}');
    log('Camera Initialized: ${cameraProvider.isCameraInitialized}');
    if (_isProcessing) {
      log('Already processing, ignoring...');
      return;
    }
    _isProcessing = true;
    try {
      if (mode == CameraMode.photo) {
        log('Taking photo...');
        await _capturePhoto(context, cameraProvider);
      } else if ([
        CameraMode.video15s,
        CameraMode.video30s,
        CameraMode.video60s,
      ].contains(mode)) {
        if (recordingProvider.isRecording) {
          log('Stopping recording...');
          await _stopRecording(context, cameraProvider, recordingProvider);
        } else {
          log('Starting recording...');
          await _startRecording(context, recordingProvider);
        }
      }
    } catch (e) {
      log('Error in capture handler: $e');
    } finally {
      _isProcessing = false;
      log('Capture handler finished');
    }
  }

  Future<void> _handleLongPress(
    BuildContext context,
    CameraStateProvider cameraProvider,
    RecordingProvider recordingProvider,
  ) async {
    final mode = cameraProvider.cameraMode;
    if ([
          CameraMode.video15s,
          CameraMode.video30s,
          CameraMode.video60s,
        ].contains(mode) &&
        !recordingProvider.isRecording) {
      await _startRecording(context, recordingProvider);
    }
  }

  Future<void> _capturePhoto(
    BuildContext context,
    CameraStateProvider cameraProvider,
  ) async {
    try {
      final file = await cameraProvider.takePicture();
      final selectedAudio = cameraProvider.selectedAudio;
      await _showPreview(
        context,
        file,
        isVideo: false,
        musicData: selectedAudio,
      );
    } catch (e) {
      log('Error capturing photo: $e');
    }
  }

  Future<void> _startRecording(
    BuildContext context,
    RecordingProvider recordingProvider,
  ) async {
    final cameraProvider = Provider.of<CameraStateProvider>(
      context,
      listen: false,
    );
    if (!cameraProvider.isCameraInitialized) {
      showSnackbar(message: 'Initializing camera...');
      await cameraProvider.initializeCamera();
      if (!cameraProvider.isCameraInitialized) {
        showSnackbar(message: 'Failed to initialize camera');
        return;
      }
    }
    try {
      await cameraProvider.startRecording(
        recordingProvider,
        onStop: (file) async {
          final musicData = cameraProvider.selectedAudio;
          log('Recording finished, file: ${file.path}');
          if (context.mounted) {
            await _showPreview(
              context,
              file,
              isVideo: true,
              musicData: musicData,
            );
          }
        },
      );
      log('Recording started successfully');
    } catch (e) {
      log("Error starting video recording: $e");
      await recordingProvider.stopRecording(); // reset state if failed
      if (context.mounted) {
        showSnackbar(message: 'Failed to start recording: ${e.toString()}');
      }
    }
  }

  Future<void> _stopRecording(
    BuildContext context,
    CameraStateProvider cameraProvider,
    RecordingProvider recordingProvider,
  ) async {
    try {
      await cameraProvider.stopRecording(
        recordingProvider,
        onStop: (file) async {
          final musicData = cameraProvider.selectedAudio;
          if (context.mounted) {
            await _showPreview(
              context,
              file,
              isVideo: true,
              musicData: musicData,
            );
          }
        },
      );
    } catch (e) {
      log('Error stopping video recording: $e');
    }
  }

  Future<void> _showPreview(
    BuildContext context,
    File file, {
    required bool isVideo,
    Map<String, dynamic>? musicData,
  }) async {
    final songSheet = context.findAncestorStateOfType<SoundListSheetState>();
    songSheet?.stopAudio();
    if (context.mounted) {
      Provider.of<MediaProvider>(context, listen: false).setSelectedMedia(file);
    }
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => MediaPreviewScreen(
          mediaFile: file,
          isVideo: isVideo,
          musicData: musicData,
        ),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}
