import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';





class CameraService {
  static final CameraService _instance = CameraService._internal();
  static const platform = MethodChannel("video_merger_channel");
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  CameraLensDirection _currentLensDirection = CameraLensDirection.back;

  // State management
  bool _isDisposed = false;
  Completer<void>? _initializationCompleter;
  Completer<void>? _recordingCompleter;

  // Recording state
  bool _isRecording = false;
  bool _isReconfiguring = false;
  File? _lastVideoFile;
  bool isInitializing = false;

  bool _isInitializedOnce = false;

  CameraController? get cameraController {
    if (_isDisposed) return null;
    if (_cameraController == null) return null;

    // Check if controller is actually still valid
    try {
      // Access a property to verify controller isn't disposed
      final _ = _cameraController!.value;
      return _cameraController;
    } catch (e) {
      log('CameraController validation failed: $e');
      _cameraController = null;
      return null;
    }
  }

  List<CameraDescription>? get cameras => _cameras;
  CameraLensDirection get currentLensDirection => _currentLensDirection;
  bool get isRecording => _isRecording;
  bool get isInitialized => _cameraController?.value.isInitialized == true;
  File? get lastVideoFile => _lastVideoFile;
  bool get isReconfiguring => _isReconfiguring;
  bool get isDisposed => _isDisposed;
  bool get isInitializedOnce => _isInitializedOnce;


