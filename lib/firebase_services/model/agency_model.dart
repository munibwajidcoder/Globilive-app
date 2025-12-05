// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

class AgencyModel {
  String? agencyId;
  String? agencyName;
  String? agencyDescription;
  String? agencyLogoUrl;
  List<AgencyMemberModel>? agencyMembers;
  DateTime? createdAt;
  String? totalStreamHours;
  String? totalRevenue;
  CreatorModel? creator;
  List<String>? activeStreamers;
  String? joiningKey;
  String? totalCreatorShare;
  AgencyModel({
    this.agencyId,
    this.agencyName,
    this.agencyDescription,
    this.agencyLogoUrl,
    this.agencyMembers,
    this.createdAt,
    this.totalStreamHours,
    this.totalRevenue,
    this.creator,
    this.activeStreamers,
    this.joiningKey,
    this.totalCreatorShare,
  });

  AgencyModel copyWith({
    String? agencyId,
    String? agencyName,
    String? agencyDescription,
    String? agencyLogoUrl,
    List<AgencyMemberModel>? agencyMembers,
    DateTime? createdAt,
    String? totalStreamHours,
    String? totalRevenue,
    CreatorModel? creator,
    List<String>? activeStreamers,
    String? joiningKey,
    String? totalCreatorShare,
  }) {
    return AgencyModel(
      agencyId: agencyId ?? this.agencyId,
      agencyName: agencyName ?? this.agencyName,
      agencyDescription: agencyDescription ?? this.agencyDescription,
      agencyLogoUrl: agencyLogoUrl ?? this.agencyLogoUrl,
      agencyMembers: agencyMembers ?? this.agencyMembers,
      createdAt: createdAt ?? this.createdAt,
      totalStreamHours: totalStreamHours ?? this.totalStreamHours,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      creator: creator ?? this.creator,
      activeStreamers: activeStreamers ?? this.activeStreamers,
      joiningKey: joiningKey ?? this.joiningKey,
      totalCreatorShare: totalCreatorShare ?? this.totalCreatorShare,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'agencyId': agencyId,
      'agencyName': agencyName,
      'agencyDescription': agencyDescription,
      'agencyLogoUrl': agencyLogoUrl,
      'agencyMembers': agencyMembers!.map((x) => x.toMap()).toList(),
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'totalStreamHours': totalStreamHours,
      'totalRevenue': totalRevenue,
      'creator': creator?.toMap(),
      'activeStreamers': activeStreamers,
      'joiningKey': joiningKey,
      'totalCreatorShare': totalCreatorShare,
    };
  }

