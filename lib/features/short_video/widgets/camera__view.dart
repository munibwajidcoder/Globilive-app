import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:globilive/features/short_video/widgets/grid_overlay.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:globilive/firebase_services/providers/recording_provider.dart';
import 'package:provider/provider.dart';

class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  bool _mounted = true;

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CameraStateProvider, RecordingProvider>(
      builder: (context, cameraProvider, recordingProvider, _) {
        return Selector<CameraStateProvider, CameraController?>(
          selector: (_, p) => p.cameraController,
          shouldRebuild: (prev, next) {
            // Only rebuild if controller actually changed
            if (prev == null && next == null) return false;
            if (prev?.hashCode != next?.hashCode) return true;
            return false;
          },
          builder: (_, controller, __) {
            if (!_mounted) return const SizedBox();

            final isRecording = recordingProvider.isRecording;

            // If recording is in progress, don't show loading spinner
            if (isRecording) {
              // Keep showing current preview if available
              if (controller != null && _isControllerValid(controller)) {
                return _buildCameraPreview(controller, cameraProvider);
              }
              // If no controller but recording, show recording UI
              return _buildRecordingUI();
            }

            // Validate controller for non-recording state
            if (!_isControllerValid(controller)) {
              return _buildLoading();
            }

            return _buildCameraPreview(controller!, cameraProvider);
          },
        );
      },
    );
  }

  bool _isControllerValid(CameraController? controller) {
    if (controller == null) return false;

    try {
      // Check if controller is initialized
      return controller.value.isInitialized;
    } catch (e) {
      return false;
    }
  }

  Widget _buildCameraPreview(CameraController controller, CameraStateProvider provider) {
    return ValueListenableBuilder<CameraValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (!_mounted) return const SizedBox();

        if (!value.isInitialized || value.hasError) {
          return _buildLoading();
        }

        return SizedBox.expand(
          child: Container(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: AspectRatio(
                    aspectRatio: provider.aspectRatio,
                    child: _SafeCameraPreview(controller: controller),
                  ),
                ),
                // Don't show grid while recording
                if (!provider.isRecording && provider.gridType != GridType.off)
                  GridOverlay(type: provider.gridType),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoading() {
    return Container(
      color: Colors.black,
      child: const Center(
        child: SpinKitFadingCircle(color: Colors.white),
      ),
    );
  }

  Widget _buildRecordingUI() {
    return Container(
      color: Colors.black,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam, color: Colors.red, size: 50),
            SizedBox(height: 16),
            Text(
              'Recording...',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafeCameraPreview extends StatelessWidget {
  final CameraController controller;

  const _SafeCameraPreview({required this.controller});

  @override
  Widget build(BuildContext context) {
    try {
      return CameraPreview(controller);
    } catch (e) {
      debugPrint('CameraPreview error: $e');
      return Container(color: Colors.black);
    }
  }
}