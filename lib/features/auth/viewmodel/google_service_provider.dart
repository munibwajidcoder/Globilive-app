import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:globilive/models/static_model.dart';
import 'package:globilive/models/user_model.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleServiceProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<UserCredential?> signInWithGoogle(BuildContext context) async {
    try {
      // Create a GoogleSignIn instance using the named constructor
      final GoogleSignIn googleSignIn = GoogleSignIn.standard();
      await googleSignIn.signOut();

      // Trigger the Google authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential for Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      if (userCredential.user != null) {
        final user = userCredential.user!;
        String email = user.email!;
        String userId = user.uid;
        String profilePic =
            user.photoURL ??
            "https://firebasestorage.googleapis.com/v0/b/mpos-651e5.appspot.com/o/profile_images%2FdefaultProfilePhoto.jpeg?alt=media&token=2f99d5d1-33da-429b-a843-4ee86acbeded";
        // store user info to firebase
        DocumentSnapshot snapshot = await _firestore
            .collection("users")
            .doc(userId)
            .get();
        if (!snapshot.exists) {
          UserModel model = UserModel(
            userId: userId,
            email: email,
            name: "",
            country: "",
            gender: "",
            dateofBirth: "",
            profilePic: profilePic,
            createdAt: Timestamp.now(),
            bio: "Hey there! I'm using Globilive. Join me and Lets connect!",
            coverPic:
                "https://firebasestorage.googleapis.com/v0/b/mpos-651e5.appspot.com/o/cover_photo%2FdefaultCoverPhoto.jpeg?alt=media&token=460d2add-96f0-449f-b597-dbf2fea665bd",

            followers: 0,
            following: 0,
            friends: 0,
            level: 0,
            likes: 0,
            views: 0,
            beans: 0,
            diamonds: 0,
            vipStatus: false,
            interests: [],
          );

          await _firestore.collection("users").doc(userId).set(model.toMap());
          StaticModel.model = model;
          showSnackbar(
            message:
                "Welcome, ${user.displayName ?? 'User'}. Let's complete your profile!",
            isError: false,
          );
          //Navigate to Details Screen
          Navigator.pushReplacementNamed(
            context,
            AppRouteNames.personalDataScreen,
          );
        } else {
          UserModel userModel = UserModel.fromMap(
            snapshot.data() as Map<String, dynamic>,
          );
          StaticModel.model = userModel;
          // check if user details is complete or not
          if (userModel.name == null || userModel.name!.isEmpty) {
            showSnackbar(
              message:
                  "Hi ${user.displayName ?? 'User'}! 👋 Please complete your profile.",
              isError: false,
            );
            // if not then navigate to details screen
            await Navigator.pushReplacementNamed(
              context,
              AppRouteNames.personalDataScreen,
            );
          } else {
            //if completed then navigate to home
            await Navigator.pushNamedAndRemoveUntil(
              context,
              AppRouteNames.bottomNavScreen,
              (route) => false,
            );
          }
        }
        showSnackbar(
          message:
              "Welcome, ${user.displayName ?? 'User'}!. Let's complete your profile. ",
          isError: false,
        );
      }
      return userCredential;
    } catch (e) {
      showSnackbar(message: 'Google Sign-In Error: $e', isError: true);
      return null;
    }
  }
}
