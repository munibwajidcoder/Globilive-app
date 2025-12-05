import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/multi_guest_stream/model/multi_guest_seat_user_model.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/pk_match_screen_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';

class SeatProfileBottomSheet extends StatelessWidget {
  final MultiGuestSeatUser user;

  const SeatProfileBottomSheet({super.key, required this.user});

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
                user.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person,
                    size: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.5),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    user.caption ?? "No bio",
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      letterSpacing: 0,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatColumn("Followers", user.followers.toString()),
                  _buildStatColumn("Following", user.following.toString()),
                  _buildStatColumn("Likes", user.likes.toString()),
                  _buildStatColumn("Daimonds", user.likes.toString()),
                  _buildStatColumn("Beans", user.likes.toString()),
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
                      label: const Text("Chat"),
                      style: ElevatedButton.styleFrom(
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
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
          top: -40,
          child: CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(user.image),
            backgroundColor: AppColors.surfaceGrey,
          ),
        ),
      ],
    );
  }

  Column _buildStatColumn(String label, String number) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          number,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
      ],
    );
  }
}
