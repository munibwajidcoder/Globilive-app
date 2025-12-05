// static_model.dart
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StaticModel {
  static UserModel? userModel;

  static Future<UserModel?> loadUserModel() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    final snapshot = await FirebaseFirestore.instance
        .collection('globiliveUsers')
        .doc(uid)
        .get();
    if (!snapshot.exists) return null;

    userModel = UserModel.fromMap(snapshot.data()!);
    return userModel;
  }
}
