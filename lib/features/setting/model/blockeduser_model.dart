import 'package:globilive/core/constants/app_images.dart';

class BlockedUser {
  final String profileUrl;
  final String name;
  final String nickname;

  BlockedUser({
    required this.profileUrl,
    required this.name,
    required this.nickname,
  });

  Map<String, dynamic> toJson() {
    return {'profileUrl': profileUrl, 'name': name, 'nickname': nickname};
  }
}

List<BlockedUser> blockedUsers = [
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'John Doe',
    nickname: 'Johnny',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Jane Smith',
    nickname: 'Janey',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Michael Brown',
    nickname: 'Mike',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Emily Davis',
    nickname: 'Em',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'David Wilson',
    nickname: 'Dave',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Sarah Taylor',
    nickname: 'Sally',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Chris Anderson',
    nickname: 'Chrisy',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Laura Thomas',
    nickname: 'Lau',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Daniel Jackson',
    nickname: 'Dan',
  ),
  BlockedUser(
    profileUrl: AppImages.profileDp,
    name: 'Olivia Harris',
    nickname: 'Liv',
  ),
];
