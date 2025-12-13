import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/short_model.dart';

class ForYouProvider with ChangeNotifier {
  List<ShortModel> _reels = [];
  int _currentIndex = 0;

  List<ShortModel> get reels => _reels;
  int get currentIndex => _currentIndex;

  void setReels(List<ShortModel> reels) {
    _reels = reels;
    _currentIndex = 0;
    notifyListeners();
  }

  /// Called from onPageChanged in UI
  void onVideoChanged(int newIndex) {
    _currentIndex = newIndex;
    notifyListeners();
  }

  // /// Toggle like state for a specific video
  // void toggleLike(int index) {
  //   if (index >= 0 && index < _reels.length) {
  //     final reel = _reels[index];
  //     reel.isLiked = !reel.isLiked;
  //     reel.likeCount += reel.isLiked ? 1 : -1;
  //     notifyListeners();
  //   }
  // }
}
