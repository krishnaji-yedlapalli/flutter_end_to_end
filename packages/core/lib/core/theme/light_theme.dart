import 'package:flutter/material.dart';

import 'app_theme_builder.dart';

class LightTheme {
  const LightTheme._();

  /// [context] is retained for API compatibility with existing call sites;
  /// responsive scaling now comes from `DeviceConfiguration` via
  /// `ResponsiveThemeExtension.fromDevice`.
  static ThemeData themeData(BuildContext context) =>
      AppThemeBuilder.build(brightness: Brightness.light);
}
