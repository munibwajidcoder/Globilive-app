import 'dart:convert';

import 'package:flutter/foundation.dart';

// ignore_for_file: public_member_api_docs, sort_constructors_first

class ShortModel {
  final String? shortId;
  final String? userId;
  final String? username;
  final String? userProfile;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String? description;
  final String? viewCount;
  final String? savedCount;
  final String? shareCount;
  final List<String>? likedBy;
  final List<CommentModel>? comments;
  final String? musicName;
  final DateTime? createdAt;
  final bool? isFollowing;
  ShortModel({
    this.shortId,
    this.userId,
    this.username,
    this.userProfile,
    this.videoUrl,
    this.thumbnailUrl,
    this.description,
    this.viewCount,
    this.savedCount,
    this.shareCount,
    this.likedBy,
    this.comments,
    this.musicName,
    this.createdAt,
    this.isFollowing,
  });

  ShortModel copyWith({
    String? shortId,
    String? userId,
    String? username,
    String? userProfile,
    String? videoUrl,
    String? thumbnailUrl,
    String? description,
    String? viewCount,
    String? savedCount,
    String? shareCount,
    List<String>? likedBy,
    List<CommentModel>? comments,
    String? musicName,
    DateTime? createdAt,
    bool? isFollowing,
  }) {
    return ShortModel(
      shortId: shortId ?? this.shortId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userProfile: userProfile ?? this.userProfile,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      description: description ?? this.description,
      viewCount: viewCount ?? this.viewCount,
      savedCount: savedCount ?? this.savedCount,
      shareCount: shareCount ?? this.shareCount,
      likedBy: likedBy ?? this.likedBy,
      comments: comments ?? this.comments,
      musicName: musicName ?? this.musicName,
      createdAt: createdAt ?? this.createdAt,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'shortId': shortId,
      'userId': userId,
      'username': username,
      'userProfile': userProfile,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'description': description,
      'viewCount': viewCount,
      'savedCount': savedCount,
      'shareCount': shareCount,
      'likedBy': likedBy,
      'comments': comments!.map((x) => x.toMap()).toList(),
      'musicName': musicName,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'isFollowing': isFollowing,
    };
  }

  factory ShortModel.fromMap(Map<String, dynamic> map) {
    return ShortModel(
      shortId: map['shortId'] != null ? map['shortId'] as String : null,
      userId: map['userId'] != null ? map['userId'] as String : null,
      username: map['username'] != null ? map['username'] as String : null,
      userProfile: map['userProfile'] != null
          ? map['userProfile'] as String
          : null,
      videoUrl: map['videoUrl'] != null ? map['videoUrl'] as String : null,
      thumbnailUrl: map['thumbnailUrl'] != null
          ? map['thumbnailUrl'] as String
          : null,
      description: map['description'] != null
          ? map['description'] as String
          : null,
      viewCount: map['viewCount'] != null ? map['viewCount'] as String : null,
      savedCount: map['savedCount'] != null
          ? map['savedCount'] as String
          : null,
      shareCount: map['shareCount'] != null
          ? map['shareCount'] as String
          : null,
      likedBy: map['likedBy'] != null
          ? List<String>.from((map['likedBy'] as List<String>))
          : null,
      comments: map['comments'] != null
          ? List<CommentModel>.from(
              (map['comments'] as List<int>).map<CommentModel?>(
                (x) => CommentModel.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      musicName: map['musicName'] != null ? map['musicName'] as String : null,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      isFollowing: map['isFollowing'] != null
          ? map['isFollowing'] as bool
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory ShortModel.fromJson(String source) =>
      ShortModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ShortModel(shortId: $shortId, userId: $userId, username: $username, userProfile: $userProfile, videoUrl: $videoUrl, thumbnailUrl: $thumbnailUrl, description: $description, viewCount: $viewCount, savedCount: $savedCount, shareCount: $shareCount, likedBy: $likedBy, comments: $comments, musicName: $musicName, createdAt: $createdAt, isFollowing: $isFollowing)';
  }

  @override
  bool operator ==(covariant ShortModel other) {
    if (identical(this, other)) return true;

    return other.shortId == shortId &&
        other.userId == userId &&
        other.username == username &&
        other.userProfile == userProfile &&
        other.videoUrl == videoUrl &&
        other.thumbnailUrl == thumbnailUrl &&
        other.description == description &&
        other.viewCount == viewCount &&
        other.savedCount == savedCount &&
        other.shareCount == shareCount &&
        listEquals(other.likedBy, likedBy) &&
        listEquals(other.comments, comments) &&
        other.musicName == musicName &&
        other.createdAt == createdAt &&
        other.isFollowing == isFollowing;
  }

  @override
  int get hashCode {
    return shortId.hashCode ^
        userId.hashCode ^
        username.hashCode ^
        userProfile.hashCode ^
        videoUrl.hashCode ^
        thumbnailUrl.hashCode ^
        description.hashCode ^
        viewCount.hashCode ^
        savedCount.hashCode ^
        shareCount.hashCode ^
        likedBy.hashCode ^
        comments.hashCode ^
        musicName.hashCode ^
        createdAt.hashCode ^
        isFollowing.hashCode;
  }
}

class CommentModel {
  final String? commentId;
  final String? shortId;
  final String? userId;
  final String? username;
  final String? userProfile;
  final String? text;
  final DateTime? createdAt;
  final List<String>? likedBy;
  final List<ReplyModel>? replies;
  CommentModel({
    this.commentId,
    this.shortId,
    this.userId,
    this.username,
    this.userProfile,
    this.text,
    this.createdAt,
    this.likedBy,
    this.replies,
  });
  Map<String, dynamic> toMap() {
    return {
      'commentId': commentId,
      'shortId': shortId,
      'userId': userId,
      'username': username,
      'userProfile': userProfile,
      'text': text,
      'createdAt': createdAt,
      'likedBy': likedBy,
      'replies': replies,
    };
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      commentId: map['commentId'] ?? '',
      shortId: map['shortId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userProfile: map['userProfile'] ?? '',
      text: map['text'] ?? '',
      createdAt: map['createdAt'] ?? '',
      likedBy: List<String>.from(map['likedBy'] ?? []),
      replies: List<ReplyModel>.from(
        map['replies']?.map((x) => ReplyModel.fromMap(x)) ?? [],
      ),
    );
  }
}

class ReplyModel {
  final String? replyId;
  final String? commentId;
  final String? shortId;
  final String? userId;
  final String? username;
  final String? userProfile;
  final String? text;
  final DateTime? createdAt;
  final String? likeCount;
  final List<String>? likedBy;
  ReplyModel({
    this.replyId,
    this.commentId,
    this.shortId,
    this.userId,
    this.username,
    this.userProfile,
    this.text,
    this.createdAt,
    this.likeCount,
    this.likedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'replyId': replyId,
      'commentId': commentId,
      'shortId': shortId,
      'userId': userId,
      'username': username,
      'userProfile': userProfile,
      'text': text,
      'createdAt': createdAt,
      'likeCount': likeCount,
      'likedBy': likedBy,
    };
  }

  factory ReplyModel.fromMap(Map<String, dynamic> map) {
    return ReplyModel(
      replyId: map['replyId'] ?? '',
      commentId: map['commentId'] ?? '',
      shortId: map['shortId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userProfile: map['userProfile'] ?? '',
      text: map['text'] ?? '',
      createdAt: map['createdAt'] ?? '',
      likeCount: map['likeCount'] ?? '',
      likedBy: List<String>.from(map['likedBy'] ?? []),
    );
  }
}
