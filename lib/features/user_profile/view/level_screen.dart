import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_global_loader.dart';
import 'package:shimmer/shimmer.dart';

class LevelsScreen extends StatefulWidget {
  final String? userId;
  const LevelsScreen({super.key, required this.userId});

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  UserModel? userModel;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (widget.userId == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .doc(widget.userId)
          .get();
      if (doc.exists) {
        setState(() => userModel = UserModel.fromMap(doc.data()!));
      }
    } catch (e) {
      debugPrint("Error fetching user data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: userModel == null
          ? const CustomGlobalLoader(isLoading: true)
          : Column(
              children: [
                _buildProfileHeader(context),
                const SizedBox(height: 16),
                Expanded(child: _LevelsTable(userModel: userModel!)),
              ],
            ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme(context).tertiary, colorScheme(context).primary],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          SafeArea(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CachedNetworkImage(
                imageUrl: userModel!.profilePicture!,
                imageBuilder: (context, imageProvider) => Container(
                  width: 50,
                  height: 50,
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
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                  ),
                ),
                errorWidget: (context, url, error) => const CircleAvatar(
                  radius: 25,
                  child: Icon(Icons.error, size: 32),
                ),
              ),
              title: Text(
                'ID: ${userModel!.yeahLiveId}',
                style: textTheme(context).bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              subtitle: Text(
                'Points: ${userModel!.level!.totalPoints}/${userModel!.level!.requiredPoints}',
                style: textTheme(context).bodyMedium?.copyWith(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Current Level Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme(context).surface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppIcon.levelIcon,
                  height: 24,
                  width: 24,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  'Current Level: ${userModel!.level!.level}',
                  style: textTheme(context).bodyLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelsTable extends StatelessWidget {
  final UserModel userModel;
  const _LevelsTable({required this.userModel});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(context),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount:
                10, // You can replace this with userModel.level!.length if dynamic
            separatorBuilder: (_, __) => const SizedBox(height: 1),
            itemBuilder: (_, index) => _buildRow(context, index),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _buildCell(context, 'Level', flex: 1),
        _buildCell(context, 'Points Required', flex: 1),
      ],
    );
  }

  Widget _buildRow(BuildContext context, int index) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme(context).surface,
              border: Border.all(
                color: colorScheme(context).onSurface.withOpacity(.2),
              ),
            ),
            child: Container(
              height: 28,
              width: 50,
              decoration: BoxDecoration(
                color: colorScheme(context).tertiary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    AppIcon.levelIcon,
                    height: 20,
                    width: 20,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${index + 1}',
                    style: textTheme(context).bodyLarge?.copyWith(
                      color: colorScheme(context).surface,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme(context).surface,
              border: Border.all(
                color: colorScheme(context).onSurface.withOpacity(.2),
              ),
            ),
            child: Text(
              '${(index + 1) * 1000} Points',
              style: textTheme(context).bodyLarge?.copyWith(
                color: colorScheme(context).onSurface,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCell(BuildContext context, String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 35,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme(context).surface,
          border: Border.all(
            color: colorScheme(context).onSurface.withOpacity(.2),
          ),
        ),
        child: Text(
          text,
          style: textTheme(context).bodyLarge?.copyWith(
            color: colorScheme(context).onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
