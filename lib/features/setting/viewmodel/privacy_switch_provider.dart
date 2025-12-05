import 'package:flutter/material.dart';

class PrivacySwitchProvider with ChangeNotifier {
  bool location = true;
  bool yourSelf = false;
  bool nearby = true;
  bool recent = false;
  bool screenShot = true;

  void toggleLocation(bool value) {
    location = value;
    notifyListeners();
  }

  void toggleYourself(bool value) {
    yourSelf = value;
    notifyListeners();
  }

  void toggleNearby(bool value) {
    nearby = value;
    notifyListeners();
  }

  void toggleRecent(bool value) {
    recent = value;
    notifyListeners();
  }

  void toggleScreenShot(bool value) {
    screenShot = value;
    notifyListeners();
  }
}
