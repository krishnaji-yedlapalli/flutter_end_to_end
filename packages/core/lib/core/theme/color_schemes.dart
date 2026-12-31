import 'package:app_core/core/environment/environment.dart';
import 'package:flutter/material.dart';

/// Builds the app's [ColorScheme] for a given brightness from the active
/// flavor's seed color (see `lib/core/environment/flavor_configurations.dart`).
class AppColorSchemes {
  const AppColorSchemes._();

  static ColorScheme forBrightness(Brightness brightness, {Color? seedColor}) {
    final Color seed = seedColor ?? Environment().configuration.seedColor;

    return ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,

      // `tonalSpot` (the default) pins the primary palette's chroma to 36 and
      // puts tertiary at the seed's hue + 60 degrees, which desaturates brand
      // colors. `fidelity` keeps the seed's own chroma and derives tertiary
      // from its temperature complement.
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,

      // Even under `fidelity` the seed lands in `primaryContainer`, while
      // `primary` stays at tone 40 (light) / 80 (dark). Pin it so the app bar
      // and elevated buttons show the exact brand color.
      primary: seed,

      // Pinning `primary` voids the algorithm's contrast guarantee for the
      // pair, and the derived `onPrimary` is white — which measures 2.78:1 to
      // 4.21:1 against the current flavor seeds, under the 4.5:1 AA floor.
      onPrimary: _readableOn(seed),
    );
  }

  /// Whichever of black/white has the higher WCAG contrast against [background].
  static Color _readableOn(Color background) {
    final double luminance = background.computeLuminance();
    final double againstWhite = 1.05 / (luminance + 0.05);
    final double againstBlack = (luminance + 0.05) / 0.05;

    return againstWhite >= againstBlack ? Colors.white : Colors.black;
  }
}
