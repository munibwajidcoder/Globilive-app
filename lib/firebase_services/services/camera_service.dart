import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  CameraLensDirection _currentLensDirection = CameraLensDirection.back;

  // Use medium preset as default for better compatibility
  ResolutionPreset _currentPreset = ResolutionPreset.medium;

  // State management
  bool _isDisposed = false;
  Completer<void>? _initializationCompleter;
  Completer<void>? _recordingCompleter;

  // Recording state
  bool _isRecording = false;
  bool _isReconfiguring = false;
  File? _lastVideoFile;

  // Add a flag to track if we're using video mode
  bool _isInVideoMode = false;

  CameraController? get cameraController => _cameraController;
  List<CameraDescription>? get cameras => _cameras;
  CameraLensDirection get currentLensDirection => _currentLensDirection;
  bool get isRecording => _isRecording;
  bool get isInitialized => _cameraController?.value.isInitialized == true;
  File? get lastVideoFile => _lastVideoFile;

  /// Initialize camera with proper error handling and retries
  Future<void> initializeCamera({bool forVideo = false}) async {
    if (_isDisposed) return;

    // Cancel previous initialization if any (only if not already completed)
    if (_initializationCompleter != null &&
        !_initializationCompleter!.isCompleted) {
      try {
        _initializationCompleter!.completeError('Cancelled');
      } catch (_) {}
    }
    _initializationCompleter = Completer<void>();

    try {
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

      // Dispose old controller properly
      await _safeDisposeController();

      // For video recording, use lower resolution for better stability
      ResolutionPreset preset = forVideo
          ? ResolutionPreset.medium
          : _currentPreset;

      log('Initializing camera with preset: $preset, forVideo: $forVideo');

      _cameraController = CameraController(
        selectedCamera,
        preset,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      // Initialize with retry logic
      await _initializeWithRetry();

      _isInVideoMode = forVideo;
      if (_initializationCompleter != null &&
          !_initializationCompleter!.isCompleted) {
        try {
          _initializationCompleter!.complete();
        } catch (_) {}
      }
    } catch (e) {
      log('Camera initialization failed: $e');
      if (_initializationCompleter != null &&
          !_initializationCompleter!.isCompleted) {
        try {
          _initializationCompleter!.completeError(e);
        } catch (_) {}
      }
      rethrow;
    }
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
      await initializeCamera(forVideo: _isInVideoMode);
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
      // Ensure camera is ready for photo
      if (_isInVideoMode) {
        await _switchToPhotoMode();
      }

      final xFile = await _cameraController!.takePicture();
      return File(xFile.path);
    } catch (e) {
      log('Error taking picture: $e');

      // Try to recover by reinitializing
      await _recoverCamera();
      rethrow;
    }
  }

  /// Start video recording with freeze prevention
  Future<void> startVideoRecording() async {
    if (!isInitialized || _isRecording || _isReconfiguring) {
      throw Exception('Camera not ready or already recording');
    }

    _recordingCompleter = Completer<void>();

    try {
      // Switch to video-optimized mode if not already
      if (!_isInVideoMode) {
        await _switchToVideoMode();
      }

      log('Starting video recording...');

      // Start recording with timeout
      await _cameraController!.startVideoRecording().timeout(
        Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Starting recording timed out');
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
      log('Failed to start recording: $e');
      _isRecording = false;
      if (_recordingCompleter != null && !_recordingCompleter!.isCompleted) {
        try {
          _recordingCompleter!.completeError(e);
        } catch (_) {}
      }

      // Try recovery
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

  /// Switch camera to photo-optimized mode
  Future<void> _switchToPhotoMode() async {
    if (_isInVideoMode && !_isRecording) {
      log('Switching to photo mode...');
      await initializeCamera(forVideo: false);
    }
  }

  /// Switch camera to video-optimized mode
  Future<void> _switchToVideoMode() async {
    if (!_isInVideoMode) {
      log('Switching to video mode...');
      await initializeCamera(forVideo: true);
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
      await initializeCamera(forVideo: _isInVideoMode);

      log('Camera recovery successful');
    } catch (e) {
      log('Camera recovery failed: $e');
      // Last resort: try with low resolution
      _currentPreset = ResolutionPreset.low;
      await initializeCamera(forVideo: false);
    }
  }

  /// Safely dispose camera controller
  Future<void> _safeDisposeController() async {
    if (_cameraController != null) {
      try {
        // Stop recording if active
        if (_isRecording) {
          try {
            await _cameraController!.stopVideoRecording();
            _isRecording = false;
          } catch (e) {
            log('Error stopping recording during dispose: $e');
          }
        }

        await _cameraController!.dispose();
      } catch (e) {
        log('Error disposing camera controller: $e');
      } finally {
        _cameraController = null;
      }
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

    await initializeCamera(forVideo: _isInVideoMode);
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

  /// Dispose everything
  Future<void> dispose() async {
    if (_isDisposed) return;

    _isDisposed = true;

    // Stop any active recording
    if (_isRecording) {
      try {
        await stopVideoRecording();
      } catch (e) {
        log('Error stopping recording on dispose: $e');
      }
    }

    // Dispose controller
    await _safeDisposeController();

    log('CameraService disposed');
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
