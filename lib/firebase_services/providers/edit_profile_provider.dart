import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class EditProfileProvider extends ChangeNotifier {
  /// 🔹 Firebase instances
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔹 Controllers
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final dobController = TextEditingController();
  final countryController = TextEditingController();
  final yeahLiveIdController = TextEditingController();

  /// 🔹 User data fields
  String? name;
  String? bio;
  String? dateOfBirth;
  String? country;
  String? gender;
  String? yeahLiveId;

  /// 🔹 Lists
  List<String> selectedInterests = [];
  List<String> selectedSkills = [];
  List<String> preferences = [];
  List<EducationModel> educationEntries = [];
  List<CareerModel> careerEntries = [];
  List<SocialLinkModel> socialLinks = [];

  /// 🔹 Image data
  File? profileImageFile;
  File? coverImageFile;
  String? profileImageUrl;
  String? coverImageUrl;

  /// 🔹 Utils
  final ImagePicker _picker = ImagePicker();
  bool isLoading = false;

  // -------------------------------------------------------
  // 🔸 Loading state management
  // -------------------------------------------------------
  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // -------------------------------------------------------
  // 🔸 Profile Update
  // -------------------------------------------------------
  Future<UserModel?> editUserProfile(String userId) async {
    try {
      setLoading(true);

      final profileUrl = profileImageFile != null
          ? await _uploadImage(
              profileImageFile!,
              'globiliveUsers/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
            )
          : profileImageUrl;

      final coverUrl = coverImageFile != null
          ? await _uploadImage(
              coverImageFile!,
              "globiliveUsers/$userId/cover_${DateTime.now().millisecondsSinceEpoch}.jpg",
            )
          : coverImageUrl;

      final updatedData = {
        "profilePicture": profileUrl,
        "coverPicture": coverUrl,
        "name": _getControllerValue(nameController, name),
        "bio": _getControllerValue(bioController, bio),
        "dateOfBirth": _getControllerValue(dobController, dateOfBirth),
        "country": _getControllerValue(countryController, country),
        "yeahLiveId": _getControllerValue(yeahLiveIdController, yeahLiveId),
        if (gender?.isNotEmpty ?? false) "gender": gender,
        "skills": selectedSkills,
        "interests": selectedInterests,
        "preferrences": preferences,
        "socialLinks": socialLinks.map((e) => e.toMap()).toList(),
        "education": educationEntries.map((e) => e.toMap()).toList(),
        "career": careerEntries.map((e) => e.toMap()).toList(),
      };

      final docRef = _firestore.collection("globiliveUsers").doc(userId);
      await docRef.get();
      await docRef.update(updatedData);
      await UserManager().refreshUser();
      showSnackbar(message: "Profile updated successfully", isError: false);

      return UserManager().currentUser;
    } catch (e) {
      showSnackbar(message: "Failed to update profile: $e", isError: true);
      return null;
    } finally {
      setLoading(false);
    }
  }

  // -------------------------------------------------------
  // 🔸 Image Pickers
  // -------------------------------------------------------
  Future<void> pickProfileImage({required bool fromCamera}) async {
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (picked != null) {
      profileImageFile = File(picked.path);
      notifyListeners();
    }
  }

  Future<void> pickCoverImage({required bool fromCamera}) async {
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (picked != null) {
      coverImageFile = File(picked.path);
      notifyListeners();
    }
  }

  // -------------------------------------------------------
  // 🔸 Firebase Storage Uploads
  // -------------------------------------------------------
  Future<String?> _uploadImage(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading image to $path: $e");
      return null;
    }
  }

  // -------------------------------------------------------
  // 🔸 Model Updaters
  // -------------------------------------------------------
  void setEducationEntries(List<EducationModel> entries) {
    educationEntries = entries;
    notifyListeners();
  }

  void updateEducationEntry(int index, EducationModel entry) {
    educationEntries[index] = entry;
    notifyListeners();
  }

  void removeEducationEntry(int index) {
    educationEntries.removeAt(index);
    notifyListeners();
  }

  void setCareerEntries(List<CareerModel> entries) {
    careerEntries = entries;
    notifyListeners();
  }

  void updateCareerEntry(int index, CareerModel entry) {
    careerEntries[index] = entry;
    notifyListeners();
  }

  void removeCareerEntry(int index) {
    careerEntries.removeAt(index);
    notifyListeners();
  }

  void setSocialLinks(List<SocialLinkModel> links) {
    socialLinks = List.from(links);
    notifyListeners();
  }

  void updatePreference(List<String> preference) {
    preferences = List.from(preference);
    notifyListeners();
  }

  // -------------------------------------------------------
  // 🔸 Skill / Interest handlers
  // -------------------------------------------------------
  void addInterest(String interest) {
    if (!selectedInterests.contains(interest)) {
      selectedInterests.add(interest);
      notifyListeners();
    }
  }

  void removeInterest(String interest) {
    selectedInterests.remove(interest);
    notifyListeners();
  }

  void addSkill(String skill) {
    if (!selectedSkills.contains(skill)) {
      selectedSkills.add(skill);
      notifyListeners();
    }
  }

  void removeSkill(String skill) {
    selectedSkills.remove(skill);
    notifyListeners();
  }

  // -------------------------------------------------------
  // 🔸 Helpers
  // -------------------------------------------------------
  String? _getControllerValue(
    TextEditingController controller,
    String? fallback,
  ) {
    final value = controller.text.trim();
    return value.isNotEmpty ? value : fallback;
  }

  // -------------------------------------------------------
  // 🔸 Clean-up
  // -------------------------------------------------------
  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    dobController.dispose();
    countryController.dispose();
    yeahLiveIdController.dispose();
    super.dispose();
  }

  Future<void> clearData() async {
    profileImageFile = null;
    coverImageFile = null;
    profileImageUrl = null;
    coverImageUrl = null;
    nameController.clear();
    bioController.clear();
    dobController.clear();
    countryController.clear();
    yeahLiveIdController.clear();
    selectedInterests.clear();
    selectedSkills.clear();
    preferences.clear();
    educationEntries.clear();
    careerEntries.clear();
    socialLinks.clear();
    notifyListeners();
  }
}
