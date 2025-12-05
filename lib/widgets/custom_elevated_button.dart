import 'package:flutter/material.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/theme/text_theme.dart';

class CustomElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double width;
  final double height;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry padding;

  // 🔥 New properties
  final bool isIcon;
  final IconData? icon;

  const CustomElevatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = double.infinity,
    this.height = 45,
    this.borderRadius = 10.0,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.textStyle,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
    this.isIcon = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = backgroundColor ?? colorSchemeLight.primary;
    final Color fg = textColor ?? colorSchemeLight.onPrimary;
    final Color bc = borderColor ?? colorSchemeLight.primary;
    final TextStyle style =
        textStyle ??
        appTextTheme.titleMedium!.copyWith(
          color: fg,
          fontWeight: FontWeight.bold,
        );

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          side: BorderSide(color: bc, width: 1.5),
          padding: padding,
          elevation: 2,
        ),
        onPressed: onPressed,
        child: isIcon && icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(text, style: style),
                  const SizedBox(width: 8),
                  Icon(icon, color: fg, size: 20),
                ],
              )
            : Text(text, style: style),
      ),
    );
  }
}
