import 'package:flutter/material.dart';

import 'feature_theme_module.dart';
import 'feature_theme_provider.dart';

/// Applies a [FeatureThemeModule] to everything below it.
///
/// Place this above a feature's subtree — typically in the feature's
/// `ShellRoute.builder` or module wrapper page. It reads the ambient theme, so
/// it inherits whichever brightness the app resolved and follows the app's
/// theme transition.
///
/// When no module resolves, [child] is returned untouched and the feature
/// simply uses the app theme.
class FeatureThemeScope extends StatelessWidget {
  /// Resolves the module from the ambient [FeatureThemeProvider] registry.
  ///
  /// Returns [child] unchanged when no provider is mounted or nothing is
  /// registered under [featureKey], so removing a feature from the host map
  /// cleanly reverts it to the app theme.
  const FeatureThemeScope({
    super.key,
    required String this.featureKey,
    required this.child,
  }) : module = null;

  /// Applies [module] directly, bypassing the host registry. Useful for
  /// standalone or embedded use of a feature.
  const FeatureThemeScope.withModule({
    super.key,
    required FeatureThemeModule this.module,
    required this.child,
  }) : featureKey = null;

  final String? featureKey;
  final FeatureThemeModule? module;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final String? key = featureKey;
    final FeatureThemeModule? resolved = module ??
        (key == null ? null : FeatureThemeProvider.moduleOf(context, key));

    if (resolved == null) return child;

    return Theme(
      data: resolved.apply(Theme.of(context)),
      child: child,
    );
  }
}
