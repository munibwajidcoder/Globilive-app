import 'package:flutter/foundation.dart';

class ToggleProvider extends ChangeNotifier {
  final Set<int> _selected = {};

  Set<int> get selectedIndexes => _selected;

  bool isSelected(int index) => _selected.contains(index);

  void toggle(int index) {
    if (_selected.contains(index)) {
      _selected.remove(index);
    } else {
      _selected.add(index);
    }
    notifyListeners();
  }

  void selectMultiple(List<int> indices) {
    for (final i in indices) {
      _selected.add(i);
    }
    notifyListeners();
  }

  void deselectMultiple(List<int> indices) {
    for (final i in indices) {
      _selected.remove(i);
    }
    notifyListeners();
  }

  void clear() {
    _selected.clear();
    notifyListeners();
  }
}
