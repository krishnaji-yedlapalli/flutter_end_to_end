import 'package:app_core/core/theme/feature_theme_module.dart';
import 'package:flutter/material.dart';

import 'schools_theme_extension.dart';

/// The Schools feature's theme contribution.
///
/// Contributes [SchoolsThemeExtension] and overrides no standard [ThemeData]
/// slots, so the feature inherits the app's look and only adds its own tokens.
class SchoolsThemeModule extends FeatureThemeModule {
  const SchoolsThemeModule();

  /// Key this module is registered under in the host registry.
  static const String featureKey = 'schools';

  /// The explicit `<dynamic>` is required — `ThemeExtension` is F-bounded
  /// (`ThemeExtension<T extends ThemeExtension<T>>`), so writing it bare
  /// instantiates to `ThemeExtension<ThemeExtension<dynamic>>` and will not
  /// accept the entries from `ThemeData.extensions`.
  @override
  List<ThemeExtension<dynamic>> extensionsFor(ThemeData base) => [
        SchoolsThemeExtension.fromBase(base),
      ];
}
