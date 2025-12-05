import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingPage1 extends StatelessWidget {
  const OnboardingPage1({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 30),
          Image.asset(AppImages.appLogo, height: 200),
          const SizedBox(height: 24),
          Text(
            "Globilive",
            style: GoogleFonts.irishGrover(
              textStyle: textTheme(context).displayLarge?.copyWith(
                fontSize: 45,
                color: colorScheme(context).surface,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "Discover\nAmazing Content",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.buttontPink,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            "Explore a diverse library of videos and live streams, spanning comedy to music and beyond.",
            style: TextStyle(fontSize: 15, color: colorSchemeLight.surface),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
