import 'dart:developer';
import 'dart:io';
import 'dart:math' hide log;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:globilive/core/utils/share_preference_helper.dart';
import 'package:globilive/firebase_services/model/static_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool isLoading = false;
  UserModel? currentUser;

  /// ---------------------------------------------------------
  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  /// ---------------------------------------------------------
  /// Generate Unique 6-digit ID
  Future<String> generateUnique6DigitId() async {
    final random = Random();
    String id;
    bool exists;

    do {
      id = (100000 + random.nextInt(900000)).toString();
      final snapshot = await _firestore
          .collection('globiliveUsers')
          .where('yeahLiveId', isEqualTo: id)
          .get();

      exists = snapshot.docs.isNotEmpty;
    } while (exists);

    return id;
  }

  /// Default random cover images
  final List<String> randomCoverImages = [
    'https://images.unsplash.com/photo-1503264116251-35a269479413',
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e',
    'https://images.unsplash.com/photo-1518837695005-2083093ee35b',
    'https://images.unsplash.com/photo-1470770841072-f978cf4d019e',
    'https://images.unsplash.com/photo-1506744038136-46273834b3fb',
  ];

  /// ---------------------------------------------------------
  /// SIGN UP USER
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final randomCover =
        randomCoverImages[DateTime.now().millisecondsSinceEpoch %
            randomCoverImages.length];

    try {
      setLoading(true);

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = _auth.currentUser!.uid;

      final userDoc = UserModel(
        userId: uid,
        email: email,
        beans: '0',
        diamonds: '0',
        yeahLiveId: await generateUnique6DigitId(),
        bio: '',
        career: [],
        education: [],
        interests: [],
        skills: [],
        country: '',
        coverPicture: randomCover,
        profilePicture: '',
        dateOfBirth: '',
        gender: '',
        isHost: false,
        isVip: false,
        isLive: false,
        isNotificationOn: true,
        level: LevelModel(
          level: '0',
          requiredPoints: '10000',
          totalPoints: '0',
        ),

        likesCount: '0',
        name: '',
        preferrences: [],
        socialLinks: [],
        viewsCount: '0',
        followedBy: [],
        following: [],
        friends: [],
        shorts: [],
        agencyId: '',
        isOnline: true,
        lastSeen: DateTime.now(),
        userToken: '',
      );

      await _firestore
          .collection('globiliveUsers')
          .doc(uid)
          .set(userDoc.toMap());
      bool isNotificationOn = await FirebaseMessagingServices.init(uid);

      userDoc.isNotificationOn = isNotificationOn;
      final token = await FirebaseMessagingServices.getDeviceToken();
      userDoc.userToken = token;
      await _firestore.collection('globiliveUsers').doc(uid).update({
        'isNotificationOn': isNotificationOn,
        'userToken': token,
      });
      FirebaseMessagingServices.listenTokenRefresh(uid);
      await SharePreferenceHelper.setNotificationsEnabled(isNotificationOn);
      await SharePreferenceHelper.setUserId(uid);
      await SharePreferenceHelper.setSignedIn(value: true, uid: uid);
      await SharePreferenceHelper.setPersonalDetailsComplete(false);

      currentUser = userDoc;
      StaticModel.userModel = userDoc;

      log('✅ User created successfully.');
      return credential;
    } catch (e) {
      log('🔥 signUpWithEmail Error: $e');
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  /// ---------------------------------------------------------
  /// UPLOAD PROFILE IMAGE
  Future<String?> uploadProfileImage(String uid, File file) async {
    try {
      setLoading(true);

      final ref = _storage.ref(
        'globiliveUsers/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final uploadTask = await ref.putFile(file);
      final url = await uploadTask.ref.getDownloadURL();

      log('✅ Profile image uploaded.');
      return url;
    } catch (e) {
      log('🔥 uploadProfileImage Error: $e');
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  /// ---------------------------------------------------------
  /// UPDATE USER PROFILE
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String country,
    required String gender,
    required String dateOfBirth,
    required File profileImage,
  }) async {
    try {
      if (uid.isEmpty) return;

      setLoading(true);

      String? imageUrl = await uploadProfileImage(uid, profileImage);

      await _firestore.collection('globiliveUsers').doc(uid).update({
        'name': name,
        'country': country,
        'gender': gender,
        'dateOfBirth': dateOfBirth,
        'profilePicture': imageUrl,
      });

      final doc = await _firestore.collection('globiliveUsers').doc(uid).get();
      currentUser = UserModel.fromMap(doc.data()!);
      StaticModel.userModel = currentUser;

      await SharePreferenceHelper.setPersonalDetailsComplete(true);

      notifyListeners();
      log('✅ User profile updated.');
    } catch (e) {
      log('🔥 updateUserProfile Error: $e');
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  /// ---------------------------------------------------------
  /// SIGN OUT
  Future<void> signOut() async {
    try {
      setLoading(true);
      await UserManager().clearUser();

      await _auth.signOut();
      await SharePreferenceHelper.setSignedIn(value: false);
      await SharePreferenceHelper.setRememberMe(false);
      await SharePreferenceHelper.setLoggedOut(true);

      currentUser = null;

      notifyListeners();
      log('✅ User signed out.');
    } catch (e) {
      log('🔥 signOut Error: $e');
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  /// ------------------------
  /// SIGN IN WITH EMAIL/PASSWORD
  /// ------------------------

  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
    required BuildContext context,
  }) async {
    try {
      setLoading(true);

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid != null) {
        await FirebaseMessagingServices.updateUserToken(uid);
      }

      if (uid != null) {
        final doc = await _firestore
            .collection('globiliveUsers')
            .doc(uid)
            .get();

        if (doc.exists) {
          currentUser = UserModel.fromMap(doc.data()!);
          StaticModel.userModel = currentUser;
        }
        await SharePreferenceHelper.getUserId();
        await SharePreferenceHelper.getSavedCredentials();
        await SharePreferenceHelper.setLoggedOut(false);
        await SharePreferenceHelper.setRememberMe(rememberMe);
        await SharePreferenceHelper.setLoggedOut(false);
      }

      log('✅ User signed in.');
      return credential;
    } on FirebaseAuthException catch (e) {
      log('🔥 FirebaseAuthException: ${e.code}');
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'The email address you entered is invalid.';
          break;
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
          message = 'The password you entered is incorrect.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'invalid-credential':
          message = 'Invalid credentials. Please check your email or password.';
          break;
        default:
          message = 'Login failed. Please try again later.';
      }

      showSnackbar(message: message, isError: true);
      return null;
    } on PlatformException catch (e) {
      log('⚠️ PlatformException: ${e.message}');
      String message =
          'Invalid credentials. Please check your email or password.';
      showSnackbar(message: message, isError: true);
      return null;
    } catch (e) {
      log('⚠️ General Error: $e');
      showSnackbar(
        message: 'Something went wrong. Please try again later.',
        isError: true,
      );
      return null;
    } finally {
      setLoading(false);
    }
  }

  /// ---------------------------------------------------------
  /// FORGOT PASSWORD
  Future<void> sendPasswordResetEmail({
    required String email,
    BuildContext? context,
  }) async {
    try {
      setLoading(true);
      await _auth.sendPasswordResetEmail(email: email);

      log('✅ reset email sent.');
    } on FirebaseAuthException catch (e) {
      String message = e.code == 'user-not-found'
          ? 'No user found with this email.'
          : 'Something went wrong.';

      if (context != null && context.mounted) {
        showSnackbar(message: message, isError: true);
      }
    } finally {
      setLoading(false);
    }
  }

  /// ---------------------------------------------------------
  /// LOAD USER ON APP START
  Future<void> loadUserOnStart(BuildContext context) async {
    final rememberMe = await SharePreferenceHelper.getRememberMe();
    final signedIn = await SharePreferenceHelper.isSignedIn();
    final uid = await SharePreferenceHelper.getUserId();

    if (rememberMe && signedIn && uid != null) {
      final doc = await _firestore.collection('globiliveUsers').doc(uid).get();

      if (doc.exists) {
        final data = doc.data()!;
        bool filled(v) => v != null && v.toString().trim().isNotEmpty;

        bool complete =
            filled(data['name']) &&
            filled(data['profilePicture']) &&
            filled(data['gender']) &&
            filled(data['country']);

        if (context.mounted) {
          Navigator.pushReplacementNamed(
            context,
            complete
                ? AppRouteNames.bottomNavScreen
                : AppRouteNames.personalDataScreen,
          );
        }
      } else {
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, AppRouteNames.signInScreen);
        }
      }
    } else {
      Navigator.pushReplacementNamed(context, AppRouteNames.signInScreen);
    }
  }
}
