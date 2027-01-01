import 'dart:ui';

import 'package:app_core/core/constants/theme_constants.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:flutter/material.dart';

/// Typography scale factors carried on [ThemeData.extensions].
///
/// This is the single source of truth for text scaling: `AppThemeBuilder`
/// builds one instance per theme and passes it to both `AppTextThemes.build`
/// and `extensions:`, so the scale used to size the [TextTheme] is the same
/// scale widgets read back via [of].
@immutable
class ResponsiveThemeExtension
    extends ThemeExtension<ResponsiveThemeExtension> {
  const ResponsiveThemeExtension({
    required this.displayScale,
    required this.headlineScale,
    required this.bodyScale,
  });

  /// Builds the scale from the current device resolution bucket, bounded by
  /// [ThemeConstants.minScaleFactor]/[ThemeConstants.maxScaleFactor].
  ///
  /// Requires `DeviceConfiguration.updateDeviceResolutionAndOrientation` to
  /// have run; `main.dart` does this inside its `OrientationBuilder` before the
  /// theme is built.
  factory ResponsiveThemeExtension.fromDevice() {
    final double base = DeviceConfiguration.getResponsiveScaleFactor().clamp(
      ThemeConstants.minScaleFactor,
      ThemeConstants.maxScaleFactor,
    );

    return ResponsiveThemeExtension(
      displayScale: base * displayMultiplier,
      headlineScale: base * headlineMultiplier,
      bodyScale: base * bodyMultiplier,
    );
  }

  /// Relative emphasis applied on top of the device scale. Set any of these to
  /// 1.0 to render that text group at its unmodified base size.
  static const double displayMultiplier = 1.2;
  static const double headlineMultiplier = 1.1;
  static const double bodyMultiplier = 1.0;

  /// Returned by [of] when no extension is registered, so a caller under a
  /// theme built outside `AppThemeBuilder` degrades instead of throwing.
  static const ResponsiveThemeExtension fallback = ResponsiveThemeExtension(
    displayScale: displayMultiplier,
    headlineScale: headlineMultiplier,
    bodyScale: bodyMultiplier,
  );

  final double displayScale;
  final double headlineScale;
  final double bodyScale;

  @override
  ResponsiveThemeExtension copyWith({
    double? displayScale,
    double? headlineScale,
    double? bodyScale,
  }) {
    return ResponsiveThemeExtension(
      displayScale: displayScale ?? this.displayScale,
      headlineScale: headlineScale ?? this.headlineScale,
      bodyScale: bodyScale ?? this.bodyScale,
    );
  }

  @override
  ResponsiveThemeExtension lerp(
    ThemeExtension<ResponsiveThemeExtension>? other,
    double t,
  ) {
    if (other is! ResponsiveThemeExtension) return this;

    return ResponsiveThemeExtension(
      displayScale: lerpDouble(displayScale, other.displayScale, t)!,
      headlineScale: lerpDouble(headlineScale, other.headlineScale, t)!,
      bodyScale: lerpDouble(bodyScale, other.bodyScale, t)!,
    );
  }

  /// The registered extension, or `null` when the ambient theme has none.
  static ResponsiveThemeExtension? maybeOf(BuildContext context) =>
      Theme.of(context).extension<ResponsiveThemeExtension>();

  /// The registered extension, falling back to [fallback] rather than throwing.
  static ResponsiveThemeExtension of(BuildContext context) =>
      maybeOf(context) ?? fallback;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ResponsiveThemeExtension &&
        other.displayScale == displayScale &&
        other.headlineScale == headlineScale &&
        other.bodyScale == bodyScale;
  }

  @override
  int get hashCode => Object.hash(displayScale, headlineScale, bodyScale);

  @override
  String toString() => 'ResponsiveThemeExtension(display: $displayScale, '
      'headline: $headlineScale, body: $bodyScale)';
}
