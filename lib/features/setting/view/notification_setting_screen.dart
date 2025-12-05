import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/setting/viewmodel/notification_switch_provider.dart';
import 'package:provider/provider.dart';

class NotificationSettingScreen extends StatefulWidget {
  const NotificationSettingScreen({super.key});

  @override
  State<NotificationSettingScreen> createState() =>
      _NotificationSettingScreenState();
}

class _NotificationSettingScreenState extends State<NotificationSettingScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NotificationProvider>(context);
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
      body: Container(
        height: double.infinity,
        width: double.infinity,
        color: AppColors.lightgrey.withOpacity(.3),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 45,
                width: double.infinity,
                color: colorScheme(context).surface,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text(
                  "Manage Notification",
                  style: textTheme(context).bodyMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: colorScheme(context).onSurface,
                  ),
                ),
              ),
              SizedBox(height: 6),
              Container(
                height: 55,
                width: double.infinity,
                color: colorScheme(context).surface,
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    "New Fans",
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
                        value: provider.newFan,
                        onChanged: provider.toggleNewFanNotification,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  "Notifies when you have new fans",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Container(
                height: 55,
                width: double.infinity,
                color: colorScheme(context).surface,
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    "Recommended broadcasters",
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
                        value: provider.recommendation,

                        onChanged: provider.toggleRecommended,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  "Recommended broadcasters you may like",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              Container(
                height: 55,
                width: double.infinity,
                color: colorScheme(context).surface,
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    "Live Notification",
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
                        value: provider.live,

                        onChanged: provider.toggleLive,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  "Turn on to get LIVE notifications",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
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
