import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';

class MemberWithUserData {
  final UserModel user;
  final AgencyMemberModel agencyMember;
  final int dailyStreamTime;
  final int weeklyStreamTime;
  final int monthlyStreamTime;
  final int todayStreamTime;

  MemberWithUserData({
    required this.user,
    required this.agencyMember,
    this.dailyStreamTime = 0,
    this.weeklyStreamTime = 0,
    this.monthlyStreamTime = 0,
    this.todayStreamTime = 0,
  });
}
