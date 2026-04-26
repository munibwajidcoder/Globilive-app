import 'package:flutter/material.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:provider/provider.dart';

class LiveCommentsBottomSheet extends StatefulWidget {
  const LiveCommentsBottomSheet({super.key});

  @override
  State<LiveCommentsBottomSheet> createState() =>
      _LiveCommentsBottomSheetState();
}

class _LiveCommentsBottomSheetState extends State<LiveCommentsBottomSheet> {
  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'now';
  }

  void _showCommentActions(String commentId, String user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Comment Actions"),
        content: Text("Choose an action for '$user'"),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text("Delete", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              final streamId = context.read<LiveStreamProvider>().currentStreamId;
              if (streamId != null) {
                await FirebaseFirestore.instance
                    .collection('globiliveActiveStreams')
                    .doc(streamId)
                    .collection('comments')
                    .doc(commentId)
                    .delete();
                if (mounted) showSnackbar(message: "Comment deleted", isError: true);
              }
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.block, color: Colors.orange),
            label: const Text("Block", style: TextStyle(color: Colors.orange)),
            onPressed: () {
              Navigator.pop(context);
              showSnackbar(message: "$user has been blocked 🚫");
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 6,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Center(
                child: Text(
                  "All Comments",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Builder(
                builder: (context) {
                  final streamId = context.watch<LiveStreamProvider>().currentStreamId;
                  if (streamId == null) return const Center(child: Text("Not live"));
                  
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('globiliveActiveStreams')
                        .doc(streamId)
                        .collection('comments')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                      final comments = snapshot.data!.docs;
                      if (comments.isEmpty) return const Center(child: Text("No comments yet"));
                      
                      return ListView.builder(
                        controller: controller,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: comments.length,
                        itemBuilder: (context, index) {
                          final doc = comments[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final user = data['username'] ?? 'User';
                          final text = data['message'] ?? '';
                          final image = data['userProfile'] ?? '';
                          final isSpecialEvent = data['isSpecialEvent'] == true;
                          final createdAt = data['createdAt'] as Timestamp?;
                          final timeStr = createdAt != null ? _formatTimeAgo(createdAt.toDate()) : 'now';

                          if (isSpecialEvent) {
                            return const SizedBox.shrink(); // Hide special events from this sheet
                          }

                          return GestureDetector(
                            onLongPress: () => _showCommentActions(doc.id, user),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
                                    child: image.isEmpty ? const Icon(Icons.person) : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              user,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              timeStr,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            text,
                                            style: const TextStyle(fontSize: 14),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  );
                }
              ),
            ),
          ],
        ),
      ),
    );
  }
}
