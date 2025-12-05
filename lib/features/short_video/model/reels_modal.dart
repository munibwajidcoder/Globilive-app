import 'package:globilive/core/constants/app_images.dart';

class ReelModal {
  final String imageUrl;
  final String avatarUrl;
  final String username;
  final String videoCaption;
  final String musicName;
  final String videoUrl;
  int likeCount;
  bool isLiked;
  ReelModal({
    required this.imageUrl,
    required this.avatarUrl,
    required this.username,
    required this.videoCaption,
    required this.musicName,
    required this.videoUrl,
    required this.likeCount,
    this.isLiked = false,
  });

  ReelModal copy() {
    return ReelModal(
      imageUrl: imageUrl,
      avatarUrl: avatarUrl,
      username: username,
      videoCaption: videoCaption,
      musicName: musicName,
      videoUrl: videoUrl,
      likeCount: likeCount,
      isLiked: isLiked,
    );
  }
}

final List<ReelModal> mockReelsData = [
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1015/500/800',
    avatarUrl: AppNetworkImages.networkFive,
    username: 'user1',
    videoCaption: 'Late night study sessions 📚',
    musicName: 'Focus Music',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    likeCount: 80,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1025/500/800',
    avatarUrl: AppNetworkImages.networkFive,
    username: 'user2',
    videoCaption: 'Hiking adventures!',
    musicName: 'Mountain Echoes',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    likeCount: 275,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1035/500/800',
    avatarUrl: AppNetworkImages.networkOne,
    username: 'user3',
    videoCaption: 'City lights at night 🌆',
    musicName: 'Night Moves',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
    likeCount: 190,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1045/500/800',
    avatarUrl: AppNetworkImages.networkThree,
    username: 'user4',
    videoCaption: 'Sunset vibes 🌅',
    musicName: 'Golden Hour',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4',
    likeCount: 230,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1055/500/800',
    avatarUrl: AppNetworkImages.networkFive,
    username: 'user5',
    videoCaption: 'Skateboarding tricks 🛹',
    musicName: 'Urban Beats',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    likeCount: 310,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1065/500/800',
    avatarUrl: AppNetworkImages.networkFive,
    username: 'user6',
    videoCaption: 'Morning workout routine 💪',
    musicName: 'Power Up',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    likeCount: 125,
  ),
  // additional entries to reach ~15 items (direct mp4 / HLS)
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1075/500/800',
    avatarUrl: AppNetworkImages.networkTwo,
    username: 'user7',
    videoCaption: 'Short city clip',
    musicName: 'City Loop',
    videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-5s.mp4',
    likeCount: 58,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1085/500/800',
    avatarUrl: AppNetworkImages.networkThree,
    username: 'user8',
    videoCaption: 'Nature cut',
    musicName: 'Ambient',
    videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-10s.mp4',
    likeCount: 142,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1095/500/800',
    avatarUrl: AppNetworkImages.networkFour,
    username: 'user9',
    videoCaption: 'Quick promo',
    musicName: 'Promo Beat',
    videoUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8', // HLS stream
    likeCount: 64,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1105/500/800',
    avatarUrl: AppNetworkImages.networkOne,
    username: 'user10',
    videoCaption: 'Drone flyover',
    musicName: 'Skyline',
    videoUrl:
        'https://bitdash-a.akamaihd.net/content/sintel/hls/playlist.m3u8', // HLS
    likeCount: 201,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1115/500/800',
    avatarUrl: AppNetworkImages.networkTwo,
    username: 'user11',
    videoCaption: 'Product demo',
    musicName: 'Demo Tune',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/VolkswagenGTIReview.mp4',
    likeCount: 95,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1125/500/800',
    avatarUrl: AppNetworkImages.networkThree,
    username: 'user12',
    videoCaption: 'Art sketch',
    musicName: 'LoFi Sketch',
    videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-20s.mp4',
    likeCount: 47,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1135/500/800',
    avatarUrl: AppNetworkImages.networkFour,
    username: 'user13',
    videoCaption: 'Cinematic clip',
    musicName: 'CineMood',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4', 
    likeCount: 188,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1145/500/800',
    avatarUrl: AppNetworkImages.networkFive,
    username: 'user14',
    videoCaption: 'Looping background',
    musicName: 'Loop One',
    videoUrl:
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/WeAreGoingOnBullrun.mp4',
    likeCount: 76,
  ),
  ReelModal(
    imageUrl: 'https://picsum.photos/id/1155/500/800',
    avatarUrl: AppNetworkImages.networkOne,
    username: 'user15',
    videoCaption: 'Sample clip',
    musicName: 'Sample Sound',
    videoUrl:
        'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
    likeCount: 53,
  ),
];
