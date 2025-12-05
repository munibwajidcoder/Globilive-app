import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/user_profile/data/user_data.dart';
import 'package:globilive/features/user_profile/models/profile_model.dart';
import 'package:globilive/features/user_profile/widgets/shorts_screen.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/follow_friends_provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class MyMomentsScreen extends StatefulWidget {
  final UserProfile userProfile;
  final UserModel? userModel;
  final bool isUserProfile;
  final bool initialIsFollowing;

  MyMomentsScreen({
    super.key,
    this.isUserProfile = true,
    this.initialIsFollowing = false,
    this.userModel,
    UserProfile? userProfile,
  }) : userProfile = userProfile ?? getDefaultUserProfile();

  @override
  State<MyMomentsScreen> createState() => _MyMomentsScreenState();
}

class _MyMomentsScreenState extends State<MyMomentsScreen> {
  late bool isFollowing;
  late FollowFriendsProvider followProvider;

  @override
  void initState() {
    super.initState();
    isFollowing = widget.initialIsFollowing;
    followProvider = context.read<FollowFriendsProvider>();
    _initializeFollowStatus();
  }

  Future<void> _initializeFollowStatus() async {
    if (widget.isUserProfile && widget.userModel != null) {
      final currentUser = context.read<UserManager>().currentUser;
      if (currentUser != null) {
        final following = await followProvider.isFollowing(
          currentUserId: currentUser.userId!,
          targetUserId: widget.userModel!.userId!,
        );
        setState(() {
          isFollowing = following;
        });
      }
    }
  }

  String chatRoomId(String user1, String user2) {
    print(user1[0].toLowerCase().codeUnits[0]);
    print(user2.toLowerCase().codeUnits[0]);
    if (user1[0].toLowerCase().codeUnits[0] >
        user2.toLowerCase().codeUnits[0]) {
      return "$user1$user2";
    } else {
      return "$user2$user1";
    }
  }

