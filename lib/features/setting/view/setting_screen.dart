import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/utils/share_preference_helper.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});
  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool isSwitched = false;
  bool isLoading = true;
  String? uid;

  @override
  void initState() {
    super.initState();
    _loadNotificationStatus();
  }

  Future<void> _loadNotificationStatus() async {
    uid = await SharePreferenceHelper.getUserId();
    if (uid == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('globiliveUsers')
          .doc(uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          isSwitched = data['isNotificationOn'] ?? false;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error fetching notification status: $e");
    }
  }

  /// Toggle notification using FirebaseMessagingServices
  Future<void> _toggleNotification(bool value) async {
    if (uid == null) return;

    setState(() {
      isSwitched = value;
    });

    try {
      await FirebaseMessagingServices.toggleNotifications(uid!, value);

      showSnackbar(
        message: value ? "Notifications Enabled" : "Notifications Disabled",
        isError: false,
      );
    } catch (e) {
      debugPrint("Error toggling notifications: $e");
      showSnackbar(message: "Failed to update notifications", isError: true);
      // Revert switch on error
      setState(() {
        isSwitched = !value;
      });
    }
  }

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: AppColors.offWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          child: SizedBox(
            height: 150,
            width: 800,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Are you Sure you want to logout?",
                    style: textTheme(context).displaySmall?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: colorScheme(context).onSurface,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          "Cancel",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontSize: 14,
                            color: AppColors.appRed,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      SizedBox(width: 30),
                      InkWell(
                        onTap: () async {
                          final auth = Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          );
                          auth
                              .signOut()
                              .then((_) async {
                                showSnackbar(
                                  message: "Logout Successfully",
                                  isError: false,
                                );

                                Navigator.pushReplacementNamed(
                                  context,
                                  AppRouteNames.signInScreen,
                                );
                              })
                              .catchError((error) {
                                showSnackbar(
                                  message: "Error: $error",
                                  isError: true,
                                );
                              });
                        },
                        child: Text(
                          "Logout",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontSize: 14,
                            color: AppColors.appRed,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFAA4BD4), Color(0xFF6501FF)],
              stops: [.2, .9],
            ),
          ),
        ),
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back,
            size: 22,
            color: colorScheme(context).onPrimary,
          ),
        ),
        title: Text(
          "Settings",
          style: textTheme(context).bodySmall?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: colorScheme(context).onPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: SizedBox(),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Container(
              height: double.infinity,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFC4E4FF), Color(0xffF6F6F7)],
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      title: Text(
                        "Notifications",
                        style: textTheme(context).bodySmall?.copyWith(
                          fontSize: 16,
                          color: colorScheme(context).onSurface,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      trailing: SizedBox(
                        height: 15,
                        child: Transform.scale(
                          scale: .8,
                          child: Switch(
                            activeTrackColor: colorScheme(context).primary,
                            inactiveTrackColor: AppColors.lightgrey.withOpacity(
                              0.6,
                            ),
                            thumbColor: WidgetStatePropertyAll(
                              colorScheme(context).surface,
                            ),
                            value: isSwitched,
                            onChanged: _toggleNotification,
                          ),
                        ),
                      ),
                    ),
                    Divider(
                      color: colorScheme(context).onPrimary,
                      thickness: .5,
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRouteNames.privacySettingScreen,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          "Privacy",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontSize: 18,
                            color: colorScheme(context).onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Divider(
                      color: colorScheme(context).onPrimary,
                      thickness: .5,
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRouteNames.blockedUsersScreem,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          "Blocked List",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontSize: 18,
                            color: colorScheme(context).onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Divider(
                      color: colorScheme(context).onPrimary,
                      thickness: .5,
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRouteNames.connectedAccScreen,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          "Connected Accounts",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontSize: 18,
                            color: colorScheme(context).onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Divider(
                      color: colorScheme(context).onPrimary,
                      thickness: .5,
                    ),
                    // InkWell(
                    //   onTap: () {
                    //     Navigator.pushNamed(
                    //       context,
                    //       AppRouteNames.callSettingScreen,
                    //     );
                    //   },
                    //   child: Padding(
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 16,
                    //       vertical: 10,
                    //     ),
                    //     child: Text(
                    //       "Call Settings",
                    //       style: textTheme(context).bodySmall?.copyWith(
                    //         fontSize: 18,
                    //         color: colorScheme(context).onSurface,
                    //         fontWeight: FontWeight.w500,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    // Divider(
                    //   color: colorScheme(context).onPrimary,
                    //   thickness: .5,
                    // ),
                    InkWell(
                      onTap: () {
                        showLogoutDialog(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          "Logout",
                          style: textTheme(context).bodySmall?.copyWith(
                            fontSize: 18,
                            color: colorScheme(context).onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
