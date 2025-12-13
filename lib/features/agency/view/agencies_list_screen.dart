import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class AgenciesListScreen extends StatefulWidget {
  const AgenciesListScreen({super.key});

  @override
  State<AgenciesListScreen> createState() => _AgenciesListScreenState();
}

class _AgenciesListScreenState extends State<AgenciesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearching = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Future<void> addSampleAgency() async {
  //   final firestore = FirebaseFirestore.instance;
  //   final agencyId = const Uuid().v4();
  //   final user = UserManager().currentUser;
  //   if (user == null) return;
  //   final sampleAgency = AgencyModel(
  //     agencyId: agencyId,
  //     agencyName: 'Sample Agency ${Random().nextInt(1000)}',
  //     agencyDescription:
  //         'This is a sample agency description. make it engaging!',
  //     agencyLogoUrl:
  //         'https://images.unsplash.com/photo-1583511541351-37ec4616818c?q=80&w=1470&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
  //     activeStreamers: [user.userId!],
  //     joiningKey: '1214',
  //     creator: CreatorModel(
  //       creatorId: user.userId!,
  //       creatorName: user.name!,
  //       creatorProfileUrl: user.profilePicture,
  //       creatorShare: '20%',

  //     ),
  //     createdAt: DateTime.now(),
  //     totalRevenue: '1000',
  //     totalStreamHours: '1:30:00',
  //     agencyMembers: [
  //       AgencyMemberModel(
  //         memberId: user.userId!,
  //         isActiveStreamer: true,
  //         streams: [
  //           MemberStreamStats(
  //             streamId: 'stream1',
  //             streamDate: DateTime.now().subtract(const Duration(days: 1)),
  //             streamDuration: '00:45:00',
  //             revenueEarned: '200',
  //           ),
  //           MemberStreamStats(
  //             streamId: 'stream2',
  //             streamDate: DateTime.now().subtract(const Duration(days: 2)),
  //             streamDuration: '00:30:00',
  //             revenueEarned: '150',
  //           ),
  //           MemberStreamStats(
  //             streamId: 'stream3',
  //             streamDate: DateTime.now().subtract(const Duration(days: 3)),
  //             streamDuration: '00:25:00',
  //             revenueEarned: '100',
  //           ),
  //         ],
  //       ),
  //     ],
  //   );

  //   await firestore
  //       .collection('globiliveAgencies')
  //       .doc(agencyId)
  //       .set(sampleAgency.toMap());
  //   await firestore.collection('globiliveUsers').doc(user.userId).update({
  //     'agencyId': agencyId,
  //   });
  // }

