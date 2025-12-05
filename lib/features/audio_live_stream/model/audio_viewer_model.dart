import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';

class AudioViewerModel {
  final String name;
  final String status;
  final String profileImage;
  final bool? isVIP;
  final Widget? none;
  final Widget? ic1;
  final Widget? ic2;
  final Widget? ic3;
  final Widget? rin;
  final String? image;

  AudioViewerModel({
    required this.none,
    required this.image,
    required this.ic1,
    required this.ic2,
    required this.ic3,
    required this.rin,
    required this.name,
    required this.status,
    required this.profileImage,
    this.isVIP = false,
  });
}

final List<AudioViewerModel> drawerviewers = [
  AudioViewerModel(
      ic1: SvgPicture.asset(AppIcon.like),
      ic2: SvgPicture.asset(AppIcon.love),
      ic3: SvgPicture.asset(AppIcon.behaviour),
      rin: SvgPicture.asset(AppIcon.rings),
      none: SvgPicture.asset(AppIcon.none),
      image: AppImages.profileDp,
      name: 'AKshey Sayal',
      status: 'i am the i am but who is am',
      profileImage: AppImages.allPopularScreen,
      isVIP: true),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'John Doe',
    status: 'Normal',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'Jane Smith',
    status: 'i am the i am but who is am',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
      image: AppImages.profileDp,
      ic1: SvgPicture.asset(AppIcon.like),
      ic2: SvgPicture.asset(AppIcon.love),
      ic3: SvgPicture.asset(AppIcon.behaviour),
      rin: SvgPicture.asset(AppIcon.rings),
      none: SvgPicture.asset(AppIcon.none),
      name: 'AKshey Sayal',
      status: 'i am the i am but who is am',
      profileImage: AppImages.allPopularScreen,
      isVIP: true),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'John Doe',
    status: 'Normal',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'Jane Smith',
    status: 'i am the i am but who is am',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
      image: AppImages.profileDp,
      ic1: SvgPicture.asset(AppIcon.like),
      ic2: SvgPicture.asset(AppIcon.love),
      ic3: SvgPicture.asset(AppIcon.behaviour),
      rin: SvgPicture.asset(AppIcon.rings),
      none: SvgPicture.asset(AppIcon.none),
      name: 'AKshey Sayal',
      status: 'i am the i am but who is am ',
      profileImage: AppImages.allPopularScreen,
      isVIP: true),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'John Doe',
    status: 'Normal',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'Jane Smith',
    status: 'i am the i am but who is am',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
      image: AppImages.profileDp,
      ic1: SvgPicture.asset(AppIcon.like),
      ic2: SvgPicture.asset(AppIcon.love),
      ic3: SvgPicture.asset(AppIcon.behaviour),
      rin: SvgPicture.asset(AppIcon.rings),
      none: SvgPicture.asset(AppIcon.none),
      name: 'AKshey Sayal',
      status: 'i am the i am but who is am',
      profileImage: AppImages.allPopularScreen,
      isVIP: true),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'John Doe',
    status: 'Normal',
    profileImage: AppImages.allPopularScreen,
  ),
  AudioViewerModel(
    image: AppImages.profileDp,
    ic1: SvgPicture.asset(AppIcon.like),
    ic2: SvgPicture.asset(AppIcon.love),
    ic3: SvgPicture.asset(AppIcon.behaviour),
    rin: SvgPicture.asset(AppIcon.rings),
    none: SvgPicture.asset(AppIcon.none),
    name: 'Jane Smith',
    status: 'i am the i am but who is am',
    profileImage: AppImages.allPopularScreen,
  ),
];
