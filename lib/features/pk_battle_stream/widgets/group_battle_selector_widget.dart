import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GroupBattleSelector extends StatefulWidget {
  final Function(BattleUserModel) onSelected;
  const GroupBattleSelector({super.key, required this.onSelected});

  @override
  State<GroupBattleSelector> createState() => _GroupBattleSelectorState();
}

class _GroupBattleSelectorState extends State<GroupBattleSelector> {
  List<BattleUserModel> users = [];
  bool _loading = true;
  BattleUserModel? selected;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final currentUid = FirebaseAuth.instance.currentUser?.uid;
      final activeStreamsSnap = await FirebaseFirestore.instance
          .collection('globiliveActiveStreams')
          .where('type', whereIn: ['live', 'pk'])
          .get();
      final Map<String, String> liveHostStreamMap = {};
      for (final doc in activeStreamsSnap.docs) {
        final data = doc.data();
        final hostId = (data['hostId'] ?? '').toString();
        if (hostId.isNotEmpty) {
          liveHostStreamMap[hostId] = doc.id;
        }
      }

      // Strict dynamic list: only users who currently have an active stream.
      final List<BattleUserModel> fetchedUsers = [];
      for (final entry in liveHostStreamMap.entries) {
        final uid = entry.key;
        if (uid == currentUid) continue;
        final userDoc = await FirebaseFirestore.instance
            .collection('globiliveUsers')
            .doc(uid)
            .get();
        if (!userDoc.exists) continue;
        final data = userDoc.data() ?? {};
        final rawName = (data['name'] ?? '').toString().trim();
        final rawAvatar = (data['profilePicture'] ?? '').toString().trim();
        if (rawName.isEmpty) continue;
        if (rawName.toLowerCase() == 'unknown') continue;
        fetchedUsers.add(
          BattleUserModel(
            name: rawName,
            avatar: rawAvatar,
            uid: uid,
            isOnline: true,
            streamId: entry.value,
            isLive: true,
          ),
        );
      }

      fetchedUsers.sort((a, b) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

      if (mounted) {
        setState(() {
          users = fetchedUsers;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Select a user for Group Battle",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (users.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Center(child: Text("No active live hosts available")),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: users.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                      itemBuilder: (context, index) {
                        final user = users[index];
                        final isSelected = selected == user;
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.grey[300],
                            backgroundImage: user.avatar.isNotEmpty
                                ? NetworkImage(user.avatar)
                                : null,
                            child: user.avatar.isEmpty
                                ? Text(user.name.isNotEmpty ? user.name[0] : '?')
                                : null,
                          ),
                          title: Text(
                            user.name,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          subtitle: Text(
                            user.isLive
                                ? 'Live now'
                                : (user.isOnline ? 'Online' : 'Offline'),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: user.isLive
                                      ? Colors.green
                                      : (user.isOnline ? Colors.orange : Colors.grey),
                                ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 26,
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              selected = user;
                            });
                          },
                        );
                      },
                    ),
                  const SizedBox(height: 18),
                  if (selected != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary.withOpacity(0.85),
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onSelected(selected!);
                        },
                        child: const Text("Invite"),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BattleUserModel {
  final String name;
  final String avatar;
  final String uid;
  final bool isOnline;
  final bool isLive;
  final String? streamId;
  BattleUserModel({
    required this.name,
    required this.avatar,
    this.uid = '',
    this.isOnline = false,
    this.isLive = false,
    this.streamId,
  });
}
