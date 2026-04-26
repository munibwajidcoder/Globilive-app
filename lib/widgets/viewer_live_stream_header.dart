import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/explore/models/stream_model.dart';

class ViewerLiveStreamHeaderwidget extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final StreamModel? stream;
  const ViewerLiveStreamHeaderwidget({
    super.key,
    required this.scaffoldKey,
    this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      color: Colors.transparent,
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    height: 36,
                    width: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: AppColors.surfaceGrey.withOpacity(0.2),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const SizedBox(width: 40),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                stream?.hostName ?? 'Streamer',
                                style: textTheme(context).labelSmall?.copyWith(
                                  letterSpacing: 0,
                                  color: colorScheme(context).onPrimary,
                                  fontSize: 10,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person,
                                    size: 9,
                                    color: colorScheme(context).onPrimary,
                                  ),
                                  const SizedBox(width: 2),
                                  if (stream != null)
                                    StreamBuilder<DocumentSnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('globiliveActiveStreams')
                                          .doc(stream!.id)
                                          .snapshots(),
                                      builder: (context, snapshot) {
                                        final data = snapshot.data?.data() as Map<String, dynamic>?;
                                        final viewers = data?['viewers'] ?? 0;
                                        final likes = data?['likes'] ?? 0;
                                        return Text(
                                          '$viewers  •  ❤️ $likes',
                                          style: textTheme(context).labelSmall
                                              ?.copyWith(
                                                color: colorScheme(context).onPrimary,
                                                letterSpacing: 0,
                                                fontSize: 9,
                                              ),
                                        );
                                      },
                                    )
                                  else
                                    Text(
                                      '0  •  ❤️ 0',
                                      style: textTheme(context).labelSmall
                                          ?.copyWith(
                                            color: colorScheme(context).onPrimary,
                                            letterSpacing: 0,
                                            fontSize: 9,
                                          ),
                                    ),
                                ],
                              ),
                            ],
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
                    foregroundImage: const AssetImage(AppImages.goldlevel1),
                    radius: 20,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: (stream?.thumbnailUrl ?? '').isNotEmpty
                            ? Image.network(stream!.thumbnailUrl, fit: BoxFit.cover)
                            : const Image(
                                image: AssetImage(AppImages.addTask),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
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
        ],
      ),
    );
  }
}
