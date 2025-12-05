import 'package:flutter/material.dart';
import '../model/reels_modal.dart';

class FollowingProvider with ChangeNotifier {
  final List<ReelModal> _reels = [];
  int _currentIndex = 0;

  List<ReelModal> get reels => _reels;
  int get currentIndex => _currentIndex;

  Future<void> loadReels(List<ReelModal> reelList) async {
    _reels.clear();
    // Copy incoming list so this provider's reels are independent.
    _reels.addAll(reelList.map((r) => r.copy()));
    _currentIndex = 0;
  }

  /// Called from UI when page changes
  void onVideoChanged(int newIndex) {
    if (newIndex < 0 || newIndex >= _reels.length) return;
    _currentIndex = newIndex;
    notifyListeners();
  }

  void onImageChanged(int newIndex) {
    _currentIndex = newIndex;
    notifyListeners();
  }

  void toggleLike(int index) {
    if (index >= 0 && index < _reels.length) {
      final reel = _reels[index];
      reel.isLiked = !reel.isLiked;
      reel.likeCount += reel.isLiked ? 1 : -1;
      notifyListeners();
    }
  }
}
