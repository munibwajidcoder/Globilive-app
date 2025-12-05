import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/firebase_services/model/memberwithuserdata_model.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:shimmer/shimmer.dart';

class ViewAllCreatorsScreen extends StatefulWidget {
  final String? agencyId;
  final bool hasJoinedAgency;
  const ViewAllCreatorsScreen({
    super.key,
    this.agencyId,
    required this.hasJoinedAgency,
  });

  @override
  State<ViewAllCreatorsScreen> createState() => _ViewAllCreatorsScreenState();
}

class _ViewAllCreatorsScreenState extends State<ViewAllCreatorsScreen> {
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String searchQuery1 = "";
  List<MemberWithUserData> _allMembers = [];
  bool _isLoading = true;
  final Set<String> _liveMemberIds = {};

  @override
  void initState() {
    super.initState();
    _loadAgencyMembers(widget.agencyId!);
    _setupLiveStreamersListener();
  }

  Future<void> _loadAgencyMembers(String agencyId) async {
    setState(() => _isLoading = true);

    try {
      // Get agency document
      final agencyDoc = await firestore
          .collection('globiliveAgencies')
          .doc(agencyId)
          .get();

      if (!agencyDoc.exists) {
        setState(() => _isLoading = false);
        return;
      }

      final agencyData = agencyDoc.data()!;
      final agencyModel = AgencyModel.fromMap(agencyData);
      final membersData = agencyModel.agencyMembers ?? [];

      if (membersData.isEmpty) {
        setState(() {
          _allMembers = [];
          _isLoading = false;
        });
        return;
      }

      final memberFutures = membersData.map((agencyMember) async {
        if (agencyMember.memberId == null || agencyMember.memberId!.isEmpty) {
          return null;
        }

        final userDoc = await firestore
            .collection('globiliveUsers')
            .doc(agencyMember.memberId!)
            .get();

        if (!userDoc.exists) return null;

        final userData = UserModel.fromMap(userDoc.data()!);

        return MemberWithUserData(user: userData, agencyMember: agencyMember);
      });

      final memberResults = await Future.wait(memberFutures);

      final allMembers = memberResults.whereType<MemberWithUserData>().toList();

      allMembers.sort(
        (a, b) => (a.user.name ?? '').compareTo(a.user.name ?? ''),
      );

      setState(() {
        _allMembers = allMembers;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading agency members: $e');
      setState(() => _isLoading = false);
    }
  }

  void _setupLiveStreamersListener() {
    final userId = auth.currentUser!.uid;

    firestore.collection('globiliveUsers').doc(userId).get().then((userDoc) {
      final agencyId = userDoc.data()?['agencyId'];
      if (agencyId != null && agencyId.isNotEmpty) {
        firestore
            .collection('globiliveAgencies')
            .doc(agencyId)
            .snapshots()
            .listen((agencySnapshot) {
              if (agencySnapshot.exists) {
                final agencyData = agencySnapshot.data()!;
                final activeStreamers = List<String>.from(
                  agencyData['activeStreamers'] ?? [],
                );

                setState(() {
                  _liveMemberIds.clear();
                  _liveMemberIds.addAll(activeStreamers);
                });
              }
            });
      }
    });
  }

  List<MemberWithUserData> _getFilteredMembers() {
    if (searchQuery1.isEmpty) return _allMembers;

    return _allMembers.where((member) {
      final name = member.user.name?.toLowerCase() ?? '';
      final yeahLiveId = member.user.yeahLiveId?.toLowerCase() ?? '';
      final query = searchQuery1.toLowerCase();

      return name.contains(query) || yeahLiveId.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredMembers = _getFilteredMembers();

    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.only(right: 16),
        surfaceTintColor: AppColors.deepBlue,
        backgroundColor: AppColors.deepBlue,
        title: Text(
          'All Creators',
          style: textTheme(context).headlineSmall?.copyWith(
            color: colorScheme(context).surface,
            fontSize: 23,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: 24,
            color: colorScheme(context).surface,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              isSearching ? Icons.close : Icons.search,
              color: colorScheme(context).surface,
              size: 30,
            ),
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                if (!isSearching) {
                  searchController.clear();
                  searchQuery1 = '';
                }
              });
            },
          ),
        ],
        bottom: isSearching
            ? PreferredSize(
                preferredSize: Size.fromHeight(65),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CustomTextField(
                    textColor: colorScheme(context).surface,
                    backgroundColor: AppColors.deepBlue,
                    borderColor: colorScheme(context).primary,
                    hintText: "Search...",
                    hintTextStyle: TextStyle(
                      fontSize: 18,
                      color: colorScheme(context).surface,
                    ),
                    height: 45,
                    prefixIcon: Icon(
                      Icons.search,
                      color: colorScheme(context).surface,
                      size: 24,
                    ),
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery1 = value;
                      });
                    },
                  ),
                ),
              )
            : null,
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filteredMembers.length,
                      separatorBuilder: (context, index) {
                        return Divider(
                          color: colorScheme(context).surface.withOpacity(0.4),
                          thickness: 1.5,
                        );
                      },
                      itemBuilder: (context, index) {
                        final member = filteredMembers[index];

                        final isActiveStreamer =
                            member.agencyMember.isActiveStreamer == true;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          minTileHeight: 39,
                          leading: CachedNetworkImage(
                            imageUrl:
                                member.user.profilePicture ??
                                AppNetworkImages.networkEighteen,
                            imageBuilder: (context, imageProvider) => Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: imageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            placeholder: (context, url) => Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              child: Container(
                                width: 45,
                                height: 45,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.error, size: 28),
                            ),
                          ),
                          title: Text(
                            member.user.name ?? 'Unknown User',
                            style: textTheme(context).bodyMedium?.copyWith(
                              color: colorScheme(context).surface,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            member.user.yeahLiveId ?? 'userid_unknown',
                            style: textTheme(context).bodyMedium?.copyWith(
                              color: colorScheme(context).surface,
                              fontSize: 13,
                            ),
                          ),
                          trailing: isActiveStreamer
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Active',
                                    style: textTheme(context).bodySmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                )
                              : null,
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
