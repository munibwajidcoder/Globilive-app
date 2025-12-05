import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';

class GlassContainer extends StatelessWidget {
  final double ? width;
  final double ? height;
  final double borderRadius;
  final Widget? child;
  final EdgeInsets padding;
  final Color? color;
  final double blur;
  final Border? border;
  final bool isGradient;

  const GlassContainer({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 20,
    this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.blur = 15.0,
    this.border,
    this.isGradient = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border:
            border ??
            Border.all(color: colorScheme(context).surface, width: 1.5),
        color: isGradient
            ? null
            : (color ?? colorScheme(context).surface.withOpacity(0.1)),
        gradient: isGradient
            ? LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  colorScheme(context).surface.withOpacity(0.95),
                  colorScheme(context).surface.withOpacity(0.05),
                ],
              )
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: child,
        ),
      ),
    );
  }
}
