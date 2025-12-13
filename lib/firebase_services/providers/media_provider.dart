import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/short_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class MediaProvider extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  File? _selectedMedia;
  bool _isVideo = false;
  bool _isloading = false;
  File? get selectedMedia => _selectedMedia;
  bool get isVideo => _isVideo;
  bool get isLoading => _isloading;
  bool checkIsVideo(String path) {
    final videoExtensions = ['.mp4', '.mov', '.avi', '.mkv', '.webm'];
    final ext = path.toLowerCase().substring(path.lastIndexOf('.'));
    return videoExtensions.contains(ext);
  }

  bool containsHashtag(String text) {
    return text.contains('#');
  }

  Future<File?> generateVideoThumbnail(File videoFile) async {
    try {
      final String? thumbPath = await VideoThumbnail.thumbnailFile(
        video: videoFile.path,
        imageFormat: ImageFormat.PNG,
        maxWidth: 128,
        quality: 75,
      );

      if (thumbPath != null) {
        return File(thumbPath);
      } else {
        return null;
      }
    } catch (e) {
      log('Thumbnail generation failed: $e');
      return null;
    }
  }

  void setLoading(bool value) {
    _isloading = value;
    notifyListeners();
  }

  Future<void> pickMedia() async {
    try {
      final XFile? media = await _picker.pickMedia(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (media != null) {
        _selectedMedia = File(media.path);
        _isVideo = checkIsVideo(media.path);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Failed to pick media: $e");
      }
    }
  }

  Future<String> uploadMediaToStorage({
    required String uid,
    required File file,
  }) async {
    try {
      final ref = _storage.ref(
        'GlobiLivePosting/$uid/short/${DateTime.now().millisecondsSinceEpoch}.${getFileTypeFromFile(file)}',
      );

      final uploadTask = await ref.putFile(file);
      final mediaUrl = await uploadTask.ref.getDownloadURL();

      log('✅ Media uploaded');
      return mediaUrl;
    } catch (e) {
      log('🔥 Upload failed: $e');
      rethrow;
    }
  }

  String extractMusicId(Map<String, dynamic>? audioData) {
    if (audioData == null) return '';
    final audio = audioData['audio'];
    if (audio == null) return '';
    return audio['audioId'] ?? '';
  }

  String getFileTypeFromFile(File file) {
    return file.path.split('.').last;
  }

  Future<void> uploadShort(
    BuildContext context, {
    required String description,
    required bool isVideo,
    Map<String, dynamic>? selectedAudio,
  }) async {
    if (_selectedMedia == null) return;
    setLoading(true);

    try {
      final String shortId = Uuid().v4();
      final user = context.read<UserManager>().currentUser!;
      final mediaUrl = await uploadMediaToStorage(
        uid: user.userId!,
        file: _selectedMedia!,
      );
      String thumbnailUrl = '';
      if (isVideo) {
        final File? thumbnailFile = await generateVideoThumbnail(
          _selectedMedia!,
        );
        if (thumbnailFile != null) {
          thumbnailUrl = await uploadMediaToStorage(
            uid: user.userId!,
            file: thumbnailFile,
          );
        }
      }

      final shortModel = ShortModel(
        shortId: shortId,
        description: description,
        hashtags: containsHashtag(description)
            ? description
                  .split(' ')
                  .where((word) => word.startsWith('#'))
                  .map((tag) => tag.replaceAll('#', ''))
                  .toList()
            : [],
        isVideo: isVideo,
        likedByUserIds: [],
        savedByUserIds: [],
        sharedByUserIds: [],
        uploaderId: user.userId!,
        uploaderProfileUrl: user.profilePicture!,
        uploaderUsername: user.name!,
        viewCount: 0,
        comments: [],
        createdAt: DateTime.now(),
        mediaUrl: mediaUrl,
        thumbnailUrl: thumbnailUrl,
        musicId: extractMusicId(selectedAudio),
      );

      await _firestore
          .collection('globiliveShorts')
          .doc(shortId)
          .set(shortModel.toMap());
      log('✅ Short uploaded to Firestore successfully');
      showSnackbar(message: 'Short uploaded successfully!');
    } catch (e) {
      rethrow;
    } finally {
      setLoading(false);
    }
  }
}
