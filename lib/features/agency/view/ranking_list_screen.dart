import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/model/memberwithuserdata_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:shimmer/shimmer.dart';

class RankingListScreen extends StatefulWidget {
  const RankingListScreen({super.key});

  @override
  State<RankingListScreen> createState() => _RankingListScreenState();
}

class _RankingListScreenState extends State<RankingListScreen> {
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String searchQuery1 = "";
  List<MemberWithUserData> _dailyMembers = [];
  List<MemberWithUserData> _weeklyMembers = [];
  List<MemberWithUserData> _monthlyMembers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgencyMembers();
  }

  int parseDurationToMinutes(String duration) {
    try {
      final parts = duration.split(':'); // HH:MM:SS
      if (parts.length != 3) return 0;
      final hours = int.parse(parts[0]);
      final mins = int.parse(parts[1]);
      return hours * 60 + mins;
    } catch (e) {
      return 0;
    }
  }

  String formatMinutesToDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  Future<void> _loadAgencyMembers() async {
    try {
      final userId = auth.currentUser!.uid;
      final userDoc = await firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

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

      final List<MemberWithUserData> dailyMembers = [];
      final List<MemberWithUserData> weeklyMembers = [];
      final List<MemberWithUserData> monthlyMembers = [];

      // Load user data for each member
      for (var agencyMember in membersData) {
        if (agencyMember.memberId != null &&
            agencyMember.memberId!.isNotEmpty) {
          final userDoc = await firestore
              .collection('globiliveUsers')
              .doc(agencyMember.memberId!)
              .get();

          if (userDoc.exists) {
            final userData = UserModel.fromMap(userDoc.data()!);

            final dailyStreamTime = _calculateDailyStreamTime(agencyMember);
            final weeklyStreamTime = _calculateWeeklyStreamTime(agencyMember);
            final monthlyStreamTime = _calculateMonthlyStreamTime(agencyMember);

            final memberWithData = MemberWithUserData(
              user: userData,
              agencyMember: agencyMember,
              dailyStreamTime: dailyStreamTime,
              weeklyStreamTime: weeklyStreamTime,
              monthlyStreamTime: monthlyStreamTime,
            );

            dailyMembers.add(memberWithData);
            weeklyMembers.add(memberWithData);
            monthlyMembers.add(memberWithData);
          }
        }
      }

      dailyMembers.sort(
        (a, b) => b.dailyStreamTime.compareTo(a.dailyStreamTime),
      );
      weeklyMembers.sort(
        (a, b) => b.weeklyStreamTime.compareTo(a.weeklyStreamTime),
      );
      monthlyMembers.sort(
        (a, b) => b.monthlyStreamTime.compareTo(a.monthlyStreamTime),
      );

      setState(() {
        _dailyMembers = dailyMembers;
        _weeklyMembers = weeklyMembers;
        _monthlyMembers = monthlyMembers;
        _isLoading = false;
      });
    } catch (e) {
      log('Error loading agency members: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  int _calculateDailyStreamTime(AgencyMemberModel member) {
    if (member.streams == null) return 0;

    final now = DateTime.now();

    int totalMinutes = 0;

    for (var stream in member.streams!) {
      if (stream.streamDate != null &&
          _isSameDay(stream.streamDate!, now) &&
          stream.streamDuration != null) {
        totalMinutes += parseDurationToMinutes(stream.streamDuration!);
      }
    }

    return totalMinutes;
  }

  int _calculateWeeklyStreamTime(AgencyMemberModel member) {
    if (member.streams == null) return 0;

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );

    int totalMinutes = 0;

    for (var stream in member.streams!) {
      if (stream.streamDate != null &&
          stream.streamDate!.isAfter(startOfWeekDate) &&
          stream.streamDuration != null) {
        totalMinutes += parseDurationToMinutes(stream.streamDuration!);
      }
    }

    return totalMinutes;
  }

  int _calculateMonthlyStreamTime(AgencyMemberModel member) {
    if (member.streams == null) return 0;

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    int totalMinutes = 0;

    for (var stream in member.streams!) {
      if (stream.streamDate != null &&
          stream.streamDate!.isAfter(startOfMonth) &&
          stream.streamDuration != null) {
        totalMinutes += parseDurationToMinutes(stream.streamDuration!);
      }
    }

    return totalMinutes;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  List<MemberWithUserData> _getFilteredMembers(
    List<MemberWithUserData> members,
  ) {
    if (searchQuery1.isEmpty) return members;

    return members.where((member) {
      final name = member.user.name?.toLowerCase() ?? '';
      final yeahLiveId = member.user.yeahLiveId?.toLowerCase() ?? '';
      final query = searchQuery1.toLowerCase();

      return name.contains(query) || yeahLiveId.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          actionsPadding: EdgeInsets.only(right: 16),
          surfaceTintColor: AppColors.deepBlue,
          backgroundColor: AppColors.deepBlue,
          title: Text(
            'Top Performers',
            style: textTheme(context).headlineSmall?.copyWith(
              color: colorScheme(context).surface,
              fontSize: 23,
              fontWeight: FontWeight.w600,
            ),
          ),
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
          actions: [
            IconButton(
              icon: Icon(
                isSearching ? Icons.close : Icons.search,
                color: colorScheme(context).surface,
                size: 30,
              ),
              onPressed: () {
                setState(() {
                  isSearching = !isSearching;
                  if (!isSearching) {
                    searchController.clear();
                    searchQuery1 = '';
                  }
                });
              },
            ),
          ],
          bottom: isSearching
              ? PreferredSize(
                  preferredSize: Size.fromHeight(65),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomTextField(
                      textColor: colorScheme(context).surface,
                      backgroundColor: AppColors.deepBlue,
                      borderColor: colorScheme(context).primary,
                      hintText: "Search...",
                      hintTextStyle: TextStyle(
                        fontSize: 18,
                        color: colorScheme(context).surface,
                      ),
                      height: 45,
                      prefixIcon: Icon(
                        Icons.search,
                        color: colorScheme(context).surface,
                        size: 24,
                      ),
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {
                          searchQuery1 = value;
                        });
                      },
                    ),
                  ),
                )
              : PreferredSize(
                  preferredSize: Size.fromHeight(60),
                  child: Builder(
                    builder: (context) {
                      final TabController tabController =
                          DefaultTabController.of(context);
                      return Container(
                        height: 50,
                        width: 355,
                        padding: EdgeInsets.only(top: 2),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          color: Colors.transparent,
                        ),
                        child: Center(
                          child: TabBar(
                            controller: tabController,
                            dividerColor: Colors.transparent,
                            dividerHeight: 0,
                            indicator: BoxDecoration(), // no underline
                            labelPadding: EdgeInsets.zero,
                            padding: EdgeInsets.zero,
                            indicatorPadding: EdgeInsets.zero,
                            tabs: List.generate(3, (index) {
                              bool isSelected = tabController.index == index;
                              final tabTitles = ["Daily", "Weekly", "Monthly"];
                              return Container(
                                height: 40,
                                width: 120,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  color: isSelected
                                      ? colorScheme(context).surface
                                      : Colors.transparent,
                                ),
                                child: Text(
                                  tabTitles[index],
                                  style: textTheme(context).bodySmall?.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? colorScheme(context).onSurface
                                        : colorScheme(context).surface,
                                  ),
                                ),
                              );
                            }),
                            onTap: (_) {
                              // Force rebuild to update colors
                              (context as Element).markNeedsBuild();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
        body: Container(
          height: double.infinity,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              // Daily Tab
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildRankingList(_dailyMembers, 0),

              // Weekly Tab
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildRankingList(_weeklyMembers, 1),

              // Monthly Tab
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildRankingList(_monthlyMembers, 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankingList(List<MemberWithUserData> members, int tabIndex) {
    final filteredMembers = _getFilteredMembers(members);

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 15),
          filteredMembers.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    searchQuery1.isEmpty
                        ? "No stream data available"
                        : "No members found for '$searchQuery1'",
                    style: textTheme(context).bodyMedium?.copyWith(
                      color: colorScheme(context).surface,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: filteredMembers.length,
                  separatorBuilder: (context, index) {
                    return Divider(
                      color: colorScheme(context).surface.withOpacity(0.4),
                      thickness: 1.5,
                    );
                  },
                  itemBuilder: (context, index) {
                    final member = filteredMembers[index];
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CachedNetworkImage(
                              imageUrl:
                                  member.user.profilePicture ??
                                  AppNetworkImages.networkEighteen,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                    width: 45,
                                    height: 45,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      image: DecorationImage(
                                        image: imageProvider,
                                        fit: BoxFit.cover,
                                      ),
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
                            SizedBox(width: 12),
                            Column(
                              children: [
                                Text(
                                  member.user.name ?? 'Unknown User',
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        color: colorScheme(context).surface,
                                        fontSize: 16,
                                      ),
                                ),
                                Text(
                                  member.user.yeahLiveId ?? 'userid_unknown',
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        color: colorScheme(context).surface,
                                        fontSize: 13,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              formatMinutesToDuration(
                                tabIndex == 0
                                    ? member.dailyStreamTime
                                    : tabIndex == 1
                                    ? member.weeklyStreamTime
                                    : member.monthlyStreamTime,
                              ),
                              style: textTheme(context).bodyMedium?.copyWith(
                                color: colorScheme(context).surface,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (index == 0 || index == 1 || index == 2)
                              SvgPicture.asset(
                                index == 0
                                    ? AppIcon.goldIcon
                                    : index == 1
                                    ? AppIcon.silverIcon
                                    : AppIcon.bronzeIcon,
                                width: 30,
                                height: 30,
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
        ],
      ),
    );
  }
}
