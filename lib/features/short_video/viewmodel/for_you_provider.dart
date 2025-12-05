import 'package:flutter/material.dart';
import '../model/reels_modal.dart';

class ForYouProvider with ChangeNotifier {
  final List<ReelModal> _reels = [];
  int _currentIndex = 0;

  List<ReelModal> get reels => _reels;
  int get currentIndex => _currentIndex;

  /// Load reels
  Future<void> loadReels(List<ReelModal> reelList) async {
    _reels.clear();
    // Make copies so this provider owns independent instances.
    _reels.addAll(reelList.map((r) => r.copy()));
    _currentIndex = 0;
    notifyListeners();
  }

  /// Called from onPageChanged in UI
  void onVideoChanged(int newIndex) {
    _currentIndex = newIndex;
    notifyListeners();
  }

  /// Toggle like state for a specific video
  void toggleLike(int index) {
    if (index >= 0 && index < _reels.length) {
      final reel = _reels[index];
      reel.isLiked = !reel.isLiked;
      reel.likeCount += reel.isLiked ? 1 : -1;
      notifyListeners();
    }
  }
}