  void _handleFollowToggle() async {
    try {
      final currentUser = context.read<UserManager>().currentUser;
      final targetUser = widget.userModel;

      if (currentUser != null && targetUser != null) {
        await followProvider.toggleFollow(
          currentUserId: currentUser.userId!,
          targetUserId: targetUser.userId!,
          isCurrentlyFollowing: isFollowing,
        );

        setState(() {
          isFollowing = !isFollowing;
        });

        showSnackbar(
          message: isFollowing
              ? 'You have started following this account'
              : 'You have unfollowed this account',
          isError: !isFollowing,
        );
      }
    } catch (e) {
      showSnackbar(message: 'Error: ${e.toString()}', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userPf = widget.userProfile;
    final user = widget.isUserProfile
        ? widget.userModel!
        : context.watch<UserManager>().currentUser!;

    return Scaffold(
      backgroundColor: colorScheme(context).surface,
      body: DefaultTabController(
        length: 5,
        child: NestedScrollView(
          physics: const BouncingScrollPhysics(),
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                automaticallyImplyLeading: false,
                expandedHeight: widget.isUserProfile ? 375 : 330,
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
                          ],
                        ),
                      ),

                      /// Profile info
                      Positioned(
                        bottom: widget.isUserProfile ? 125 : 85,
                        left: 16,
                        right: 16,
                        child: SizedBox(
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
                                    placeholder: (context, url) =>
                                        Shimmer.fromColors(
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
                                          child: Icon(
                                            Icons.error,
                                            color: Colors.red,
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
                                      user.name!,
                                      style: textTheme(context).titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
                                        if (user.isVip == true)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.purple,
                                              borderRadius:
                                                  BorderRadius.circular(20),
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
                      ),

                      /// Stats row
                      Positioned(
                        bottom: widget.isUserProfile ? 50 : 8,
                        left: 0,
                        right: 0,
                        child: StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('globiliveUsers')
                              .doc(user.userId)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Container(
                                height: 50,
                                color: colorScheme(context).surface,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1,
                                  ),
                                ),
                              );
                            }

                            // Handle errors
                            if (snapshot.hasError) {
                              return Container(
                                height: 50,
                                color: colorScheme(context).surface,
                                child: Center(
                                  child: Text(
                                    'Error loading stats',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              );
                            }

                            // Handle no data
                            if (!snapshot.hasData || snapshot.data == null) {
                              return Container(
                                height: 50,
                                color: colorScheme(context).surface,
                                child: Center(
                                  child: Text(
                                    'No data available',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              );
                            }

                            final data =
                                snapshot.data!.data()
                                    as Map<String, dynamic>? ??
                                {};

                            final followersCount =
                                (data['followedBy'] as List?)?.length ?? 0;
                            final followingCount =
                                (data['following'] as List?)?.length ?? 0;
                            final friendsCount =
                                (data['friends'] as List?)?.length ?? 0;
                            final likesCount =
                                data['likesCount'] ?? user.likesCount ?? 0;
                            final viewsCount =
                                data['viewsCount'] ?? user.viewsCount ?? 0;

                            return Container(
                              color: colorScheme(context).surface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStat(
                                    followersCount.toString(),
                                    'Followers',
                                  ),
                                  _buildStat(
                                    followingCount.toString(),
                                    'Following',
                                  ),
                                  _buildStat(
                                    friendsCount.toString(),
                                    'Friends',
                                  ),
                                  _buildStat(likesCount.toString(), 'Likes'),
                                  _buildStat(viewsCount.toString(), 'Views'),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      /// Follow + Chat buttons
                      if (widget.isUserProfile)
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              SizedBox(
                                width: isFollowing ? 150 : 325,
                                child: ElevatedButton.icon(
                                  onPressed: _handleFollowToggle,
                                  icon: Icon(
                                    isFollowing ? Icons.check : Icons.add,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isFollowing ? 'Following' : 'Follow',
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(
                                          color: isFollowing
                                              ? colorScheme(context).onSurface
                                              : Theme.of(
                                                  context,
                                                ).colorScheme.onPrimary,
                                        ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isFollowing
                                        ? AppColors.surfaceGrey
                                        : colorScheme(context).primary,
                                    foregroundColor: isFollowing
                                        ? colorScheme(context).onSurface
                                        : colorScheme(context).onPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                              if (isFollowing)
                                SizedBox(
                                  width: 150,
                                  child: OutlinedButton.icon(
                                    icon: const Icon(
                                      Icons.message_outlined,
                                      size: 16,
                                    ),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRouteNames.chatRoomScreen,
                                        arguments: {
                                          'chatId': chatRoomId(
                                            context
                                                .read<UserManager>()
                                                .currentUser!
                                                .userId!,
                                            widget.userModel!.userId!,
                                          ),
                                          'receiverId':
                                              widget.userModel!.userId!,
                                          'receiverName':
                                              widget.userModel!.name!,
                                          'receiverProfileImage':
                                              widget.userModel!.profilePicture!,
                                        },
                                      );
                                    },
                                    label: Text(
                                      'Chat',
                                      style: textTheme(context).bodyLarge
                                          ?.copyWith(
                                            color: colorScheme(context).primary,
                                          ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      side: BorderSide(
                                        color: colorScheme(context).primary,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      Positioned(
                        top: 1,
                        left: 10,
                        child: SafeArea(
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const CircleAvatar(
                              radius: 17,
                              backgroundColor: Colors.black45,
                              child: Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 17,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.isUserProfile == false)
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
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  TabBar(
                    labelPadding: EdgeInsets.zero,
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorColor: colorScheme(context).primary,
                    tabs: const [
                      Tab(icon: Icon(Icons.grid_view, size: 26)),
                      Tab(icon: Icon(Icons.lock_outline, size: 26)),
                      Tab(icon: Icon(Icons.repeat, size: 26)),
                      Tab(icon: Icon(Icons.folder_open, size: 26)),
                      Tab(icon: Icon(Icons.favorite_border, size: 26)),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: SafeArea(
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(
                5,
                (_) => ShortsScreen(shorts: userPf.shorts),
              ),
            ),
          ),
        ),
      ),
    );
  }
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

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: colorScheme(context).surface, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) => false;
}
