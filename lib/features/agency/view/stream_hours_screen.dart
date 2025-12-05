import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/model/memberwithuserdata_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:shimmer/shimmer.dart';

class StreamHoursScreen extends StatefulWidget {
  final String agencyId;
  const StreamHoursScreen({super.key, required this.agencyId});

  @override
  State<StreamHoursScreen> createState() => _StreamHoursScreenState();
}

class _StreamHoursScreenState extends State<StreamHoursScreen> {
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String _searchQuery = "";
  List<MemberWithUserData> _todayMembers = [];
  List<MemberWithUserData> _weeklyMembers = [];
  bool _isLoading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadAgencyMembers();
  }

  int parseDurationToMinutes(String duration) {
    try {
      if (duration.isEmpty) return 0;

      final parts = duration.split(':'); 
      if (parts.length != 3) return 0;

      final hours = int.parse(parts[0]);
      final mins = int.parse(parts[1]);

      return (hours * 60) + mins;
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
      final agencyDoc = await firestore
          .collection('globiliveAgencies')
          .doc(widget.agencyId)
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

      final List<MemberWithUserData> todayMembers = [];
      final List<MemberWithUserData> weeklyMembers = [];

      for (var agencyMember in membersData) {
        if (agencyMember.memberId != null &&
            agencyMember.memberId!.isNotEmpty) {
          final userDoc = await firestore
              .collection('globiliveUsers')
              .doc(agencyMember.memberId!)
              .get();

          if (userDoc.exists) {
            final userData = UserModel.fromMap(userDoc.data()!);

            final todayStreamTime = _calculateTodayStreamTime(agencyMember);
            final weeklyStreamTime = _calculateWeeklyStreamTime(agencyMember);

            final memberWithData = MemberWithUserData(
              user: userData,
              agencyMember: agencyMember,
              todayStreamTime: todayStreamTime,
              weeklyStreamTime: weeklyStreamTime,
            );

            todayMembers.add(memberWithData);
            weeklyMembers.add(memberWithData);
          }
        }
      }
      todayMembers.sort(
        (a, b) => b.todayStreamTime.compareTo(a.todayStreamTime),
      );
      weeklyMembers.sort(
        (a, b) => b.weeklyStreamTime.compareTo(a.weeklyStreamTime),
      );

      setState(() {
        _todayMembers = todayMembers;
        _weeklyMembers = weeklyMembers;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading agency members: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  int _calculateTodayStreamTime(AgencyMemberModel member) {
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

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  int _getTotalStreamTime(List<MemberWithUserData> members) {
    switch (_selectedTab) {
      case 0:
        return members.fold(
          0,
          (total, member) => total + member.todayStreamTime,
        );
      case 1:
        return members.fold(
          0,
          (total, member) => total + member.weeklyStreamTime,
        );

      default:
        return 0;
    }
  }

  List<MemberWithUserData> _getCurrentMembers() {
    switch (_selectedTab) {
      case 0:
        return _todayMembers;
      case 1:
        return _weeklyMembers;

      default:
        return _todayMembers;
    }
  }

  String _getTimePeriodText() {
    switch (_selectedTab) {
      case 0:
        return "Today";
      case 1:
        return "This Week";
      default:
        return "Today";
    }
  }

  List<MemberWithUserData> _getFilteredMembers(
    List<MemberWithUserData> members,
  ) {
    if (_searchQuery.isEmpty) return members;

    return members.where((member) {
      final name = member.user.name?.toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();

      return name.contains(query);
    }).toList();
  }

  int _getStreamTimeForMember(MemberWithUserData member) {
    switch (_selectedTab) {
      case 0:
        return member.todayStreamTime;
      case 1:
        return member.weeklyStreamTime;
      default:
        return member.todayStreamTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMembers = _getCurrentMembers();
    final filteredMembers = _getFilteredMembers(currentMembers);
    final totalStreamTime = _getTotalStreamTime(currentMembers);

    return Scaffold(
      appBar: AppBar(
        actionsPadding: const EdgeInsets.only(right: 16),
        surfaceTintColor: AppColors.deepBlue,
        backgroundColor: AppColors.deepBlue,
        title: Text(
          'Stream Hours',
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
            ),
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                if (!isSearching) {
                  searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
        ],
        bottom: isSearching
            ? PreferredSize(
                preferredSize: const Size.fromHeight(65),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CustomTextField(
                    textColor: colorScheme(context).surface,
                    backgroundColor: AppColors.deepBlue,
                    borderColor: colorScheme(context).primary,
                    hintText: "Search creators...",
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
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
              )
            : PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: Container(
                  height: 50,
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.transparent,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTimePeriodTab(0, "Today"),
                        _buildTimePeriodTab(1, "Weekly"),
                      ],
                    ),
                  ),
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    GlassContainer(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      border: Border.all(
                        color: colorScheme(context).surface,
                        width: 1.5,
                      ),
                      color: colorScheme(context).surface.withOpacity(0.1),
                      width: double.infinity,
                      borderRadius: 12,
                      blur: 10,
                      child: ListTile(
                        minTileHeight: 40,
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        tileColor: Colors.transparent,
                        leading: Icon(
                          Icons.timer,
                          size: 39,
                          color: AppColors.lightgrey.withOpacity(.7),
                        ),
                        title: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Stream Hours: ",
                                style: textTheme(context).bodySmall?.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme(context).onSurface,
                                ),
                              ),
                              TextSpan(
                                text: formatMinutesToDuration(totalStreamTime),
                                style: textTheme(context).bodySmall?.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme(context).onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        subtitle: Text(
                          "${_getTimePeriodText()}'s total stream time",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: colorScheme(
                              context,
                            ).onSurface.withOpacity(.6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    filteredMembers.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Text(
                              _searchQuery.isEmpty
                                  ? "No stream data available for ${_getTimePeriodText().toLowerCase()}"
                                  : "No members found for '$_searchQuery'",
                              style: textTheme(context).bodyMedium?.copyWith(
                                color: colorScheme(context).surface,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: filteredMembers.length,
                            separatorBuilder: (context, index) {
                              return Divider(
                                color: colorScheme(
                                  context,
                                ).surface.withOpacity(0.4),
                                thickness: 1.5,
                              );
                            },
                            itemBuilder: (context, index) {
                              final member = filteredMembers[index];
                              return _buildMemberListItem(
                                context,
                                member,
                                _getStreamTimeForMember(member),
                              );
                            },
                          ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTimePeriodTab(int index, String title) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        height: 40,
        width: 100,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: isSelected ? colorScheme(context).surface : Colors.transparent,
        ),
        child: Text(
          title,
          style: textTheme(context).bodySmall?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: isSelected
                ? colorScheme(context).onSurface
                : colorScheme(context).surface,
          ),
        ),
      ),
    );
  }

  Widget _buildMemberListItem(
    BuildContext context,
    MemberWithUserData member,
    int streamTime,
  ) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      minTileHeight: 39,
      leading: CachedNetworkImage(
        imageUrl:
            member.user.profilePicture ?? AppNetworkImages.networkEighteen,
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
        member.user.name ?? 'Unknown User',
        style: textTheme(context).bodyMedium?.copyWith(
          color: colorScheme(context).surface,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        member.user.yeahLiveId ?? 'userid_unknown',
        style: textTheme(context).bodyMedium?.copyWith(
          color: colorScheme(context).surface,
          fontSize: 13,
        ),
      ),
      trailing: Text(
        formatMinutesToDuration(streamTime),
        style: textTheme(context).bodyMedium?.copyWith(
          fontSize: 13,
          color: colorScheme(context).surface,
        ),
      ),
    );
  }
}
