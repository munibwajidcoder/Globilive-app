import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/model/ratio_model.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:provider/provider.dart';

class CameraRightControls extends StatelessWidget {
  const CameraRightControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 100),
        SizedBox(height: 16),
        _GridButton(),
        SizedBox(height: 16),
        _FlipButton(),
        SizedBox(height: 16),
        _FlashButton(),
        SizedBox(height: 16),
        _ControlButton(
          icon: Icons.aspect_ratio,
          label: 'Aspect',
          modalBuilder: AspectRatioModal.show,
        ),
        SizedBox(height: 16),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Function(BuildContext) modalBuilder;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.modalBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => modalBuilder(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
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
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(height: 6),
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
        ),
      ],
    );
  }
}

class _GridButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CameraStateProvider>(
      builder: (context, cameraProvider, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => cameraProvider.toggleGrid(),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: cameraProvider.gridType != GridType.off
                      ? LinearGradient(
                          colors: [
                            Colors.amber.shade400,
                            Colors.amber.shade600,
                          ],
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
                      color: cameraProvider.gridType != GridType.off
                          ? Colors.amber.withOpacity(0.4)
                          : Colors.black.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.grid_on,
                  color: cameraProvider.gridType != GridType.off
                      ? Colors.black
                      : Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Grid',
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
            ),
          ],
        );
      },
    );
  }
}

class _FlipButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CameraStateProvider>(
      builder: (context, cameraProvider, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => cameraProvider.flipCamera(),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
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
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.flip_camera_ios,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Flip',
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
            ),
          ],
        );
      },
    );
  }
}

class _FlashButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CameraStateProvider>(
      builder: (context, cameraProvider, child) {
        final isActive = cameraProvider.flashMode != FlashMode.off;
        final icon = switch (cameraProvider.flashMode) {
          FlashMode.off => Icons.flash_off,
          FlashMode.on => Icons.flash_on,
          FlashMode.auto => Icons.flash_auto,
          FlashMode.torch => Icons.highlight,
        };

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => cameraProvider.toggleFlashMode(),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: isActive
                      ? LinearGradient(
                          colors: [
                            Colors.amber.shade400,
                            Colors.amber.shade600,
                          ],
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
            ),
            const SizedBox(height: 6),
            Text(
              'Flash',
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
            ),
          ],
        );
      },
    );
  }
}
