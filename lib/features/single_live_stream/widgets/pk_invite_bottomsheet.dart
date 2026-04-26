import 'package:flutter/material.dart';
import 'package:globilive/features/pk_battle_stream/widgets/pk_battle_countdown_widget.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/pk_invite_service.dart';
import 'package:provider/provider.dart';

class PkBattleInviteBottomSheet extends StatefulWidget {
  const PkBattleInviteBottomSheet({super.key});

  @override
  State<PkBattleInviteBottomSheet> createState() =>
      _PkBattleInviteBottomSheetState();
}

class _PkBattleInviteBottomSheetState extends State<PkBattleInviteBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final PkInviteService _inviteService = PkInviteService();

  String? selectedUserId;
  String selectedUserName = "";
  String selectedUserAvatar = "";

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 6,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search streamer...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // List of Streamers
            Expanded(
              child: Builder(
                builder: (context) {
                  final provider = context.watch<LiveStreamProvider>();
                  final currentStreamId = provider.currentStreamId;
                  
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('globiliveActiveStreams')
                        .where('type', isEqualTo: 'live')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                      
                      final docs = snapshot.data!.docs;
                      final activeCutoff = DateTime.now().subtract(const Duration(minutes: 2));
                      final me = context.read<UserManager>().currentUser;

                      // Filter out current user and inactive streams
                      final streamers = docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final hostId = data['hostId'] ?? '';
                        final lastActive = (data['lastActive'] as Timestamp?)?.toDate();
                        
                        return hostId != me?.userId && 
                               lastActive != null && 
                               lastActive.isAfter(activeCutoff);
                      }).toList();
                      
                      if (streamers.isEmpty) {
                        return const Center(child: Text("No other live streamers right now."));
                      }
                      
                      return ListView.builder(
                        controller: controller,
                        itemCount: streamers.length,
                        itemBuilder: (context, index) {
                          final data = streamers[index].data() as Map<String, dynamic>;
                          final name = data['hostName'] ?? 'Unknown';
                          final userId = data['hostId'] ?? '';
                          final image = data['thumbnailUrl'] ?? '';
                          final isSelected = selectedUserId == userId;

                          if (_searchController.text.isNotEmpty &&
                              !name.toLowerCase().contains(
                                _searchController.text.toLowerCase(),
                              )) {
                            return const SizedBox.shrink();
                          }

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
                              child: image.isEmpty ? const Icon(Icons.person) : null,
                              radius: 25,
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(fontSize: 16),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle, color: Colors.green)
                                : null,
                            onTap: () {
                              setState(() {
                                selectedUserId = userId;
                                selectedUserName = name;
                                selectedUserAvatar = image;
                              });
                            },
                          );
                        },
                      );
                    }
                  );
                }
              ),
            ),

            // Fixed Invite Button at Bottom
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: selectedUserId != null
                      ? Colors.blue
                      : Colors.grey,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: selectedUserId != null
                    ? () async {
                        final userManager = context.read<UserManager>();
                        final liveProvider = context.read<LiveStreamProvider>();
                        
                        final me = userManager.currentUser;
                        final channelId = liveProvider.currentStreamId;

                        if (me == null || channelId == null) {
                          showSnackbar(message: "Error: Stream not initialized", isError: true);
                          return;
                        }

                        try {
                          final inviteId = await _inviteService.sendInvite(
                            inviterId: me.userId!,
                            inviterName: me.name ?? 'Host',
                            inviterAvatar: me.profilePicture ?? '',
                            inviteeId: selectedUserId!,
                            inviteeName: selectedUserName ?? 'Opponent',
                            inviteeAvatar: selectedUserAvatar ?? '',
                            channelId: channelId,
                          );

                          if (mounted) {
                            liveProvider.trackPkInvite(inviteId);
                            showSnackbar(message: "Invite sent to $selectedUserName");
                            Navigator.pop(context);
                          }
                        } catch (e) {
                          showSnackbar(message: "Failed to send invite: $e", isError: true);
                        }
                      }
                    : null,
                child: Text(
                  selectedUserId != null
                      ? "Invite $selectedUserName"
                      : "Select a user to invite",
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
