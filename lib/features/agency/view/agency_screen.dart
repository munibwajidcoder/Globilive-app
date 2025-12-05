import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/agency_model.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:shimmer/shimmer.dart';

class AgencyScreen extends StatefulWidget {
  final bool isJoinedAgency;
  final String? agencyId;
  const AgencyScreen({super.key, required this.isJoinedAgency, this.agencyId});

  @override
  State<AgencyScreen> createState() => _AgencyScreenState();
}

class _AgencyScreenState extends State<AgencyScreen> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  String? _displayAgencyId;
  @override
  void initState() {
    super.initState();
    if (widget.isJoinedAgency) {
      fetchUserAgency();
    } else {
      _displayAgencyId = widget.agencyId;
    }
  }

  Future<void> fetchUserAgency() async {
    final userId = auth.currentUser!.uid;
    final userDoc = await firestore
        .collection('globiliveUsers')
        .doc(userId)
        .get();
    final agencyId = userDoc.data()?['agencyId'];
    if (agencyId != null && agencyId.isNotEmpty) {
      setState(() => _displayAgencyId = agencyId);
      await updateAgencyMetrics(agencyId);
    }
  }

  Stream<DocumentSnapshot<AgencyModel>> getUserAgencyStream() {
    if (_displayAgencyId == null) {
      return const Stream.empty();
    }

    final agencyRef = firestore
        .collection('globiliveAgencies')
        .doc(_displayAgencyId)
        .withConverter<AgencyModel>(
          fromFirestore: (snap, _) => AgencyModel.fromMap(snap.data() ?? {}),
          toFirestore: (agency, _) => agency.toMap(),
        );

    return agencyRef.snapshots();
  }

  double parseDuration(String duration) {
    try {
      if (RegExp(r'^\d+:\d+:\d+$').hasMatch(duration)) {
        final parts = duration.split(':').map(int.parse).toList();
        return parts[0] + (parts[1] / 60) + (parts[2] / 3600);
      }

      // Original regex for "1h 30m 45s"
      final hoursMatch = RegExp(r'(\d+(\.\d+)?)\s*h').firstMatch(duration);
      final minsMatch = RegExp(r'(\d+(\.\d+)?)\s*m').firstMatch(duration);
      final secsMatch = RegExp(r'(\d+(\.\d+)?)\s*s').firstMatch(duration);

      double hours = hoursMatch != null
          ? double.parse(hoursMatch.group(1)!)
          : 0;
      double mins = minsMatch != null ? double.parse(minsMatch.group(1)!) : 0;
      double secs = secsMatch != null ? double.parse(secsMatch.group(1)!) : 0;

      return hours + (mins / 60.0) + (secs / 3600.0);
    } catch (e) {
      log('Error parsing duration: $duration, error: $e');
      return 0.0;
    }
  }

  double parseCreatorShare(String share) {
    try {
      return double.parse(share.replaceAll('%', ''));
    } catch (e) {
      log('Error parsing creator share: $e');
      return 0;
    }
  }

  Future<void> updateAgencyMetrics(String agencyId) async {
    try {
      final agencyDocRef = FirebaseFirestore.instance
          .collection('globiliveAgencies')
          .doc(agencyId);
      final agencySnapshot = await agencyDocRef.get();

      if (!agencySnapshot.exists) {
        log('Agency document does not exist: $agencyId');
        return;
      }

      final agencyData = agencySnapshot.data()!;
      final membersData = agencyData['agencyMembers'] as List<dynamic>?;

      if (membersData == null || membersData.isEmpty) {
        log('No members found for agency: $agencyId');
        return;
      }

      double totalHours = 0.0;
      double totalRevenue = 0.00;
      final activeMemberIds = <String>[];
      final seenMemberIds = <String>{};

      for (var memberMap in membersData) {
        final member = AgencyMemberModel.fromMap(memberMap);

        if (member.isActiveStreamer == true &&
            member.memberId != null &&
            !seenMemberIds.contains(member.memberId!)) {
          activeMemberIds.add(member.memberId!);
          seenMemberIds.add(member.memberId!);
        }

        if (member.streams != null) {
          for (var stream in member.streams!) {
            // Calculate hours
            if (stream.streamDuration != null &&
                stream.streamDuration!.isNotEmpty) {
              totalHours += parseDuration(stream.streamDuration!);
            }

            // Calculate revenue
            if (stream.revenueEarned != null &&
                stream.revenueEarned!.isNotEmpty) {
              final revenue = double.tryParse(stream.revenueEarned!) ?? 0;
              totalRevenue += revenue;
            }
          }
        }
      }
      double creatorSharePercent = 0;
      if (agencyData['creator'] != null &&
          agencyData['creator']['creatorShare'] != null &&
          (agencyData['creator']['creatorShare'] as String).isNotEmpty) {
        creatorSharePercent = parseCreatorShare(
          agencyData['creator']['creatorShare'],
        );
      }

      // Calculate creator share (50% of total revenue)
      final creatorShare = totalRevenue * (creatorSharePercent / 100);

      // Update Firestore
      await agencyDocRef.update({
        'totalStreamHours': totalHours.toStringAsFixed(1),
        'totalRevenue': totalRevenue.toStringAsFixed(2),
        'totalCreatorShare': creatorShare.toStringAsFixed(2),
        'activeStreamers': activeMemberIds,
        'activeStreamersCount': activeMemberIds.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      log(
        '✅ Agency metrics updated for $agencyId: \n'
        '- Total Stream Hours: ${totalHours.toStringAsFixed(1)}\n'
        '- Total Revenue: \$${totalRevenue.toStringAsFixed(2)}\n'
        '- Creator Share: \$${creatorShare.toStringAsFixed(2)}\n'
        '- Active Streamers: ${activeMemberIds.length}\n'
        '- Last Updated: ${DateTime.now()}',
      );
    } catch (e) {
      log('❌ Error updating agency metrics: $e');
      rethrow;
    }
  }

  Map<String, String> getFormattedMetrics(AgencyModel agencyData) {
    try {
      final totalRevenue = double.tryParse(agencyData.totalRevenue ?? '0') ?? 0;
      final totalStreamHours =
          double.tryParse(agencyData.totalStreamHours ?? '0') ?? 0;
      final activeMembersCount = agencyData.activeStreamers?.length ?? 0;

      double creatorSharePercent = 0;
      if (agencyData.creator != null &&
          agencyData.creator!.creatorShare != null &&
          agencyData.creator!.creatorShare!.isNotEmpty) {
        creatorSharePercent = parseCreatorShare(
          agencyData.creator!.creatorShare!,
        );
      }

      final creatorShare = totalRevenue * (creatorSharePercent / 100);

      return {
        'totalRevenue': '\$${totalRevenue.toStringAsFixed(2)}',
        'totalStreamHours': '${totalStreamHours.toStringAsFixed(1)} hrs',
        'activeMembersCount': '$activeMembersCount',
        'creatorShare': '\$${creatorShare.toStringAsFixed(2)}',
      };
    } catch (e) {
      log('Error formatting metrics: $e');
      return {
        'totalRevenue': '\$0.00',
        'totalStreamHours': '0.0 hrs',
        'activeMembersCount': '0',
        'creatorShare': '\$0.00',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    // keep background behind the AppBar but push content down so it's not
    // obscured by the status bar / app bar. This preserves the visual from
    // the design while allowing the gradient to extend behind the AppBar.
    final double topPadding =
        MediaQuery.of(context).padding.top + (kToolbarHeight * 0.5);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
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
        title: Text(
          'Agency Profile',
          style: textTheme(context).headlineMedium?.copyWith(
            color: colorScheme(context).surface,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        actions: widget.isJoinedAgency
            ? [
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRouteNames.agenciesListScreen,
                    );
                  },
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        AppIcon.agencyIcon,
                        height: 30,
                        width: 30,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'View Agencies',
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ]
            : null,
      ),
      body: SafeArea(
        top: false,
        child: Container(
          height: double.infinity,
          width: double.infinity,
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: topPadding + 14,
            bottom: 14,
          ),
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
          child: _displayAgencyId == null
              ? const Center(child: CircularProgressIndicator())
              : StreamBuilder<DocumentSnapshot<AgencyModel>>(
                  stream: getUserAgencyStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return const Center(child: Text("No Agency Found"));
                    }

                    final agencyData = snapshot.data!.data()!;
                    final metrics = getFormattedMetrics(agencyData);
                    final activeMembersCount =
                        agencyData.activeStreamers?.length ?? 0;
                    final totalRevenue = metrics['totalRevenue']!;
                    final totalStreamHours = metrics['totalStreamHours']!;
                    final creatorShare = metrics['creatorShare']!;
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 25),
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.25),
                                  Colors.white.withOpacity(0.08),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.2),
                                  blurRadius: 2,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(4),
                            child: CachedNetworkImage(
                              imageUrl: agencyData.agencyLogoUrl!,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                    width: 100,
                                    height: 100,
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
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.error, size: 40),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Center(
                            child: Text(
                              agencyData.agencyName!,
                              style: textTheme(context).headlineSmall?.copyWith(
                                color: colorScheme(context).surface,
                                fontWeight: FontWeight.w700,
                                fontSize: 22,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              agencyData.agencyDescription!,
                              style: textTheme(context).bodyMedium?.copyWith(
                                color: colorScheme(context).surface,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                              softWrap: true,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 5,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 8),
                          Divider(
                            color: colorScheme(context).surface.withOpacity(.6),
                            thickness: 1.5,
                          ),

                          SizedBox(height: 5),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Earnings Overview",
                              style: textTheme(context).headlineSmall?.copyWith(
                                color: colorScheme(context).surface,
                                fontWeight: FontWeight.w600,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    height: 125,
                                    width: 130,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.appRed,
                                          AppColors.appRed.withOpacity(0.8),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.appRed.withOpacity(
                                            0.4,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Center(
                                          child: Text(
                                            "Total Revenue",
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        SizedBox(height: 15),
                                        Center(
                                          child: Text(
                                            totalRevenue,
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Container(
                                    height: 155,
                                    width: 130,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.deepSeaGreen,
                                          AppColors.deepSeaGreen.withOpacity(
                                            0.8,
                                          ),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.deepSeaGreen
                                              .withOpacity(0.4),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Center(
                                          child: Text(
                                            "Active Streamers",
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        SizedBox(height: 15),
                                        Center(
                                          child: Text(
                                            "$activeMembersCount",
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Container(
                                    height: 155,
                                    width: 130,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.loadingPurple,
                                          AppColors.loadingPurple.withOpacity(
                                            0.8,
                                          ),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.loadingPurple
                                              .withOpacity(0.4),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Center(
                                          child: Text(
                                            "Stream hours",
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        SizedBox(height: 15),
                                        Center(
                                          child: Text(
                                            totalStreamHours,
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Container(
                                    height: 125,
                                    width: 130,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.deepOrange,
                                          AppColors.deepOrange.withOpacity(0.8),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.deepOrange
                                              .withOpacity(0.4),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Center(
                                          child: Text(
                                            "Creator Share",
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        SizedBox(height: 15),
                                        Center(
                                          child: Text(
                                            creatorShare,
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 25),
                          widget.isJoinedAgency
                              ? Container(
                                  height: 200,
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      colors: [
                                        colorScheme(context).surface,
                                        colorScheme(
                                          context,
                                        ).surface.withOpacity(0.9),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 15,
                                        offset: const Offset(0, 8),
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.1),
                                        blurRadius: 1,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Performance Metrics",
                                        style: textTheme(context).bodyMedium
                                            ?.copyWith(
                                              color: colorScheme(
                                                context,
                                              ).onSurface,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      ListTile(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRouteNames.streamHoursScreen,
                                            arguments: {
                                              'agencyId': agencyData.agencyId,
                                            },
                                          );
                                        },
                                        minLeadingWidth: 10,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          Icons.access_time_filled,
                                          size: 20,
                                          color: AppColors.appRed,
                                        ),
                                        title: Text(
                                          "Stream Hours",
                                          style: textTheme(context).bodyMedium
                                              ?.copyWith(
                                                color: colorScheme(
                                                  context,
                                                ).onSurface,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        subtitle: Text(
                                          "Total Stream Hours: ${agencyData.totalStreamHours!} hours",
                                          style: textTheme(context).bodyMedium
                                              ?.copyWith(
                                                color: colorScheme(
                                                  context,
                                                ).onSurface.withOpacity(.5),
                                                fontSize: 13,
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),
                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 17,
                                          color: colorScheme(
                                            context,
                                          ).onSurface.withOpacity(.5),
                                        ),
                                      ),
                                      ListTile(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRouteNames.rankingListScreen,
                                          );
                                        },
                                        minLeadingWidth: 10,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          Icons.timeline,
                                          size: 20,
                                          color: AppColors.appRed,
                                        ),
                                        title: Text(
                                          "Top Performance",
                                          style: textTheme(context).bodyMedium
                                              ?.copyWith(
                                                color: colorScheme(
                                                  context,
                                                ).onSurface,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        subtitle: Text(
                                          "Highlighting best creators/sub-agencies",
                                          style: textTheme(context).bodyMedium
                                              ?.copyWith(
                                                color: colorScheme(
                                                  context,
                                                ).onSurface.withOpacity(.5),
                                                fontSize: 13,
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),
                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 17,
                                          color: colorScheme(
                                            context,
                                          ).onSurface.withOpacity(.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Container(),
                          SizedBox(height: 15),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: LinearGradient(
                                colors: [
                                  colorScheme(context).surface.withOpacity(.9),
                                  colorScheme(context).surface.withOpacity(.7),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.isJoinedAgency
                                      ? "Creator Management"
                                      : "Agency Members",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        color: colorScheme(context).onSurface,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                SizedBox(height: 8),
                                ListTile(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRouteNames.viewAllCreatorsScreen,
                                      arguments: {
                                        'agencyId': agencyData.agencyId,
                                        'hasJoinedAgency':
                                            widget.isJoinedAgency,
                                      },
                                    );
                                  },
                                  dense: true,
                                  minTileHeight: 30,
                                  minLeadingWidth: 10,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.people,
                                    size: 20,
                                    color: AppColors.appRed,
                                  ),
                                  title: Text(
                                    "View All Creators",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).onSurface,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),

                                  trailing: Icon(
                                    Icons.arrow_forward_ios,
                                    size: 17,
                                    color: colorScheme(
                                      context,
                                    ).onSurface.withOpacity(.5),
                                  ),
                                ),
                                widget.isJoinedAgency
                                    ? ListTile(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRouteNames.taskManagementScreen,
                                          );
                                        },
                                        minTileHeight: 30,
                                        dense: true,
                                        minLeadingWidth: 10,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          Icons.task_rounded,
                                          size: 20,
                                          color: AppColors.appRed,
                                        ),
                                        title: Text(
                                          "Tasks/Goals",
                                          style: textTheme(context).bodyMedium
                                              ?.copyWith(
                                                color: colorScheme(
                                                  context,
                                                ).onSurface,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),

                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 17,
                                          color: colorScheme(
                                            context,
                                          ).onSurface.withOpacity(.5),
                                        ),
                                      )
                                    : Container(),
                              ],
                            ),
                          ),
                          SizedBox(height: 15),
                          widget.isJoinedAgency
                              ? Container(
                                  height: 95,
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      colors: [
                                        colorScheme(
                                          context,
                                        ).surface.withOpacity(.9),
                                        colorScheme(
                                          context,
                                        ).surface.withOpacity(.7),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 15,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Payout Settings",
                                        style: textTheme(context).bodyMedium
                                            ?.copyWith(
                                              color: colorScheme(
                                                context,
                                              ).onSurface,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      SizedBox(height: 8),
                                      ListTile(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRouteNames.transactionScreen,
                                            arguments: {'showPayout': true},
                                          );
                                        },
                                        dense: true,
                                        minTileHeight: 30,
                                        minLeadingWidth: 10,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          Icons.credit_card,
                                          size: 20,
                                          color: AppColors.appRed,
                                        ),
                                        title: Text(
                                          "View Payout History",
                                          style: textTheme(context).bodyMedium
                                              ?.copyWith(
                                                color: colorScheme(
                                                  context,
                                                ).onSurface,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),

                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 17,
                                          color: colorScheme(
                                            context,
                                          ).onSurface.withOpacity(.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Container(),
                          SizedBox(height: 25),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
