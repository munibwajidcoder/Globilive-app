import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _logoAnimation;
  late final Animation<Offset> _textAnimation;
  late final Animation<double> _glowOpacity;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoAnimation = Tween<Offset>(
      begin: Offset(1.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));
    _textAnimation = Tween<Offset>(
      begin: Offset(-1.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));
    _glowOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        context.read<AuthProvider>().loadUserOnStart(context);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget buildGlowTrail({required Alignment alignment}) {
    return Align(
      alignment: alignment,
      child: FadeTransition(
        opacity: _glowOpacity,
        child: Container(
          width: 100,
          height: 8,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppColors.appPink.withOpacity(0.6),
                colorScheme(context).surface.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.splashBgImage),
            fit: BoxFit.cover,
          ),
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SlideTransition(
                  position: _logoAnimation,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      buildGlowTrail(alignment: Alignment.centerRight),
                      Image.asset(AppImages.appLogo, width: 140, height: 140),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SlideTransition(
                  position: _textAnimation,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      buildGlowTrail(alignment: Alignment.centerLeft),
                      Text(
                        "Globilive",
                        style: GoogleFonts.irishGrover(
                          textStyle: textTheme(context).displayLarge?.copyWith(
                            fontSize: 45,
                            color: colorScheme(context).surface,
                            shadows: [
                              Shadow(
                                color: Colors.purpleAccent.withOpacity(0.6),
                                blurRadius: 18,
                                offset: Offset(0, 0),
                              ),
                              Shadow(
                                color: Colors.pinkAccent.withOpacity(0.4),
                                blurRadius: 32,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
