import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';

class FollowFriendsProvider with ChangeNotifier {
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  bool isLoading = false;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> followUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    try {
      setLoading(true);

      final currentUserDoc = await firestore
          .collection('globiliveUsers')
          .doc(currentUserId)
          .get();
      final targetUserDoc = await firestore
          .collection('globiliveUsers')
          .doc(targetUserId)
          .get();

      if (!currentUserDoc.exists || !targetUserDoc.exists) {
        throw Exception('User not found');
      }

      final currentUser = UserModel.fromMap(currentUserDoc.data()!);
      final targetUser = UserModel.fromMap(targetUserDoc.data()!);

      final currentUserFollowing = List<String>.from(
        currentUser.following ?? [],
      );
      final targetUserFollowers = List<String>.from(
        targetUser.followedBy ?? [],
      );
      final currentUserFriends = List<String>.from(currentUser.friends ?? []);
      final targetUserFriends = List<String>.from(targetUser.friends ?? []);

      final targetUserFollowing = List<String>.from(targetUser.following ?? []);
      final isMutualFollow = targetUserFollowing.contains(currentUserId);

      if (!currentUserFollowing.contains(targetUserId)) {
        currentUserFollowing.add(targetUserId);
      }

      if (!targetUserFollowers.contains(currentUserId)) {
        targetUserFollowers.add(currentUserId);
      }

      if (isMutualFollow) {
        if (!currentUserFriends.contains(targetUserId)) {
          currentUserFriends.add(targetUserId);
        }
        if (!targetUserFriends.contains(currentUserId)) {
          targetUserFriends.add(currentUserId);
        }
      }

      final batch = firestore.batch();

      batch.update(firestore.collection('globiliveUsers').doc(currentUserId), {
        'following': currentUserFollowing,
        'friends': currentUserFriends,
      });

      batch.update(firestore.collection('globiliveUsers').doc(targetUserId), {
        'followedBy': targetUserFollowers,
        'friends': targetUserFriends,
      });

      await batch.commit();
      await UserManager().refreshUser();

      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  Future<void> unfollowUser({
    required String currentUserId,
    required String targetUserId,
  }) async {
    try {
      setLoading(true);

      final currentUserDoc = await firestore
          .collection('globiliveUsers')
          .doc(currentUserId)
          .get();
      final targetUserDoc = await firestore
          .collection('globiliveUsers')
          .doc(targetUserId)
          .get();

      if (!currentUserDoc.exists || !targetUserDoc.exists) {
        throw Exception('User not found');
      }

      final currentUser = UserModel.fromMap(currentUserDoc.data()!);
      final targetUser = UserModel.fromMap(targetUserDoc.data()!);

      final currentUserFollowing = List<String>.from(
        currentUser.following ?? [],
      );
      final targetUserFollowers = List<String>.from(
        targetUser.followedBy ?? [],
      );
      final currentUserFriends = List<String>.from(currentUser.friends ?? []);
      final targetUserFriends = List<String>.from(targetUser.friends ?? []);

      currentUserFollowing.remove(targetUserId);
      targetUserFollowers.remove(currentUserId);

      currentUserFriends.remove(targetUserId);
      targetUserFriends.remove(currentUserId);

      final batch = firestore.batch();

      batch.update(firestore.collection('globiliveUsers').doc(currentUserId), {
        'following': currentUserFollowing,
        'friends': currentUserFriends,
      });

      batch.update(firestore.collection('globiliveUsers').doc(targetUserId), {
        'followedBy': targetUserFollowers,
        'friends': targetUserFriends, 
      });

      await batch.commit();
      await UserManager().refreshUser();

      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> isFollowing({
    required String currentUserId,
    required String targetUserId,
  }) async {
    try {
      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(currentUserId)
          .get();

      if (userDoc.exists) {
        final user = UserModel.fromMap(userDoc.data()!);
        return user.following?.contains(targetUserId) ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isFollowedBy({
    required String currentUserId,
    required String targetUserId,
  }) async {
    try {
      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(currentUserId)
          .get();

      if (userDoc.exists) {
        final user = UserModel.fromMap(userDoc.data()!);
        return user.followedBy?.contains(targetUserId) ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> areFriends({
    required String userId1,
    required String userId2,
  }) async {
    try {
      final user1Doc = await firestore
          .collection('globiliveUsers')
          .doc(userId1)
          .get();
      final user2Doc = await firestore
          .collection('globiliveUsers')
          .doc(userId2)
          .get();

      if (user1Doc.exists && user2Doc.exists) {
        final user1 = UserModel.fromMap(user1Doc.data()!);
        final user2 = UserModel.fromMap(user2Doc.data()!);

        final user1FollowingUser2 = user1.following?.contains(userId2) ?? false;
        final user2FollowingUser1 = user2.following?.contains(userId1) ?? false;

        return user1FollowingUser2 && user2FollowingUser1;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<int> getFollowersCount(String userId) async {
    try {
      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final user = UserModel.fromMap(userDoc.data()!);
        return user.followedBy?.length ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getFollowingCount(String userId) async {
    try {
      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final user = UserModel.fromMap(userDoc.data()!);
        return user.following?.length ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getFriendsCount(String userId) async {
    try {
      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final user = UserModel.fromMap(userDoc.data()!);
        return user.friends?.length ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<void> toggleFollow({
    required String currentUserId,
    required String targetUserId,
    required bool isCurrentlyFollowing,
  }) async {
    if (isCurrentlyFollowing) {
      await unfollowUser(
        currentUserId: currentUserId,
        targetUserId: targetUserId,
      );
    } else {
      await followUser(
        currentUserId: currentUserId,
        targetUserId: targetUserId,
      );
    }
  }
}
