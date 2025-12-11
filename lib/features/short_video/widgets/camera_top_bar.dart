import 'dart:developer';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/view/media_preview_screen.dart';
import 'package:globilive/features/short_video/widgets/sound_bottom_sheet.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:globilive/firebase_services/services/media_services.dart';
import 'package:provider/provider.dart';

class CameraTopBar extends StatefulWidget {
  const CameraTopBar({super.key});

  @override
  State<CameraTopBar> createState() => _CameraTopBarState();
}

class _CameraTopBarState extends State<CameraTopBar> {
  final AudioPlayer _audioPlayer = AudioPlayer(); // <-- add player

  @override
  void dispose() {
    _audioPlayer.stop(); // stop audio when top bar disposed
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _playSelectedAudioIfExists();
  }

  Future<void> _playSelectedAudioIfExists() async {
    final cameraProvider = context.read<CameraStateProvider>();
    final audio = cameraProvider.selectedAudio;
    if (audio != null) {
      await _playSelectedAudio(audio);
    }
  }

  Future<void> _playSelectedAudio(Map<String, dynamic> audio) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(audio["url"]));
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  Future<void> _showSoundPicker(BuildContext context) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SoundListSheet(
        onSelect: (audio) {
          Navigator.pop(context, audio); // Return selected audio
        },
      ),
    );

    if (result != null) {
      final cameraProvider = context.read<CameraStateProvider>();
      cameraProvider.setSelectedAudio(result);

      // Play audio automatically
      await _playSelectedAudio(result);
    }
  }

  // When user removes selected audio
  void _removeAudio() {
    final cameraProvider = context.read<CameraStateProvider>();
    _audioPlayer.stop();
    cameraProvider.clearSelectedAudio();
  }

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
    final cameraProvider = context.watch<CameraStateProvider>();
    final selectedAudio = cameraProvider.selectedAudio;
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
            selectedAudio != null
                ? _buildSelectedAudio(selectedAudio)
                : _buildAddSoundButton(context),
            _buildGalleryButton(context),
          ],
        ),
      ),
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
          GestureDetector(
            onTap: _removeAudio,
            child: const Icon(Icons.close, color: Colors.white, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildAddSoundButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSoundPicker(context),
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

  String trimAudioName(String name) {
    final words = name.split(' ');
    if (words.length <= 2) return name;
    return words.sublist(0, 2).join(' ');
  }
}
