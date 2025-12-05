import 'package:flutter/material.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/theme/text_theme.dart';


class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final bool enabled;
  final double height;

  const PasswordTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.validator,
    this.enabled = true,
    this.height = 45,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _obscureText,
      enabled: widget.enabled,
      style: appTextTheme.bodyLarge?.copyWith(
        color: colorSchemeLight.onSurface,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hintText,
        hintStyle: appTextTheme.bodyMedium?.copyWith(
          color: colorSchemeLight.outline,
        ),
        prefixIcon: Icon(
          Icons.lock_outline,
          color: colorSchemeLight.outline,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: colorSchemeLight.outline,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        ),
        filled: true,
        fillColor: colorSchemeLight.surface,
        
        contentPadding: EdgeInsets.symmetric(
          vertical: (widget.height - 20) / 2, 
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorStyle: const TextStyle(
          fontSize: 12,
          height: 1, 
        ),
      ),
    );
  }
}
