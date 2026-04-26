import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/short_video/viewmodel/for_you_provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareButton extends StatelessWidget {
  final int index;
  final String shortId;
  final String mediaUrl;

  const ShareButton({
    super.key,
    required this.index,
    required this.shortId,
    required this.mediaUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ForYouProvider>(
      builder: (context, provider, child) {
        final reel = provider.reels[index];
        final shareCount = reel.sharedByUserIds.length;

        return GestureDetector(
          onTap: () async {
            final user = context.read<UserManager>().currentUser;
            if (user != null) {
              await provider.trackShare(index, user.userId!);
            }
            // Use a real dynamic link if available, otherwise mediaUrl
            Share.share('Check out this video on Globilive: $mediaUrl');
          },
          child: Column(
            children: [
              SvgPicture.asset(AppIcon.shareIcon1, height: 34),
              Text(
                'Share',
                style: textTheme(context).bodyMedium?.copyWith(
                      color: colorScheme(context).onPrimary,
                    ),
              ),
              Text(
                shareCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
