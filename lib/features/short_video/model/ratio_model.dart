import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class AspectRatioModal {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _AspectRatioModalContent(),
    );
  }
}

class _AspectRatioModalContent extends StatelessWidget {
  const _AspectRatioModalContent();

  final List<Map<String, dynamic>> aspectRatios = const [
    {'label': '4:3', 'value': 4 / 3},
    {'label': '16:9', 'value': 16 / 9},
    {'label': '1:1', 'value': 1.0},
    {'label': '9:16', 'value': 9 / 16},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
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
            children: aspectRatios.map((ratio) {
              return GestureDetector(
                onTap: () {
                  _applyAspectRatio(context, ratio);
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
                    ratio['label'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'Note: Changing aspect ratio may affect video quality',
            style: TextStyle(color: Colors.white70, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _applyAspectRatio(BuildContext context, Map<String, dynamic> ratio) {
    final cameraProvider = context.read<CameraStateProvider>();
    cameraProvider.setAspectRatio(ratio['value']);
    showSnackbar(message: 'Aspect ratio set to ${ratio['label']}');
  }
}
