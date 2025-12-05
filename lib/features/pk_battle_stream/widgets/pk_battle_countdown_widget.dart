import 'dart:async';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/routes/app_routes_names.dart';

class PkBattleCountdown extends StatefulWidget {
  final int initialCountdown;
  const PkBattleCountdown({super.key, this.initialCountdown = 5});

  @override
  State<PkBattleCountdown> createState() => _PkBattleCountdownState();
}

class _PkBattleCountdownState extends State<PkBattleCountdown> {
  late int countdown;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    countdown = widget.initialCountdown;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (countdown > 1) {
        setState(() => countdown--);
      } else {
        t.cancel();
        Navigator.pushReplacementNamed(
          context,
          AppRouteNames.streamerPkMatchScreen,
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.audiolivebakground),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: colors.surface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Your PK Battle is going\nto start In",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Text(
                    "$countdown",
                    key: ValueKey(countdown),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 120,
                      fontWeight: FontWeight.bold,
                      color: colors.onPrimary,
                      shadows: [
                        Shadow(
                          blurRadius: 12,
                          color: Colors.black.withOpacity(0.4),
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
