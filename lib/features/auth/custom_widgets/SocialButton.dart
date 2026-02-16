import 'package:flutter/material.dart';
import '../../../core/constants/color_managers.dart';

class SocialButton extends StatelessWidget {
  final String assetPath;
  final VoidCallback? onTap; // ✅ خليه nullable

  const SocialButton({
    super.key,
    required this.assetPath,
    this.onTap, // ✅ مش required
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // ✅ تفضل زي ما هي
      child: Container(
        width: 60,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: ColorManagers.kLightBlue,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Image.asset(
            assetPath,
            width: 24,
            height: 24,
          ),
        ),
      ),
    );
  }
}
