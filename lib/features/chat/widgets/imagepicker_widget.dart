import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CustomImagePickerSheet extends StatelessWidget {
  final Function(File file, BuildContext sheetContext) onImagePicked;

  const CustomImagePickerSheet({super.key, required this.onImagePicked});

  Future<void> _pickImage(BuildContext sheetContext, ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      final imageFile = File(image.path);

      // Call the onImagePicked callback with the file
      onImagePicked(imageFile, sheetContext);
    } else {
      // Just close the sheet if no image selected
      Navigator.of(sheetContext, rootNavigator: true).pop();
    }
  }

  Widget _buildAttachmentOption(
    BuildContext context,
    IconData icon,
    String label,
    Color bgColor,
    ImageSource source,
  ) {
    return GestureDetector(
      onTap: () => _pickImage(context, source),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: bgColor,
            child: Icon(icon, size: 28, color: Colors.blue),
          ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Choose an option",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildAttachmentOption(
                      context,
                      Icons.photo_library,
                      "Gallery",
                      Colors.grey.shade200,
                      ImageSource.gallery,
                    ),
                    _buildAttachmentOption(
                      context,
                      Icons.camera_alt,
                      "Camera",
                      Colors.grey.shade200,
                      ImageSource.camera,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
