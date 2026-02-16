import 'package:flutter/cupertino.dart';
import 'package:kethara_kids/features/Music_Player_Screen/MusicPlayerScreen.dart';
import 'package:kethara_kids/features/albums_screen/Albums_Screen.dart';
import 'package:kethara_kids/features/auth/login_screen.dart';
import 'package:kethara_kids/features/favorites_screen/Favorites_Screen.dart';
import 'package:kethara_kids/features/home_screen/Home_Screen.dart';
import 'package:kethara_kids/features/onboarding_screen/OnboardingScreen.dart';
import 'package:kethara_kids/features/settings_screen/Setting%20_Screen.dart';
import 'package:kethara_kids/features/tracks_screen/Tracks_Screen.dart';
import 'package:kethara_kids/features/welcome_screen/Welcome_Screen.dart';
import '../../features/auth/RegisterScreen.dart';
import '../../features/home_screen/custom_bottom_nav_bar_main_home_screen.dart';

class RoutesManagers{
  static Map<String, WidgetBuilder>  routes={
    RoutesName.kWelcome:(context) => const WelcomeScreen(),
    RoutesName.kOnBoardingScreen:(context) => const OnboardingScreen(),
    RoutesName.kHomeScreen:(context) => const Home(),
    RoutesName.kMainNavigationScreen:(context) => const MainNavigationScreen(),
    RoutesName.kFavoritesScreen:(context) =>  FavoritesScreen(),
    RoutesName.kTracksScreen:(context) =>  TracksScreen(),
    RoutesName.kSettingScreen:(context) => const SettingScreen(),
    RoutesName.kAlbumsScreen:(context) => const AlbumsScreen(),
    RoutesName.kMusicPlayerScreen:(context) => MusicPlayerScreen(),
    RoutesName.kLogin:(context) => Login(),
    RoutesName.kRegisterScreen:(context) => RegisterScreen(),
    RoutesName.kWelcomeScreen:(context) => WelcomeScreen(),
   };
}class RoutesName{
  static const String kWelcome="/kSplashScreen";
  static const String kOnBoardingScreen="/kOnBoardingScreen";
  static const String kHomeScreen="/kHomeScreen";
  static const String kMainNavigationScreen="/kMainNavigationScreen";
  static const String kFavoritesScreen="/kFavoritesScreen";
  static const String kTracksScreen="/kTracksScreen";
  static const String kSettingScreen="/kSettingScreen";
  static const String kAlbumsScreen="/kAlbumsScreen";
  static const String kMusicPlayerScreen="/kMusicPlayerScreen";
  static const String kLogin="/kLogin";
  static const String kRegisterScreen="/kRegisterScreen";
  static const String kWelcomeScreen="/kWelcomeScreen";
}