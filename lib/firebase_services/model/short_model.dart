// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';
import 'package:flutter/foundation.dart';

class ShortModel {
  String shortId;
  String uploaderId;
  String uploaderUsername;
  String uploaderProfileUrl;
  String mediaUrl;
  String thumbnailUrl;
  bool isVideo;
  String description;
  int viewCount;
  List<CommentModel>? comments;
  List<String> likedByUserIds;
  List<String> sharedByUserIds;
  List<String> savedByUserIds;
  List<String> hashtags;
  DateTime? createdAt;
  String musicId;
  ShortModel({
    required this.shortId,
    required this.uploaderId,
    required this.uploaderUsername,
    required this.uploaderProfileUrl,
    required this.mediaUrl,
    required this.thumbnailUrl,
    required this.isVideo,
    required this.description,
    required this.viewCount,
    this.comments,
    required this.likedByUserIds,
    required this.sharedByUserIds,
    required this.savedByUserIds,
    required this.hashtags,
    this.createdAt,
    required this.musicId,
  });

  ShortModel copyWith({
    String? shortId,
    String? uploaderId,
    String? uploaderUsername,
    String? uploaderProfileUrl,
    String? mediaUrl,
    String? thumbnailUrl,
    bool? isVideo,
    String? description,
    int? viewCount,
    List<CommentModel>? comments,
    List<String>? likedByUserIds,
    List<String>? sharedByUserIds,
    List<String>? savedByUserIds,
    List<String>? hashtags,
    DateTime? createdAt,
    String? musicId,
  }) {
    return ShortModel(
      shortId: shortId ?? this.shortId,
      uploaderId: uploaderId ?? this.uploaderId,
      uploaderUsername: uploaderUsername ?? this.uploaderUsername,
      uploaderProfileUrl: uploaderProfileUrl ?? this.uploaderProfileUrl,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      isVideo: isVideo ?? this.isVideo,
      description: description ?? this.description,
      viewCount: viewCount ?? this.viewCount,
      comments: comments ?? this.comments,
      likedByUserIds: likedByUserIds ?? this.likedByUserIds,
      sharedByUserIds: sharedByUserIds ?? this.sharedByUserIds,
      savedByUserIds: savedByUserIds ?? this.savedByUserIds,
      hashtags: hashtags ?? this.hashtags,
      createdAt: createdAt ?? this.createdAt,
      musicId: musicId ?? this.musicId,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'shortId': shortId,
      'uploaderId': uploaderId,
      'uploaderUsername': uploaderUsername,
      'uploaderProfileUrl': uploaderProfileUrl,
      'mediaUrl': mediaUrl,
      'thumbnailUrl': thumbnailUrl,
      'isVideo': isVideo,
      'description': description,
      'viewCount': viewCount,
      'comments': comments!.map((x) => x.toMap()).toList(),
      'likedByUserIds': likedByUserIds,
      'sharedByUserIds': sharedByUserIds,
      'savedByUserIds': savedByUserIds,
      'hashtags': hashtags,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'musicId': musicId,
    };
  }