  /// Initialize camera with proper error handling and retries
  Future<void> initializeCamera() async {
    if (_isDisposed) return;
    if (_cameraController != null) {
      try {
        final isInitialized = _cameraController!.value.isInitialized;
        final sameDirection =
            _currentLensDirection ==
            _cameraController!.description.lensDirection;

        if (isInitialized && sameDirection && !_isReconfiguring) {
          log(
            'CameraService: Already initialized with same settings, skipping',
          );
          return;
        }
      } catch (e) {
        // Controller is disposed or invalid, clear it
        log('CameraService: Controller invalid, clearing: $e');
        _cameraController = null;
      }
    }

    if (isInitializing) {
      log('CameraService: Already initializing, waiting...');
      await _initializationCompleter?.future;
      return;
    }

    isInitializing = true;
    _initializationCompleter = Completer<void>();

    try {
      log('CameraService: Starting initialization process...');

      // Stop recording if active
      if (_isRecording) {
        try {
          await stopVideoRecording();
        } catch (e) {
          log('Error stopping recording during init: $e');
        }
      }

      // Dispose old controller properly before creating new one
      await _safeDisposeController();

      _cameras ??= await availableCameras();

      if (_cameras!.isEmpty) {
        throw Exception('No cameras available');
      }

      // Select camera based on lens direction
      CameraDescription selectedCamera;
      try {
        selectedCamera = _cameras!.firstWhere(
          (c) => c.lensDirection == _currentLensDirection,
        );
      } catch (e) {
        selectedCamera = _cameras!.first;
      }

      // For video recording, use lower resolution for better stability
      ResolutionPreset preset = ResolutionPreset.low;

      log('CameraService: Creating new controller with preset: $preset');

      _cameraController = CameraController(
        selectedCamera,
        preset,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      try {
        await _cameraController!.initialize();
      } catch (e) {
        log('Camera init failed, retrying with lower resolution: $e');
        _cameraController = CameraController(
          selectedCamera,
          ResolutionPreset.low,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.yuv420,
        );
        await _cameraController!.initialize();
      }

      // Initialize with retry logic
      await _initializeWithRetry();
      _isInitializedOnce = true;

      log('CameraService: Initialization successful');
      _initializationCompleter?.complete();
    } catch (e, stackTrace) {
      log('CameraService: Initialization failed: $e\n$stackTrace');
      _cameraController = null;
      _initializationCompleter?.completeError(e);
      rethrow;
    } finally {
      isInitializing = false;
    }
  }

  Future<void> reinitializeCamera() async {
    log('CameraService: Reinitializing camera...');
    await _safeDisposeController();
    await Future.delayed(Duration(milliseconds: 100)); // Small delay
    await initializeCamera();
  }

  Future<void> _safeDisposeController() async {
    if (_cameraController != null) {
      final controller = _cameraController!;
      _cameraController = null; // Clear reference first to prevent use

      try {
        // Stop recording if active
        if (_isRecording) {
          try {
            await controller.stopVideoRecording();
            _isRecording = false;
          } catch (e) {
            log('Error stopping recording during dispose: $e');
          }
        }

        await controller.dispose();
        log('CameraService: Controller disposed successfully');
      } catch (e) {
        log('Error disposing camera controller: $e');
      }
    }
  }

  Future<void> dispose() async {
    if (_isDisposed) return;

    log('CameraService: Disposing...');
    _isDisposed = true;

    // Cancel completers
    try {
      _initializationCompleter?.completeError('Service disposed');
      _recordingCompleter?.completeError('Service disposed');
    } catch (_) {}

    await _safeDisposeController();

    // Clear all references
    _initializationCompleter = null;
    _recordingCompleter = null;
    _lastVideoFile = null;

    log('CameraService: Disposed successfully');
  }

  Future<Map<String, dynamic>> prepareVideoWithAudio({
    required File videoFile,
    required String audioUrl,
  }) async {
    try {
      log('prepareVideoWithAudio: downloading audio from $audioUrl');

      // If local path passed (not http), use it directly
      File audioFile;
      if (audioUrl.startsWith('http')) {
        final response = await http.get(Uri.parse(audioUrl));
        if (response.statusCode != 200) {
          throw Exception('Failed to download audio: ${response.statusCode}');
        }

        final tempDir = await getTemporaryDirectory();
        final audioPath =
            '${tempDir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.mp3';
        audioFile = File(audioPath);
        await audioFile.writeAsBytes(response.bodyBytes);
        log('Audio downloaded to: $audioPath');
      } else {
        audioFile = File(audioUrl);
        if (!await audioFile.exists()) {
          throw Exception('Local audio file not found: $audioUrl');
        }
        log('Using local audio file: ${audioFile.path}');
      }

      return {'videoFile': videoFile, 'audioFile': audioFile, 'hasAudio': true};
    } catch (e, st) {
      log('prepareVideoWithAudio error: $e\n$st');
      return {'videoFile': videoFile, 'audioFile': null, 'hasAudio': false};
    }
  }

  Future<File> mergeVideoAndAudio({
    required File videoFile,
    required File audioFile,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final outputPath =
        "${tempDir.path}/merged_${DateTime.now().millisecondsSinceEpoch}.mp4";

    final path = await platform.invokeMethod<String>("mergeVideoAndAudio", {
      "videoPath": videoFile.path,
      "audioPath": audioFile.path,
      "outputPath": outputPath,
    });

    return File(path!);
  }

  Future<void> _initializeWithRetry({int maxRetries = 2}) async {
    int retryCount = 0;

    while (retryCount <= maxRetries) {
      try {
        await _cameraController!.initialize().timeout(
          Duration(seconds: 10),
          onTimeout: () =>
              throw TimeoutException('Camera initialization timed out'),
        );
        return;
      } catch (e) {
        retryCount++;
        if (retryCount > maxRetries) rethrow;

        log('Retry $retryCount: Camera init failed: $e');
        await Future.delayed(Duration(milliseconds: 500 * retryCount));

        // Try with lower resolution on retry
        if (retryCount > 0) {
          await _safeDisposeController();
          _cameraController = CameraController(
            _cameraController!.description,
            ResolutionPreset.low,
            enableAudio: true,
            imageFormatGroup: ImageFormatGroup.yuv420,
          );
        }
      }
    }
  }

  /// Flip camera - stops recording if active
  Future<void> flipCamera() async {
    if (_isDisposed || _isReconfiguring) return;

    _isReconfiguring = true;

    try {
      // Stop recording if active
      if (_isRecording) {
        try {
          await stopVideoRecording();
        } catch (e) {
          log('Error stopping recording during flip: $e');
        }
      }

      _currentLensDirection = _currentLensDirection == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      // Reinitialize with current mode
      await initializeCamera();
    } finally {
      _isReconfiguring = false;
    }
  }

  /// Take picture - optimized to prevent freezes
  Future<File> takePicture() async {
    if (!isInitialized) {
      throw Exception('Camera not initialized');
    }

    try {
      final xFile = await _cameraController!.takePicture();
      return File(xFile.path);
    } catch (e) {
      log('Error taking picture: $e');

      // Try to recover by reinitializing
      await _recoverCamera();
      rethrow;
    }
  }

  Future<void> startVideoRecording() async {
    if (_isDisposed) throw Exception('Camera service is disposed');
    if (_isRecording) throw Exception('Already recording');
    if (_isReconfiguring) throw Exception('Camera is reconfiguring');
    if (!isInitialized) await initializeCamera();

    _recordingCompleter = Completer<void>();

    try {
      log('CameraService: Starting video recording...');

      // Start recording with timeout - don't block on polling
      await _cameraController!.startVideoRecording().timeout(
        Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Video recording startup timed out');
        },
      );

      _isRecording = true;
      if (_recordingCompleter != null && !_recordingCompleter!.isCompleted) {
        try {
          _recordingCompleter!.complete();
        } catch (_) {}
      }

      log('Video recording started successfully');
    } catch (e) {
      _isRecording = false;
      log('Failed to start recording: $e');
      await _recoverCamera();
      rethrow;
    }
  }

  /// Stop video recording with proper cleanup
  Future<File> stopVideoRecording() async {
    if (!_isRecording || _isReconfiguring) {
      throw Exception('Not recording or reconfiguring');
    }

    try {
      log('Stopping video recording...');

      final xFile = await _cameraController!.stopVideoRecording().timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Stopping recording timed out');
        },
      );

      final videoFile = File(xFile.path);
      _lastVideoFile = videoFile;
      _isRecording = false;

      log('Video saved to: ${videoFile.path}');

      return videoFile;
    } catch (e) {
      log('Error stopping video recording: $e');
      _isRecording = false;

      // Even if stop fails, try to recover camera
      await _recoverCamera();
      rethrow;
    }
  }

  /// Recover camera from failed state
  Future<void> _recoverCamera() async {
    log('Attempting camera recovery...');

    try {
      await _safeDisposeController();

      // Wait a bit before reinitializing
      await Future.delayed(Duration(milliseconds: 500));

      // Reinitialize with current mode
      await initializeCamera();

      log('Camera recovery successful');
    } catch (e) {
      log('Camera recovery failed: $e');

      await initializeCamera();
    }
  }

  /// Pause camera (for app lifecycle)
  Future<void> pauseCamera() async {
    if (_isRecording) {
      try {
        await stopVideoRecording();
      } catch (e) {
        log('Error stopping recording on pause: $e');
      }
    }

    await _safeDisposeController();
  }

  /// Resume camera (for app lifecycle)
  Future<void> resumeCamera() async {
    if (_isDisposed) return;

    await initializeCamera();
  }

  /// Set flash mode
  Future<void> setFlashMode(FlashMode mode) async {
    if (!isInitialized) return;

    try {
      await _cameraController!.setFlashMode(mode);
    } catch (e) {
      log('Error setting flash mode: $e');
    }
  }

  /// Set focus mode
  Future<void> setFocusMode(FocusMode mode) async {
    if (!isInitialized) return;

    try {
      await _cameraController!.setFocusMode(mode);
    } catch (e) {
      log('Error setting focus mode: $e');
    }
  }

  /// Set zoom level
  Future<void> setZoomLevel(double zoom) async {
    if (!isInitialized) return;

    try {
      await _cameraController!.setZoomLevel(zoom);
    } catch (e) {
      log('Error setting zoom level: $e');
    }
  }

  /// Helper method to get camera state for UI
  CameraState getCameraState() {
    if (_isDisposed) return CameraState.disposed;
    if (!isInitialized) return CameraState.initializing;
    if (_isReconfiguring) return CameraState.reconfiguring;
    if (_isRecording) return CameraState.recording;
    return CameraState.ready;
  }
}

enum CameraState { disposed, initializing, reconfiguring, recording, ready }
