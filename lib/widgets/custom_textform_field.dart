import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/theme/text_theme.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool enabled;
  final TextStyle? hintTextStyle;
  final bool readOnly;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final double height;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final double? textSize;
  final Function(String)? onChanged;
  final VoidCallback? onTap;
  final bool filled;
  final Color? fillColor;
  final Color? hintColor;
  final double? hintSize;

  /// NEW PROPERTIES
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  const CustomTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.readOnly = false,
    this.hintTextStyle,
    this.prefixIcon,
    this.suffixIcon,
    this.height = 45,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.textSize,
    this.onChanged,
    this.onTap,
    this.filled = true,
    this.fillColor,
    this.hintColor,
    this.hintSize,
    this.inputFormatters,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = backgroundColor ?? colorSchemeLight.surface;
    final Color brColor = borderColor ?? Colors.transparent;
    final Color txtColor = textColor ?? colorSchemeLight.onSurface;
    final double txtSize = textSize ?? appTextTheme.bodyLarge?.fontSize ?? 14.0;

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      style: appTextTheme.bodyLarge?.copyWith(
        color: txtColor,
        fontSize: txtSize,
      ),
      decoration: InputDecoration(
        counterText: '', // hides the default maxLength counter
        labelText: (labelText != null && labelText!.isNotEmpty)
            ? labelText
            : null,
        labelStyle: appTextTheme.bodyMedium?.copyWith(
          color: colorSchemeLight.outline,
        ),
        hintText: hintText,
        hintStyle:
            hintTextStyle ??
            appTextTheme.bodyMedium?.copyWith(
              color: hintColor ?? colorSchemeLight.outline,
              fontSize: hintSize ?? 14.0,
            ),
        isDense: true,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: filled,
        fillColor: fillColor ?? bgColor,
        contentPadding: EdgeInsets.symmetric(
          vertical: (height - 20) / 2,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: brColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: brColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: brColor, width: 1.5),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
