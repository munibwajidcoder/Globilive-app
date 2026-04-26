import 'package:flutter/material.dart';
import 'package:globilive/features/agency/view/agencies_list_screen.dart';
import 'package:globilive/features/agency/view/agency_screen.dart';
import 'package:globilive/features/audio_live_stream/view/select_seats_audio_stream_screen.dart';
import 'package:globilive/features/audio_live_stream/view/streamer/streamer_audio_live_stream_screen.dart';
import 'package:globilive/features/audio_live_stream/view/viewer/viewer_audio_live_stream_screen.dart';
import 'package:globilive/features/chat/view/call_screen.dart';
import 'package:globilive/features/chat/view/incoming_call_screen.dart';
import 'package:globilive/features/common/coming_soon_screen.dart';
import 'package:globilive/features/multi_guest_stream/view/streamer/streamer_multi_guest_live_stream_screen.dart';
import 'package:globilive/features/multi_guest_stream/view/viewer/viewer_multi_guest_live_stream_screen.dart';
import 'package:globilive/features/pk_battle_stream/models/matchmodal.dart';
import 'package:globilive/features/pk_battle_stream/view/viewer/viewer_pk_match_screen.dart';
import 'package:globilive/features/pk_battle_stream/view/viewer/viewer_pk_matches_list_screen.dart';
import 'package:globilive/features/single_live_stream/view/streamer/streamer_single_live_stream_screen.dart';
import 'package:globilive/features/agency/view/ranking_list_screen.dart'
    show RankingListScreen;
