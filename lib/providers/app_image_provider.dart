import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AppImageProvider extends ChangeNotifier {
  File? pickedImage;
  String imageUrl = ""; // Global URL variable

  /// Pick image from gallery or camera
  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      pickedImage = File(picked.path);

      // Use a unique path for Firebase Storage
      final storagePath =
          "profile_images/${DateTime.now().millisecondsSinceEpoch}.jpg";

      // Upload image immediately
      await uploadImage(pathInStorage: storagePath);

      notifyListeners();
    }
  }

  /// Show image picker dialog
  void showImagePickerDialog(BuildContext context, ColorScheme colorScheme) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image, size: 48, color: colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: Icon(Icons.photo_library_outlined),
                label: Text("Gallery"),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  await pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: Icon(Icons.camera_alt_outlined),
                label: Text("Camera"),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  await pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Upload picked image to Firebase Storage
  Future<void> uploadImage({required String pathInStorage}) async {
    if (pickedImage == null) return;

    try {
      final storageRef = FirebaseStorage.instance.ref().child(pathInStorage);
      await storageRef.putFile(pickedImage!);

      // Store the download URL
      imageUrl = await storageRef.getDownloadURL();
      notifyListeners();
    } catch (e) {
      debugPrint("Failed to upload image: $e");
    }
  }
}
