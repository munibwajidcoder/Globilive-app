import 'package:flutter/foundation.dart';
import 'dart:async';

class RecordingProvider extends ChangeNotifier {
  Timer? _recordingTimer;
  int _recordingSeconds = 0;
  bool _isRecording = false;
  double _recordingProgress = 0.0;
  final List<int> _availableDurations = [15, 30, 60];
  int _selectedDurationIndex = 0;

  // Add disposed flag
  bool _isDisposed = false;

  int get recordingSeconds => _recordingSeconds;
  bool get isRecording => _isRecording;
  double get recordingProgress => _recordingProgress;
  List<int> get availableDurations => _availableDurations;
  int get selectedDurationIndex => _selectedDurationIndex;
  int get selectedDuration => _availableDurations[_selectedDurationIndex];

  String get formattedTime {
    final minutes = _recordingSeconds ~/ 60;
    final seconds = _recordingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void setRecording(bool isRecording) {
    if (_isDisposed) return;

    _isRecording = isRecording;
    notifyListeners();
  }

  void setDurationIndex(int index) {
    if (_isDisposed) return;

    if (index >= 0 && index < _availableDurations.length) {
      _selectedDurationIndex = index;
      notifyListeners();
    }
  }

  Future<void> startRecording({VoidCallback? onAutoStop}) async {
    if (_isDisposed || _isRecording) return;

    _isRecording = true;
    _recordingSeconds = 0;
    _recordingProgress = 0.0;

    // Notify immediately so UI can update
    notifyListeners();

    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed) {
        timer.cancel();
        return;
      }

      _recordingSeconds++;
      _recordingProgress = _recordingSeconds / selectedDuration;

      if (_recordingSeconds >= selectedDuration) {
        timer.cancel();
        _isRecording = false;
        _recordingTimer = null;
        notifyListeners();
        onAutoStop?.call();
        return;
      }

      notifyListeners();
    });
  }

  Future<void> stopRecording({VoidCallback? onAutoStop}) async {
    if (_isDisposed || !_isRecording) return;

    _recordingTimer?.cancel();
    _recordingTimer = null;
    _isRecording = false;
    _recordingProgress = 0.0;

    notifyListeners();

    onAutoStop?.call();
  }

  void reset() {
    if (_isDisposed) return;

    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
    _isRecording = false;
    _recordingProgress = 0.0;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _recordingTimer?.cancel();
    super.dispose();
  }
}
