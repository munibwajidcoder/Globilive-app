import 'package:flutter/material.dart';

class TabProvider extends ChangeNotifier {
  int _selectedIndex = 3; // Default to 'For You'

  int get selectedIndex => _selectedIndex;

  void updateSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}
