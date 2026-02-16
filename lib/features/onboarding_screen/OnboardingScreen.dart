import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import '../../core/constants/color_managers.dart';
import '../../core/constants/text_styles.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    double imageHeight = isTablet ? 400 : 280;
    double titleFontSize = isTablet ? 26 : 20;
    double bodyFontSize = isTablet ? 18 : 14;

    return IntroductionScreen(
      globalBackgroundColor: Colors.white,
      pages: [
        _buildPage(
          image: 'assets/images/Pope-Tawadros.png',
          title: " بصلوات \n قداسة البابا تواضروس الثانى",
          body:
          " بابا الإسكندرية وبطريرك الكرازة المرقسية ",
          imageHeight: imageHeight,
          titleFontSize: titleFontSize,
          bodyFontSize: bodyFontSize,
        ),
        _buildPage(
          image: 'assets/images/Bishop_Moussa.png',
          title: "تحت رعاية\n  نيافة الحبر الجليل الأنبا موسى",
          body: "أسقف عام الشباب ",
          imageHeight: imageHeight,
          titleFontSize: titleFontSize,
          bodyFontSize: bodyFontSize,
        ),
        _buildPage(
          image: 'assets/images/Bishop-Raphael.png',
          title: "  ونيافة الحبر الجليل الأنبا رافائيل",
          body: "الاسقف العام ",
          imageHeight: imageHeight,
          titleFontSize: titleFontSize,
          bodyFontSize: bodyFontSize,
        ),
        _buildPage(
          image: 'assets/images/YB.png',
          title: "اسقفية الشياب",
          body: "",
          imageHeight: imageHeight,
          titleFontSize: titleFontSize,
          bodyFontSize: bodyFontSize,
        ),
        _buildPage(
          image: 'assets/images/Tofola.png',
          title: "لجنة الطفولة\n  باسقفية الشباب",
          body: "تطبيق  كورال قيثارة كيدز",
          imageHeight: imageHeight,
          titleFontSize: titleFontSize,
          bodyFontSize: bodyFontSize,
        ),
      ],
      onDone: () {
        Navigator.of(context).pushReplacementNamed('/kLogin');
      },
      onSkip: () {
        Navigator.of(context).pushReplacementNamed('/kLogin');
      },
      showSkipButton: true,
      skip: Text("تخطي", style: TextStyles.medium),
      showBackButton: true,
      back: Text("السابق", style: TextStyles.medium),
      next: Text("التالي", style: TextStyles.medium),
      done: Text("ابدأ", style: TextStyles.semiBold),
      dotsDecorator: const DotsDecorator(
        activeColor:ColorManagers.kBlue,
        size: Size(8, 8),
        activeSize: Size(12, 12),
        spacing: EdgeInsets.symmetric(horizontal: 3),
      ),
      dotsFlex: 2,
      curve: Curves.easeInOut,
      controlsPadding: const EdgeInsets.only(bottom: 50),
      controlsMargin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  PageViewModel _buildPage({
    required String image,
    required String title,
    required String body,
    required double imageHeight,
    required double titleFontSize,
    required double bodyFontSize,
  }) {
    return PageViewModel(
      titleWidget: Column(
        children: [
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyles.bold.copyWith(
              fontSize: titleFontSize,
              color: ColorManagers.kRed,
            ),
          ),
        ],
      ),
      bodyWidget: Text(
        body,
        textAlign: TextAlign.center,
        style: TextStyles.regular.copyWith(
          fontSize: bodyFontSize,
          color: ColorManagers.kBrown
        ),
      ),
      image: Image.asset(
        image,
        height: imageHeight,
        fit: BoxFit.contain,
      ),
    );
  }
}
