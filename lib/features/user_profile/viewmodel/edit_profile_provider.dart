import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class EditProfileProvider extends ChangeNotifier {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final dobController = TextEditingController();
  final countryController = TextEditingController();
  String? name;
  String? bio;
  String? dateofBirth;
  String? country;
  String? gender;
  File? _profileImage;
  File? _coverImage;
  File? get profileImage => _profileImage;
  File? get coverImage => _coverImage;
  final ImagePicker _picker = ImagePicker();
  // select date

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dobController.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }

  //edit user profile data
  Future<void> editUserProfile(String userId) async {
    try {
      String? profileImageUrl,
          coverImageUrl,
          updatedname,
          updatedBio,
          updatedDob,
          updatedCountry;
      profileImageUrl = await uploadProfileImage(userId);
      coverImageUrl = await uploadCoverImage(userId);
      updatedname = (nameController.text.trim().isNotEmpty)
          ? nameController.text.trim()
          : name;
      updatedBio = bioController.text.trim().isNotEmpty
          ? bioController.text.trim()
          : bio;
      updatedDob = dobController.text.trim().isNotEmpty
          ? dobController.text.trim()
          : dateofBirth;
      updatedCountry = countryController.text.trim().isNotEmpty
          ? countryController.text.trim()
          : country;
      DocumentSnapshot snapshot = await _firestore
          .collection("users")
          .doc(userId)
          .get();
      if (snapshot.exists) {
        await _firestore.collection("users").doc(userId).update({
          if (profileImageUrl != null) "profilePic": profileImageUrl,
          if (coverImageUrl != null) "coverPic": coverImageUrl,
          if (updatedname != null && updatedname.isNotEmpty)
            "name": updatedname,
          if (updatedBio != null && updatedBio.isNotEmpty) "bio": updatedBio,
          if (updatedDob != null && updatedDob.isNotEmpty)
            "dateofBirth": updatedDob,
          if (updatedCountry != null && updatedCountry.isNotEmpty)
            "country": updatedCountry,
          if (gender != null && gender!.isNotEmpty) "gender": gender,
        });

        showSnackbar(message: "Profile updated sucessfully", isError: false);
      }

      notifyListeners();
    } catch (e) {
      showSnackbar(message: "Failed to update profile $e", isError: true);
    }
  }

  // Pick a profile image from gallery

  Future<void> pickProfileImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _profileImage = File(pickedFile.path);
      // await uploadProfileImage(userId);
      notifyListeners();
    }
  }

  // Pick a profile image from camera
  Future<void> pickProfileImageFromCamera() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      _profileImage = File(pickedFile.path);
      // await uploadProfileImage(userId);
      notifyListeners();
    }
  }

  // Pick a Cover image from gallery
  Future<void> pickCoverImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _coverImage = File(pickedFile.path);
      // await uploadCoverImage(userId);
      notifyListeners();
    }
  }

  // Pick a profile image from Camera
  Future<void> pickCoverImageFromCamera() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      _coverImage = File(pickedFile.path);
      // await uploadCoverImage(userId);
      notifyListeners();
    }
  }

  //upload profile image to firebase storage
  Future<String?> uploadProfileImage(String userId) async {
    if (_profileImage == null) return null;

    try {
      // Create a reference with a unique path for the user
      final storageRef = _storage
          .ref()
          .child("profile_images")
          .child("$userId.jpg");

      // Upload the file
      await storageRef.putFile(_profileImage!);

      // Get the download URL
      String downloadUrl = await storageRef.getDownloadURL();
      // await _firestore.collection("users").doc(userId).update({
      //   "profilePic": downloadUrl,
      // });
      notifyListeners();
      return downloadUrl;
    } catch (e) {
      debugPrint("Error uploading profile image: $e");
      return null;
    }
  }

  //upload Cover image to firebase storage
  Future<String?> uploadCoverImage(String userId) async {
    if (_coverImage == null) return null;

    try {
      final storageRef = _storage
          .ref()
          .child("cover_images")
          .child("$userId.jpg");

      await storageRef.putFile(_coverImage!);

      String downloadUrl = await storageRef.getDownloadURL();
      // await _firestore.collection("users").doc(userId).update({
      //   "coverPic": downloadUrl,
      // });
      notifyListeners();
      return downloadUrl;
    } catch (e) {
      debugPrint("Error uploading cover image: $e");
      return null;
    }
  }
}
