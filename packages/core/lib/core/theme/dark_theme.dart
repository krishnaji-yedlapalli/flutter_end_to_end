import 'package:flutter/material.dart';

import 'app_theme_builder.dart';

class DarkTheme {
  const DarkTheme._();

  /// [context] is retained for symmetry with [LightTheme.themeData]; responsive
  /// scaling comes from `DeviceConfiguration` via
  /// `ResponsiveThemeExtension.fromDevice`.
  static ThemeData themeData(BuildContext context) =>
      AppThemeBuilder.build(brightness: Brightness.dark);
}
