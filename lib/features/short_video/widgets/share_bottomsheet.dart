import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/short_video/viewmodel/share_provider.dart';
import 'package:provider/provider.dart';


class ShareButton extends StatelessWidget {
  const ShareButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SharesProvider>(
      builder: (context, shareProvider, child) {
        return GestureDetector(
          onTap: () => shareProvider.shareVideo("https://youtu.be/VYUPMFu4fR8"),
          child: Column(
            children: [
              SvgPicture.asset(AppIcon.shareIcon1, height: 34),
              Text('Share',
                  style: textTheme(context)
                      .bodyMedium
                      ?.copyWith(color: colorScheme(context).onPrimary)),
                      Text(
                      '3,814', // Example share count, replace with real data if available
                      style: TextStyle(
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
