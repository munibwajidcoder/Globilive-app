import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/setting/viewmodel/privacy_switch_provider.dart';
import 'package:provider/provider.dart';

class PrivacySettingScreen extends StatefulWidget {
  const PrivacySettingScreen({super.key});

  @override
  State<PrivacySettingScreen> createState() => _PrivacySettingScreenState();
}

class _PrivacySettingScreenState extends State<PrivacySettingScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PrivacySwitchProvider>(context);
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
          "Privacy Setting",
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
              SizedBox(height: 15),
              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                minLeadingWidth: 0,
                title: Text(
                  "Hide location",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 16,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: SizedBox(
                  height: 15,
                  child: Transform.scale(
                    scale: .8,
                    child: Switch(
                      activeTrackColor: colorScheme(context).primary,
                      inactiveTrackColor: AppColors.lightgrey.withOpacity(0.6),

                      thumbColor: WidgetStatePropertyAll(
                        colorScheme(context).surface,
                      ),
                      value: provider.location,

                      onChanged: provider.toggleLocation,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  "After turning this on, your location won’t appear in Profile or your LIVE notification",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  softWrap: true,
                ),
              ),

              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                minLeadingWidth: 0,
                title: Text(
                  "Hide your videos in Nearby",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 16,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: SizedBox(
                  height: 15,
                  child: Transform.scale(
                    scale: .8,
                    child: Switch(
                      activeTrackColor: colorScheme(context).primary,
                      inactiveTrackColor: AppColors.lightgrey.withOpacity(0.6),

                      thumbColor: WidgetStatePropertyAll(
                        colorScheme(context).surface,
                      ),
                      value: provider.nearby,

                      onChanged: provider.toggleNearby,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  "After turning this on, your video won’t appear in Nearby",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  softWrap: true,
                ),
              ),

              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                minLeadingWidth: 0,
                title: Text(
                  "Hide yourself in Nearby",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 16,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: SizedBox(
                  height: 15,
                  child: Transform.scale(
                    scale: .8,
                    child: Switch(
                      activeTrackColor: colorScheme(context).primary,
                      inactiveTrackColor: AppColors.lightgrey.withOpacity(0.6),

                      thumbColor: WidgetStatePropertyAll(
                        colorScheme(context).surface,
                      ),
                      value: provider.yourSelf,

                      onChanged: provider.toggleYourself,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  "After turning this on, your won’t appear in Nearby people",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  softWrap: true,
                ),
              ),

              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                minLeadingWidth: 0,
                title: Text(
                  "Hide your recent active time",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 16,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: SizedBox(
                  height: 15,
                  child: Transform.scale(
                    scale: .8,
                    child: Switch(
                      activeTrackColor: colorScheme(context).primary,
                      inactiveTrackColor: AppColors.lightgrey.withOpacity(0.6),

                      thumbColor: WidgetStatePropertyAll(
                        colorScheme(context).surface,
                      ),
                      value: provider.recent,

                      onChanged: provider.toggleRecent,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  "After turning this on, others won’t see your recent active time",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  softWrap: true,
                ),
              ),

              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                minLeadingWidth: 0,
                title: Text(
                  "Close screenshots in Profile",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 16,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: SizedBox(
                  height: 15,
                  child: Transform.scale(
                    scale: .8,
                    child: Switch(
                      activeTrackColor: AppColors.appRed,
                      inactiveTrackColor: AppColors.lightgrey.withOpacity(0.6),

                      thumbColor: WidgetStatePropertyAll(
                        colorScheme(context).surface,
                      ),
                      value: provider.screenShot,

                      onChanged: provider.toggleScreenShot,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  "After turning this on, others could not download or screenshot your photos in Profile",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
                    color: colorScheme(context).onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  softWrap: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
