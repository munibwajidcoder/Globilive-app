import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:shimmer/shimmer.dart';

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({super.key});
  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = true;

  List<UserModel> _allUsers = [];
  Timer? _debounce;

  List<UserModel> get _filteredUsers {
    final query = _controller.text.toLowerCase();
    if (query.isEmpty) {
      return _allUsers;
    } else {
      return _allUsers.where((user) {
        final name = user.name!.toLowerCase();
        final userId = user.yeahLiveId!.toLowerCase();
        return name.contains(query) || userId.contains(query);
      }).toList();
    }
  }

  void _fetchAllUsers() async {
    setState(() => _isLoading = true);
    _allUsers.clear();
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('globiliveUsers')
        .where('email', isNotEqualTo: UserManager().currentUser!.email!)
        .get();
    _allUsers = snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
    setState(() => _isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    _fetchAllUsers();
    _controller.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 300), () {
        setState(() {});
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  color: colorScheme(context).onPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.transparent),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              color: colorScheme(context).surface,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                autofocus: true,
                                style: TextStyle(
                                  color: colorScheme(context).surface,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search users',
                                  hintStyle: TextStyle(
                                    color: colorScheme(
                                      context,
                                    ).onPrimary.withOpacity(0.6),
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            if (_controller.text.isNotEmpty)
                              IconButton(
                                tooltip: 'Clear',
                                icon: Icon(
                                  Icons.close,
                                  color: colorScheme(context).onPrimary,
                                ),
                                onPressed: () => _controller.clear(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF150A44),
              Color(0xFFF17557),
              Color(0xFF9C4BD4),
              Color(0xFF5701FF),
            ],
            stops: [0.0, 0.45, 0.75, 1.0],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 60,
          ),
          child: _isLoading
              ? SpinKitSpinningLines(
                  color: colorScheme(context).secondary,
                  size: 40,
                )
              : _filteredUsers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: colorScheme(context).surface,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No users found',
                        style: textTheme(context).titleMedium?.copyWith(
                          color: colorScheme(context).surface,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _filteredUsers.length,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.16),
                            ),
                          ),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            leading: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colorScheme(
                                    context,
                                  ).primary.withOpacity(0.35),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.12),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),

                              child: ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: user.profilePicture ?? '',
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: 48,
                                          height: 48,
                                          color: Colors.white,
                                        ),
                                      ),
                                  errorWidget: (context, url, error) =>
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: colorScheme(
                                          context,
                                        ).surfaceContainerLowest,
                                        child: const Icon(
                                          Icons.person,
                                          color: Colors.white70,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            title: Text(
                              user.name!,
                              style: textTheme(context).titleMedium,
                            ),
                            subtitle: Text(
                              '@${user.yeahLiveId!}',
                              style: textTheme(context).bodySmall?.copyWith(
                                color: colorScheme(context).onSurface,
                              ),
                            ),
                            trailing: ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRouteNames.myMomentsScreen,
                                  arguments: {
                                    'isUserProfile': true,
                                    'userModel': user,
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme(context).primary,
                                foregroundColor: colorScheme(context).onPrimary,
                                shape: const StadiumBorder(),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text('View'),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
