import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/model/short_model.dart';

class ShortsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isLoading = false;
  List<ShortModel> forYouShorts = [];
  // List<ReelModal> followingShorts = [];
  // List<ReelModal> exploreShorts = [];
  // List<ReelModal> stemShorts = [];

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> loadForYouShorts() async {
    if (isLoading) return;
    isLoading = true;
    notifyListeners();

    final snapshot = await _firestore
        .collection('globiliveShorts')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();

    forYouShorts = snapshot.docs
        .map((doc) => ShortModel.fromMap(doc.data()))
        .toList();

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadFollowingShorts() async {
    setLoading(true);
    // Simulate data fetching
    await Future.delayed(const Duration(seconds: 2));
    setLoading(false);
  }

  Future<void> loadExploreShorts() async {
    setLoading(true);
    // Simulate data fetching
    await Future.delayed(const Duration(seconds: 2));
    setLoading(false);
  }

  Future<void> loadStemShorts() async {
    setLoading(true);
    // Simulate data fetching
    await Future.delayed(const Duration(seconds: 2));
    setLoading(false);
  }
}
