import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/model/memberwithuserdata_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TaskManagementScreen extends StatefulWidget {
  const TaskManagementScreen({super.key});

  @override
  State<TaskManagementScreen> createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen> {
  bool _isLoading = true;
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  UserModel? _currentUser;
  List<MemberWithUserData> _allMembers = [];

  @override
  void initState() {
    super.initState();
    _loadCurrentUserAndAgencyMembers();
  }

  Future<void> _loadCurrentUserAndAgencyMembers() async {
    try {
      // Get current user
      final userId = auth.currentUser!.uid;

      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        _currentUser = UserModel.fromMap(userDoc.data()!);
      }

      // Get user's agency ID
      final agencyId = userDoc.data()?['agencyId'];
      if (agencyId == null || agencyId.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Get agency data
      final agencyDoc = await firestore
          .collection('globiliveAgencies')
          .doc(agencyId)
          .get();

      if (!agencyDoc.exists) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final agencyData = agencyDoc.data()!;
      final agencyModel = AgencyModel.fromMap(agencyData);
      final membersData = agencyModel.agencyMembers ?? [];

      final List<MemberWithUserData> allMembers = [];

      // Load user data for each member
      for (var agencyMember in membersData) {
        if (agencyMember.memberId != null &&
            agencyMember.memberId!.isNotEmpty) {
          final memberUserDoc = await firestore
              .collection('globiliveUsers')
              .doc(agencyMember.memberId!)
              .get();

          if (memberUserDoc.exists) {
            final userData = UserModel.fromMap(memberUserDoc.data()!);

            final memberWithData = MemberWithUserData(
              user: userData,
              agencyMember: agencyMember,
            );

            allMembers.add(memberWithData);
          }
        }
      }

      // Sort by name alphabetically
      allMembers.sort(
        (a, b) => (a.user.name ?? '').compareTo(b.user.name ?? ''),
      );

      setState(() {
        _allMembers = allMembers;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading agency members: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Sample task data - you can replace this with real data from Firebase
  final List<Task> newcomerTasks = [
    Task(
      name: 'Complete Profile',
      reward: 100,
      unfinished: false,
      icon: AppIcon.giftIcon,
    ),
    Task(
      name: 'First Stream',
      reward: 200,
      unfinished: true,
      icon: AppIcon.giftIcon,
    ),
    Task(
      name: 'Add Profile Picture',
      reward: 50,
      unfinished: false,
      icon: AppIcon.giftIcon,
    ),
    Task(
      name: 'Follow 5 Creators',
      reward: 80,
      unfinished: true,
      icon: AppIcon.giftIcon,
    ),
  ];

  final List<Task> dailyTasks = [
    Task(
      name: 'Check In',
      reward: 300,
      unfinished: false,
      icon: AppIcon.checkIcon,
    ),
    Task(
      name: 'Watch Live for (3 min)',
      reward: 150,
      unfinished: true,
      icon: AppIcon.videoIcon,
    ),
    Task(
      name: 'Send 5 Gifts',
      reward: 200,
      unfinished: true,
      icon: AppIcon.giftIcon,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: AppColors.deepBlue,
        backgroundColor: AppColors.deepBlue,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: 24,
            color: colorScheme(context).surface,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Task Management',
          style: textTheme(context).headlineSmall?.copyWith(
            color: colorScheme(context).surface,
            fontSize: 23,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF150A44),
              Color(0xFFF17557),
              Color(0xFF9C4BD4),
              Color(0xFF5701FF),
            ],
            stops: [0.0, 0.45, 0.75, 1.0],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    // Current User Profile
                    _buildCurrentUserProfile(),
                    const SizedBox(height: 10),
                    Divider(
                      thickness: 1.5,
                      color: colorScheme(context).surface,
                    ),
                    const SizedBox(height: 15),

                    // Newcomer Tasks
                    _buildSectionHeader("Newcomer Tasks"),
                    const SizedBox(height: 15),
                    _buildTaskList(tasks: newcomerTasks, isNewcomer: true),

                    const SizedBox(height: 25),

                    // Daily Tasks
                    _buildSectionHeader("Daily Tasks"),
                    const SizedBox(height: 15),
                    _buildTaskList(tasks: dailyTasks, isNewcomer: false),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCurrentUserProfile() {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      minTileHeight: 39,
      leading: CachedNetworkImage(
        imageUrl:
            _currentUser?.profilePicture ?? AppNetworkImages.networkEighteen,
        imageBuilder: (context, imageProvider) => Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
          ),
        ),
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.error, size: 28),
        ),
      ),
      title: Text(
        _currentUser?.name ?? 'Loading...',
        style: textTheme(context).bodyMedium?.copyWith(
          color: colorScheme(context).surface,
          fontSize: 18,
        ),
      ),
      subtitle: Text(
        _currentUser?.yeahLiveId ?? 'userid_unknown',
        style: textTheme(context).bodyMedium?.copyWith(
          color: colorScheme(context).surface,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: textTheme(context).bodyMedium?.copyWith(
          color: colorScheme(context).surface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTaskList({required List tasks, required bool isNewcomer}) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme(context).surface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: tasks.length,
        separatorBuilder: (context, index) => Divider(
          thickness: 1.5,
          color: colorScheme(context).surface.withOpacity(0.5),
        ),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return ListTile(
            leading: isNewcomer
                ? SvgPicture.asset(AppIcon.giftIcon, width: 40, height: 40)
                : SvgPicture.asset(task.icon, width: 40, height: 40),
            title: Text(
              task.name,
              style: textTheme(context).bodyMedium?.copyWith(
                color: colorScheme(context).surface,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              'Coins: ${task.reward}',
              style: textTheme(context).bodyMedium?.copyWith(
                color: colorScheme(context).surface.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: task.unfinished
                    ? AppColors.lightgrey.withOpacity(0.5)
                    : colorScheme(context).tertiary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: task.unfinished
                      ? colorScheme(context).surface.withOpacity(0.5)
                      : Colors.transparent,
                ),
              ),
              child: Text(
                task.unfinished ? 'Unfinished' : 'Claim',
                style: textTheme(context).bodySmall?.copyWith(
                  color: colorScheme(context).surface,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
class Task {
  final String name;
  final int reward;
  final bool unfinished;
  final String icon;

  Task({
    required this.name,
    required this.reward,
    required this.unfinished,
    required this.icon,
  });
}
