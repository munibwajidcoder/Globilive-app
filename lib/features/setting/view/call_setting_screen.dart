import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/setting/viewmodel/call_switch_provider.dart';
import 'package:provider/provider.dart';

class CallSettingScreen extends StatefulWidget {
  const CallSettingScreen({super.key});

  @override
  State<CallSettingScreen> createState() => _CallSettingScreenState();
}

class _CallSettingScreenState extends State<CallSettingScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CallSwitchProvider>(context);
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
          "Call Setting",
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 15),
              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                minLeadingWidth: 0,
                title: Text(
                  "Call Notification",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 19,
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
                  "After turning this on, your call would appear in Phone or your LIVE notification",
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
                  "Vibration",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 19,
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
                  "After turning this on, Vibrate mobile during  calls",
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
                  "Audio/Video Settings",
                  style: textTheme(context).bodyMedium?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: colorScheme(context).onSurface,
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
                  "After turning this on, you will able to audio and vedio calls",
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
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  "Micro Phone Setting",
                  style: textTheme(context).bodyMedium?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: colorScheme(context).onSurface,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
                minTileHeight: 39,
                minLeadingWidth: 0,
                title: Text(
                  "Enable Micro Phone",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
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
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
                minTileHeight: 30,
                minLeadingWidth: 0,
                title: Text(
                  "Enable Camera",
                  style: textTheme(context).bodySmall?.copyWith(
                    fontSize: 14,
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
            ],
          ),
        ),
      ),
    );
  }
}
