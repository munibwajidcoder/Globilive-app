import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/user_profile/widgets/coin_buy_diaogue.dart';
import 'package:globilive/features/user_profile/widgets/hiring_banner_widget.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UserManager>().refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    final userManager = context.watch<UserManager>();
    final user = userManager.currentUser;
    if (user == null) {
      return Scaffold(
        body: Center(
          child: SpinKitSpinningLines(
            color: colorScheme(context).secondary,
            size: 40,
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: colorScheme(context).surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            automaticallyImplyLeading: false,
            expandedHeight: 340,
            backgroundColor: colorScheme(context).surface,
            pinned: false,
            floating: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    color: Colors.white,
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            SizedBox(
                              height: 250,
                              width: double.infinity,
                              child: CachedNetworkImage(
                                imageUrl: user.coverPicture ?? '',
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(color: Colors.grey.shade300),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.image, size: 50, color: Colors.grey),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 1,
                              right: 10,
                              child: SafeArea(
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRouteNames.editProfileScreen,
                                      arguments: {'userModel': user},
                                    );
                                  },
                                  child: const CircleAvatar(
                                    radius: 17,
                                    backgroundColor: Colors.black45,
                                    child: Icon(
                                      Icons.settings_outlined,
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Positioned(
                    bottom: 95,
                    left: 16,
                    right: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.grey[200],
                            child: ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: user.profilePicture ?? '',
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    width: 64,
                                    height: 64,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) =>
                                    CircleAvatar(
                                      radius: 32,
                                      backgroundColor: colorScheme(context).primaryContainer,
                                      child: Text(
                                        (user.name ?? 'U')[0].toUpperCase(),
                                        style: TextStyle(color: colorScheme(context).primary),
                                      ),
                                    ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name ?? 'Globi User',
                                style: textTheme(context).titleMedium?.copyWith(
                                  color: colorScheme(context).onSurface,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Level ${user.level?.level ?? '0'}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (user.isVip == true)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.purple,
                                        borderRadius: BorderRadius.circular(
                                          20,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            AppIcon.tagCrown,
                                            height: 14,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          const Text(
                                            'VIP',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: colorScheme(context).surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat('${user.followedBy?.length ?? 0}', 'Followers'),
                          _buildStat('${user.following?.length ?? 0}', 'Following'),
                          _buildStat('${user.friends?.length ?? 0}', 'Friends'),
                          _buildStat('${user.likesCount ?? '0'}', 'Likes'),
                          _buildStat('${user.viewsCount ?? '0'}', 'Views'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: const Divider(thickness: 10)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: HiringBannerCarousel(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: _buildCurrencyCard(
                      context,
                      title: 'Beans',
                      value: user.beans ?? '0',
                      iconPath: AppIcon.beanIcon,
                      color: Colors.orange.shade50,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => CoinBuyDialogue(
                            title: 'Buy Coins',
                            message: 'You can buy Coin from App and Resellers',
                            firstButtonText: 'Store',
                            secondButtonText: 'Resellers',
                            onFirstPressed: () {
                              Navigator.of(context).pop();
                              Navigator.pushNamed(context, AppRouteNames.coinStore);
                            },
                            onSecondPressed: () {
                              Navigator.of(context).pop();
                              Navigator.pushNamed(context, AppRouteNames.storeScreen);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCurrencyCard(
                      context,
                      title: 'Diamonds',
                      value: user.diamonds ?? '0',
                      icon: Icons.diamond_outlined,
                      color: Colors.blue.shade50,
                      onTap: () {
                        Navigator.pushNamed(context, AppRouteNames.walletScreen);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildFeatureGridSection(context, [
              _buildFeatureIcon(context, AppIcon.vipStoreIcon, 'Vip Store', () {
                Navigator.pushNamed(context, AppRouteNames.vipStoreScreen);
              }),

              _buildFeatureIcon(context, AppImages.shopIcon, 'GlobiShop', () {
                Navigator.pushNamed(context, AppRouteNames.comingSoonScreen);
              }),
              _buildFeatureIcon(context, AppImages.vipcard, 'Vip', () {
                Navigator.pushNamed(context, AppRouteNames.vipSubScreen);
              }),
              _buildFeatureIcon(context, AppImages.shop, 'My Bag', () {
                Navigator.pushNamed(context, AppRouteNames.myBagScreen);
              }),
              _buildFeatureIcon(
                context,
                AppIcon.inviteFriendsIcon,
                'Invite Friends',
                () {
                  Navigator.pushNamed(
                    context,
                    AppRouteNames.inviteFriendsScreen,
                  );
                },
              ),
              _buildFeatureIcon(context, AppIcon.agencyIcon, 'My Agency', () {
                Navigator.pushNamed(
                  context,
                  AppRouteNames.agencyScreen,
                  arguments: {'isJoinedAgency': user.agencyId != null},
                );
              }),
              _buildFeatureIcon(context, AppIcon.topUpIcon, 'Top Up', () {
                Navigator.pushNamed(context, AppRouteNames.storeScreen);
              }),

              _buildFeatureIcon(context, AppIcon.myMomentsIcon, 'Moments', () {
                Navigator.pushNamed(
                  context,
                  AppRouteNames.myMomentsScreen,
                  arguments: {'isUserProfile': false, 'userModel': user},
                );
              }),
            ]),
          ),
          SliverToBoxAdapter(child: const Divider(thickness: 10)),
          SliverToBoxAdapter(
            child: _buildFeatureGridSection(context, [
              _buildFeatureIcon(
                context,
                AppIcon.rankingIcon,
                'Host\nApplication',
                () {
                  Navigator.pushNamed(
                    context,
                    AppRouteNames.hostApplicationScreen,
                  );
                },
              ),
              _buildFeatureIcon(context, AppIcon.settingsIcon, 'Setting', () {
                Navigator.pushNamed(context, AppRouteNames.settingScreen);
              }),
              _buildFeatureIcon(context, AppIcon.levelIcon, 'Levels', () {
                Navigator.pushNamed(
                  context,
                  AppRouteNames.levelScreen,
                  arguments: {'userId': user.userId},
                );
              }),

              _buildFeatureIcon(context, AppImages.medal, 'Medals', () {
                Navigator.pushNamed(context, AppRouteNames.comingSoonScreen);
              }),
              _buildFeatureIcon(
                context,
                AppImages.helpcenter,
                'Help Center',
                () {
                  Navigator.pushNamed(context, AppRouteNames.faqsScreen);
                },
              ),
              _buildFeatureIcon(context, AppImages.fanclub, 'Fan Club', () {
                Navigator.pushNamed(context, AppRouteNames.comingSoonScreen);
              }),
              _buildFeatureIcon(context, AppImages.followus, 'Follow Us', () {
                Navigator.pushNamed(context, AppRouteNames.followUsScreen);
              }),
            ]),
          ),

          SliverToBoxAdapter(child: const SizedBox(height: 70)),
        ],
      ),
    );
  }

  Widget _buildFeatureGridSection(BuildContext context, List<Widget> features) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.1,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: features,
      ),
    );
  }

  Widget _buildCurrencyCard(
    BuildContext context, {
    required String title,
    required String value,
    String? iconPath,
    IconData? icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            if (iconPath != null)
              SvgPicture.asset(iconPath, height: 32, width: 32)
            else
              Icon(icon, color: colorScheme(context).primary, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: textTheme(context).bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: textTheme(context).titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.black45,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureIcon(
    BuildContext context,
    String icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon.toLowerCase().endsWith('.svg'))
              SvgPicture.asset(icon, height: 28, width: 28, fit: BoxFit.contain)
            else
              Image.asset(icon, height: 28, width: 28, fit: BoxFit.contain),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
