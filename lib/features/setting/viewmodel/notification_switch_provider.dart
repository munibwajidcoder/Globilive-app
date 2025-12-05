import 'package:flutter/material.dart';

class NotificationProvider with ChangeNotifier {
  bool newFan = true;
  bool recommendation = false;
  bool live = true;

  void toggleNewFanNotification(bool value) {
    newFan = value;
    notifyListeners();
  }

  void toggleRecommended(bool value) {
    recommendation = value;
    notifyListeners();
  }

  void toggleLive(bool value) {
    live = value;
    notifyListeners();
  }
}