  factory AgencyModel.fromMap(Map<String, dynamic> map) {
    return AgencyModel(
      agencyId: map['agencyId'] != null ? map['agencyId'] as String : null,
      agencyName: map['agencyName'] != null
          ? map['agencyName'] as String
          : null,
      agencyDescription: map['agencyDescription'] != null
          ? map['agencyDescription'] as String
          : null,
      agencyLogoUrl: map['agencyLogoUrl'] != null
          ? map['agencyLogoUrl'] as String
          : null,
      agencyMembers: map['agencyMembers'] != null
          ? List<AgencyMemberModel>.from(
              (map['agencyMembers'] as List<dynamic>).map<AgencyMemberModel?>(
                (x) => AgencyMemberModel.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      totalStreamHours: map['totalStreamHours'] != null
          ? map['totalStreamHours'] as String
          : null,
      totalRevenue: map['totalRevenue'] != null
          ? map['totalRevenue'] as String
          : null,
      creator: map['creator'] != null
          ? CreatorModel.fromMap(map['creator'] as Map<String, dynamic>)
          : null,
      activeStreamers: List<String>.from(map['activeStreamers'] ?? []),
      joiningKey: map['joiningKey'] != null
          ? map['joiningKey'] as String
          : null,
      totalCreatorShare: map['totalCreatorShare'] != null
          ? map['totalCreatorShare'] as String 
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory AgencyModel.fromJson(String source) =>
      AgencyModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'AgencyModel(agencyId: $agencyId, agencyName: $agencyName, agencyDescription: $agencyDescription, agencyLogoUrl: $agencyLogoUrl, agencyMembers: $agencyMembers, createdAt: $createdAt, totalStreamHours: $totalStreamHours, totalRevenue: $totalRevenue, creator: $creator, activeStreamers: $activeStreamers, joiningKey: $joiningKey, totalCreatorShare: $totalCreatorShare)';
  }

  @override
  bool operator ==(covariant AgencyModel other) {
    if (identical(this, other)) return true;

    return other.agencyId == agencyId &&
        other.agencyName == agencyName &&
        other.agencyDescription == agencyDescription &&
        other.agencyLogoUrl == agencyLogoUrl &&
        listEquals(other.agencyMembers, agencyMembers) &&
        other.createdAt == createdAt &&
        other.totalStreamHours == totalStreamHours &&
        other.totalRevenue == totalRevenue &&
        other.creator == creator &&
        listEquals(other.activeStreamers, activeStreamers) &&
        other.joiningKey == joiningKey &&
        other.totalCreatorShare == totalCreatorShare;

  }

  @override
  int get hashCode {
    return agencyId.hashCode ^
        agencyName.hashCode ^
        agencyDescription.hashCode ^
        agencyLogoUrl.hashCode ^
        agencyMembers.hashCode ^
        createdAt.hashCode ^
        totalStreamHours.hashCode ^
        totalRevenue.hashCode ^
        creator.hashCode ^
        activeStreamers.hashCode ^
        joiningKey.hashCode ^
        totalCreatorShare.hashCode;
  }
}

class CreatorModel {
  String? creatorId;
  String? creatorName;
  String? creatorProfileUrl;
  String? creatorShare;
  CreatorModel({
    this.creatorId,
    this.creatorName,
    this.creatorProfileUrl,
    this.creatorShare,
  });
  Map<String, dynamic> toMap() {
    return {
      'creatorId': creatorId,
      'creatorName': creatorName,
      'creatorProfileUrl': creatorProfileUrl,
      'creatorShare': creatorShare,
    };
  }

  factory CreatorModel.fromMap(Map<String, dynamic> map) {
    return CreatorModel(
      creatorId: map['creatorId'] ?? '',
      creatorName: map['creatorName'] ?? '',
      creatorProfileUrl: map['creatorProfileUrl'] ?? '',
      creatorShare: map['creatorShare'] ?? '',
    );
  }
}

class AgencyMemberModel {
  String? memberId;
  List<MemberStreamStats>? streams;
  bool? isActiveStreamer;
  AgencyMemberModel({this.memberId, this.streams, this.isActiveStreamer});

  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'streams': streams?.map((e) => e.toMap()).toList(),
      'isActiveStreamer': isActiveStreamer,
    };
  }

  factory AgencyMemberModel.fromMap(Map<String, dynamic> map) {
    return AgencyMemberModel(
      memberId: map['memberId'] ?? '',
      streams: (map['streams'] as List<dynamic>?)
          ?.map((e) => MemberStreamStats.fromMap(e))
          .toList(),
      isActiveStreamer: map['isActiveStreamer'] ?? false,
    );
  }
}

class MemberStreamStats {
  String? streamId;
  DateTime? streamDate;
  String? streamDuration;
  String? revenueEarned;

  MemberStreamStats({
    this.streamId,
    this.streamDate,
    this.streamDuration,
    this.revenueEarned,
  });
  Map<String, dynamic> toMap() {
    return {
      'streamId': streamId,
      'streamDate': streamDate?.toIso8601String(),
      'streamDuration': streamDuration,
      'revenueEarned': revenueEarned,
    };
  }

  factory MemberStreamStats.fromMap(Map<String, dynamic> map) {
    return MemberStreamStats(
      streamId: map['streamId'] ?? '',
      streamDate: map['streamDate'] != null
          ? DateTime.parse(map['streamDate'])
          : null,
      streamDuration: map['streamDuration'] ?? '',
      revenueEarned: map['revenueEarned'] ?? '',
    );
  }
}
