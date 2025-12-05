class StreamModel {
  final String id;
  final String title;
  final String hostName;
  final String thumbnailUrl;
  final int viewers;
  final StreamType type;

  StreamModel({
    required this.id,
    required this.title,
    required this.hostName,
    required this.thumbnailUrl,
    required this.viewers,
    required this.type,
  });
}

enum StreamType { audio, live, multi, pk }
