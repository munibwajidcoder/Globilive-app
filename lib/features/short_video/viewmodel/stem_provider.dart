import 'package:flutter/material.dart';
import '../model/reels_modal.dart';

class StemProvider extends ChangeNotifier {
  List<ReelModal> _reels = [];
  int _currentIndex = 0;

  List<ReelModal> get reels => _reels;
  int get currentIndex => _currentIndex;

  void loadReels(List<ReelModal> reels) {
    // Use copies so this provider doesn't share mutable ReelModal instances
    // with other providers/screens.
    _reels = reels.map((r) => r.copy()).toList();
    notifyListeners();
  }

  void onVideoChanged(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}
