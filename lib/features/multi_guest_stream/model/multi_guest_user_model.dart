import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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

class MultiGuestUser {
  final int rank;
  final Widget select;
  final Widget done;
  final Widget star;
  final Widget ic;
  final Widget ic2;
  final Widget diamond;
  final String name;
  final String imageUrl;
  final String status;
  final bool isLive;
  final List<TagItem> tags;
  final int diamondsToReach;
  final String fans;
  final String following;
  final String zircon;
  final String ruby;

  MultiGuestUser({
    required this.fans,
    required this.following,
    required this.zircon,
    required this.ruby,
    required this.rank,
    required this.name,
    required this.tags,
    required this.star,
    required this.diamond,
    required this.done,
    required this.select,
    required this.imageUrl,
    required this.status,
    required this.isLive,
    required this.diamondsToReach,
    required this.ic,
    required this.ic2,
  });
}

List<MultiGuestUser> multiGuestUser = [
  MultiGuestUser(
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
          text: 'Top'),
    ],
    ic: SvgPicture.asset(AppIcon.ring),
    ic2: SvgPicture.asset(AppIcon.ring1),
    diamond: SvgPicture.asset(AppIcon.diamond1),
    star: SvgPicture.asset(AppIcon.star),
    select: SvgPicture.asset(AppIcon.select),
    done: SvgPicture.asset(AppIcon.done),
    rank: 1,
    name: 'Jeanette King',
    imageUrl: AppImages.profilePhoto,
    status: 'Top1',
    isLive: true,
    diamondsToReach: 192998,
    fans: '100k',
    following: '200M',
    ruby: '9K',
    zircon: '203',
  ),
  MultiGuestUser(
      fans: '100k',
      following: '200M',
      ruby: '9K',
      zircon: '203',
      ic: SvgPicture.asset(AppIcon.ring),
      ic2: SvgPicture.asset(AppIcon.ring1),
      diamond: SvgPicture.asset(AppIcon.diamond1),
      star: SvgPicture.asset(AppIcon.star),
      select: SvgPicture.asset(AppIcon.select),
      done: SvgPicture.asset(AppIcon.done),
      rank: 2,
      name: 'The King',
      imageUrl: AppImages.profilePhoto,
      status: 'To reach person above',
      isLive: false,
      diamondsToReach: 192998,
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
      ]),
  MultiGuestUser(
      fans: '100k',
      following: '200M',
      ruby: '9K',
      zircon: '203',
      ic: SvgPicture.asset(AppIcon.ring),
      ic2: SvgPicture.asset(AppIcon.ring1),
      diamond: SvgPicture.asset(AppIcon.diamond1),
      star: SvgPicture.asset(AppIcon.star),
      select: SvgPicture.asset(AppIcon.select),
      done: SvgPicture.asset(AppIcon.done),
      rank: 3,
      name: 'Akshay Syal',
      imageUrl: AppImages.profilePhoto,
      status: 'To reach person above',
      isLive: false,
      diamondsToReach: 192998,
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
      ]),
  MultiGuestUser(
      fans: '100k',
      following: '200M',
      ruby: '9K',
      zircon: '203',
      ic: SvgPicture.asset(AppIcon.ring),
      ic2: SvgPicture.asset(AppIcon.ring1),
      diamond: SvgPicture.asset(AppIcon.diamond1),
      star: SvgPicture.asset(AppIcon.star),
      select: SvgPicture.asset(AppIcon.select),
      done: SvgPicture.asset(AppIcon.done),
      rank: 4,
      name: 'Akshay Syal',
      imageUrl: AppImages.profilePhoto,
      status: 'To reach person above',
      isLive: false,
      diamondsToReach: 192998,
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
            text: 'Top'),
      ]),
  MultiGuestUser(
      fans: '100k',
      following: '200M',
      ruby: '9K',
      zircon: '203',
      ic: SvgPicture.asset(AppIcon.ring),
      ic2: SvgPicture.asset(AppIcon.ring1),
      diamond: SvgPicture.asset(AppIcon.diamond1),
      star: SvgPicture.asset(AppIcon.star),
      select: SvgPicture.asset(AppIcon.select),
      done: SvgPicture.asset(AppIcon.done),
      rank: 5,
      name: 'Akshay Syal',
      imageUrl: AppImages.profilePhoto,
      status: 'To reach person above',
      isLive: false,
      diamondsToReach: 192998,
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
      ]),
];
