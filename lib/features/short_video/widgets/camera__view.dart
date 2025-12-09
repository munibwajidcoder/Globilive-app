import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:globilive/features/short_video/widgets/grid_overlay.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:provider/provider.dart';

class CameraView extends StatelessWidget {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraStateProvider>(
      builder: (context, cameraProvider, child) {
        final controller = cameraProvider.cameraController;

        if (controller == null || !controller.value.isInitialized) {
          return const Center(
            child: SpinKitFadingCircle(color: Colors.white, size: 50.0),
          );
        }

        return SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildCameraPreview(controller),
              if (cameraProvider.gridType != GridType.off)
                GridOverlay(type: cameraProvider.gridType),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCameraPreview(CameraController controller) {
    return CameraPreview(controller);
  }
}
