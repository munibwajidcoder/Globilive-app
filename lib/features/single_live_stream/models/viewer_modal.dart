import 'package:globilive/core/constants/app_images.dart';

class Viewer {
  final String name;
  final String status;
  final String profileImage;
  final bool isVIP;

  // 👉 Add the extra fields used in ProfileBottomSheet
  final String followers;
  final String following;
  final String likes;
  final String diamonds;
  final String beans;

  Viewer({
    required this.name,
    required this.status,
    required this.profileImage,
    this.isVIP = false,
    this.followers = "0",
    this.following = "0",
    this.likes = "0",
    this.diamonds = "0",
    this.beans = "0",
  });
}

final List<Viewer> liveviewersdrawer = [
  Viewer(
    name: 'Akshay Sayal',
    status: 'i am the i am but who is am',
    profileImage: AppImages.allPopularScreen,
    isVIP: true,
    followers: "1200",
    following: "300",
    likes: "5000",
    diamonds: "250",
    beans: "700",
  ),
  Viewer(
    name: 'John Doe',
    status: 'Normal',
    profileImage: AppImages.allPopularScreen,
    followers: "800",
    following: "120",
    likes: "2100",
    diamonds: "150",
    beans: "400",
  ),
  Viewer(
    name: 'Jane Smith',
    status: 'Live & Happy',
    profileImage: AppImages.allPopularScreen,
    followers: "950",
    following: "180",
    likes: "3200",
    diamonds: "180",
    beans: "500",
  ),
  Viewer(
    name: 'Michael Brown',
    status: 'Chilling here!',
    profileImage: AppImages.allPopularScreen,
    isVIP: true,
    followers: "2200",
    following: "450",
    likes: "7500",
    diamonds: "300",
    beans: "900",
  ),
  Viewer(
    name: 'Sophia Lee',
    status: 'Smiles all day',
    profileImage: AppImages.allPopularScreen,
    followers: "1800",
    following: "320",
    likes: "6400",
    diamonds: "270",
    beans: "800",
  ),
  Viewer(
    name: 'Chris Evans',
    status: 'Captain of the live!',
    profileImage: AppImages.allPopularScreen,
    followers: "3500",
    following: "500",
    likes: "12000",
    diamonds: "500",
    beans: "1200",
  ),
  Viewer(
    name: 'Emma Watson',
    status: 'Magic vibes ✨',
    profileImage: AppImages.allPopularScreen,
    isVIP: true,
    followers: "4100",
    following: "600",
    likes: "15000",
    diamonds: "650",
    beans: "1500",
  ),
  Viewer(
    name: 'David Miller',
    status: 'Music is life',
    profileImage: AppImages.allPopularScreen,
    followers: "2900",
    following: "400",
    likes: "9200",
    diamonds: "330",
    beans: "950",
  ),
  Viewer(
    name: 'Olivia Green',
    status: 'Enjoying live moments',
    profileImage: AppImages.allPopularScreen,
    followers: "1750",
    following: "290",
    likes: "5400",
    diamonds: "200",
    beans: "650",
  ),
  Viewer(
    name: 'Liam Johnson',
    status: 'Focused & positive',
    profileImage: AppImages.allPopularScreen,
    isVIP: true,
    followers: "5000",
    following: "700",
    likes: "20000",
    diamonds: "800",
    beans: "2200",
  ),
  Viewer(
    name: 'Ava Martinez',
    status: 'Good vibes only 🌸',
    profileImage: AppImages.allPopularScreen,
    followers: "2100",
    following: "340",
    likes: "8600",
    diamonds: "290",
    beans: "780",
  ),
  Viewer(
    name: 'Ethan Wilson',
    status: 'Streaming fun',
    profileImage: AppImages.allPopularScreen,
    followers: "3200",
    following: "470",
    likes: "11000",
    diamonds: "420",
    beans: "1100",
  ),
];

