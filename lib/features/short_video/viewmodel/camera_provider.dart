// lib/features/short_video/viewmodel/camera_provider.dart
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:chewie/chewie.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:video_player/video_player.dart';

class CameraProvider extends ChangeNotifier {
  CameraController? _cameraController;
  ChewieController? _chewieController;
  VideoPlayerController? _videoPlayerController;
  dynamic _selectedMedia;
  bool _isFrontCamera = false;
  bool _isFlashOn = false;
  String? _mediaError;

  // internal guards
  bool _isInitializing = false;
  bool _isDisposed = false;

  // PUBLIC getters
  CameraController? get cameraController => _cameraController;
  bool get isFrontCamera => _isFrontCamera;
  bool get isFlashOn => _isFlashOn;
  dynamic get selectedMedia => _selectedMedia;
  ChewieController? get chewieController => _chewieController;
  String? get mediaError => _mediaError;
  bool get hasCamera =>
      _cameraController != null && _cameraController!.value.isInitialized;

  /// Initialize camera safely. Multiple calls won't race.
  Future<void> initializeCamera({
    ResolutionPreset preset = ResolutionPreset.medium,
  }) async {
    if (_isDisposed) return;
    if (_isInitializing || hasCamera) return;

    _isInitializing = true;
    try {
      final cameras = await availableCameras();
      if (_isDisposed) return;
      if (cameras.isEmpty) {
        throw Exception('No cameras available');
      }

      // Try to get the requested camera (front/back), fallback to first available
      CameraDescription? selectedCamera;
      if (_isFrontCamera) {
        selectedCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        );
      } else {
        selectedCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        );
      }

