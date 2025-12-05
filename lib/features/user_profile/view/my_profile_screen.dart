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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserManager().refreshUser();
    });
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
                              child: Image.network(
                                user.coverPicture!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) {
                                        return child;
                                      }
                                      return Shimmer.fromColors(
                                        baseColor: Colors.grey.shade300,
                                        highlightColor: Colors.grey.shade100,
                                        child: Container(
                                          width: double.infinity,
                                          height: double.infinity,
                                          color: Colors.grey.shade300,
                                        ),
                                      );
                                    },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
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
                                      Icons.more_vert_outlined,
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
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.grey[200],
                          child: ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: user.profilePicture!,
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
                                  const CircleAvatar(
                                    radius: 32,
                                    backgroundColor: Colors.grey,
                                    child: Icon(Icons.error, color: Colors.red),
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
                                user.name!,
                                style: textTheme(context).titleMedium?.copyWith(
                                  color: colorScheme(context).onSecondary,
                                  fontWeight: FontWeight.bold,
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
                                      'Level ${user.level!.level}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  user.isVip == true
                                      ? Container(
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
                                        )
                                      : SizedBox.shrink(),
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
                          _buildStat('${user.followedBy!.length}', 'Followers'),
                          _buildStat('${user.following!.length}', 'Following'),
                          _buildStat('${user.friends!.length}', 'Friends'),
                          _buildStat('${user.likesCount}', 'Likes'),
                          _buildStat('${user.viewsCount}', 'Views'),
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
                    child: GestureDetector(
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
                              Navigator.pushNamed(
                                context,
                                AppRouteNames.coinStore,
                              );
                            },
                            onSecondPressed: () {
                              Navigator.of(context).pop();
                              Navigator.pushNamed(
                                context,
                                AppRouteNames.storeScreen,
                              );
                            },
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black.withOpacity(0.01),
                          border: Border.all(color: Colors.black),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              AppIcon.beanIcon,
                              height: 34,
                              width: 34,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Beans',
                              style: textTheme(context).bodySmall?.copyWith(
                                color: colorScheme(context).onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              user.beans.toString(),
                              style: textTheme(context).bodyMedium?.copyWith(
                                color: colorScheme(context).onSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRouteNames.walletScreen,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black.withOpacity(0.03),
                          border: Border.all(color: Colors.black),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.diamond,
                              color: colorScheme(context).primary,
                              size: 34,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Diamonds',
                              style: textTheme(context).bodySmall?.copyWith(
                                color: colorScheme(context).onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              user.diamonds.toString(),
                              style: textTheme(context).bodyMedium?.copyWith(
                                color: colorScheme(context).onSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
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
              // _buildFeatureIcon(context, AppIcon.walletIcon, 'Wallet', () {
              //   Navigator.pushNamed(context, AppRouteNames.walletScreen);
              // }),
              _buildFeatureIcon(context, AppIcon.agencyIcon, 'My Agency', () {
                Navigator.pushNamed(
                  context,
                  AppRouteNames.agencyScreen,
                  arguments: {'isJoinedAgency': user.agencyId != null},
                );
              }),

              // _buildFeatureIcon(context, AppImages.resellers, 'Resellers', () {
              //   Navigator.pushNamed(context, AppRouteNames.comingSoonScreen);
              // }),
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
              // _buildFeatureIcon(context, AppImages.livedata, 'Live Data', () {
              //   Navigator.pushNamed(context, AppRouteNames.comingSoonScreen);
              // }),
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
        childAspectRatio: 1.4,
        children: features,
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildFeatureIcon(
    BuildContext context,
    String icon,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon.toLowerCase().endsWith('.svg'))
            SvgPicture.asset(icon, height: 30, width: 30, fit: BoxFit.contain)
          else
            Image.asset(icon, height: 30, width: 30, fit: BoxFit.contain),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ---------------- Banner widgets below ----------------

class BannerSlide extends StatelessWidget {
  final String title;
  final String email;
  final List<String> phones;
  final Color startColor;
  final Color endColor;
  final String leadingIcon;

  const BannerSlide({
    super.key,
    required this.title,
    required this.email,
    required this.phones,
    required this.startColor,
    required this.endColor,
    required this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ClipPath(
        clipper: BannerClipper(),
        child: Container(
          height: 150,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [startColor, endColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // watermark icon on the right
              if (leadingIcon.isNotEmpty)
                Positioned(
                  right: 12,
                  top: 8,
                  bottom: 8,
                  child: Opacity(
                    opacity: 0.12,
                    child: (leadingIcon.toLowerCase().endsWith('.svg'))
                        ? SvgPicture.asset(
                            leadingIcon,
                            height: 110,
                            width: 110,
                            color: Colors.white,
                          )
                        : Image.asset(
                            leadingIcon,
                            height: 110,
                            width: 110,
                            color: Colors.white,
                          ),
                  ),
                ),

              // main content
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (leadingIcon.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  shape: BoxShape.circle,
                                ),
                                child:
                                    (leadingIcon.toLowerCase().endsWith('.svg'))
                                    ? SvgPicture.asset(
                                        leadingIcon,
                                        height: 20,
                                        width: 20,
                                        color: Colors.white,
                                      )
                                    : Image.asset(
                                        leadingIcon,
                                        height: 20,
                                        width: 20,
                                        color: Colors.white,
                                      ),
                              ),
                            if (leadingIcon.isNotEmpty)
                              const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.email,
                              color: Colors.white70,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                email,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Use Wrap to avoid render overflow on small screens
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: phones
                              .map((p) => _phoneChip(context, p))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _phoneChip(BuildContext context, String phone) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // WhatsApp icon in front of each phone
          SvgPicture.asset(
            AppIcon.whtspp,
            height: 14,
            width: 14,
            color: Colors.white70,
          ),
          const SizedBox(width: 6),
          Text(
            phone,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class BannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.15);
    path.quadraticBezierTo(size.width * 0.1, 0, size.width * 0.35, 0);
    path.lineTo(size.width * 0.85, 0);
    path.quadraticBezierTo(
      size.width * 0.95,
      0,
      size.width,
      size.height * 0.12,
    );
    path.lineTo(size.width, size.height * 0.85);
    path.quadraticBezierTo(
      size.width * 0.95,
      size.height,
      size.width * 0.75,
      size.height,
    );
    path.lineTo(size.width * 0.15, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height * 0.85);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class BannerPainter extends CustomPainter {
  final Color startColor;
  final Color endColor;
  BannerPainter({required this.startColor, required this.endColor});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [startColor, endColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final r = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    canvas.drawRRect(r, paint);

    // subtle diagonal accent
    final accent = Paint()..color = Colors.white.withOpacity(0.06);
    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..lineTo(size.width * 0.8, size.height * 0.15)
      ..lineTo(size.width, size.height * 0.15)
      ..lineTo(size.width, size.height * 0.4)
      ..lineTo(size.width * 0.2, size.height * 0.9)
      ..close();
    canvas.drawPath(path, accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
