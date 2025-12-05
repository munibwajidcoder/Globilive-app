import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:provider/provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';

class ConnectedAccScreen extends StatefulWidget {
  const ConnectedAccScreen({super.key});

  @override
  State<ConnectedAccScreen> createState() => _ConnectedAccScreenState();
}

class _ConnectedAccScreenState extends State<ConnectedAccScreen> {
  Stream<UserModel?> getConnectedAccountsStream() {
    final user = context.read<UserManager>().currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('globiliveUsers')
        .doc(user.userId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists || snapshot.data() == null) return null;
          return UserModel.fromMap(snapshot.data()!);
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFAA4BD4), Color(0xFF6501FF)],
            ),
          ),
        ),
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Icon(
            Icons.arrow_back,
            size: 22,
            color: colorScheme(context).onPrimary,
          ),
        ),
        title: Text(
          "Connected Accounts",
          style: textTheme(context).bodySmall?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: colorScheme(context).onPrimary,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: SizedBox(),
        ),
      ),
      body: StreamBuilder<UserModel?>(
        stream: getConnectedAccountsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final userModel = snapshot.data;
          final socialLinks = userModel?.socialLinks ?? [];

          if (socialLinks.isEmpty) {
            return const Center(child: Text("No connected accounts"));
          }

          return Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFC4E4FF), Color(0xffF6F6F7)],
              ),
            ),
            child: ListView.separated(
              itemCount: socialLinks.length,
              separatorBuilder: (context, index) =>
                  Divider(color: colorScheme(context).surface),
              itemBuilder: (context, index) {
                final link = socialLinks[index];
                String iconPath;
                switch (link.name.toLowerCase()) {
                  case 'facebook':
                    iconPath = AppImages.facebook;
                    break;
                  case 'youtube':
                    iconPath = AppImages.youtube;
                    break;
                  case 'twitter':
                    iconPath = AppImages.twitter;
                    break;
                  case 'snapchat':
                    iconPath = AppImages.snapchat;
                    break;
                  case 'pinterest':
                    iconPath = AppImages.pintrest;
                    break;
                  case 'instagram':
                    iconPath = AppImages.insta;
                    break;
                  case 'linkedin':
                    iconPath = AppImages.linkedin;
                    break;
                  default:
                    iconPath = AppImages.facebook;
                }

                return ListTile(
                  leading: Image(
                    image: AssetImage(iconPath),
                    height: 30,
                    width: 30,
                  ),
                  title: Text(
                    link.url,
                    style: textTheme(context).bodySmall?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.lightgrey,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
