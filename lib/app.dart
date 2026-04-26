import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/theme/app_theme.dart';
import 'package:globilive/features/chat/view/incoming_call_screen.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/giftstab_provider.dart';
import 'package:globilive/features/pk_battle_stream/viewmodel/pk_match_screen_provider.dart';
import 'package:globilive/features/setting/viewmodel/call_switch_provider.dart';
import 'package:globilive/features/setting/viewmodel/notification_switch_provider.dart';
import 'package:globilive/features/setting/viewmodel/privacy_switch_provider.dart';
import 'package:globilive/features/setting/viewmodel/remove_user_blocked.dart';
import 'package:globilive/firebase_services/providers/agency_provider.dart';
import 'package:globilive/firebase_services/providers/call_provider.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:globilive/features/short_video/viewmodel/camera_provider.dart';
import 'package:globilive/features/short_video/viewmodel/comment_provider.dart';
import 'package:globilive/features/short_video/viewmodel/favourite_provider.dart';
import 'package:globilive/features/short_video/viewmodel/following_provider.dart';
import 'package:globilive/features/short_video/viewmodel/for_you_provider.dart';
import 'package:globilive/features/short_video/viewmodel/explore_provider.dart';
import 'package:globilive/features/short_video/viewmodel/stem_provider.dart';
import 'package:globilive/features/short_video/viewmodel/share_provider.dart';
import 'package:globilive/features/short_video/viewmodel/tab_provider.dart';
import 'package:globilive/features/short_video/viewmodel/time_selection_peovider.dart';
import 'package:globilive/features/single_live_stream/viewmodel/single_live_stream_provider.dart';
import 'package:globilive/features/user_profile/data/user_data.dart';
import 'package:globilive/features/user_profile/viewmodel/profile_controller.dart';
import 'package:globilive/features/user_profile/viewmodel/share_provider.dart';
import 'package:globilive/features/wallet/viewmodel/timer_provider.dart';
import 'package:globilive/features/agency/viewmodel/toggle_provider.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';
import 'package:globilive/firebase_services/providers/chat_provider.dart';
import 'package:globilive/firebase_services/providers/edit_profile_provider.dart';
import 'package:globilive/firebase_services/providers/follow_friends_provider.dart';
import 'package:globilive/firebase_services/providers/recording_provider.dart';
import 'package:globilive/firebase_services/providers/shorts_provider.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/firebase_services/services/audio_player.dart';
import 'package:globilive/firebase_services/services/call_listener_service_new.dart';
import 'package:globilive/firebase_services/services/firebase_messaging_services.dart';
import 'package:globilive/firebase_services/providers/media_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/routes/routes.dart';
import 'package:globilive/widgets/custom_global_loader.dart';
import 'package:globilive/firebase_services/providers/live_stream_provider.dart';
import 'package:provider/provider.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void dispose() {
    CallListenerService.dispose();
    FirebaseMessagingServices.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ToggleProvider()),
        ChangeNotifierProvider(create: (_) => ShareProvider()),
        ChangeNotifierProvider(create: (_) => EditProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => PrivacySwitchProvider()),
        ChangeNotifierProvider(create: (_) => CallSwitchProvider()),
        ChangeNotifierProvider(create: (_) => BlockedUsersProvider()),
        ChangeNotifierProvider(create: (_) => CameraProvider()),
        ChangeNotifierProvider(create: (_) => CommentProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => FollowingProvider()),
        ChangeNotifierProvider(create: (_) => ForYouProvider()),
        ChangeNotifierProvider(create: (_) => ExploreProvider()),
        ChangeNotifierProvider(create: (_) => StemProvider()),
        ChangeNotifierProvider(create: (_) => SharesProvider()),
        ChangeNotifierProvider(create: (_) => TabProvider()),
        ChangeNotifierProvider(create: (_) => TimeSelectionProvider()),
        ChangeNotifierProvider(create: (_) => GiftTabProvider()),
        ChangeNotifierProvider(create: (_) => PkMatchProvider()),
        ChangeNotifierProvider(create: (_) => SingleLiveStreamProvider()),
        ChangeNotifierProvider(create: (_) => UserManager()..initialize()),
        ChangeNotifierProvider(create: (_) => FollowFriendsProvider()),
        ChangeNotifierProvider(create: (_) => AgencyProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => AudioPlayerService()),
        ChangeNotifierProvider(create: (context) => CallProvider(context)),
        ChangeNotifierProvider(create: (_) => CameraStateProvider()),
        ChangeNotifierProvider(create: (_) => RecordingProvider()),
        ChangeNotifierProvider(create: (_) => MediaProvider()),
        ChangeNotifierProvider(create: (_) => ShortsProvider()),
        // ChangeNotifierProvider(create: (_) => MultiGuestChatProvider()),
        // ChangeNotifierProvider(create: (_) => MultiGuestCreateRoomProvider()),
        // ChangeNotifierProvider(create: (_) => ProfileBottomSheetProvider()),
        ChangeNotifierProvider(
          create: (_) => TabTimerProvider(
            diamondStartTime: const Duration(
              hours: 20,
              minutes: 15,
              seconds: 35,
            ),
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LiveStreamProvider()),
        ChangeNotifierProvider(
          create: (_) =>
              ProfileController(userProfile: getDefaultUserProfile()),
        ),
      ],
      child: MaterialApp(
        title: 'Globilive',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: scaffoldMessengerKey,
        theme: AppTheme.instance.lightheme,
        initialRoute: AppRouteNames.splashScreen,
        navigatorKey: NavigationService.navigatorKey,
        navigatorObservers: [NavigationService.routeObserver],
        onGenerateRoute: AppRoutes.generateRoute,
        routes: {
          AppRouteNames.incomingCallScreen: (context) {
            final route = ModalRoute.of(context);
            final arguments =
                route?.settings.arguments as Map<String, dynamic>? ?? {};
            return IncomingCallScreen(callData: arguments);
          },
        },

        builder: (context, child) {
          final userManager = context.read<UserManager>();
          if (userManager.currentUser != null) {
            CallListenerService.initialize(context);
          }
          final auth = context.watch<AuthProvider>();
          return Stack(
            children: [
              child!,
              IgnorePointer(
                ignoring: !auth.isLoading,
                child: CustomGlobalLoader(isLoading: auth.isLoading),
              ),
            ],
          );
        },
      ),
    );
  }
}
