import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/features/user_profile/models/profile_model.dart';

// You can define a function to return a default user profile
UserProfile getDefaultUserProfile() {
  return UserProfile(
    locationtag: 20,
    levelTag: 30,
    marsTag: 40,
    id: '01251421',
    name: 'Akshay Syal',
    profilePhoto: AppImages.profilePhoto,
    fans: '130M',
    following: '260k',
    zircons: '450',
    rubies: '230',
    description:
        'One day I woke up and realized I was not made for anyone. I was made for me.',
    contributions: [
      Contribution(type: 'Platinum', imageUrl: AppImages.profilePlatinum),
      Contribution(type: 'Gold', imageUrl: AppImages.profileGold),
    ],

    shorts: [
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1011/200/300',
        views: '1.2K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1012/200/300',
        views: '1.3K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1013/200/300',
        views: '1.4K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1014/200/300',
        views: '1.5K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1015/200/300',
        views: '1.6K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1016/200/300',
        views: '1.7K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1027/200/300',
        views: '1.8K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1018/200/300',
        views: '1.9K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1019/200/300',
        views: '2.0K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1020/200/300',
        views: '2.1K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1021/200/300',
        views: '2.2K',
      ),
      ShortVideo(
        thumbnail: 'https://picsum.photos/id/1022/200/300',
        views: '2.3K',
      ),
    ],

    dateOfBirth: '11 Oct 1988',
    knownLanguages: ['Hindi', 'English'],
    interests: ['Singing', 'Traveling', 'Dancing'],
    skills: ['UX Research', 'Prototyping', 'Coding'],
    education: [
      EducationCareer(
        title: 'Institute of Engineering, Delhi',
        dateRange: '2004-2008',
      ),
    ],
    career: [
      EducationCareer(
        title: 'CEO, Bams Technologies',
        dateRange: 'Feb 2019 - Present',
      ),
    ],
    socialProfiles: [
      SocialProfile(platformName: 'Facebook', imageUrl: AppImages.facebook),
      SocialProfile(platformName: 'Instagram', imageUrl: AppImages.insta),
      SocialProfile(platformName: 'Linkedin', imageUrl: AppImages.linkedin),
      SocialProfile(platformName: 'Pinterest', imageUrl: AppImages.pintrest),
    ],
  );
}
