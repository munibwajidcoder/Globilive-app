import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/explore/models/stream_model.dart';

class ViewerSIngleLiveStreamHeader extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final StreamModel stream;

  const ViewerSIngleLiveStreamHeader({
    super.key,
    required this.scaffoldKey,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 3),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      height: 36,
                      width: 145,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: AppColors.surfaceGrey.withOpacity(0.2),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            const SizedBox(width: 40),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    stream.hostName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme(context).labelSmall?.copyWith(
                                      letterSpacing: 0,
                                      color: colorScheme(context).onPrimary,
                                      fontSize: 10,
                                    ),
                                  ),
                                  StreamBuilder<DocumentSnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('globiliveActiveStreams')
                                        .doc(stream.id)
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      final data = snapshot.data?.data() as Map<String, dynamic>?;
                                      final viewers = data?['viewers'] ?? stream.viewers;
                                      final likes = data?['likes'] ?? stream.likes;
                                      
                                      return Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.person,
                                            size: 9,
                                            color: colorScheme(context).onPrimary,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            '$viewers',
                                            style: textTheme(context).labelSmall?.copyWith(
                                              color: colorScheme(context).onPrimary,
                                              letterSpacing: 0,
                                              fontSize: 9,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.favorite,
                                            size: 9,
                                            color: Colors.red,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            '$likes',
                                            style: textTheme(context).labelSmall?.copyWith(
                                              color: colorScheme(context).onPrimary,
                                              letterSpacing: 0,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ],
                                      );
                                    }
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.add_circle,
                              size: 18,
                              color: AppColors.textGrey,
                            ),
                          ],
                        ),
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: Colors.transparent,
                      foregroundImage: const AssetImage(AppImages.goldlevel),
                      radius: 20,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: stream.thumbnailUrl.isNotEmpty
                              ? Image.network(stream.thumbnailUrl, fit: BoxFit.cover)
                              : const Icon(Icons.person),
                        ),
                      ),
                    ),
                  ],
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    scaffoldKey.currentState?.openEndDrawer();
                  },
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: colorScheme(
                      context,
                    ).onSurface.withOpacity(0.3),
                    child: Icon(
                      Icons.remove_red_eye_outlined,
                      size: 19,
                      color: colorScheme(context).surface.withOpacity(0.7),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: colorScheme(
                      context,
                    ).onSurface.withOpacity(0.3),
                    child: Icon(
                      Icons.close,
                      size: 19,
                      color: colorScheme(context).surface.withOpacity(0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAvatar(String imagePath, double radius) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: CircleAvatar(
        backgroundColor: Colors.transparent,
        foregroundImage: AssetImage(imagePath),
        radius: radius,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Image.network(AppImages.allPopularScreen),
          ),
        ),
      ),
    );
  }
}
