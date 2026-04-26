import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:provider/provider.dart';
import '../features/single_live_stream/models/viewer_modal.dart';

class LiveViewerDrawer extends StatelessWidget {
  const LiveViewerDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final streamId = context.watch<LiveStreamProvider>().currentStreamId;
    
    return Drawer(
      child: streamId == null 
        ? const Center(child: Text("Not live"))
        : StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('globiliveActiveStreams')
                .doc(streamId)
                .collection('viewers')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              final viewers = snapshot.data!.docs;
              
              return SingleChildScrollView(
                padding: const EdgeInsets.only(left: 10, top: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          '${viewers.length} Viewers',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (viewers.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text("No viewers yet"),
                      )
                    else
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(8),
                        itemCount: viewers.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final data = viewers[index].data() as Map<String, dynamic>;
                          final name = data['name'] ?? 'Viewer';
                          final profileImage = data['profileImage'] ?? '';
                          final status = data['status'] ?? 'Watching';
                          
                          return Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.all(0),
                                leading: CircleAvatar(
                                  backgroundImage: profileImage.isNotEmpty ? NetworkImage(profileImage) : null,
                                  child: profileImage.isEmpty ? const Icon(Icons.person) : null,
                                ),
                                title: Text(
                                  name,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  status,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                  ),
                                ),
                                onTap: () {
                                  // Can implement viewer profile sheet here later if needed
                                },
                              ),
                              Divider(color: AppColors.surfaceGrey, thickness: 1),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              );
            }
          ),
    );
  }
}
