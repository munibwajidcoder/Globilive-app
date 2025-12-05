class MultiGuestSeatUser {
  final String id;
  final String name;
  final String image;
  final String? caption;
  final int followers;
  final int following;
  final int likes;

  MultiGuestSeatUser({
    required this.id,
    required this.name,
    required this.image,
    this.caption,
    this.followers = 0,
    this.following = 0,
    this.likes = 0,
  });

  factory MultiGuestSeatUser.fromJson(Map<String, dynamic> json) {
    return MultiGuestSeatUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      caption: json['caption'],
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
      likes: json['likes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'caption': caption,
      'followers': followers,
      'following': following,
      'likes': likes,
    };
  }
}
