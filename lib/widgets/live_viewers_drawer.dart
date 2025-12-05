import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/widgets/viewer_profile_bottomsheet.dart';
import '../features/single_live_stream/models/viewer_modal.dart';

class LiveViewerDrawer extends StatelessWidget {
  const LiveViewerDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 10, top: 16),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  '${liveviewersdrawer.length} Viewers',
                  style: textTheme(
                    context,
                  ).titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                itemCount: liveviewersdrawer.length,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.all(0),
                        leading: CircleAvatar(
                          foregroundImage: NetworkImage(
                            liveviewersdrawer[index].profileImage,
                          ),
                        ),
                        title: Text(
                          liveviewersdrawer[index].name,
                          style: textTheme(
                            context,
                          ).bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          liveviewersdrawer[index].status,
                          style: textTheme(context).bodySmall?.copyWith(
                            color: colorScheme(
                              context,
                            ).onSurface.withOpacity(0.5),
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) {
                              return ViewerProfileBottomSheet(
                                viewer: liveviewersdrawer[index], index: index,
                              );
                            },
                          );
                        },
                      ),

                      Divider(color: AppColors.surfaceGrey, thickness: 1),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
