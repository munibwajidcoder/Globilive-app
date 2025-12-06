import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/conversation_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  TextEditingController searchController = TextEditingController();
  List<ConversationModel> _filteredUsers = [];
  List<ConversationModel> _allUsers = [];

  @override
  void initState() {
    super.initState();
    _filteredUsers = _allUsers;
    searchController.addListener(_filterUsers);
  }

  void _filterUsers() {
    final query = searchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _allUsers.where((user) {
        return user.friendName!.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    searchController.removeListener(_filterUsers);
    searchController.dispose();
    super.dispose();
  }

  String formatLastMessageTime(DateTime? timestamp) {
    if (timestamp == null) return '';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(
      timestamp.year,
      timestamp.month,
      timestamp.day,
    );

    if (messageDate == today) {
      return DateFormat('jm').format(timestamp); // Today, show time only
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(timestamp).inDays < 7) {
      return DateFormat('EEEE').format(timestamp); // Day of week
    } else {
      return DateFormat('MMM d').format(timestamp); // Month and day
    }
  }

  String chatRoomId(String user1, String user2) {
    log('user1: $user1, user2: $user2');
    if (user1.compareTo(user2) < 0) {
      log('chatRoomId: $user1$user2');
      return "$user1$user2";
    } else {
      log('chatRoomId: $user2$user1');
      return "$user2$user1";
    }
  }

  void _navigateToChatRoom(ConversationModel user) {
    Navigator.pushNamed(
      context,
      AppRouteNames.chatRoomScreen,
      arguments: {
        'chatId': chatRoomId(
          context.read<UserManager>().currentUser!.userId!,
          user.friendId!,
        ),
        'receiverId': user.friendId!,
        'receiverName': user.friendName!,
        'receiverProfileImage': user.friendProfileImage!,
      },
    );
  }

  Widget buildLastMessage(ConversationModel model) {
    switch (model.lastmessagetype) {
      case 'text':
        return Text(
          model.lastmessage!,
          style: const TextStyle(color: Color(0xFF797C7B), fontSize: 16),
        );
      case 'image':
        return const Text(
          '📷 Image',
          style: TextStyle(color: Color(0xFF797C7B), fontSize: 16),
        );
      case 'voice':
        return const Text(
          '🎤 Voice Message',
          style: TextStyle(color: Color(0xFF797C7B), fontSize: 16),
        );
      case 'audio call':
        return const Text(
          '📞 Audio Call',
          style: TextStyle(color: Color(0xFF797C7B), fontSize: 16),
        );
      case 'video call':
        return const Text(
          '📹 Video Call',
          style: TextStyle(color: Color(0xFF797C7B), fontSize: 16),
        );
      default:
        return const Text(
          'Unsupported message type',
          style: TextStyle(color: Color(0xFF797C7B), fontSize: 16),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<UserManager>().currentUser!;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF9C4BD4), Color(0xFF5701FF)],
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        title: Text(
          "Chats",
          style: textTheme(context).titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme(context).onPrimary,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        actionsPadding: EdgeInsets.only(right: 16),

        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
            child: CustomTextField(
              controller: searchController,
              backgroundColor: AppColors.lightgrey.withOpacity(.4),
              prefixIcon: Icon(
                Icons.search,
                size: 24,
                color: colorScheme(context).onPrimary,
              ),
              hintText: 'Search',
              hintTextStyle: textTheme(context).bodySmall?.copyWith(
                fontSize: 16,
                color: colorScheme(context).onPrimary.withOpacity(.7),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
      body: user.userId == null
          ? Center(
              child: Text(
                'User not found',
                style: textTheme(context).bodyMedium?.copyWith(
                  fontSize: 18,
                  color: colorScheme(context).onSurface.withOpacity(0.6),
                ),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('globiliveConversations')
                  .where("userId", isEqualTo: user.userId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      'No chats yet',
                      style: textTheme(context).bodyMedium?.copyWith(
                        fontSize: 18,
                        color: colorScheme(context).onSurface.withOpacity(0.6),
                      ),
                    ),
                  );
                }
                final docs = snapshot.data!.docs;
                _allUsers = docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return ConversationModel.fromMap(data);
                }).toList();
                if (searchController.text.isNotEmpty) {
                  _filteredUsers = _allUsers.where((user) {
                    final q = searchController.text.toLowerCase();
                    return user.friendName!.toLowerCase().contains(q);
                  }).toList();
                } else {
                  _filteredUsers = _allUsers;
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: _filteredUsers.length,
                  separatorBuilder: (context, index) {
                    return Divider(color: AppColors.appPurple.withOpacity(.5));
                  },
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    return _buildChatListItem(user);
                  },
                );
              },
            ),
    );
  }

  Widget _buildChatListItem(ConversationModel user) {
    return GestureDetector(
      onTap: () => _navigateToChatRoom(user),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: ClipOval(
            child: CachedNetworkImage(
              width: 48,
              height: 48,
              imageUrl: user.friendProfileImage!,
              fit: BoxFit.cover,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey[400]!,
                highlightColor: Colors.grey[100]!,
                child: Container(width: 48, height: 48, color: Colors.white),
              ),
              errorWidget: (context, url, error) => CircleAvatar(
                radius: 24,
                backgroundColor: colorScheme(context).surfaceContainerLowest,
                child: const Icon(Icons.person, color: Colors.white70),
              ),
            ),
          ),
          title: Text(
            user.friendName!,
            style: textTheme(
              context,
            ).bodyMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: buildLastMessage(user),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (user.unreadCount > 0) _buildUnreadBadge(user.unreadCount),
              const SizedBox(height: 4),
              Text(
                formatLastMessageTime(user.time),
                style: textTheme(context).labelSmall?.copyWith(
                  color: AppColors.lightgrey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnreadBadge(int count) {
    final badgeCount = count > 9 ? '9+' : count.toString();
    final badgeSize = badgeCount.length > 2 ? 28.0 : 24.0;

    return Container(
      height: badgeSize,
      width: badgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme(
          context,
        ).primary, // Or use Colors.red for traditional look
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Center(
        child: Text(
          badgeCount,
          style: textTheme(context).labelSmall?.copyWith(
            color: colorScheme(context).onPrimary,
            fontSize: badgeCount.length > 2 ? 8 : 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
