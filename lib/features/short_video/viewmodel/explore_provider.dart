import 'package:flutter/material.dart';
import '../model/reels_modal.dart';

class ExploreProvider extends ChangeNotifier {
  List<ReelModal> _reels = [];
  int _currentIndex = 0;

  List<ReelModal> get reels => _reels;
  int get currentIndex => _currentIndex;

  void loadReels(List<ReelModal> reels) {
    // Copy incoming list so changes here don't affect other feeds.
    _reels = reels.map((r) => r.copy()).toList();
    notifyListeners();
  }

  void onVideoChanged(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}