  Future<void> joinAgency(AgencyModel agency) async {
    final currentUser = UserManager().currentUser;
    if (currentUser == null) return;

    final firestore = FirebaseFirestore.instance;
    final userRef = firestore
        .collection('globiliveUsers')
        .doc(currentUser.userId);
    final agencyRef = firestore
        .collection('globiliveAgencies')
        .doc(agency.agencyId);

    await firestore.runTransaction((transaction) async {
      final userSnap = await transaction.get(userRef);
      final agencySnap = await transaction.get(agencyRef);

      if (!agencySnap.exists || !userSnap.exists) return;

      // 🔒 Prevent multiple agencies
      final existingAgencyId = userSnap.data()?['agencyId'];
      if (existingAgencyId != null && existingAgencyId.isNotEmpty) {
        throw Exception('User already in an agency');
      }

      final List<dynamic> members = agencySnap.data()?['agencyMembers'] ?? [];

      final alreadyMember = members.any(
        (m) => m['memberId'] == currentUser.userId,
      );

      if (!alreadyMember) {
        members.add({
          'memberId': currentUser.userId,
          'isActiveStreamer': false,
          'streams': [],
        });

        transaction.update(agencyRef, {'agencyMembers': members});
      }

      transaction.update(userRef, {'agencyId': agency.agencyId});
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = UserManager().currentUser;
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Container(
          height: double.infinity,
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 15),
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
          child: Column(
            children: [
              SizedBox(height: 25),
              Row(
                children: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: colorScheme(context).surface,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),

                  Text(
                    'Agencies',
                    style: textTheme(context).titleLarge?.copyWith(
                      color: colorScheme(context).surface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(_isSearching ? 0.12 : 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                    boxShadow: _isSearching
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 6),
                      Icon(
                        Icons.search,
                        color: colorScheme(context).surface.withOpacity(0.9),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          style: textTheme(context).bodyMedium?.copyWith(
                            color: colorScheme(context).surface,
                          ),
                          cursorColor: colorScheme(context).surface,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search agencies',
                            hintStyle: textTheme(context).bodyMedium?.copyWith(
                              color: colorScheme(
                                context,
                              ).surface.withOpacity(0.7),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {});
                          },
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() {});
                            _searchFocusNode.unfocus();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: colorScheme(
                                context,
                              ).surface.withOpacity(0.8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: StreamBuilder<QuerySnapshot<AgencyModel>>(
                  stream: FirebaseFirestore.instance
                      .collection('globiliveAgencies')
                      .orderBy('agencyName')
                      .withConverter<AgencyModel>(
                        fromFirestore: (snapshot, _) =>
                            AgencyModel.fromMap(snapshot.data()!),
                        toFirestore: (agency, _) => agency.toMap(),
                      )
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }

                    final docs = snapshot.data?.docs ?? [];
                    final query = _searchController.text.trim().toLowerCase();
                    final filteredDocs = docs.where((doc) {
                      final agency = doc.data();

                      final name = agency.agencyName?.toLowerCase() ?? "";
                      final key = agency.joiningKey?.toLowerCase() ?? "";

                      return name.contains(query) || key.contains(query);
                    }).toList();

                    if (filteredDocs.isEmpty) {
                      return Center(
                        child: Text(
                          'No agencies found',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: filteredDocs.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final agency = filteredDocs[index].data();
                        final name = agency.agencyName ?? 'Unknown Agency';
                        final imageUrl =
                            agency.agencyLogoUrl ?? AppImages.aeroplane_1;
                        final totalMembers = agency.agencyMembers?.length ?? 0;

                        final hasJoined =
                            agency.agencyMembers?.any(
                              (member) =>
                                  member.memberId == currentUser!.userId!,
                            ) ??
                            false;

                        return Material(
                          color: Theme.of(
                            context,
                          ).colorScheme.surface.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: imageUrl,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                placeholder: (c, u) => Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey.shade300,
                                ),
                                errorWidget: (c, u, e) => Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.business, size: 28),
                                ),
                              ),
                            ),
                            title: Text(
                              name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Row(
                              children: [
                                SizedBox(width: 4),
                                SvgPicture.asset(
                                  AppIcon.agencyIcon,
                                  width: 16,
                                  height: 16,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  ' $totalMembers',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            trailing: CustomElevatedButton(
                              text: hasJoined ? 'Joined' : 'Join',
                              onPressed: hasJoined
                                  ? null
                                  : () {
                                      final currentUser =
                                          UserManager().currentUser;

                                      if (currentUser == null) return;
                                      if (currentUser.isHost == false) {
                                        showSnackbar(
                                          message:
                                              'You can join only when you are a streamer.',
                                        );
                                        return;
                                      }
                                      if (currentUser.agencyId != null &&
                                          currentUser.agencyId!.isNotEmpty) {
                                        showSnackbar(
                                          message:
                                              'You can join only one agency at a time.',
                                        );
                                        return;
                                      }

                                      joinAgency(agency)
                                          .then((_) {
                                            showSnackbar(
                                              message:
                                                  'Joined ${agency.agencyName} successfully!',
                                            );
                                          })
                                          .catchError((error) {
                                            showSnackbar(
                                              message:
                                                  'Failed to join agency: $error',
                                              isError: true,
                                            );
                                          });
                                    },
                              width: 50,
                              height: 35,
                              padding: EdgeInsets.zero,
                              textStyle: textTheme(context).bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRouteNames.agencyScreen,
                                arguments: {
                                  'isJoinedAgency': hasJoined,
                                  'agencyId': agency.agencyId,
                                },
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {},
      //   backgroundColor: colorScheme(context).primary,
      //   child: const Icon(Icons.add, color: Colors.white),
      // ),
    );
  }
}
