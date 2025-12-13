import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:globilive/features/short_video/widgets/sound_bottom_sheet.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:provider/provider.dart';

class CameraTopBar extends StatefulWidget {
  const CameraTopBar({super.key});

  @override
  State<CameraTopBar> createState() => _CameraTopBarState();
}

class _CameraTopBarState extends State<CameraTopBar> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _audioPlayer.stop();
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

  String trimAudioName(String name) {
    const maxLength = 15;
    if (name.length <= maxLength) return name;
    return '${name.substring(0, maxLength - 3)}...';
  }

  @override
  Widget build(BuildContext context) {
    final cameraProvider = Provider.of<CameraStateProvider>(context);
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
            _FlipButton(),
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
}

Widget _buildCloseButton(BuildContext context) {
  return GestureDetector(
    onTap: () async {
      final cameraProvider = context.read<CameraStateProvider>();
      await cameraProvider.closeCameraPreview();
      cameraProvider.selectedAudio != null
          ? cameraProvider.clearSelectedAudio()
          : null;
      if (context.mounted) {
        Navigator.of(context).pop();
      }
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
