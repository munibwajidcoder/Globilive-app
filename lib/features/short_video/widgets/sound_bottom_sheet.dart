import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class SoundListSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSelect;
  const SoundListSheet({super.key, required this.onSelect});

  @override
  State<SoundListSheet> createState() => SoundListSheetState();
}

class SoundListSheetState extends State<SoundListSheet> {
  String? playingSoundId;
  String? loadingSoundId; 
  final AudioPlayer audioPlayer = AudioPlayer();

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }
   void stopAudio() async {
    if (playingSoundId != null) {
      await audioPlayer.stop();
      setState(() {
        playingSoundId = null;
        loadingSoundId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 16),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Select a Sound",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("globiliveAudio")
                  .orderBy("uploadedAt", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No audios available yet.",
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                final audioDocs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: audioDocs.length,
                  itemBuilder: (context, index) {
                    final doc = audioDocs[index];
                    final audioData = doc["audio"];
                    final audioId = doc.id;
                    final isPlaying = playingSoundId == audioId;
                    final isLoading = loadingSoundId == audioId;

                    return GestureDetector(
                      onTap: () {
                        if (isLoading) return;
                        widget.onSelect(audioData); // Close the bottom sheet
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            // Song Avatar
                            Container(
                              width: 45,
                              height: 45,
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white12,
                              ),
                              child: ClipOval(
                                child: Image.network(
                                  audioData["audioThumbUrl"] ?? "",
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.music_note,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 14),

                            // Title + Singer + Duration
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trimAudioName(
                                      audioData["name"] ?? "Unknown",
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${audioData["singer"] ?? "Unknown"} • ${formatDuration(audioData["duration"] ?? 0)}",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Play / Pause / Loading Button
                            GestureDetector(
                              onTap: () async {
                                if (isPlaying) {
                                  await audioPlayer.pause();
                                  setState(() {
                                    playingSoundId = null;
                                    loadingSoundId = null;
                                  });
                                } else {
                                  setState(() {
                                    loadingSoundId = audioId;
                                  });
                                  await audioPlayer.stop();
                                  await audioPlayer.play(
                                    UrlSource(audioData["url"]),
                                  );
                                  setState(() {
                                    playingSoundId = audioId;
                                    loadingSoundId = null;
                                  });
                                  audioPlayer.onPlayerComplete.listen((event) {
                                    setState(() {
                                      playingSoundId = null;
                                      loadingSoundId = null;
                                    });
                                  });
                                }
                              },
                              child: isLoading
                                  ? const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Icon(
                                      isPlaying
                                          ? Icons.pause_circle_filled
                                          : Icons.play_circle_fill,
                                      size: 32,
                                      color: Colors.white,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Converts duration in seconds to mm:ss
  String formatDuration(int seconds) {
    final min = (seconds ~/ 60).toString().padLeft(1, '0');
    final sec = (seconds % 60).toString().padLeft(2, '0');
    return "$min:$sec";
  }

  /// Trims the audio name to at most 2 words
  String trimAudioName(String name) {
    final words = name.split(' ');
    if (words.length <= 2) return name;
    return words.sublist(0, 2).join(' ');
  }
}
