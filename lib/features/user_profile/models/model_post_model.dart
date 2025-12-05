
import 'package:globilive/core/constants/app_images.dart';

class MomentPost {
  final List<String> mediaUrls; // This will hold both local and network URLs
  final String authorName;
  final String profileImage;
  final String location;
  final String postImage;
  final String caption;
  final String timepassed;
  int likes;
  bool isLiked;
  bool isReported;
  bool isExpanded;
  final int commentCount;

  MomentPost({
    required this.mediaUrls,
    required this.authorName,
    required this.profileImage,
    required this.location,
    required this.postImage,
    required this.caption,
    required this.timepassed,
    this.likes = 0,
    this.isLiked = false,
    this.isReported = false,
    this.isExpanded = false,
    this.commentCount = 0,
  });
}

List<MomentPost> momentPostList = [
  MomentPost(
    mediaUrls: [
      'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
      'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
      'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
      'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ],
    timepassed: '99 minutes ago',
    commentCount: 54,
    authorName: 'Akshay Syal',
    location: 'SilverKey Executive Stays, Noida',
    profileImage: AppImages.profilePhoto,
    postImage: AppImages.image1,
    caption:
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in',
    isExpanded: false,
    likes: 238562,
  ),
  MomentPost(
    mediaUrls: [
      'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
      //  'https://assets.mixkit.co/videos/4830/4830-720.mp4',
      //   'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
      //   'https://static.vecteezy.com/system/resources/previews/005/346/410/non_2x/close-up-portrait-of-smiling-handsome-young-caucasian-man-face-looking-at-camera-on-isolated-light-gray-studio-background-photo.jpg',
    ],
    timepassed: '99 minutes ago',
    commentCount: 54,
    authorName: 'Akshay Syal',
    location: 'SilverKey Executive Stays, Noida',
    profileImage: AppImages.profilePhoto,
    postImage: AppImages.image2,
    caption:
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in',
    isExpanded: false,
    likes: 238562,
  ),
];
