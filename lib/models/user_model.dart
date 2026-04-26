// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class UserModel {
  String? userId;
  String? email;
  String? name;
  String? profilePic;
  String? coverPic;
  String? dateofBirth;
  String? country;
  String? gender;
  String? bio;
  int? followers;
  int? following;
  int? friends;
  int? likes;
  int? views;
  int? beans;
  int? diamonds;
  bool? vipStatus;
  int? level;
  List<String>? interests;
  Timestamp? createdAt;
  UserModel({
    this.userId,
    this.email,
    this.name,
    this.profilePic,
    this.coverPic,
    this.dateofBirth,
    this.country,
    this.gender,
    this.bio,
    this.followers,
    this.following,
    this.friends,
    this.likes,
    this.views,
    this.beans,
    this.diamonds,
    this.vipStatus,
    this.level,
    this.interests,
    this.createdAt,
  });

  UserModel copyWith({
    String? userId,
    String? email,
    String? name,
    String? profilePic,
    String? coverPic,
    String? dateofBirth,
    String? country,
    String? gender,
    String? bio,
    int? followers,
    int? following,
    int? friends,
    int? likes,
    int? views,
    int? beans,
    int? diamonds,
    bool? vipStatus,
    int? level,
    List<String>? interests,
    Timestamp? createdAt,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePic: profilePic ?? this.profilePic,
      coverPic: coverPic ?? this.coverPic,
      dateofBirth: dateofBirth ?? this.dateofBirth,
      country: country ?? this.country,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      friends: friends ?? this.friends,
      likes: likes ?? this.likes,
      views: views ?? this.views,
      beans: beans ?? this.beans,
      diamonds: diamonds ?? this.diamonds,
      vipStatus: vipStatus ?? this.vipStatus,
      level: level ?? this.level,
      interests: interests ?? this.interests,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'email': email,
      'name': name,
      'profilePic': profilePic,
      'coverPic': coverPic,
      'dateofBirth': dateofBirth,
      'country': country,
      'gender': gender,
      'bio': bio,
      'followers': followers,
      'following': following,
      'friends': friends,
      'likes': likes,
      'views': views,
      'beans': beans,
      'diamonds': diamonds,
      'vipStatus': vipStatus,
      'level': level,
      'interests': interests,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] != null ? map['userId'] as String : null,
      email: map['email'] != null ? map['email'] as String : null,
      name: map['name'] != null ? map['name'] as String : null,
      profilePic: map['profilePic'] != null
          ? map['profilePic'] as String
          : null,
      coverPic: map['coverPic'] != null ? map['coverPic'] as String : null,
      dateofBirth: map['dateofBirth'] != null
          ? map['dateofBirth'] as String
          : null,
      country: map['country'] != null ? map['country'] as String : null,
      gender: map['gender'] != null ? map['gender'] as String : null,
      bio: map['bio'] != null ? map['bio'] as String : null,
      followers: map['followers'] != null ? map['followers'] as int : null,
      following: map['following'] != null ? map['following'] as int : null,
      friends: map['friends'] != null ? map['friends'] as int : null,
      likes: map['likes'] != null ? map['likes'] as int : null,
      views: map['views'] != null ? map['views'] as int : null,
      beans: map['beans'] != null ? map['beans'] as int : null,
      diamonds: map['diamonds'] != null ? map['diamonds'] as int : null,
      vipStatus: map['vipStatus'] != null ? map['vipStatus'] as bool : null,
      level: map['level'] != null ? map['level'] as int : null,
      interests: map['interests'] != null
          ? List<String>.from(map['interests'] as List)
          : null,
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt']
          : Timestamp.fromMillisecondsSinceEpoch(map['createdAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(userId: $userId, email: $email, name: $name, profilePic: $profilePic, coverPic: $coverPic, dateofBirth: $dateofBirth, country: $country, gender: $gender, bio: $bio, followers: $followers, following: $following, friends: $friends, likes: $likes, views: $views, beans: $beans, diamonds: $diamonds, vipStatus: $vipStatus, level: $level, interests: $interests, createdAt: $createdAt)';
  }

  @override
  bool operator ==(covariant UserModel other) {
    if (identical(this, other)) return true;

    return other.userId == userId &&
        other.email == email &&
        other.name == name &&
        other.profilePic == profilePic &&
        other.coverPic == coverPic &&
        other.dateofBirth == dateofBirth &&
        other.country == country &&
        other.gender == gender &&
        other.bio == bio &&
        other.followers == followers &&
        other.following == following &&
        other.friends == friends &&
        other.likes == likes &&
        other.views == views &&
        other.beans == beans &&
        other.diamonds == diamonds &&
        other.vipStatus == vipStatus &&
        other.level == level &&
        listEquals(other.interests, interests) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        email.hashCode ^
        name.hashCode ^
        profilePic.hashCode ^
        coverPic.hashCode ^
        dateofBirth.hashCode ^
        country.hashCode ^
        gender.hashCode ^
        bio.hashCode ^
        followers.hashCode ^
        following.hashCode ^
        friends.hashCode ^
        likes.hashCode ^
        views.hashCode ^
        beans.hashCode ^
        diamonds.hashCode ^
        vipStatus.hashCode ^
        level.hashCode ^
        interests.hashCode ^
        createdAt.hashCode;
  }
}
