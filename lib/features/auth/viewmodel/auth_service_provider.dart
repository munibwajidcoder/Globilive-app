import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:globilive/models/static_model.dart';
import 'package:globilive/models/user_model.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Create user account with email and password and store in to database
  Future<User?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim().toLowerCase(),
            password: password,
          );
      if (userCredential.user != null) {
        String userId = _auth.currentUser!.uid;
        UserModel model = UserModel(
          userId: userId,
          email: email,
          name: "",
          country: "",
          gender: "",
          dateofBirth: "",
          profilePic:
              "https://firebasestorage.googleapis.com/v0/b/mpos-651e5.appspot.com/o/profile_images%2FdefaultProfilePhoto.jpeg?alt=media&token=2f99d5d1-33da-429b-a843-4ee86acbeded",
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
        Navigator.pushReplacementNamed(
          context,
          AppRouteNames.personalDataScreen,
        );
        showSnackbar(message: "Account created successfully!");
      }
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        showSnackbar(
          message: 'The account already exists for that email.',
          isError: true,
        );
        return null;
      } else {
        showSnackbar(
          message: e.message ?? 'An error occurred. Please try again.',
          isError: true,
        );
      }
      return null;
    }
  }

  // update user profile details
  Future<void> profileDetails({
    required String profilePic,
    required String name,
    required String dateOfBirth,
    required String country,
    required String gender,
    required BuildContext context,
  }) async {
    try {
      String userId = _auth.currentUser!.uid;
      await _firestore.collection("users").doc(userId).update({
        "profilePic": profilePic.isNotEmpty
            ? profilePic
            : "https://firebasestorage.googleapis.com/v0/b/mpos-651e5.appspot.com/o/profile_images%2FdefaultProfilePhoto.jpeg?alt=media&token=2f99d5d1-33da-429b-a843-4ee86acbeded",
        "name": name,
        "dateofBirth": dateOfBirth,
        "country": country,
        "gender": gender,
      });

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouteNames.bottomNavScreen,
        (route) => false,
        arguments: 4,
      );
      showSnackbar(
        message: "Profile details saved successfully!",
        isError: false,
      );
    } catch (e) {
      showSnackbar(message: "Failed to save profile details $e", isError: true);
    }
  }

  // Log in via email and password and fetch user data from database
  Future<void> signinUser({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      if (userCredential.user != null) {
        QuerySnapshot snapshot = await _firestore
            .collection("users")
            .where("email", isEqualTo: email)
            .get();
        if (snapshot.docs.isNotEmpty) {
          UserModel userModel = UserModel.fromMap(
            snapshot.docs[0].data() as Map<String, dynamic>,
          );
          StaticModel.model = userModel;
          notifyListeners();
          if (userModel.name == "" || userModel.name!.isEmpty) {
            Navigator.pushReplacementNamed(
              context,
              AppRouteNames.personalDataScreen,
            );
          } else {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRouteNames.bottomNavScreen,
              (route) => false,
            );
          }
          showSnackbar(message: "Logged in successfully!", isError: false);
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        showSnackbar(message: "No user found for that email.", isError: true);
      } else if (e.code == 'wrong-password') {
        showSnackbar(
          message: "Wrong password provided for that user,",
          isError: true,
        );
      } else {
        showSnackbar(
          message: "An error occurred please try again,",
          isError: true,
        );
      }
    }
  }

  //-------------------------------------------------------------------------------
  //!forget password function
  Future<void> forgetPassword({
    required String email,
    required BuildContext context,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      showSnackbar(
        message: "Password reset email sent! Check your Gmail.",
        isError: false,
      );

      Future.delayed(Duration(seconds: 2));
      Navigator.pop(context);
    } catch (e) {
      showSnackbar(
        message: "An error occurred please try again,",
        isError: true,
      );
    }
  }
}
