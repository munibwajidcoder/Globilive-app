import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/short_video/view/following_screen.dart';
import 'package:globilive/features/short_video/view/for_you_screen.dart';
import 'package:globilive/features/short_video/view/explore_screen.dart';
import 'package:globilive/features/short_video/view/stem_screen.dart';
import 'package:globilive/features/short_video/viewmodel/following_provider.dart';
import 'package:globilive/features/short_video/viewmodel/for_you_provider.dart';
import 'package:globilive/features/short_video/viewmodel/explore_provider.dart';
import 'package:globilive/features/short_video/viewmodel/stem_provider.dart';
import 'package:globilive/features/short_video/viewmodel/tab_provider.dart';
import 'package:globilive/features/short_video/widgets/following_foryou_tabbar.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';
import '../model/reels_modal.dart';

class ShortVideoScreen extends StatefulWidget {
  const ShortVideoScreen({super.key});

  @override
  ShortVideoScreenState createState() => ShortVideoScreenState();
}

class ShortVideoScreenState extends State<ShortVideoScreen> {
  final PageController _followingPageController = PageController();
  final PageController _forYouPageController = PageController();
  final PageController _explorePageController = PageController();
  final PageController _stemPageController = PageController();
  final GlobalKey _pageViewKey = GlobalKey();
  BuildContext? mycontext;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stemProvider = Provider.of<StemProvider>(context, listen: false);
      final exploreProvider = Provider.of<ExploreProvider>(
        context,
        listen: false,
      );
      final followingProvider = Provider.of<FollowingProvider>(
        context,
        listen: false,
      );
      final forYouProvider = Provider.of<ForYouProvider>(
        context,
        listen: false,
      );
      stemProvider.loadReels(mockReelsData);
      exploreProvider.loadReels(mockReelsData);
      followingProvider.loadReels(mockReelsData);
      forYouProvider.loadReels(mockReelsData);
      Future.delayed(Duration(milliseconds: 500), () {
        ShowCaseWidget.of(mycontext!).startShowCase([_pageViewKey]);
      });
    });
  }

  @override
  void dispose() {
    _followingPageController.dispose();
    _forYouPageController.dispose();
    _explorePageController.dispose();
    _stemPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      autoPlay: false,
      autoPlayDelay: const Duration(seconds: 3),
      builder: (context) {
        mycontext = context;
        return Scaffold(
          backgroundColor: colorScheme(context).onSurface,
          body: Stack(
            children: [
              Consumer<TabProvider>(
                builder: (context, tabProvider, child) {
                  return _buildCurrentScreen(tabProvider.selectedIndex);
                },
              ),
              // Top bar row (LIVE, tabs, search)
              Positioned(
                left: 0,
                right: 0,
                top: 30,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // LIVE icon as Icon widget
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: IconButton(
                        icon: Icon(
                          Icons.live_tv_sharp,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRouteNames.bottomNavScreen,
                            arguments: 2,
                          );
                        },
                      ),
                    ),
                    // Spacer for tabs
                    const Expanded(
                      child: Center(child: FollowingForYouTabBar()),
                    ),
                    // Search icon
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: IconButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRouteNames.userSearchScreen,
                          );
                        },
                        icon: Icon(
                          Icons.search,
                          color: colorScheme(context).onPrimary,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrentScreen(int selectedIndex) {
    switch (selectedIndex) {
      case 0:
        return StemScreen(pageController: _stemPageController);
      case 1:
        return ExploreScreen(pageController: _explorePageController);
      case 2:
        return FollowingScreen(pageController: _followingPageController);
      case 3:
        return ForYouScreen(pageController: _forYouPageController);
      default:
        return StemScreen(pageController: _stemPageController);
    }
  }
}