import 'package:globilive/features/agency/view/stream_hours_screen.dart';
import 'package:globilive/features/agency/view/task_management_screen.dart';
import 'package:globilive/features/agency/view/view_all_creators_screen.dart';
import 'package:globilive/features/single_live_stream/view/viewer/viewer_single_live_stream_screen.dart';
import 'package:globilive/features/auth/view/forget_password_screen.dart';
import 'package:globilive/features/auth/view/personal_data_screen.dart';
import 'package:globilive/features/auth/view/sign_in_screen.dart';
import 'package:globilive/features/auth/view/sign_up_screen.dart';
import 'package:globilive/features/bottomnav/view/bottom_nav_screen.dart';
import 'package:globilive/features/chat/view/chat_room_screen.dart';
import 'package:globilive/features/chat/view/chats_screen.dart';
import 'package:globilive/features/explore/models/stream_model.dart';
import 'package:globilive/features/explore/view/explore_screen.dart';
import 'package:globilive/features/onboarding/view/on_boarding_screen.dart';
import 'package:globilive/features/onboarding/view/splash_screen.dart';
import 'package:globilive/features/onboarding/view/terms_services_screen.dart';
import 'package:globilive/features/pk_battle_stream/view/streamer/streamer_pk_match_screen.dart';
import 'package:globilive/features/setting/view/blocked_users_screen.dart';
import 'package:globilive/features/setting/view/call_setting_screen.dart';
import 'package:globilive/features/setting/view/connected_acc_screen.dart';
import 'package:globilive/features/setting/view/notification_setting_screen.dart';
import 'package:globilive/features/setting/view/privacy_setting_screen.dart';
import 'package:globilive/features/setting/view/setting_screen.dart';
import 'package:globilive/features/short_video/view/camera_preview_screen.dart';
import 'package:globilive/features/short_video/view/select_sound_screen.dart';
import 'package:globilive/features/store/view/agent_store_screen.dart';
import 'package:globilive/features/store/view/coin_store.dart';
import 'package:globilive/features/store/view/store_screen.dart';
import 'package:globilive/features/user_profile/view/bag_screen.dart';
import 'package:globilive/features/user_profile/view/career_screen.dart';
import 'package:globilive/features/user_profile/view/edit_profile_screen.dart';
import 'package:globilive/features/user_profile/view/education_screen.dart';
import 'package:globilive/features/user_profile/view/faqs_screen.dart';
import 'package:globilive/features/user_profile/view/follow_us_screen.dart';
import 'package:globilive/features/user_profile/view/host_application_screen.dart';
import 'package:globilive/features/user_profile/view/invite_friends_screen.dart';
import 'package:globilive/features/user_profile/view/level_screen.dart';
import 'package:globilive/features/user_profile/view/my_moments_screen.dart';
import 'package:globilive/features/user_profile/view/preference_screen.dart';
import 'package:globilive/features/user_profile/view/social_links_screen.dart';
import 'package:globilive/features/vip_store/view/vip_store_screen.dart';
import 'package:globilive/features/vip_sub/view/sub_vip_screen.dart';
import 'package:globilive/features/wallet/view/convert_screen.dart';
import 'package:globilive/features/wallet/view/transaction_screen.dart';
import 'package:globilive/features/wallet/view/wallet_screen.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/routes/routes_transition.dart';
import 'package:globilive/features/user_profile/view/user_search_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      //!----------------------- OnBoarding Routes--------------------------------------

      case AppRouteNames.splashScreen:
        return SlidePageRoute(page: SplashScreen(), settings: settings);
      case AppRouteNames.onBoardingScreen:
        return SlidePageRoute(page: OnBoardingScreen(), settings: settings);
      case AppRouteNames.termsServicesScreen:
        return SlidePageRoute(page: TermsServicesScreen(), settings: settings);

      //!----------------------- Auth Routes--------------------------------------

      case AppRouteNames.signInScreen:
        return SlidePageRoute(page: SignInScreen(), settings: settings);
      case AppRouteNames.signUpScreen:
        return SlidePageRoute(page: SignUpScreen(), settings: settings);
      case AppRouteNames.personalDataScreen:
        return SlidePageRoute(page: PersonalDataScreen(), settings: settings);
      case AppRouteNames.forgetPasswordScreen:
        return SlidePageRoute(page: ForgetPasswordScreen(), settings: settings);

      //!----------------------- Profile Routes--------------------------------------

      case AppRouteNames.myMomentsScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MyMomentsScreen(
            userModel: args?['userModel'],
            isUserProfile: args?['isUserProfile'] ?? true,
            initialIsFollowing: args?['isFollowing'] ?? false,
          ),
        );

      case AppRouteNames.editProfileScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: EditProfileScreen(userModel: args?['userModel']),
          settings: settings,
        );
      case AppRouteNames.educationScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: EducationScreen(
            initialEducation: args?['educationEntries'] ?? [],
          ),
          settings: settings,
        );
      case AppRouteNames.careerScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: CareerScreen(initialCareer: args?['careerEntries'] ?? []),
          settings: settings,
        );
      case AppRouteNames.socialLinksScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: SocialLinksScreen(
            existingLinks:
                (args?['existingLinks'] as Map<String, String>?) ?? {},
          ),
          settings: settings,
        );

      case AppRouteNames.preferenceScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: PreferenceScreen(
            existingRegions: args?['existingRegions'] ?? [],
          ),
          settings: settings,
        );
      case AppRouteNames.hostApplicationScreen:
        return SlidePageRoute(
          page: HostApplicationScreen(),
          settings: settings,
        );
      case AppRouteNames.inviteFriendsScreen:
        return SlidePageRoute(page: InviteFriendsScreen(), settings: settings);
      case AppRouteNames.myBagScreen:
        return SlidePageRoute(page: MyBagScreen(), settings: settings);
      case AppRouteNames.followUsScreen:
        return SlidePageRoute(page: FollowUsScreen(), settings: settings);
      case AppRouteNames.levelScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        final userId = args?['userId'] as String?;
        return SlidePageRoute(
          page: LevelsScreen(userId: userId),
          settings: settings,
        );
      case AppRouteNames.faqsScreen:
        return SlidePageRoute(page: FaqsScreen(), settings: settings);

      //!-------------------------------bottomNav route-------------------------

      case AppRouteNames.bottomNavScreen:
        final args = settings.arguments;
        final initialIndex = (args is int) ? args : 0;
        return SlidePageRoute(
          page: BottomNavigationScreen(initialIndex: initialIndex),
          settings: settings,
        );

      //!-------------------------------chat Routes------------------------
      case AppRouteNames.chatsScreen:
        return SlidePageRoute(page: ChatsScreen(), settings: settings);
      case AppRouteNames.chatRoomScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: ChatRoomScreen(
            chatId: args?['chatId'] ?? '',
            receiverId: args?['receiverId'] ?? '',
            receiverName: args?['receiverName'] ?? '',
            receiverProfileImage: args?['receiverProfileImage'] ?? '',
          ),
          settings: settings,
        );
      case AppRouteNames.callScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: CallScreen(
            chatId: args?['chatId'] ?? '',
            receiverID: args?['receiverID'] ?? '',
            receiverName: args?['receiverName'] ?? '',
            receiverProfileImage: args?['receiverProfileImage'],
            token: args?['token'] ?? '',
            isVideo: args?['isVideo'] ?? false,
            isInitiator: args?['isInitiator'] ?? false,
            channelId: args?['channelId'] ?? '',
          ),
          settings: settings,
        );
      case AppRouteNames.incomingCallScreen:
        final args = settings.arguments as Map<String, dynamic>;
        return SlidePageRoute(
          page: IncomingCallScreen(callData: args),
          settings: settings,
        );

      //!--------------------------------setting Routes-------------------

      case AppRouteNames.settingScreen:
        return SlidePageRoute(page: SettingScreen(), settings: settings);
      case AppRouteNames.privacySettingScreen:
        return SlidePageRoute(page: PrivacySettingScreen(), settings: settings);
      case AppRouteNames.callSettingScreen:
        return SlidePageRoute(page: CallSettingScreen(), settings: settings);
      case AppRouteNames.notificationSettingScreen:
        return SlidePageRoute(
          page: NotificationSettingScreen(),
          settings: settings,
        );
      case AppRouteNames.connectedAccScreen:
        return SlidePageRoute(page: ConnectedAccScreen(), settings: settings);
      case AppRouteNames.blockedUsersScreem:
        return SlidePageRoute(page: BlockedUsersScreen(), settings: settings);

      //!----------------------------------Wallet routes---------------------

      case AppRouteNames.walletScreen:
        return SlidePageRoute(page: WalletScreen(), settings: settings);
      case AppRouteNames.transactionScreen:
        final args = settings.arguments;
        bool showPayout = false;
        if (args is Map<String, dynamic> && args['showPayout'] is bool) {
          showPayout = args['showPayout'] as bool;
        }
        return SlidePageRoute(
          page: TransactionScreen(showPayout: showPayout),
          settings: settings,
        );
      case AppRouteNames.convertScreen:
        return SlidePageRoute(page: ConvertScreen(), settings: settings);

      //!-------------------------------Vip Routes------------------------

      case AppRouteNames.vipSubScreen:
        return SlidePageRoute(page: VipSubScreen(), settings: settings);

      //!------------------------------Agency Routes------------------------

      case AppRouteNames.agencyScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: AgencyScreen(
            isJoinedAgency: args?['isJoinedAgency'] ?? true,
            agencyId: args?['agencyId'],
          ),
          settings: settings,
        );
      case AppRouteNames.streamHoursScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: StreamHoursScreen(agencyId: args?['agencyId'] ?? ''),
          settings: settings,
        );
      case AppRouteNames.rankingListScreen:
        return SlidePageRoute(page: RankingListScreen(), settings: settings);
      case AppRouteNames.viewAllCreatorsScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return SlidePageRoute(
          page: ViewAllCreatorsScreen(
            agencyId: args?['agencyId'],
            hasJoinedAgency: args?['hasJoinedAgency'] ?? true,
          ),
          settings: settings,
        );
      case AppRouteNames.taskManagementScreen:
        return SlidePageRoute(page: TaskManagementScreen(), settings: settings);
      case AppRouteNames.agenciesListScreen:
        return SlidePageRoute(page: AgenciesListScreen(), settings: settings);

      //!-------------------------------short video Routes-------------------------

      case AppRouteNames.cameraPreviewScreen:
        return SlidePageRoute(page: CameraPreviewScreen(), settings: settings);
      case AppRouteNames.selectSoundScreen:
        return SlidePageRoute(page: SelectSoundScreen(), settings: settings);

      //!-------------------------------PK Routes----------------------------------

      case AppRouteNames.viewerPkMatchesListScreen:
        return SlidePageRoute(
          page: ViewerPkMatchesListScreen(matchups: <Matchup>[]),
          settings: settings,
        );
      case AppRouteNames.streamerPkMatchScreen:
        return SlidePageRoute(
          page: StreamerPkMatchScreen(),
          settings: settings,
        );
      case AppRouteNames.viewerPkMatchScreen:
        final stream = settings.arguments as StreamModel;
        return SlidePageRoute(
          page: ViewerPkMatchScreen(stream: stream),
          settings: settings,
        );

      //!-------------------------------VIP Store Routes-------------------------------

      case AppRouteNames.vipStoreScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        final showAsStore = args?['showAsStore'] as bool? ?? false;
        return SlidePageRoute(
          page: VipStoreScreen(showAsStore: showAsStore),
          settings: settings,
        );

      //!-------------------------------Store Routes-------------------------------

      case AppRouteNames.storeScreen:
        return SlidePageRoute(page: StoreScreen(), settings: settings);
      case AppRouteNames.agentStoreScreen:
        return SlidePageRoute(page: AgentStoreScreen(), settings: settings);
      case AppRouteNames.coinStore:
        return SlidePageRoute(page: CoinStoreScreen(), settings: settings);

      //!-------------------------------Audio Live Routes------------------------

      case AppRouteNames.selectSeatsAudioStreamScreen:
        return SlidePageRoute(
          page: SelectSeatsAudioStreamScreen(),
          settings: settings,
        );
      case AppRouteNames.streamerAudioLiveStreamScreen:
        return SlidePageRoute(
          page: StreamerAudioLiveStreamScreen(),
          settings: settings,
        );
      case AppRouteNames.viewerAudioLiveStreamScreen:
        return SlidePageRoute(
          page: ViewerAudioLiveStreamScreen(),
          settings: settings,
        );

      //!--------------------------Explore Section Route------------------------------------

      case AppRouteNames.exploreScreen:
        return SlidePageRoute(page: ExploreScreen(), settings: settings);

      //!--------------------------Search Route------------------------------------
      case AppRouteNames.userSearchScreen:
        return SlidePageRoute(page: UserSearchScreen(), settings: settings);

      //!----------------------- Single Video Live Stream Routes------------------------------

      case AppRouteNames.streamerSingleLiveStreamScreen:
        return SlidePageRoute(
          page: StreamerSIngleLiveStreamScreen(),
          settings: settings,
        );

      case AppRouteNames.viewerSingleLiveStreamScreen:
        final stream = settings.arguments as StreamModel;
        return SlidePageRoute(
          page: ViewerSIngleLiveStreamScreen(stream: stream),
          settings: settings,
        );

      //!----------------------- Multi Guest Live Stream Routes------------------------------

      case AppRouteNames.streamerMultiGuestLiveStreamscreen:
        return SlidePageRoute(
          page: StreamerMultiGuestLiveStreamScreen(),
          settings: settings,
        );
      case AppRouteNames.viewerMultiGuestLiveStreamscreen:
        return SlidePageRoute(
          page: ViewerMultiGuestLiveStreamScreen(),
          settings: settings,
        );

      //!----------------------- Coming Soon Routes------------------------------
      case AppRouteNames.comingSoonScreen:
        return SlidePageRoute(page: ComingSoonScreen(), settings: settings);

      //!--------------------------Default Route------------------------------------
      default:
        return SlidePageRoute(page: TermsServicesScreen(), settings: settings);
    }
  }
}
