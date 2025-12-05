import 'package:flutter/material.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/theme/text_theme.dart';

class AppTheme {
  AppTheme._();

  factory AppTheme() {
    return instance;
  }

  static final AppTheme instance = AppTheme._();

  ThemeData get lightheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorSchemeLight,
      textTheme: appTextTheme,
    );
  }
}
