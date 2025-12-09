import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/view/media_preview_screen.dart';
import 'package:globilive/firebase_services/services/media_services.dart';

class CameraTopBar extends StatelessWidget {
  const CameraTopBar({super.key});
  Future<void> _pickFromGallery(BuildContext context) async {
    try {
      final mediaService = MediaService();
      final file = await mediaService.pickImageFromGallery();

      if (file != null && context.mounted) {
        final isVideo = mediaService.isVideoFile(file.path);
        await _showPreview(context, file, isVideo: isVideo);
      }
    } catch (e) {
      if (context.mounted) {
        log('Error picking from gallery: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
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
            _buildCloseButton(context),
            _buildAddSoundButton(),
            _buildGalleryButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.close, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildAddSoundButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.music_note, color: Colors.white, size: 16),
            SizedBox(width: 6),
            Text(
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
    );
  }

  // Widget _buildSettingsButton() {
  //   return Consumer<CameraStateProvider>(
  //     builder: (context, cameraProvider, child) {
  //       return GestureDetector(
  //         onTap: () =>
  //         child: _buildGalleryButton(context)
  //     },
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

  // void _showSettingsMenu(BuildContext context, CameraStateProvider provider) {
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.grey.shade900,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //     ),
  //     builder: (context) => Container(
  //       padding: const EdgeInsets.all(20),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Container(
  //             width: 40,
  //             height: 4,
  //             decoration: BoxDecoration(
  //               color: Colors.white.withOpacity(0.3),
  //               borderRadius: BorderRadius.circular(2),
  //             ),
  //           ),
  //           const SizedBox(height: 20),
  //           const Text(
  //             'Camera Settings',
  //             style: TextStyle(
  //               color: Colors.white,
  //               fontSize: 18,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //           const SizedBox(height: 20),
  //           _buildSettingItem(
  //             icon: Icons.flash_on,
  //             title: 'Flash Mode',
  //             value: provider.flashMode.name.toUpperCase(),
  //             onTap: () => provider.toggleFlashMode(),
  //           ),
  //           _buildSettingItem(
  //             icon: Icons.grid_on,
  //             title: 'Grid',
  //             value: provider.gridType.name.toUpperCase(),
  //             onTap: () => provider.toggleGrid(),
  //           ),
  //           _buildSettingItem(
  //             icon: Icons.face,
  //             title: 'Beauty Mode',
  //             value: provider.beautyModeEnabled ? 'ON' : 'OFF',
  //             onTap: () => provider.toggleBeautyMode(),
  //           ),
  //           const SizedBox(height: 20),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildSettingItem({
  //   required IconData icon,
  //   required String title,
  //   required String value,
  //   required VoidCallback onTap,
  // }) {
  //   return ListTile(
  //     leading: Icon(icon, color: Colors.white),
  //     title: Text(title, style: const TextStyle(color: Colors.white)),
  //     trailing: Text(value, style: const TextStyle(color: Colors.white70)),
  //     onTap: onTap,
  //   );
  // }
  Future<void> _showPreview(
    BuildContext context,
    File file, {
    required bool isVideo,
  }) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MediaPreviewScreen(mediaFile: file, isVideo: isVideo),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}
