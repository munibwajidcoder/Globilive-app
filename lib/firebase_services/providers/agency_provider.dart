import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/model/memberwithuserdata_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';

class AgencyProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // State variables
  bool _isLoading = false;
  List<MemberWithUserData> _allMembers = [];
  List<MemberWithUserData> _dailyMembers = [];
  List<MemberWithUserData> _weeklyMembers = [];
  List<MemberWithUserData> _monthlyMembers = [];
  Set<String> _liveMemberIds = {};
  UserModel? _currentUser;

  // Getters
  bool get isLoading => _isLoading;
  List<MemberWithUserData> get allMembers => _allMembers;
  List<MemberWithUserData> get dailyMembers => _dailyMembers;
  List<MemberWithUserData> get weeklyMembers => _weeklyMembers;
  List<MemberWithUserData> get monthlyMembers => _monthlyMembers;
  Set<String> get liveMemberIds => _liveMemberIds;
  UserModel? get currentUser => _currentUser;

  // Parse duration string to minutes
  int parseDurationToMinutes(String duration) {
    try {
      if (duration.isEmpty) return 0;

      final hoursMatch = RegExp(r'(\d+)h').firstMatch(duration);
      final minsMatch = RegExp(r'(\d+)m').firstMatch(duration);

      final hours = hoursMatch != null ? int.parse(hoursMatch.group(1)!) : 0;
      final mins = minsMatch != null ? int.parse(minsMatch.group(1)!) : 0;

      return (hours * 60) + mins;
    } catch (e) {
      return 0;
    }
  }

  // Format minutes to duration string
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

  // Parse duration for agency metrics (returns hours as double)
  double parseDuration(String duration) {
    final hoursMatch = RegExp(r'(\d+)h').firstMatch(duration);
    final minsMatch = RegExp(r'(\d+)m').firstMatch(duration);

    final hours = hoursMatch != null ? int.parse(hoursMatch.group(1)!) : 0;
    final mins = minsMatch != null ? int.parse(minsMatch.group(1)!) : 0;

    return hours + (mins / 60.0);
  }

  // Get user agency stream
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserAgencyStream() {
    final userId = _auth.currentUser!.uid;

    return _firestore
        .collection('globiliveUsers')
        .doc(userId)
        .snapshots()
        .asyncMap((userSnapshot) async {
          if (!userSnapshot.exists) {
            throw Exception('User not found');
          }
          final agencyId = userSnapshot.data()?['agencyId'];
          if (agencyId == null || agencyId.isEmpty) {
            throw Exception('User has not joined any agency');
          }

          final agencyDoc = await _firestore
              .collection('globiliveAgencies')
              .doc(agencyId)
              .get();
          return agencyDoc;
        });
  }

  // Update agency metrics
  Future<void> updateAgencyMetrics(String agencyId) async {
    final agencyDocRef = _firestore
        .collection('globiliveAgencies')
        .doc(agencyId);
    final agencySnapshot = await agencyDocRef.get();

    if (!agencySnapshot.exists) return;

    final agencyData = agencySnapshot.data()!;
    final membersData = agencyData['agencyMembers'] as List<dynamic>?;

    if (membersData == null || membersData.isEmpty) return;

    double totalHours = 0;
    final activeMemberIds = <String>[];
    for (var memberMap in membersData) {
      final member = AgencyMemberModel.fromMap(memberMap);
      // Count active streamers
      if (member.isActiveStreamer == true && member.memberId != null) {
        activeMemberIds.add(member.memberId!);
      }
      // Sum stream hours
      if (member.streams != null) {
        for (var stream in member.streams!) {
          if (stream.streamDuration != null &&
              stream.streamDuration!.isNotEmpty) {
            totalHours += parseDuration(stream.streamDuration!);
          }
        }
      }
    }

    await agencyDocRef.update({
      'totalStreamHours': totalHours.toStringAsFixed(1),
      'activeStreamers': activeMemberIds,
    });

    if (kDebugMode) {
      print(
        'Agency metrics updated: $totalHours hours, ${activeMemberIds.length} active streamers',
      );
    }
  }

  // Load current user and agency members
  Future<void> loadCurrentUserAndAgencyMembers() async {
    _setLoading(true);
    try {
      final userId = _auth.currentUser!.uid;

      // Get current user
      final userDoc = await _firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        _currentUser = UserModel.fromMap(userDoc.data()!);
      }

      // Get user's agency ID
      final agencyId = userDoc.data()?['agencyId'];
      if (agencyId == null || agencyId.isEmpty) {
        _setLoading(false);
        return;
      }

      await _loadAgencyMembers(agencyId);

      // Setup live streamers listener
      _setupLiveStreamersListener(agencyId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading current user and agency members: $e');
      }
      _setLoading(false);
    }
  }

  // Load agency members with ranking data
  Future<void> loadAgencyMembersWithRanking() async {
    _setLoading(true);
    try {
      final userId = _auth.currentUser!.uid;
      final userDoc = await _firestore
          .collection('globiliveUsers')
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        _setLoading(false);
        return;
      }

      final agencyId = userDoc.data()?['agencyId'];
      if (agencyId == null || agencyId.isEmpty) {
        _setLoading(false);
        return;
      }

      await _loadAgencyMembersWithTimeData(agencyId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading agency members with ranking: $e');
      }
      _setLoading(false);
    }
  }

  // Load agency members for stream hours
  Future<void> loadAgencyMembersForStreamHours(String agencyId) async {
    _setLoading(true);
    try {
      await _loadAgencyMembersWithTimeData(agencyId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading agency members for stream hours: $e');
      }
      _setLoading(false);
    }
  }

  // Private method to load agency members with time data
  Future<void> _loadAgencyMembersWithTimeData(String agencyId) async {
    final agencyDoc = await _firestore
        .collection('globiliveAgencies')
        .doc(agencyId)
        .get();

    if (!agencyDoc.exists) {
      _setLoading(false);
      return;
    }

    final agencyData = agencyDoc.data()!;
    final agencyModel = AgencyModel.fromMap(agencyData);
    final membersData = agencyModel.agencyMembers ?? [];

    final List<MemberWithUserData> dailyMembers = [];
    final List<MemberWithUserData> weeklyMembers = [];
    final List<MemberWithUserData> monthlyMembers = [];

    for (var agencyMember in membersData) {
      if (agencyMember.memberId != null && agencyMember.memberId!.isNotEmpty) {
        final userDoc = await _firestore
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
            // For stream hours screen
          );

          dailyMembers.add(memberWithData);
          weeklyMembers.add(memberWithData);
          monthlyMembers.add(memberWithData);
        }
      }
    }

    // Sort by respective time periods
    dailyMembers.sort((a, b) => b.dailyStreamTime.compareTo(a.dailyStreamTime));
    weeklyMembers.sort(
      (a, b) => b.weeklyStreamTime.compareTo(a.weeklyStreamTime),
    );
    monthlyMembers.sort(
      (a, b) => b.monthlyStreamTime.compareTo(a.monthlyStreamTime),
    );

    _dailyMembers = dailyMembers;
    _weeklyMembers = weeklyMembers;
    _monthlyMembers = monthlyMembers;
    _setLoading(false);
  }

  Future<void> _loadAgencyMembers(String agencyId) async {
    final agencyDoc = await _firestore
        .collection('globiliveAgencies')
        .doc(agencyId)
        .get();

    if (!agencyDoc.exists) {
      _setLoading(false);
      return;
    }

    final agencyData = agencyDoc.data()!;
    final agencyModel = AgencyModel.fromMap(agencyData);
    final membersData = agencyModel.agencyMembers ?? [];

    final List<MemberWithUserData> allMembers = [];

    for (var agencyMember in membersData) {
      if (agencyMember.memberId != null && agencyMember.memberId!.isNotEmpty) {
        final userDoc = await _firestore
            .collection('globiliveUsers')
            .doc(agencyMember.memberId!)
            .get();

        if (userDoc.exists) {
          final userData = UserModel.fromMap(userDoc.data()!);

          final memberWithData = MemberWithUserData(
            user: userData,
            agencyMember: agencyMember,
          );

          allMembers.add(memberWithData);
        }
      }
    }

    // Sort by name alphabetically
    allMembers.sort((a, b) => (a.user.name)!.compareTo(b.user.name!));

    _allMembers = allMembers;
    _setLoading(false);
  }

  // Setup live streamers listener
  void _setupLiveStreamersListener(String agencyId) {
    _firestore.collection('globiliveAgencies').doc(agencyId).snapshots().listen(
      (agencySnapshot) {
        if (agencySnapshot.exists) {
          final agencyData = agencySnapshot.data()!;
          final activeStreamers = List<String>.from(
            agencyData['activeStreamers'] ?? [],
          );

          _liveMemberIds = Set<String>.from(activeStreamers);
          notifyListeners();
        }
      },
    );
  }

  // Calculate daily stream time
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

  // Calculate weekly stream time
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

  // Calculate monthly stream time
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

  // Check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Filter members by search query
  List<MemberWithUserData> filterMembersBySearch(
    List<MemberWithUserData> members,
    String query,
  ) {
    if (query.isEmpty) return members;

    return members.where((member) {
      final name = member.user.name!.toLowerCase();
      final yeahLiveId = member.user.yeahLiveId?.toLowerCase() ?? '';
      final searchQuery = query.toLowerCase();

      return name.contains(searchQuery) || yeahLiveId.contains(searchQuery);
    }).toList();
  }

  // Get total stream time for a list of members
  int getTotalStreamTime(List<MemberWithUserData> members, int timePeriod) {
    switch (timePeriod) {
      case 0: // Daily/Today
        return members.fold(
          0,
          (total, member) => total + member.dailyStreamTime,
        );
      case 1: // Weekly
        return members.fold(
          0,
          (total, member) => total + member.weeklyStreamTime,
        );
      case 2: // Monthly
        return members.fold(
          0,
          (total, member) => total + member.monthlyStreamTime,
        );
      default:
        return 0;
    }
  }

  // Clear all data (useful for logout)
  void clearData() {
    _allMembers = [];
    _dailyMembers = [];
    _weeklyMembers = [];
    _monthlyMembers = [];
    _liveMemberIds = {};
    _currentUser = null;
    _isLoading = false;
    notifyListeners();
  }
}
