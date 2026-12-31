import 'package:app_core/core/theme/feature_theme_module.dart';
import 'package:schools/core/theme/schools_theme_module.dart';

/// Per-feature theme contributions, registered by the host.
///
/// `app_core` defines the [FeatureThemeModule] contract but cannot import
/// feature packages, so the concrete wiring lives here — mirroring
/// `Routing.featureRoutes` in `lib/core/routing/routing.dart`.
///
/// Removing an entry reverts that feature to the app-wide theme without any
/// change inside the feature package. Features with no entry are unaffected.
const Map<String, FeatureThemeModule> featureThemes = <String, FeatureThemeModule>{
  SchoolsThemeModule.featureKey: SchoolsThemeModule(),
};