      _cameraController = CameraController(
        selectedCamera,
        preset,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();

      // Configure camera settings after initialization
      try {
        await Future.wait([
          _cameraController!.setFlashMode(FlashMode.off),
          _cameraController!.setFocusMode(FocusMode.auto),
          _cameraController!.setExposureMode(ExposureMode.auto),
        ]);
        _isFlashOn = false;
      } catch (e) {
        // Log but don't fail initialization for optional settings
        if (kDebugMode) {
          print('Warning: Could not set camera settings: $e');
        }
      }

      _mediaError = null;
      notifyListeners();
    } catch (e, s) {
      _mediaError = 'Camera initialization failed: ${e.toString()}';
      if (kDebugMode) {
        print('Camera initialization error: $e\n$s');
      }
      notifyListeners();
      // Re-throw to let UI handle error state
      throw Exception('Failed to initialize camera: $e');
    } finally {
      _isInitializing = false;
    }
  }

  /// Flip camera safely
  Future<void> flipCamera() async {
    if (_isInitializing || _isDisposed) return;
    _isFrontCamera = !_isFrontCamera;

    try {
      // swap out controller first to avoid build race
      final old = _cameraController;
      _cameraController = null;
      notifyListeners();
      try {
        await old?.dispose();
      } catch (_) {}

      await initializeCamera(); // will pick front/back based on _isFrontCamera
    } catch (e) {
      _mediaError = 'Failed to flip camera: $e';
      notifyListeners();
    }
  }

  Future<void> toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    try {
      _isFlashOn = !_isFlashOn;
      await _cameraController!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
      notifyListeners();
    } catch (e) {
      _mediaError = 'Flash error: $e';
      notifyListeners();
    }
  }

  /// Take picture -> compress -> release camera -> set selectedMedia
  Future<void> takePicture({
    int compressQuality = 80,
    int maxWidth = 1080,
    int maxHeight = 1920,
  }) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      throw Exception('Camera is not initialized');
    }
    try {
      // Ensure flash is set correctly before capture
      if (_isFlashOn) {
        await _cameraController!.setFlashMode(FlashMode.torch);
      }

      final XFile image = await _cameraController!.takePicture();

      // Turn off flash after capture if it was on
      if (_isFlashOn) {
        await _cameraController!.setFlashMode(FlashMode.off);
      }

      // compress saved image to smaller file
      final compressedPath = '${image.path}_compressed.jpg';
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        image.path,
        compressedPath,
        quality: compressQuality,
        minWidth: maxWidth,
        minHeight: maxHeight,
      );

      _selectedMedia = compressedFile ?? File(image.path);
      _mediaError = null;
      notifyListeners();
    } catch (e) {
      _mediaError = 'Capture failed: $e';
      notifyListeners();
      throw e; // Re-throw to let UI handle error display
    }
  }

  Future<void> startVideoRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (_cameraController!.value.isRecordingVideo) return;
    try {
      await _cameraController!.startVideoRecording();
      notifyListeners();
    } catch (e) {
      _mediaError = 'Start recording failed: $e';
      notifyListeners();
    }
  }

  Future<void> stopVideoRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (!_cameraController!.value.isRecordingVideo) return;
    try {
      final XFile video = await _cameraController!.stopVideoRecording();

      // release camera to free memory immediately (race-free)
      await _safeDisposeCamera();

      _selectedMedia = File(video.path);
      await _setupVideoPlayer();
    } catch (e) {
      _mediaError = 'Stop recording failed: $e';
      notifyListeners();
    }
  }

  Future<void> _setupVideoPlayer() async {
    if (_isDisposed) return;

    // dispose old players safely
    try {
      await _videoPlayerController?.dispose();
    } catch (_) {}
    try {
      _chewieController?.dispose();
    } catch (_) {}

    if (_selectedMedia == null) return;

    try {
      _videoPlayerController = VideoPlayerController.file(
        _selectedMedia as File,
      );
      await _videoPlayerController!.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
      );
      _mediaError = null;
      notifyListeners();
    } catch (e) {
      _mediaError = 'Failed to load video: $e';
      notifyListeners();
    }
  }

  /// Pick media from gallery -> release camera -> set selectedMedia
  Future<void> pickMedia() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.media,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return;

      // release camera before loading heavy media
      await _safeDisposeCamera();

      final path = result.files.single.path;
      if (path == null) return;

      final file = File(path);
      if (file.path.toLowerCase().endsWith('.mp4')) {
        _selectedMedia = file;
        await _setupVideoPlayer();
      } else {
        // compress chosen image
        final compressedPath = '${file.path}_compressed.jpg';
        final compressedFile = await FlutterImageCompress.compressAndGetFile(
          file.path,
          compressedPath,
          quality: 80,
          minWidth: 1080,
          minHeight: 1920,
        );
        _selectedMedia = compressedFile ?? file;
        _mediaError = null;
        notifyListeners();
      }
    } catch (e) {
      _mediaError = 'Pick media failed: $e';
      notifyListeners();
    }
  }

  /// Clear selected media (go back to camera)
  Future<void> clearSelectedMedia({bool reInitCamera = true}) async {
    // Dispose media players safely
    final vController = _videoPlayerController;
    final cController = _chewieController;

    _videoPlayerController = null;
    _chewieController = null;
    _selectedMedia = null;
    _mediaError = null;

    try {
      if (vController != null) {
        await vController.dispose();
      }
    } catch (_) {}

    try {
      if (cController != null) {
        cController.dispose();
      }
    } catch (_) {}

    notifyListeners();

    // Optionally re-initialize camera
    if (reInitCamera && !_isDisposed) {
      await initializeCamera();
    }
  }

  /// Safely dispose the camera controller (internal)
  Future<void> _safeDisposeCamera() async {
    // swap out the controller first, then dispose to avoid build races
    final old = _cameraController;
    _cameraController = null;
    notifyListeners();
    try {
      await old?.dispose();
    } catch (_) {}
  }

  /// Public helper to release camera without touching media
  Future<void> releaseCameraOnly() async {
    await _safeDisposeCamera();
  }

  @override
  void dispose() {
    _isDisposed = true;
    // dispose everything safely
    try {
      _cameraController?.dispose();
    } catch (_) {}
    try {
      _videoPlayerController?.dispose();
    } catch (_) {}
    try {
      _chewieController?.dispose();
    } catch (_) {}

    _cameraController = null;
    _videoPlayerController = null;
    _chewieController = null;
    super.dispose();
  }
}
