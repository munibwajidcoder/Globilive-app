// blocked_users_provider.dart
import 'package:flutter/material.dart';
import 'package:globilive/features/setting/model/blockeduser_model.dart';

class BlockedUsersProvider extends ChangeNotifier {
  List<BlockedUser> get users => blockedUsers;

  void removeUser(int index) {
    blockedUsers.removeAt(index);
    notifyListeners();
  }
}
