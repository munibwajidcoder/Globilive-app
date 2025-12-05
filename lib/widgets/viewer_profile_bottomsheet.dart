import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/single_live_stream/models/viewer_modal.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/pk_match_screen_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';

class ViewerProfileBottomSheet extends StatelessWidget {
  final Viewer viewer;
  const ViewerProfileBottomSheet({
    super.key,
    required this.viewer,
    required int index,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 40),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                viewer.name,
                style: textTheme(
                  context,
                ).titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person,
                    size: 16,
                    color: colorScheme(context).onSurface.withOpacity(0.5),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    viewer.status,
                    style: textTheme(context).labelLarge?.copyWith(
                      letterSpacing: 0,
                      color: colorScheme(context).onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatColumn(
                    context,
                    viewer.followers,
                    'Followers',
                    null,
                  ),
                  _buildStatColumn(
                    context,
                    viewer.following,
                    'Following',
                    null,
                  ),
                  _buildStatColumn(context, viewer.likes, 'Likes', null),
                  _buildStatColumn(
                    context,
                    viewer.diamonds,
                    'Diamonds',
                    AppIcon.zircon,
                  ),
                  _buildStatColumn(context, viewer.beans, 'Beans', null),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Consumer<PkMatchProvider>(
                    builder: (context, buttonColorProvider, child) {
                      return SizedBox(
                        width: 150,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            buttonColorProvider.toggleButton();
                          },
                          icon: Icon(
                            buttonColorProvider.isFollwoed
                                ? Icons.check
                                : Icons.add,
                            size: 16,
                          ),
                          label: Text(
                            buttonColorProvider.isFollwoed
                                ? 'Following'
                                : 'Follow',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: buttonColorProvider.isFollwoed
                                      ? colorScheme(context).onSurface
                                      : Theme.of(context).colorScheme.onPrimary,
                                ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColorProvider.isFollwoed
                                ? AppColors.surfaceGrey
                                : colorScheme(context).primary,
                            foregroundColor: buttonColorProvider.isFollwoed
                                ? colorScheme(context).onSurface
                                : colorScheme(context).onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(
                    width: 150,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.message_outlined, size: 16),
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRouteNames.chatRoomScreen,
                        );
                      },
                      label: Text(
                        'Chat',
                        style: textTheme(context).bodyLarge?.copyWith(
                          color: colorScheme(context).primary,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        side: BorderSide(color: colorScheme(context).primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        Positioned(
          top: -10,
          child: CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(viewer.profileImage),
            backgroundColor: AppColors.surfaceGrey,
          ),
        ),
      ],
    );
  }
  Column _buildStatColumn(
    BuildContext context,
    String number,
    String label,
    String? imagepath,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            if (imagepath != null) SvgPicture.asset(imagepath),
            if (imagepath != null) const SizedBox(width: 2),
            Text(
              number,
              style: textTheme(
                context,
              ).titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme(
            context,
          ).labelSmall?.copyWith(color: AppColors.textGrey),
        ),
      ],
    );
  }
}
