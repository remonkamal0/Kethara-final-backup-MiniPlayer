import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/color_managers.dart';
import '../../core/constants/height_values_managers.dart';
import '../../core/constants/strings_values_managers.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _navigateAndSave(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenWelcome', true);
    Navigator.of(context).pushReplacementNamed('/kOnBoardingScreen');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: HeightValuesManagers.h30),
              Column(
                children: [
                  Lottie.asset('assets/images/logo_kids.json',height: 200,width: 200),
                  const SizedBox(height: HeightValuesManagers.h20),
                  const Text(
                    'اهلا بيك فى كورال قيثارة كيدز',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                   SizedBox(height: HeightValuesManagers.h10),
                  const Text(
                    'تعال نسمع احلى ترانيم روحية',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:  ColorManagers.kBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _navigateAndSave(context),
                  child:  Text(
                    StringsValuesManagers.WelcomeScreenTitle,
                    style: TextStyle(
                      color: ColorManagers.kWhite,
                      fontWeight: FontWeight.bold,                      fontSize: 16,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
