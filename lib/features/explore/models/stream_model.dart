class StreamModel {
  final String id;
  final String title;
  final String hostName;
  final String hostId;
  final String thumbnailUrl;
  final int viewers;
  final int likes;
  final StreamType type;
  final String? pkChannelId; // ID of the channel to join if in PK
  final String? opponentName;
  final String? opponentImage;
  final String? opponentId;

  StreamModel({
    required this.id,
    required this.title,
    required this.hostName,
    required this.hostId,
    required this.thumbnailUrl,
    required this.viewers,
    this.likes = 0,
    required this.type,
    this.pkChannelId,
    this.opponentName,
    this.opponentImage,
    this.opponentId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'hostName': hostName,
      'hostId': hostId,
      'thumbnailUrl': thumbnailUrl,
      'viewers': viewers,
      'likes': likes,
      'type': type.name,
      'pkChannelId': pkChannelId,
      'opponentName': opponentName,
      'opponentImage': opponentImage,
      'opponentId': opponentId,
    };
  }

  factory StreamModel.fromMap(Map<String, dynamic> map) {
    return StreamModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      hostName: map['hostName'] ?? '',
      hostId: map['hostId'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      viewers: map['viewers'] ?? 0,
      likes: map['likes'] ?? 0,
      type: StreamType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => StreamType.live,
      ),
      pkChannelId: map['pkChannelId'],
      opponentName: map['opponentName'],
      opponentImage: map['opponentImage'],
      opponentId: map['opponentId'],
    );
  }
}

enum StreamType { audio, live, multi, pk }
