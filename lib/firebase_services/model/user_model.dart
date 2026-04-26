import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

// ignore_for_file: public_member_api_docs, sort_constructors_first
class UserModel {
  String? userId;
  String? yeahLiveId;
  String? name;
  String? email;
  String? userToken;
  String? profilePicture;
  String? coverPicture;
  String? dateOfBirth;
  String? gender;
  String? country;
  String? bio;
  String? likesCount;
  String? viewsCount;
  LevelModel? level;
  String? diamonds;
  String? beans;
  bool? isVip;
  bool? isHost;
  bool? isLive;
  bool? isNotificationOn;
  String? agencyId;
  List<String>? interests;
  List<String>? skills;
  List<EducationModel>? education;
  List<CareerModel>? career;
  List<SocialLinkModel>? socialLinks;
  List<String>? preferrences;
  List<String>? followedBy;
  List<String>? following;
  List<String>? friends;
  List<String>? shorts;
  DateTime? lastSeen;
  bool? isOnline;
  UserModel({
    this.userId,
    this.yeahLiveId,
    this.name,
    this.email,
    this.userToken,
    this.profilePicture,
    this.coverPicture,
    this.dateOfBirth,
    this.gender,
    this.country,
    this.bio,
    this.likesCount,
    this.viewsCount,
    this.level,
    this.diamonds,
    this.beans,
    this.isVip,
    this.isHost,
    this.isLive,
    this.isNotificationOn,
    this.agencyId,
    this.interests,
    this.skills,
    this.education,
    this.career,
    this.socialLinks,
    this.preferrences,
    this.followedBy,
    this.following,
    this.friends,
    this.shorts,
    this.lastSeen,
    this.isOnline,
  });

