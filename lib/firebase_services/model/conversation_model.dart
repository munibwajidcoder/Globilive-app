// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class ConversationModel {
  String? friendName;
  String? friendId;
  String? friendProfileImage;
  String? lastmessage;
  String? chatId;
  DateTime? time;
  String? userId;
  String? id;
  String? lastmessagetype;
  int unreadCount;
  ConversationModel({
    this.friendName,
    this.friendId,
    this.friendProfileImage,
    this.lastmessage,
    this.chatId,
    this.time,
    this.userId,
    this.id,
    this.lastmessagetype,
    required this.unreadCount,
  });

  ConversationModel copyWith({
    String? friendName,
    String? friendId,
    String? friendProfileImage,
    String? lastmessage,
    String? chatId,
    DateTime? time,
    String? userId,
    String? id,
    String? lastmessagetype,
    int? unreadCount,
  }) {
    return ConversationModel(
      friendName: friendName ?? this.friendName,
      friendId: friendId ?? this.friendId,
      friendProfileImage: friendProfileImage ?? this.friendProfileImage,
      lastmessage: lastmessage ?? this.lastmessage,
      chatId: chatId ?? this.chatId,
      time: time ?? this.time,
      userId: userId ?? this.userId,
      id: id ?? this.id,
      lastmessagetype: lastmessagetype ?? this.lastmessagetype,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'friendName': friendName,
      'friendId': friendId,
      'friendProfileImage': friendProfileImage,
      'lastmessage': lastmessage,
      'chatId': chatId,
      'time': time?.millisecondsSinceEpoch,
      'userId': userId,
      'id': id,
      'lastmessagetype': lastmessagetype,
      'unreadCount': unreadCount,
    };
  }

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    final dynamic timeField = map['time'];
    DateTime? parsedTime;
    if (timeField is Timestamp) {
      parsedTime = timeField.toDate();
    } else if (timeField is int) {
      parsedTime = DateTime.fromMillisecondsSinceEpoch(timeField);
    } else if (timeField is String) {
      try {
        parsedTime = DateTime.parse(timeField);
      } catch (_) {
        parsedTime = null;
      }
    }

    return ConversationModel(
      friendName: map['friendName'] != null
          ? map['friendName'] as String
          : null,
      friendId: map['friendId'] != null ? map['friendId'] as String : null,
      friendProfileImage: map['friendProfileImage'] != null
          ? map['friendProfileImage'] as String
          : null,
      lastmessage: map['lastmessage'] != null
          ? map['lastmessage'] as String
          : null,
      chatId: map['chatId'] != null ? map['chatId'] as String : null,
      time: parsedTime,
      userId: map['userId'] != null ? map['userId'] as String : null,
      id: map['id'] != null ? map['id'] as String : null,
      lastmessagetype: map['lastmessagetype'] != null
          ? map['lastmessagetype'] as String
          : null,
      unreadCount: map['unreadCount'] as int,
    );
  }

  String toJson() => json.encode(toMap());

  factory ConversationModel.fromJson(String source) =>
      ConversationModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ConversationModel(friendName: $friendName, friendId: $friendId, friendProfileImage: $friendProfileImage, lastmessage: $lastmessage, chatId: $chatId, time: $time, userId: $userId, id: $id, lastmessagetype: $lastmessagetype, unreadCount: $unreadCount)';
  }

  @override
  bool operator ==(covariant ConversationModel other) {
    if (identical(this, other)) return true;

    return other.friendName == friendName &&
        other.friendId == friendId &&
        other.friendProfileImage == friendProfileImage &&
        other.lastmessage == lastmessage &&
        other.chatId == chatId &&
        other.time == time &&
        other.userId == userId &&
        other.id == id &&
        other.lastmessagetype == lastmessagetype &&
        other.unreadCount == unreadCount;
  }

  @override
  int get hashCode {
    return friendName.hashCode ^
        friendId.hashCode ^
        friendProfileImage.hashCode ^
        lastmessage.hashCode ^
        chatId.hashCode ^
        time.hashCode ^
        userId.hashCode ^
        id.hashCode ^
        lastmessagetype.hashCode ^
        unreadCount.hashCode;
  }
}
