import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:camera/camera.dart' as camera_package;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:globilive/firebase_services/services/camera_service.dart';
import 'package:globilive/firebase_services/providers/recording_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraMode { video15s, video30s, video60s, photo }

enum FlashMode { off, on, auto, torch }

enum GridType { off, threeByThree, fourByFour, goldenRatio }

class CameraStateProvider extends ChangeNotifier {
  final CameraService _cameraService = CameraService();

  CameraMode _cameraMode = CameraMode.video15s;
  FlashMode _flashMode = FlashMode.off;
  GridType _gridType = GridType.off;
  bool _isFrontCamera = false;
  double _zoomLevel = 1.0;
  double _recordingSpeed = 1.0;
  int _timerSeconds = 0;
  bool _beautyModeEnabled = false;
  ResolutionPreset _currentPreset = ResolutionPreset.low;

  // Lifecycle & concurrency guards
  bool _isDisposed = false;
  bool _isInitializing = false;
  bool _isRecording = false;

  CameraMode get cameraMode => _cameraMode;
  FlashMode get flashMode => _flashMode;
  GridType get gridType => _gridType;
  bool get isFrontCamera => _isFrontCamera;
  double get zoomLevel => _zoomLevel;
  int get timerSeconds => _timerSeconds;
  bool get beautyModeEnabled => _beautyModeEnabled;
  ResolutionPreset get currentPreset => _currentPreset;
  set currentPreset(ResolutionPreset preset) => _currentPreset = preset;
  bool get isCameraInitialized =>
      _cameraService.cameraController?.value.isInitialized ?? false;

  bool get isDisposed => _isDisposed;
  bool get isRecording => _isRecording;
  Map<String, dynamic>? _selectedAudio;
  Map<String, dynamic>? get selectedAudio => _selectedAudio;

  void setSelectedAudio(Map<String, dynamic>? audio) {
    if (_isDisposed) return;
    _selectedAudio = audio;
    _safeNotify();
  }

  void clearSelectedAudio() {
    if (_isDisposed) return;
    _selectedAudio = null;
    _safeNotify();
  }

