import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/constants/color_managers.dart';
import '../core/constants/font_managers.dart';
import '../core/constants/routes_managers.dart';

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      title: 'Kethara Kids',
      theme: ThemeData(
        fontFamily: FontManager.cairo,
        scaffoldBackgroundColor: ColorManagers.kWhite,
        primaryColor: ColorManagers.kBlue,
        useMaterial3: true,
      ),
      initialRoute: initialRoute,
      routes: RoutesManagers.routes,
    );
  }
}