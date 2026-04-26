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
  double _uploadProgress = 0.0;
  bool _isVideo = false;
  bool _isloading = false;
  File? get selectedMedia => _selectedMedia;
  bool get isVideo => _isVideo;
  bool get isLoading => _isloading;
  double get uploadProgress => _uploadProgress;

  void setUploadProgress(double progress) {
    _uploadProgress = progress;
    notifyListeners();
  }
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

  void setSelectedMedia(File? file) {
    _selectedMedia = file;
    if (file != null) {
      _isVideo = checkIsVideo(file.path);
    }
    notifyListeners();
  }

  void setVideo(bool value) {
    _isVideo = value;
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
    Function(double)? onProgress,
  }) async {
    try {
      final ext = file.path.split('.').last.toLowerCase();
      final isVideo = ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
      final contentType = isVideo ? 'video/mp4' : 'image/jpeg';

      final ref = _storage.ref(
        'GlobiLivePosting/$uid/short/${DateTime.now().millisecondsSinceEpoch}.$ext',
      );

      // Explicit metadata is critical — without it Firebase Storage may serve
      // the file as application/octet-stream which causes players to drop audio
      final metadata = SettableMetadata(
        contentType: contentType,
        customMetadata: {'uploadedBy': uid, 'hasAudio': isVideo ? 'true' : 'false'},
      );

      final uploadTask = ref.putFile(file, metadata);
      
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((event) {
          double progress = event.bytesTransferred / event.totalBytes;
          onProgress(progress);
        });
      }

      final snapshot = await uploadTask;
      final mediaUrl = await snapshot.ref.getDownloadURL();

      log('✅ Media uploaded: $mediaUrl (contentType: $contentType)');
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
      final String shortId = const Uuid().v4();
      final user = context.read<UserManager>().currentUser!;
      
      setUploadProgress(0.1); // Initial progress

      // Upload Video
      final mediaUrl = await uploadMediaToStorage(
        uid: user.userId!,
        file: _selectedMedia!,
        onProgress: (p) {
          // If there's a thumbnail, video is 80% of total
          double totalProgress = isVideo ? (p * 0.8) : p;
          setUploadProgress(totalProgress);
        },
      );
      
      String thumbnailUrl = '';
      if (isVideo) {
        setUploadProgress(0.85);
        final File? thumbnailFile = await generateVideoThumbnail(
          _selectedMedia!,
        );
        if (thumbnailFile != null) {
          thumbnailUrl = await uploadMediaToStorage(
            uid: user.userId!,
            file: thumbnailFile,
            onProgress: (p) {
              // Thumbnail is last 10%
              setUploadProgress(0.8 + (p * 0.15));
            },
          );
        }
      }

      setUploadProgress(0.95);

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
        uploaderProfileUrl: user.profilePicture ?? '',
        uploaderUsername: user.name ?? 'Unknown',
        viewCount: 0,
        comments: [],
        createdAt: DateTime.now(),
        mediaUrl: mediaUrl,
        thumbnailUrl: thumbnailUrl,
        musicId: extractMusicId(selectedAudio),
      );

      final Map<String, dynamic> data = shortModel.toMap();
      data['createdAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('globiliveShorts')
          .doc(shortId)
          .set(data);
      setUploadProgress(1.0);
      log('✅ Short uploaded to Firestore successfully');
      // showSnackbar(message: 'Short uploaded successfully!');
    } catch (e) {
      setUploadProgress(0.0);
      rethrow;
    } finally {
      setLoading(false);
      // Wait a bit then reset progress for next time
      Future.delayed(const Duration(seconds: 1), () => setUploadProgress(0.0));
    }
  }
}
