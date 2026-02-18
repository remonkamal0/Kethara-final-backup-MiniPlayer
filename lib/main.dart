import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'App/My_App.dart';
import 'core/constants/routes_managers.dart';
import 'core/services/audio_player_service.dart';
import 'core/services/kethara_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioHandler = await AudioService.init(
    builder: () => KetharaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.tofolayb.ketharakidsteam.audio',
      androidNotificationChannelName: 'Kethara Kids Playback',
      androidNotificationOngoing: true,
    ),
  );
  AudioPlayerService.setAudioHandler(audioHandler);

  await Supabase.initialize(
    url: 'https://zgmgupplifcogdttkazw.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpnbWd1cHBsaWZjb2dkdHRrYXp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDgyODQ5MTMsImV4cCI6MjA2Mzg2MDkxM30.L4UAAkJ9uOFhrsHtAib3jOaiPqpgjyi1vOGQgizkqfw',
  );

  final prefs = await SharedPreferences.getInstance();
  final hasSeenWelcome = prefs.getBool('hasSeenWelcome') ?? false;

  final session = Supabase.instance.client.auth.currentSession;

  late final String initialRoute;

  if (!hasSeenWelcome) {
    initialRoute = RoutesName.kWelcomeScreen;
  } else if (session != null) {
    initialRoute = RoutesName.kMainNavigationScreen;
  } else {
    initialRoute = RoutesName.kLogin;
  }

  runApp(MyApp(initialRoute: initialRoute));
}
