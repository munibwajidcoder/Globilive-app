
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';

class TagItem {
  final Color backgroundColor;
  final String? iconPath;
  final String? text;

  TagItem({
    required this.backgroundColor,
    this.iconPath,
    this.text,
  });
}

class TopFan {
  final String avatarUrl;
  final String name;
  final String caption;
  final String rating;
  final String fans;
  final String following;
  final String zircon;
  final String ruby;
  final List<TagItem> tags;

  TopFan({
    required this.fans,
    required this.following,
    required this.zircon,
    required this.ruby,
    required this.avatarUrl,
    required this.name,
    required this.caption,
    required this.rating,
    required this.tags,
  });
}

List<TopFan> topFans = [
  TopFan(
    fans: '100k',
    following: '200M',
    ruby: '9K',
    zircon: '203',
    avatarUrl: AppImages.allPopularScreen,
    name: 'John Doe',
    caption: 'Great broadcaster',
    rating: '2',
    tags: [
      TagItem(
          backgroundColor: AppColors.tagBlue,
          iconPath: AppIcon.tagLocation,
          text: 'New'),
      TagItem(
          backgroundColor: AppColors.tagRed,
          iconPath: AppIcon.tagMars,
          text: null),
      TagItem(
          backgroundColor: AppColors.tagGreen, iconPath: null, text: 'Lv.234'),
      TagItem(
          backgroundColor: AppColors.tagOrange,
          iconPath: AppIcon.tagCrown,
          text: 'Top')
    ],
  ),
  TopFan(
    fans: '100k',
    following: '200M',
    ruby: '9K',
    zircon: '203',
    avatarUrl: AppImages.allPopularScreen,
    name: 'Jane Smith',
    caption: 'Awesome performer',
    rating: '2',
    tags: [
      TagItem(
          backgroundColor: AppColors.tagBlue,
          iconPath: AppIcon.tagLocation,
          text: 'New'),
      TagItem(
          backgroundColor: AppColors.tagRed,
          iconPath: AppIcon.tagMars,
          text: null),
      TagItem(
          backgroundColor: AppColors.tagGreen, iconPath: null, text: 'Lv.234'),
      TagItem(
          backgroundColor: AppColors.tagOrange,
          iconPath: AppIcon.tagCrown,
          text: 'Top')
    ],
  ),
];
