import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:globilive/features/audio_live_stream/view/select_seats_audio_stream_screen.dart';
import 'package:globilive/features/go_live/models/stream_type_model.dart';
import 'package:globilive/features/multi_guest_stream/view/select_seats_multi_guest_stream_screen.dart';
import 'package:globilive/features/short_video/view/post_create_live_screen.dart';
import 'package:globilive/features/single_live_stream/view/streamer/streamer_single_live_stream_screen.dart';
import 'package:globilive/features/pk_battle_stream/view/streamer/streamer_pk_match_screen.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:uuid/uuid.dart';

class ChooseStreamTypeScreen extends StatefulWidget {
  const ChooseStreamTypeScreen({super.key});

  @override
  State<ChooseStreamTypeScreen> createState() => _ChooseStreamTypeScreenState();
}

class _ChooseStreamTypeScreenState extends State<ChooseStreamTypeScreen> {
  File? pickedAudioFile;
  String? pickedAudioName;
  Duration? pickedAudioDuration;

  /// Call this on FloatingActionButton
  Future<void> previewAudio(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a'],
    );
    if (result == null) return;

    pickedAudioFile = File(result.files.single.path!);
    pickedAudioName = result.files.single.name;

    final player = AudioPlayer();
    await player.setSourceDeviceFile(pickedAudioFile!.path);

    pickedAudioDuration = await player.getDuration() ?? Duration.zero;

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Preview Audio"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(pickedAudioName!),
            SizedBox(height: 12),
            StreamBuilder<Duration>(
              stream: player.onPositionChanged,
              builder: (context, snapshot) {
                final pos = snapshot.data ?? Duration.zero;
                return Text(
                  "${pos.inMinutes}:${(pos.inSeconds % 60).toString().padLeft(2, '0')} / "
                  "${pickedAudioDuration!.inMinutes}:${(pickedAudioDuration!.inSeconds % 60).toString().padLeft(2, '0')}",
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(Icons.play_arrow),
                  onPressed: () => player.resume(),
                ),
                IconButton(
                  icon: Icon(Icons.pause),
                  onPressed: () => player.pause(),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              player.stop();
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              player.stop();
              Navigator.pop(context);
              await uploadAudio(context);
            },
            child: Text("Upload"),
          ),
        ],
      ),
    );
  }
  

  /// Upload function, uses the picked audio and duration
  Future<void> uploadAudio(BuildContext context) async {
    if (pickedAudioFile == null ||
        pickedAudioName == null ||
        pickedAudioDuration == null)
      return;

    try {
      final userId = UserManager().currentUser!.userId!;
      final audioId = Uuid().v4();
      final uniqueName =
          "${DateTime.now().millisecondsSinceEpoch}_$pickedAudioName";

      final ref = FirebaseStorage.instance.ref().child(
        "globilive_audio_songs/$uniqueName",
      );
      await ref.putFile(pickedAudioFile!);
      final audioUrl = await ref.getDownloadURL();
      final audioThumbUrl =
          "https://firebasestorage.googleapis.com/v0/b/global-4cf28.appspot.com/o/images%2F35%20Thought-Provoking%20Illustrations%20That%20I%20Created%20Over%20The%20Past%20Couple%20Of%20Years.jpeg?alt=media&token=bd23615b-725a-4d2e-bd25-465851cfbc83"; // You can implement thumbnail generation if needed

      await FirebaseFirestore.instance
          .collection("globiliveAudio")
          .doc(audioId)
          .set({
            "userId": userId,
            "audio": {
              "audioId": audioId,
              "url": audioUrl,
              "name": pickedAudioName,
              "singer": "Coolio ",
              "audioThumbUrl": audioThumbUrl,
              "duration": pickedAudioDuration!.inSeconds,
            },
            "uploadedAt": FieldValue.serverTimestamp(),
          });

      if (!context.mounted) return;
      showSnackbar(message: "Audio uploaded successfully!");
    } catch (e) {
      if (!context.mounted) return;
      showSnackbar(message: "Error uploading audio: $e");
    }

    // Clear after upload
    pickedAudioFile = null;
    pickedAudioName = null;
    pickedAudioDuration = null;
  }

  int selectedIndex = -1;

  List<StreamTypeOption> getOptions(bool isHost) {
    return [
      StreamTypeOption(title: "Go Live", icon: LucideIcons.video),
      StreamTypeOption(title: "Audio Stream", icon: LucideIcons.mic),
      StreamTypeOption(title: "Multi Broadcasting", icon: LucideIcons.users),
      StreamTypeOption(title: "PK Battle", icon: LucideIcons.swords),
      StreamTypeOption(title: "Create Videos", icon: LucideIcons.video),
    ];
  }

  void _navigateToScreen(int index, bool isHost) {
    Widget screen;
    switch (index) {
      case 0:
        screen = const StreamerSingleLiveStreamWrapper();
        break;
      case 1:
        screen = const SelectSeatsAudioStreamScreen();
        break;
      case 2:
        screen = SelectSeatsMultiGuestStreamScreen();
        break;
      case 3:
        screen = const StreamerPkMatchWrapper();
        break;
      case 4:
        screen = PostCreateLiveScreen();
        break;
      default:
        return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = UserManager().currentUser;
    final options = getOptions(user!.isHost!);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1B0B3A),
              Color(0xFF5701FF),
              Color(0xFFF17557),
              Color(0xFF9C4BD4),
            ],
            stops: [0.0, 0.4, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.live_tv_rounded,
                      color: Color(0xFF7C5CFA),
                      size: 30,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      user.isHost!
                          ? "Choose Stream Type"
                          : "Create Short Video",
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.1,
                        fontFamily: 'Montserrat',
                        shadows: [Shadow(color: Colors.black26, blurRadius: 6)],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 18),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = index == selectedIndex;

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() => selectedIndex = index);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 18,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.10)
                              : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? Color(0xFF7C5CFA)
                                : Colors.transparent,
                            width: 2.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? Color(0xFF7C5CFA).withOpacity(0.18)
                                  : Colors.black.withOpacity(0.07),
                              blurRadius: isSelected ? 18 : 8,
                              spreadRadius: isSelected ? 1 : 0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? Color(0xFF7C5CFA)
                                    : Colors.white12,
                                boxShadow: [
                                  if (isSelected)
                                    BoxShadow(
                                      color: Color(
                                        0xFF7C5CFA,
                                      ).withOpacity(0.18),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                ],
                              ),
                              padding: const EdgeInsets.all(13),
                              child: Icon(
                                option.icon,
                                size: 30,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white70,
                              ),
                            ),
                            const SizedBox(width: 22),
                            Expanded(
                              child: Text(
                                option.title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontSize: 18,
                                  fontFamily: 'Montserrat',
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF7C5CFA),
                                size: 28,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (selectedIndex != -1)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Montserrat',
                        ),
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Color(0xFF7C5CFA).withOpacity(0.18),
                      ),
                      onPressed: () =>
                          _navigateToScreen(selectedIndex, user.isHost!),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C5CFA), Color(0xFF23243A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: const Text("Continue"),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => previewAudio(context),
      //   backgroundColor: Colors.black54,
      //   child: const Icon(Icons.add, color: Colors.white),
      // ),
    );
  }
}
