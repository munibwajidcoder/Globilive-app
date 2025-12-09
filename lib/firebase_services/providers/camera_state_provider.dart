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
  ResolutionPreset _currentPreset = ResolutionPreset.high;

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
  CameraController? get cameraController => _cameraService.cameraController;
  bool get isCameraInitialized =>
      _cameraService.cameraController?.value.isInitialized ?? false;

  bool get isDisposed => _isDisposed;
  bool get isRecording => _isRecording;

  // Safely notify listeners: if the framework is currently in a frame
  // callback or layout phase, schedule the notification after the frame
  // to avoid "setState() or markNeedsBuild() called when widget tree was locked".
  void _safeNotify() {
    try {
      final phase = SchedulerBinding.instance.schedulerPhase;
      if (phase == SchedulerPhase.idle) {
        notifyListeners();
      } else {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          try {
            notifyListeners();
          } catch (_) {}
        });
      }
    } catch (_) {
      // Fallback: try to notify directly if scheduling fails
      try {
        notifyListeners();
      } catch (_) {}
    }
  }

  /// Initialize the camera via CameraService. Safe to call multiple times.
  Future<void> initializeCamera() async {
    if (_isDisposed) return;

    // Prevent concurrent initializations
    if (_isInitializing) {
      // Wait until initialization completes (or is cancelled by dispose)
      while (_isInitializing && !_isDisposed) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      return;
    }

    _isInitializing = true;
    try {
      await _cameraService.initializeCamera();
    } catch (e, st) {
      log('Error in provider initializeCamera: $e\n$st');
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

  Future<File?> startStopVideoRecording() async {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      throw Exception('Camera not ready');
    }

    // Already recording → stop
    if (cameraController!.value.isRecordingVideo) {
      final file = await cameraController!.stopVideoRecording();
      // Wait a tiny bit to let camera release surfaces
      await Future.delayed(const Duration(milliseconds: 100));
      return File(file.path);
    }

    // Start recording
    try {
      await cameraController!.startVideoRecording();
      return null;
    } catch (e) {
      log('Error starting recording: $e');

      // Fallback: reinitialize camera with lower resolution
      final fallbackPresets = [ResolutionPreset.medium, ResolutionPreset.low];
      for (final preset in fallbackPresets) {
        if (preset == currentPreset) continue;
        try {
          currentPreset = preset;
          await initializeCamera();
          await cameraController!.startVideoRecording();
          return null;
        } catch (_) {
          continue;
        }
      }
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
        await controller.dispose();
        await _cameraService.initializeCamera();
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

      await _cameraService.startVideoRecording();
      _isRecording = true;
      _safeNotify();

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
      rethrow;
    }
  }

  Future<void> stopRecording(
    RecordingProvider recordingProvider, {
    required ValueChanged<File> onStop,
  }) async {
    if (_isDisposed || !_isRecording) return;

    try {
      // Stop recording only if not already stopped by autoStop
      _isRecording = false;
      final file = await _cameraService.stopVideoRecording();
      _safeNotify();

      // Stop RecordingProvider safely without triggering its callback twice
      await recordingProvider.stopRecording(onAutoStop: () {});
      onStop(file);
      await Future.delayed(const Duration(milliseconds: 100));
      await refreshCameraPreview();
    } catch (e) {
      _isRecording = false;
      log('Error stopping recording: $e');
      recordingProvider.stopRecording(onAutoStop: () {});
      rethrow;
    }
  }

  /// Safely dispose camera resources. Can be awaited externally.
  Future<void> disposeCamera() async {
    if (_isDisposed) return;
    _isDisposed = true;
    try {
      // cancel any ongoing recording first
      if (_isRecording) {
        try {
          await _cameraService.stopVideoRecording();
        } catch (e) {
          log('Error stopping ongoing recording during dispose: $e');
        }
        _isRecording = false;
      }

      await _cameraService.dispose();
    } catch (e) {
      log('Error disposing camera service: $e');
    } finally {
      _safeNotify();
      log('Camera disposed successfully');
    }
  }

  @override
  void dispose() {
    // schedule async cleanup but don't await here
    disposeCamera();
    super.dispose();
  }
}
