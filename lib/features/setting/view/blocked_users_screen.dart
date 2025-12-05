import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/setting/viewmodel/remove_user_blocked.dart';
import 'package:provider/provider.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  void showLogoutDialog(BuildContext context, int index) {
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
                    "Are you sure to remove he/she from your blocklist?",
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
                            color: colorScheme(context).onSurface,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      SizedBox(width: 30),
                      InkWell(
                        onTap: () {
                          context.read<BlockedUsersProvider>().removeUser(
                            index,
                          );
                          Navigator.pop(context); // Close dialog after removing
                        },
                        child: Text(
                          "Remove",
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
    final provider = Provider.of<BlockedUsersProvider>(context);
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
          "Blocked Users List",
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
      body: Container(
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
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final user = provider.users[index];
                  return ListTile(
                    leading: ClipRRect(
                      child: Image(image: AssetImage(user.profileUrl)),
                    ),
                    title: Text(
                      user.name,
                      style: textTheme(context).bodySmall?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: colorScheme(context).onSurface,
                      ),
                    ),
                    subtitle: Text(
                      user.name,
                      style: textTheme(context).bodySmall?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.lightgrey,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        showLogoutDialog(context, index);
                      },
                      icon: Icon(
                        Icons.remove_circle_outline_sharp,
                        size: 26,
                        color: AppColors.lightgrey,
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return Divider(
                    color: colorScheme(context).surface,
                    thickness: 1.5,
                  );
                },
                itemCount: provider.users.length,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
