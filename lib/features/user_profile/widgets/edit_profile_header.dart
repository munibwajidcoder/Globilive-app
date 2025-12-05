import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/providers/edit_profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class EditProfileHeader extends StatelessWidget {
  const EditProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EditProfileProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                /// 🔹 Cover image with shimmer
                GestureDetector(
                  onTap: () => _showImageSourceDialog(
                    context,
                    onCamera: () => provider.pickCoverImage(fromCamera: true),
                    onGallery: () => provider.pickCoverImage(fromCamera: false),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: _buildCoverImage(provider),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),

                /// 🔹 Transparent AppBar overlay
                Positioned(
                  top: 0,
                  right: 10,
                  left: 10,
                  child: AppBar(
                    scrolledUnderElevation: 0,
                    leadingWidth: 20,
                    centerTitle: false,
                    backgroundColor: Colors.transparent,
                    leading: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: colorScheme(context).onPrimary,
                      ),
                    ),
                    actions: [
                      GestureDetector(
                        onTap: () => _showImageSourceDialog(
                          context,
                          onCamera: () =>
                              provider.pickCoverImage(fromCamera: true),
                          onGallery: () =>
                              provider.pickCoverImage(fromCamera: false),
                        ),
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.tagBlue,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// 🔹 Profile image + edit icon with shimmer
                Positioned(
                  bottom: 0,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: _buildProfileImage(provider),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => _showImageSourceDialog(
                            context,
                            onCamera: () =>
                                provider.pickProfileImage(fromCamera: true),
                            onGallery: () =>
                                provider.pickProfileImage(fromCamera: false),
                          ),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: colorScheme(context).primary,
                            child: const Icon(
                              Icons.camera_alt,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// ✅ Profile image with shimmer
  Widget _buildProfileImage(EditProfileProvider provider) {
    if (provider.profileImageFile != null) {
      return CircleAvatar(
        radius: 45,
        backgroundImage: FileImage(provider.profileImageFile!),
      );
    } else {
      final imageUrl = provider.profileImageUrl ?? AppNetworkImages.networkFive;

      return CachedNetworkImage(
        imageUrl: imageUrl,
        imageBuilder: (context, imageProvider) =>
            CircleAvatar(radius: 45, backgroundImage: imageProvider),
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: const CircleAvatar(radius: 45, backgroundColor: Colors.white),
        ),
        errorWidget: (context, url, error) => const CircleAvatar(
          radius: 45,
          backgroundColor: Colors.grey,
          child: Icon(Icons.error, color: Colors.red),
        ),
      );
    }
  }

  /// ✅ Cover image with shimmer
  Widget _buildCoverImage(EditProfileProvider provider) {
    if (provider.coverImageFile != null) {
      return Image.file(
        provider.coverImageFile!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    } else {
      final imageUrl = provider.coverImageUrl ?? AppNetworkImages.networkThree;

      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(color: Colors.white),
        ),
        errorWidget: (context, url, error) => Container(
          color: Colors.grey[200],
          child: const Icon(Icons.error, color: Colors.red),
        ),
      );
    }
  }

  /// 🔹 Dialog for selecting image source
  void _showImageSourceDialog(
    BuildContext context, {
    required VoidCallback onCamera,
    required VoidCallback onGallery,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a photo'),
                onTap: () {
                  Navigator.pop(context);
                  onCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(context);
                  onGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