  factory ShortModel.fromMap(Map<String, dynamic> map) {
    return ShortModel(
      shortId: map['shortId'] as String,
      uploaderId: map['uploaderId'] as String,
      uploaderUsername: map['uploaderUsername'] as String,
      uploaderProfileUrl: map['uploaderProfileUrl'] as String,
      mediaUrl: map['mediaUrl'] as String,
      thumbnailUrl: map['thumbnailUrl'] as String,
      isVideo: map['isVideo'] as bool,
      description: map['description'] as String,
      viewCount: map['viewCount'] as int,
      comments: (map['comments'] as List?)
          ?.map((e) => CommentModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      likedByUserIds: List<String>.from(map['likedByUserIds'] ?? []),
      savedByUserIds: List<String>.from(map['savedByUserIds'] ?? []),
      sharedByUserIds: List<String>.from(map['sharedByUserIds'] ?? []),
      hashtags: List<String>.from((map['hashtags'] ?? [])),
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      musicId: map['musicId'] as String? ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory ShortModel.fromJson(String source) =>
      ShortModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ShortModel(shortId: $shortId, uploaderId: $uploaderId, uploaderUsername: $uploaderUsername, uploaderProfileUrl: $uploaderProfileUrl, mediaUrl: $mediaUrl, thumbnailUrl: $thumbnailUrl, isVideo: $isVideo, description: $description, viewCount: $viewCount, comments: $comments, likedByUserIds: $likedByUserIds, sharedByUserIds: $sharedByUserIds, savedByUserIds: $savedByUserIds, hashtags: $hashtags, createdAt: $createdAt, musicId: $musicId)';
  }

  @override
  bool operator ==(covariant ShortModel other) {
    if (identical(this, other)) return true;

    return other.shortId == shortId &&
        other.uploaderId == uploaderId &&
        other.uploaderUsername == uploaderUsername &&
        other.uploaderProfileUrl == uploaderProfileUrl &&
        other.mediaUrl == mediaUrl &&
        other.thumbnailUrl == thumbnailUrl &&
        other.isVideo == isVideo &&
        other.description == description &&
        other.viewCount == viewCount &&
        listEquals(other.comments, comments) &&
        listEquals(other.likedByUserIds, likedByUserIds) &&
        listEquals(other.sharedByUserIds, sharedByUserIds) &&
        listEquals(other.savedByUserIds, savedByUserIds) &&
        listEquals(other.hashtags, hashtags) &&
        other.createdAt == createdAt &&
        other.musicId == musicId;
  }

  @override
  int get hashCode {
    return shortId.hashCode ^
        uploaderId.hashCode ^
        uploaderUsername.hashCode ^
        uploaderProfileUrl.hashCode ^
        mediaUrl.hashCode ^
        thumbnailUrl.hashCode ^
        isVideo.hashCode ^
        description.hashCode ^
        viewCount.hashCode ^
        comments.hashCode ^
        likedByUserIds.hashCode ^
        sharedByUserIds.hashCode ^
        savedByUserIds.hashCode ^
        hashtags.hashCode ^
        createdAt.hashCode ^
        musicId.hashCode;
  }
}

class CommentModel {
  String commentId;
  String userId;
  String username;
  String userProfile;
  String text;
  DateTime? createdAt;
  int likesCount;
  List<ReplyModel>? replies;
  CommentModel({
    required this.commentId,
    required this.userId,
    required this.username,
    required this.userProfile,
    required this.text,
    this.createdAt,
    required this.likesCount,
    this.replies,
  });
  Map<String, dynamic> toMap() {
    return {
      'commentId': commentId,
      'userId': userId,
      'username': username,
      'userProfile': userProfile,
      'text': text,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'likesCount': likesCount,
      'replies': replies?.map((x) => x.toMap()).toList(),
    };
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      commentId: map['commentId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userProfile: map['userProfile'] ?? '',
      text: map['text'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      likesCount: map['likesCount'] ?? 0,
      replies: (map['replies'] as List?)
          ?.map((e) => ReplyModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class ReplyModel {
  String replyId;
  String userId;
  String username;
  String userProfile;
  String text;
  DateTime? createdAt;
  int likesCount;
  ReplyModel({
    required this.replyId,
    required this.userId,
    required this.username,
    required this.userProfile,
    required this.text,
    this.createdAt,
    required this.likesCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'replyId': replyId,
      'userId': userId,
      'username': username,
      'userProfile': userProfile,
      'text': text,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'likesCount': likesCount,
    };
  }

  factory ReplyModel.fromMap(Map<String, dynamic> map) {
    return ReplyModel(
      replyId: map['replyId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userProfile: map['userProfile'] ?? '',
      text: map['text'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      likesCount: map['likesCount'] ?? 0,
    );
  }
}
