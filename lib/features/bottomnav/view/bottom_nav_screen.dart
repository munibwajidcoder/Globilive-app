import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/chat/view/chats_screen.dart';
import 'package:globilive/features/explore/view/explore_screen.dart';
import 'package:globilive/features/go_live/view/chose_stream_type_screen.dart';
import 'package:globilive/features/short_video/view/short_video_screen.dart';
import 'package:globilive/features/user_profile/view/my_profile_screen.dart';

class BottomNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const BottomNavigationScreen({super.key, this.initialIndex = 4});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int currentIndex = 4;

  final List<Widget> screens = [
    ShortVideoScreen(),
    ExploreScreen(),
    ChooseStreamTypeScreen(),
    ChatsScreen(),
    MyProfileScreen(),
  ];
  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final colorSchemeData = colorScheme(context);
    final activeColor = colorSchemeData.onPrimary;
    final inactiveColor = colorSchemeData.onPrimary.withOpacity(0.5);
    Widget navIcon(String assetPath, bool isActive) {
      return Opacity(
        opacity: isActive ? 1.0 : 0.5,
        child: Image.asset(
          assetPath,
          height: 24,
          width: 24,
          fit: BoxFit.contain,
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: SafeArea(top: false, child: screens[currentIndex]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFF17557), Color(0xFF9C4BD4), Color(0xFF5701FF)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            backgroundColor: Colors.transparent,
            selectedItemColor: activeColor,
            unselectedItemColor: inactiveColor,
            onTap: (index) => setState(() => currentIndex = index),
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: navIcon(AppImages.shortvideoicon, currentIndex == 0),
                label: 'MY Feed',
              ),
              BottomNavigationBarItem(
                icon: navIcon(AppImages.searchImage, currentIndex == 1),
                label: 'Explore',
              ),
              BottomNavigationBarItem(
                icon: navIcon(AppImages.goLiveIcon, currentIndex == 2),
                label: 'Go live',
              ),
              BottomNavigationBarItem(
                icon: navIcon(AppImages.chatImage, currentIndex == 3),
                label: 'Chat',
              ),
              BottomNavigationBarItem(
                icon: navIcon(AppImages.profileImage, currentIndex == 4),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