  void _safeNotify() {
    if (_isDisposed) return;
    if (_cameraService.isDisposed) return;

    try {
      if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
        notifyListeners();
      } else {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!_isDisposed && !_cameraService.isDisposed) {
            notifyListeners();
          }
        });
      }
    } catch (_) {}
  }

  Future<bool> requestCameraAndMicPermissions() async {
    var statuses = await [Permission.camera, Permission.microphone].request();

    return statuses[Permission.camera]!.isGranted &&
        statuses[Permission.microphone]!.isGranted;
  }

  Future<void> initializeCamera() async {
    if (_isDisposed) return;

    // Prevent concurrent initializations
    if (_isInitializing) {
      // Wait until initialization completes
      log('CameraProvider: Already initializing, waiting...');
      await Future.delayed(const Duration(milliseconds: 100));
      return;
    }

    _isInitializing = true;
    try {
      log('CameraProvider: Initializing camera via service...');
      if (await requestCameraAndMicPermissions()) {
        // Initialize camera controller and start recording
        await _cameraService.initializeCamera();
      } else {
        // Inform user
        print("Camera or microphone permission denied!");
        // Optionally show a snackbar or dialog
      }
    } catch (e, st) {
      log('CameraProvider: Error in initializeCamera: $e\n$st');
      rethrow;
    } finally {
      _isInitializing = false;
      if (!_isDisposed) _safeNotify();
    }
  }

  Future<void> flipCamera() async {
    if (_isDisposed) return;

    // don't flip while initializing or while recording
    if (_isInitializing || _isRecording) return;

    try {
      await _cameraService.flipCamera();
      _isFrontCamera = !_isFrontCamera;
      _safeNotify();
    } catch (e) {
      log('Error flipping camera: $e');
      rethrow;
    }
  }

  /// Release controller temporarily (app background). Doesn't mark provider disposed.
  Future<void> pauseCamera() async {
    if (_isDisposed) return;

    try {
      await _cameraService.pauseCamera();
    } catch (e) {
      log('Error pausing camera: $e');
    }
    if (!_isDisposed) _safeNotify();
  }

  void setCameraMode(CameraMode mode) {
    if (_isDisposed) return;
    if (_cameraMode != mode) {
      _cameraMode = mode;
      _safeNotify();
    }
  }

  Future<void> setFlashMode(FlashMode mode) async {
    if (_isDisposed) return;
    if (_flashMode == mode) return;

    _flashMode = mode;
    final cameraFlashMode = _convertToCameraFlashMode(mode);

    try {
      await _cameraService.setFlashMode(cameraFlashMode);
    } catch (e) {
      log('Error setting flash mode: $e');
    }

    if (!_isDisposed) _safeNotify();
  }

  camera_package.FlashMode _convertToCameraFlashMode(FlashMode mode) {
    switch (mode) {
      case FlashMode.off:
        return camera_package.FlashMode.off;
      case FlashMode.on:
        return camera_package.FlashMode.always;
      case FlashMode.auto:
        return camera_package.FlashMode.auto;
      case FlashMode.torch:
        return camera_package.FlashMode.torch;
    }
  }

  void toggleFlashMode() {
    if (_isDisposed) return;
    final modes = FlashMode.values;
    final currentIndex = modes.indexOf(_flashMode);
    final nextIndex = (currentIndex + 1) % modes.length;
    setFlashMode(modes[nextIndex]);
  }

  void setGridType(GridType type) {
    if (_isDisposed) return;
    if (_gridType != type) {
      _gridType = type;
      _safeNotify();
    }
  }

  void toggleGrid() {
    if (_isDisposed) return;
    final types = GridType.values;
    final currentIndex = types.indexOf(_gridType);
    final nextIndex = (currentIndex + 1) % types.length;
    setGridType(types[nextIndex]);
  }

  Future<void> setZoomLevel(double zoom) async {
    if (_isDisposed) return;
    if ((_zoomLevel - zoom).abs() < 1e-6) return;

    _zoomLevel = zoom;
    try {
      await _cameraService.setZoomLevel(zoom);
    } catch (e) {
      log('Error setting zoom level: $e');
    }

    if (!_isDisposed) _safeNotify();
  }

  void setRecordingSpeed(double speed) {
    if (_isDisposed) return;
    if (_recordingSpeed != speed) {
      _recordingSpeed = speed;
      _safeNotify();
    }
  }

  void setTimerSeconds(int seconds) {
    if (_isDisposed) return;
    if (_timerSeconds != seconds) {
      _timerSeconds = seconds;
      _safeNotify();
    }
  }

  void toggleBeautyMode() {
    if (_isDisposed) return;
    _beautyModeEnabled = !_beautyModeEnabled;
    _safeNotify();
  }

  Future<File> takePicture() async {
    if (_isDisposed) {
      throw Exception('Camera provider is disposed');
    }

    try {
      return await _cameraService.takePicture();
    } catch (e, st) {
      log('Error taking picture in provider: $e\n$st');
      rethrow;
    }
  }

  Future<void> refreshCameraPreview() async {
    if (_isDisposed) return;

    final controller = cameraController;
    if (controller == null) return;

    try {
      // If controller is initialized but preview may be frozen
      if (controller.value.isInitialized && !_isRecording) {
        // Reinitialize controller without fully disposing service
        await _cameraService.reinitializeCamera();
        _safeNotify();
      }
    } catch (e) {
      log('Error refreshing camera preview: $e');
    }
  }

  Future<void> startRecording(
    RecordingProvider recordingProvider, {
    required ValueChanged<File> onStop,
  }) async {
    if (_isDisposed || _isRecording) return;

    try {
      if (!isCameraInitialized) await initializeCamera();
      _isRecording = true;
      _safeNotify();
      log('CameraProvider: UI state updated, now starting camera service...');
      // Start the actual recording in the background
      _cameraService.startVideoRecording();

      // Start the recording provider timer immediately
      recordingProvider.startRecording(
        onAutoStop: () async {
          // Only stop camera here if recording is still active
          if (!_isRecording) return;

          try {
            final file = await _cameraService.stopVideoRecording();
            _isRecording = false;
            _safeNotify();
            onStop(file); // call preview callback only once
          } catch (e) {
            log('Error auto-stopping recording: $e');
          }
        },
      );
    } catch (e) {
      _isRecording = false;
      recordingProvider.stopRecording();
      log('CameraProvider: Error in startRecording: $e');
      rethrow;
    }
  }

  Future<void> stopRecording(
    RecordingProvider recordingProvider, {
    required ValueChanged<File> onStop,
  }) async {
    if (_isDisposed) return;
    if (!_isRecording) {
      log('CameraProvider: stopRecording called but not recording');
      return;
    }

    try {
      log('CameraProvider: Stopping recording...');
      // Check if camera service is still valid
      if (_cameraService.isDisposed || !_cameraService.isRecording) {
        log('CameraProvider: Camera service disposed or not recording');
        _isRecording = false;
        _safeNotify();
        return;
      }

      // First stop recording in camera service
      _isRecording = false;
      final cameraService = _cameraService;
      final originalFile = await cameraService.stopVideoRecording();
      File finalFile = originalFile;
      log('CameraProvider: Recording stopped, file: ${originalFile.path}');

      // Merge audio if selected
      if (_selectedAudio != null && _selectedAudio!["url"] != null) {
        try {
          final audioUrl = _selectedAudio!["url"] as String;

          // 1) Download / prepare audio
          final prepared = await cameraService.prepareVideoWithAudio(
            videoFile: originalFile,
            audioUrl: audioUrl,
          );

          if (prepared['hasAudio'] == true && prepared['audioFile'] != null) {
            final audioFile = prepared['audioFile'] as File;

            // 2) Call native Android muxer via existing mergeVideoAndAudio()
            final mergedFile = await cameraService.mergeVideoAndAudio(
              videoFile: originalFile,
              audioFile: audioFile,
            );

            // If native merge returned a file, use it; otherwise fallback to original
            if (mergedFile.path.isNotEmpty && await mergedFile.exists()) {
              finalFile = mergedFile;
              log('Audio merge completed: ${finalFile.path}');
            } else {
              log('Merge returned invalid file, using original video');
              finalFile = originalFile;
            }
          } else {
            log('No audio prepared (download failed), using original video');
            finalFile = originalFile;
          }
        } catch (e, st) {
          log('Error merging audio, using original video: $e\n$st');
          // Keep original file if merge fails
          finalFile = originalFile;
        }
      } else {
        log('No audio selected, using original video');
      }

      _safeNotify();

      // Stop recording provider
      await recordingProvider.stopRecording(onAutoStop: () {});

      // Pass the final file (with or without merged audio) to preview
      onStop(finalFile);

      // Short delay before refreshing preview
      await Future.delayed(const Duration(milliseconds: 100));
      await refreshCameraPreview();
    } catch (e, st) {
      _isRecording = false;
      log('Error in stopRecording: $e\n$st');
      recordingProvider.stopRecording(onAutoStop: () {});
      rethrow;
    }
  }

  Future<void> res() async {
    if (_isDisposed) return;

    try {
      await _cameraService.resumeCamera();
    } catch (e) {
      log('Error resuming camera: $e');
    }
    if (!_isDisposed) _safeNotify();
  }

  Future<void> disposeCamera() async {
    if (_isDisposed) return;
    log('CameraStateProvider: Disposing camera...');
    _isDisposed = true;
    _isRecording = false;
    _isInitializing = false;
    try {
      await _cameraService.dispose();
    } catch (e) {
      log('Error disposing camera service: $e');
    }
    log('CameraStateProvider: Camera disposed successfully');
  }

  Future<void> closeCameraPreview() async {
    if (_isDisposed) return;

    try {
      await _cameraService.pauseCamera();
    } catch (e) {
      log('Error closing preview: $e');
    }
  }

  @override
  void dispose() {
    log('CameraStateProvider: dispose() called');
    if (!_isDisposed) {
      disposeCamera();
    }
    super.dispose();
  }

  CameraController? get cameraController {
    if (_isDisposed) return null;

    final controller = _cameraService.cameraController;
    if (controller == null) return null;

    // Additional validation
    try {
      if (!controller.value.isInitialized) return null;
      return controller;
    } catch (e) {
      log('CameraController getter error: $e');
      return null;
    }
  }
}
