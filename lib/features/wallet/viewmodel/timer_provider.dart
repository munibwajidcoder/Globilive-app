import 'dart:async';
import 'package:flutter/material.dart';

class TabTimerProvider extends ChangeNotifier {
  Duration _diamondDuration;
  Timer? _diamondTimer;

  TabTimerProvider({required Duration diamondStartTime})
    : _diamondDuration = diamondStartTime {
    _startDiamondTimer();
  }

  // Getters
  Duration get diamondDuration => _diamondDuration;

  // Format
  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours : $minutes : $seconds";
  }

  // Start Diamond Timer
  void _startDiamondTimer() {
    _diamondTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_diamondDuration.inSeconds > 0) {
        _diamondDuration -= const Duration(seconds: 1);
        notifyListeners();
      } else {
        _diamondTimer?.cancel();
      }
    });
  }


  @override
  void dispose() {
    _diamondTimer?.cancel();
    super.dispose();
  }
}