  UserModel copyWith({
    String? userId,
    String? yeahLiveId,
    String? name,
    String? email,
    String? userToken,
    String? profilePicture,
    String? coverPicture,
    String? dateOfBirth,
    String? gender,
    String? country,
    String? bio,
    String? likesCount,
    String? viewsCount,
    LevelModel? level,
    String? diamonds,
    String? beans,
    bool? isVip,
    bool? isHost,
    bool? isLive,
    bool? isNotificationOn,
    String? agencyId,
    List<String>? interests,
    List<String>? skills,
    List<EducationModel>? education,
    List<CareerModel>? career,
    List<SocialLinkModel>? socialLinks,
    List<String>? preferrences,
    List<String>? followedBy,
    List<String>? following,
    List<String>? friends,
    List<String>? shorts,
    DateTime? lastSeen,
    bool? isOnline,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      yeahLiveId: yeahLiveId ?? this.yeahLiveId,
      name: name ?? this.name,
      email: email ?? this.email,
      userToken: userToken ?? this.userToken,
      profilePicture: profilePicture ?? this.profilePicture,
      coverPicture: coverPicture ?? this.coverPicture,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      country: country ?? this.country,
      bio: bio ?? this.bio,
      likesCount: likesCount ?? this.likesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      level: level ?? this.level,
      diamonds: diamonds ?? this.diamonds,
      beans: beans ?? this.beans,
      isVip: isVip ?? this.isVip,
      isHost: isHost ?? this.isHost,
      isLive: isLive ?? this.isLive,
      isNotificationOn: isNotificationOn ?? this.isNotificationOn,
      agencyId: agencyId ?? this.agencyId,
      interests: interests ?? this.interests,
      skills: skills ?? this.skills,
      education: education ?? this.education,
      career: career ?? this.career,
      socialLinks: socialLinks ?? this.socialLinks,
      preferrences: preferrences ?? this.preferrences,
      followedBy: followedBy ?? this.followedBy,
      following: following ?? this.following,
      friends: friends ?? this.friends,
      shorts: shorts ?? this.shorts,
      lastSeen: lastSeen ?? this.lastSeen,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'yeahLiveId': yeahLiveId,
      'name': name,
      'email': email,
      'userToken': userToken,
      'profilePicture': profilePicture,
      'coverPicture': coverPicture,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'country': country,
      'bio': bio,
      'likesCount': likesCount,
      'viewsCount': viewsCount,
      'level': level?.toMap() ?? LevelModel(level: '0', requiredPoints: '0', totalPoints: '0').toMap(),
      'diamonds': diamonds,
      'beans': beans,
      'isVip': isVip,
      'isHost': isHost,
      'isLive': isLive,
      'isNotificationOn': isNotificationOn,
      'agencyId': agencyId,
      'interests': interests,
      'skills': skills,
      'education': education?.map((x) => x.toMap()).toList() ?? [],
      'career': career?.map((x) => x.toMap()).toList() ?? [],
      'socialLinks': socialLinks?.map((x) => x.toMap()).toList() ?? [],
      'preferrences': preferrences,
      'followedBy': followedBy,
      'following': following,
      'friends': friends,
      'shorts': shorts,
      'lastSeen': lastSeen?.millisecondsSinceEpoch,
      'isOnline': isOnline,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] != null ? map['userId'] as String : null,
      yeahLiveId: map['yeahLiveId'] != null
          ? map['yeahLiveId'] as String
          : null,
      name: map['name'] != null ? map['name'] as String : null,
      email: map['email'] != null ? map['email'] as String : null,
      userToken: map['userToken'] != null ? map['userToken'] as String : null,
      profilePicture: map['profilePicture'] != null
          ? map['profilePicture'] as String
          : null,
      coverPicture: map['coverPicture'] != null
          ? map['coverPicture'] as String
          : null,
      dateOfBirth: map['dateOfBirth'] != null
          ? map['dateOfBirth'] as String
          : null,
      gender: map['gender'] != null ? map['gender'] as String : null,
      country: map['country'] != null ? map['country'] as String : null,
      bio: map['bio'] != null ? map['bio'] as String : null,
      likesCount: map['likesCount'] != null
          ? map['likesCount'] as String
          : null,
      viewsCount: map['viewsCount'] != null
          ? map['viewsCount'] as String
          : null,
      level: map['level'] != null
          ? LevelModel.fromMap(Map<String, dynamic>.from(map['level']))
          : null,
      diamonds: map['diamonds'] != null ? map['diamonds'] as String : null,
      beans: map['beans'] != null ? map['beans'] as String : null,
      isVip: map['isVip'] != null ? map['isVip'] as bool : null,
      isHost: map['isHost'] != null ? map['isHost'] as bool : null,
      isLive: map['isLive'] != null ? map['isLive'] as bool : null,
      isNotificationOn: map['isNotificationOn'] != null
          ? map['isNotificationOn'] as bool
          : null,
      agencyId: map['agencyId'] != null ? map['agencyId'] as String : null,
      interests: List<String>.from((map['interests'] ?? [])),
      skills: List<String>.from((map['skills'] ?? [])),
      education: (map['education'] as List?)
          ?.map((e) => EducationModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      career: (map['career'] as List?)
          ?.map((e) => CareerModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      socialLinks: (map['socialLinks'] as List?)
          ?.map((e) => SocialLinkModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      preferrences: List<String>.from(map['preferrences'] ?? []),
      followedBy: List<String>.from((map['followedBy'] ?? [])),
      following: List<String>.from((map['following'] ?? [])),
      friends: List<String>.from((map['friends'] ?? [])),
      shorts: List<String>.from((map['shorts'] ?? [])),
      lastSeen: map['lastSeen'] != null
          ? (map['lastSeen'] is int
                ? DateTime.fromMillisecondsSinceEpoch(map['lastSeen'] as int)
                : (map['lastSeen'] as Timestamp).toDate())
          : null,

      isOnline: map['isOnline'] != null ? map['isOnline'] as bool : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(userId: $userId, yeahLiveId: $yeahLiveId, name: $name, email: $email, userToken: $userToken, profilePicture: $profilePicture, coverPicture: $coverPicture, dateOfBirth: $dateOfBirth, gender: $gender, country: $country, bio: $bio, likesCount: $likesCount, viewsCount: $viewsCount, level: $level, diamonds: $diamonds, beans: $beans, isVip: $isVip, isHost: $isHost, isLive: $isLive, isNotificationOn: $isNotificationOn, agencyId: $agencyId, interests: $interests, skills: $skills, education: $education, career: $career, socialLinks: $socialLinks, preferrences: $preferrences, followedBy: $followedBy, following: $following, friends: $friends, shorts: $shorts, lastSeen: $lastSeen, isOnline: $isOnline)';
  }

  @override
  bool operator ==(covariant UserModel other) {
    if (identical(this, other)) return true;

    return other.userId == userId &&
        other.yeahLiveId == yeahLiveId &&
        other.name == name &&
        other.email == email &&
        other.userToken == userToken &&
        other.profilePicture == profilePicture &&
        other.coverPicture == coverPicture &&
        other.dateOfBirth == dateOfBirth &&
        other.gender == gender &&
        other.country == country &&
        other.bio == bio &&
        other.likesCount == likesCount &&
        other.viewsCount == viewsCount &&
        other.level == level &&
        other.diamonds == diamonds &&
        other.beans == beans &&
        other.isVip == isVip &&
        other.isHost == isHost &&
        other.isLive == isLive &&
        other.isNotificationOn == isNotificationOn &&
        other.agencyId == agencyId &&
        listEquals(other.interests, interests) &&
        listEquals(other.skills, skills) &&
        listEquals(other.education, education) &&
        listEquals(other.career, career) &&
        listEquals(other.socialLinks, socialLinks) &&
        listEquals(other.preferrences, preferrences) &&
        listEquals(other.followedBy, followedBy) &&
        listEquals(other.following, following) &&
        listEquals(other.friends, friends) &&
        listEquals(other.shorts, shorts) &&
        other.lastSeen == lastSeen &&
        other.isOnline == isOnline;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        yeahLiveId.hashCode ^
        name.hashCode ^
        email.hashCode ^
        userToken.hashCode ^
        profilePicture.hashCode ^
        coverPicture.hashCode ^
        dateOfBirth.hashCode ^
        gender.hashCode ^
        country.hashCode ^
        bio.hashCode ^
        likesCount.hashCode ^
        viewsCount.hashCode ^
        level.hashCode ^
        diamonds.hashCode ^
        beans.hashCode ^
        isVip.hashCode ^
        isHost.hashCode ^
        isLive.hashCode ^
        isNotificationOn.hashCode ^
        agencyId.hashCode ^
        agencyId.hashCode ^
        interests.hashCode ^
        skills.hashCode ^
        education.hashCode ^
        career.hashCode ^
        socialLinks.hashCode ^
        preferrences.hashCode ^
        followedBy.hashCode ^
        following.hashCode ^
        friends.hashCode ^
        shorts.hashCode ^
        lastSeen.hashCode ^
        isOnline.hashCode;
  }
}

// ---------------- EDUCATION MODEL ----------------
class EducationModel {
  String schoolName;
  String graduationYear;
  EducationModel({required this.schoolName, required this.graduationYear});

  Map<String, dynamic> toMap() {
    return {'schoolName': schoolName, 'graduationYear': graduationYear};
  }

  factory EducationModel.fromMap(Map<String, dynamic> map) {
    return EducationModel(
      schoolName: map['schoolName'] ?? '',
      graduationYear: map['graduationYear'] ?? '',
    );
  }
}

// ---------------- CAREER MODEL ----------------
class CareerModel {
  String companyName;
  String position;
  String startDate;
  String endDate;

  CareerModel({
    required this.companyName,
    required this.position,
    required this.startDate,
    required this.endDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'companyName': companyName,
      'position': position,
      'startDate': startDate,
      'endDate': endDate,
    };
  }

  factory CareerModel.fromMap(Map<String, dynamic> map) {
    return CareerModel(
      companyName: map['companyName'] ?? '',
      position: map['position'] ?? '',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
    );
  }
}

///Social Links Model
class SocialLinkModel {
  final String name;
  final String url;

  SocialLinkModel({required this.name, required this.url});

  Map<String, dynamic> toMap() => {'name': name, 'url': url};

  factory SocialLinkModel.fromMap(Map<String, dynamic> map) {
    return SocialLinkModel(name: map['name'] ?? '', url: map['url'] ?? '');
  }

  @override
  String toString() => '$name: $url';
}

class LevelModel {
  final String level;
  final String requiredPoints;
  final String totalPoints;

  LevelModel({
    required this.level,
    required this.requiredPoints,
    required this.totalPoints,
  });

  Map<String, dynamic> toMap() {
    return {
      'level': level,
      'requiredPoints': requiredPoints,
      'totalPoints': totalPoints,
    };
  }

  factory LevelModel.fromMap(Map<String, dynamic> map) {
    return LevelModel(
      level: map['level']?.toString() ?? '0',
      requiredPoints: map['requiredPoints']?.toString() ?? '0',
      totalPoints: map['totalPoints']?.toString() ?? '0',
    );
  }
}
