import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/features/short_video/viewmodel/short_video_base_provider.dart';

class FollowingProvider extends ShortVideoBaseProvider {
  @override
  Query get baseQuery => FirebaseFirestore.instance
      .collection(collectionPath)
      .orderBy('viewCount', descending: true); // Example sorting for following
}
