import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_images.dart';

class ProfileOption {
  final Widget icon;
  final String label;
  final String? subLabel;

  ProfileOption({
    required this.icon,
    required this.label,
    this.subLabel,
  });
}

class ProfileOptionModel {
  static List<List<ProfileOption>> get profileOptions => [
        [
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.vipStoreIcon),
            label: "Vip Store",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.storeIcon),
            label: "Store",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.walletIcon),
            label: "Wallet",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.agencyIcon),
            label: "Agency",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.verificationIcon),
            label: "Verification",
          ),
        ],
        [
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.levelIcon),
            label: "Level",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.inviteIcon),
            label: "Invite",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.rankingIcon),
            label: "Ranking",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.topUpIcon),
            label: "Top Up",
          ),
          ProfileOption(
            icon: SvgPicture.asset(AppIcon.settingsIcon),
            label: "Setting",
          ),
        ],
   
      ];
}
