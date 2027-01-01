# app_core

Core infrastructure package shared by all feature modules in the Flutter End to End monorepo.

## Overview

`app_core` provides the foundational services, utilities, and configurations that every feature module depends on. It consolidates analytics/error handling, database infrastructure, routing, theming, IoT/kiosk controllers, connectivity management, and localization into a single shared package so that features remain focused on their domain logic.

## Package Structure

```
packages/core/
├── lib/
│   ├── analytics_exception_handler/   # Error reporting & analytics
│   │   ├── analytics_logging.dart
│   │   ├── custom_exception.dart
│   │   ├── error_reporting.dart
│   │   └── exception_handler.dart
│   ├── core/                          # App-wide infrastructure
│   │   ├── common/                    # Shared base classes, logger
│   │   ├── constants/                 # Responsive & theme constants
│   │   ├── data/                      # Data layer infrastructure
│   │   │   ├── cache/                 # Caching layer
│   │   │   ├── db/                    # SQLite DB config, handlers, queries
│   │   │   ├── interceptors/          # Dio interceptors
│   │   │   ├── models/                # Core data models
│   │   │   ├── network/               # Network layer
│   │   │   ├── strategy/              # Data strategies
│   │   │   ├── token/                 # Token management
│   │   │   └── utils/                 # Service enums, typedefs
│   │   ├── device/                    # Device config & capabilities
│   │   ├── environment/               # Flavor/environment configuration
│   │   ├── extensions/                # Dart extension methods
│   │   ├── firebase/                  # Firebase init, analytics, services
│   │   ├── kiosk/                     # Raspberry Pi kiosk controllers
│   │   │   ├── controllers/           # Backlight, window, gesture
│   │   │   ├── platform/             # Platform-specific kiosk code
│   │   │   └── services/             # Kiosk service abstractions
│   │   ├── local_server/              # Shelf-based local HTTP server
│   │   ├── mixins/                    # Shared mixins (date, validators)
│   │   ├── platform/                  # Platform-specific code (web, embedded)
│   │   ├── routing/                   # GoRouter setup & navigation
│   │   ├── splash/                    # Splash screen
│   │   ├── theme/                     # Material 3 theme definitions
│   │   └── utils/                     # Connectivity, helpers, type defs
│   └── l10n/                          # Localization (ARB + generated)
│       ├── app_en.arb
│       ├── app_es.arb
│       ├── app_he.arb
│       ├── app_hi.arb
│       └── app_localizations*.dart    # Generated localization code
└── pubspec.yaml
```

## Public API

### Analytics & Exception Handling

- `analytics_exception_handler/exception_handler.dart` — Singleton `ExceptionHandler` for Dio and network error handling with toast notifications
- `analytics_exception_handler/error_reporting.dart` — `ReportError` utility for logging errors to Crashlytics
- `analytics_exception_handler/custom_exception.dart` — Custom exception types (e.g., `OfflineException`)
- `analytics_exception_handler/analytics_logging.dart` — Analytics event logging

### Database & Offline

- `core/data/db/db_handler.dart` — SQLite database handler abstraction
- `core/data/db/db_handler_registry.dart` — Registry for module-specific DB handlers
- `core/data/db/db_config_repository.dart` — Database configuration repository
- `core/data/db/offline_handler.dart` — Offline queue and sync management
- `core/data/db/offline_injection_module.dart` — DI module for offline infrastructure
- `core/data/db/cubit/db_config_cubit.dart` — BLoC/Cubit for DB configuration state
- `core/data/db/queries/*.sql` — SQL query files for table creation

### Networking

- `core/data/base_service.dart` — Base Dio service with interceptors
- `core/data/urls.dart` — API URL constants
- `core/data/interceptors/` — Dio request/response interceptors
- `core/data/cache/` — Response caching layer
- `core/data/network/` — Network configuration
- `core/data/token/` — Token storage and refresh

### Routing

- `core/routing/routing_exports.dart` — Barrel export for all routing utilities
- `core/routing/navigation_keys.dart` — Global navigator keys
- `core/routing/navigation_utils.dart` — Navigation helper methods
- `core/routing/router_helper.dart` — GoRouter configuration helper
- `core/routing/route_constants.dart` — Named route constants
- `core/notifications/local_notification_service.dart` — Local display and tap callbacks. The host validates destinations and owns navigation.

### Theming

Light and dark are produced by a **single code path**. `AppThemeBuilder.build` takes a `Brightness`, resolves the matching `ColorScheme`, and assembles every component theme from it — so adding a component theme covers both brightnesses at once and dark cannot drift from light.

- `core/theme/app_theme_builder.dart` — `AppThemeBuilder.build({required Brightness, Color? seedColor})`, the single assembly point for `ThemeData`
- `core/theme/theme.dart` — `CustomTheme` facade (`lightThemeData(context)` / `darkThemeData(context)`) plus the barrel exports
- `core/theme/light_theme.dart`, `core/theme/dark_theme.dart` — thin delegations to `AppThemeBuilder`
- `core/theme/color_schemes.dart` — `AppColorSchemes.forBrightness`, the seeded `ColorScheme` (see Color generation below)
- `core/theme/text_themes.dart` — `AppTextThemes.build({colorScheme, scale})`, typography driven by the scheme and the responsive scale
- `core/theme/component_themes/` — per-component factories (app bar, buttons, cards, navigation rail, data table, dialog/snackbar/banner/dropdown/icon). **Every factory takes a `ColorScheme`** and derives its colors from it; none hold hardcoded light-mode colors
- `core/extensions/responsive_theme_extension.dart` — `ResponsiveThemeExtension`, the single source of typography scale, registered on both themes

#### Color generation

Schemes are generated from the active flavor's `seedColor` (`AppConfiguration.seedColor`), with two deliberate departures from a plain `ColorScheme.fromSeed`:

- **`DynamicSchemeVariant.fidelity`** instead of the default `tonalSpot`. `tonalSpot` pins the primary palette's chroma to 36 and places tertiary at the seed's hue + 60°, which desaturates brand colors and sends accents to an unrelated hue. `fidelity` keeps the seed's own chroma and derives tertiary from its temperature complement.
- **`primary` pinned to the seed.** Even under `fidelity`, the seed lands in `primaryContainer` while `primary` stays at tone 40 (light) / 80 (dark). Pinning it makes the app bar and elevated buttons show the exact brand color. `onPrimary` is pinned alongside it to whichever of black/white has the higher WCAG contrast — overriding `primary` alone would void the algorithm's contrast guarantee and leave white text at 2.78:1–4.21:1, below the 4.5:1 AA floor.

Because `primary` is pinned, it is the same literal color in both brightnesses. To let dark derive its own tone-80 primary, gate the override on `brightness` in `AppColorSchemes.forBrightness`.

#### Responsive typography

`ResponsiveThemeExtension.fromDevice()` reads `DeviceConfiguration.getResponsiveScaleFactor()`, clamped by `ThemeConstants.minScaleFactor`/`maxScaleFactor`. `AppThemeBuilder` builds one instance, passes it to `AppTextThemes.build` to size the `TextTheme`, and registers that same instance on `ThemeData.extensions` — so the scale that sized the text is the scale widgets read back via `ResponsiveThemeExtension.of(context)`.

Scaling is **stepped, not continuous**: `getResponsiveScaleFactor()` returns a per-bucket constant (mobile portrait 1.0, mobile landscape 0.9, tablet portrait 1.1, tablet landscape 1.15, desktop 1.1), so text resizes only when a resolution breakpoint or orientation changes, not on every pixel of resize. Display and headline roles apply an additional `displayMultiplier` (1.2) and `headlineMultiplier` (1.1); set either to `1.0` to render that group at its base size.

`of(context)` falls back to `ResponsiveThemeExtension.fallback` rather than throwing when no extension is registered, so a widget under a theme built outside `AppThemeBuilder` degrades instead of crashing.

#### Per-feature theme overrides

A package can contribute its own design tokens to its own subtree. `app_core` holds only the contract — it has no dependency on any feature — so features implement it and the **host registers** them, mirroring `FeatureRouteModule` / `Routing.featureRoutes`.

- `core/theme/feature_theme_module.dart` — `FeatureThemeModule`, the contract
- `core/theme/feature_theme_provider.dart` — `FeatureThemeProvider`, the inherited widget carrying the host's map
- `core/theme/feature_theme_scope.dart` — `FeatureThemeScope`, which applies a module to everything below it

**1. Declare the tokens.** Derive every value from the passed `ThemeData` rather than hardcoding colors — that is what makes the tokens correct in both brightnesses without the feature knowing which one is active. Implement `copyWith`, `lerp`, `==`/`hashCode`, and a null-safe `of`:

```dart
@immutable
class SchoolsThemeExtension extends ThemeExtension<SchoolsThemeExtension> {
  const SchoolsThemeExtension({required this.editAction, /* … */});

  factory SchoolsThemeExtension.fromBase(ThemeData base) =>
      SchoolsThemeExtension(editAction: base.colorScheme.primary /* … */);

  static SchoolsThemeExtension of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<SchoolsThemeExtension>() ??
        SchoolsThemeExtension.fromBase(theme);   // degrades, never throws
  }
}
```

**2. Declare the module.** Override `extensionsFor` only; leave `overrides` alone unless you genuinely need a standard slot:

```dart
class SchoolsThemeModule extends FeatureThemeModule {
  const SchoolsThemeModule();
  static const String featureKey = 'schools';

  @override
  List<ThemeExtension<dynamic>> extensionsFor(ThemeData base) =>
      [SchoolsThemeExtension.fromBase(base)];
}
```

The explicit `<dynamic>` is required. `ThemeExtension` is F-bounded (`ThemeExtension<T extends ThemeExtension<T>>`), so bare `ThemeExtension` instantiates to `ThemeExtension<ThemeExtension<dynamic>>`, which will not accept the entries out of `ThemeData.extensions`. The analyzer accepts the bare form; the compiler rejects it.

Extend `FeatureThemeModule`, don't `implement` it — `implements` forces every member to be redeclared, defeating "override only what you need."

**3. Register it in the host** — `lib/core/theme/feature_themes.dart`:

```dart
const featureThemes = <String, FeatureThemeModule>{
  SchoolsThemeModule.featureKey: SchoolsThemeModule(),
};
```

published from `MaterialApp.builder` in `lib/main.dart`. Removing an entry reverts that feature to the app theme with no change inside the feature package.

**4. Mount the scope** above the feature's subtree — for `schools` that is `SchoolModuleWrapperPage`:

```dart
FeatureThemeScope(
  featureKey: SchoolsThemeModule.featureKey,
  child: /* feature subtree */,
)
```

Use `FeatureThemeScope.withModule(module: const SchoolsThemeModule(), …)` to bypass the registry for standalone or embedded use.

##### Gotchas

- **Replacing `colorScheme` via `overrides` does not retint component themes.** `AppThemeBuilder` already baked `cardTheme`, `appBarTheme`, and the rest from the original scheme, and they will not follow a swapped scheme. To re-derive everything from a different accent, return a whole new theme instead: `AppThemeBuilder.build(brightness: base.brightness, seedColor: x)`.
- **Extensions need a real `lerp`.** Without one, feature colors snap instead of animating while the app's theme transition runs.
- **Not every feature has an attachment point.** `ShellRoute` features (`schools`, `smart_control_iot`, `smart_control_mqtt`, `push_notifications`) have a single wrapping widget. `StatefulShellRoute` features (`regular_widgets`, `routing_feature`) hand their builder a `StatefulNavigationShell` rather than a plain `child`, and the remaining features return bare `GoRoute`s with no wrapper — those need a wrapper added before a scope can be mounted.
- **`FeatureThemeModule.apply` merges extensions explicitly** because `ThemeData.copyWith(extensions:)` replaces the whole map. Contributions are appended after the inherited entries, so a feature wins on a type collision and `ResponsiveThemeExtension` survives.

### IoT / Kiosk (Raspberry Pi)

- `core/kiosk/kiosk_service.dart` — Kiosk mode service interface
- `core/kiosk/kiosk_service_impl.dart` — Kiosk service implementation
- `core/kiosk/kiosk_injection_module.dart` — DI registration for kiosk services
- `core/kiosk/kiosk_gesture_wrapper.dart` — Gesture handling for kiosk mode
- `core/kiosk/kiosk_state.dart` — Kiosk state management
- `core/kiosk/controllers/backlight_controller.dart` — Display backlight control via `dart_periphery`
- `core/kiosk/controllers/window_manager.dart` — Window management for embedded
- `core/kiosk/controllers/exit_gesture_detector.dart` — Admin exit gesture detection

### Connectivity

- `core/utils/connectivity_handler.dart` — `ConnectivityHandler` singleton for monitoring network state and triggering offline sync

### Environment & Configuration

- `core/environment/environment.dart` — Environment enum and config
- `core/environment/environment_type.dart` — Environment type definitions
- `core/environment/app_configuration.dart` — App-level configuration

### Firebase

- `core/firebase/firebase_initializer.dart` — Firebase initialization
- `core/firebase/firebase_injection_module.dart` — Firebase DI module
- `core/firebase/analytics_route_observer.dart` — Route-aware analytics observer
- `core/firebase/services/` — Firebase service contracts
- `core/firebase/services_impl/` — Firebase service implementations

### Platform

- `core/platform/platform.dart` — Platform detection utilities
- `core/platform/web/` — Web-specific implementations
- `core/platform/embedded/` — Embedded device (Raspberry Pi) implementations
- `core/platform/stubs/` — Platform stubs for conditional imports

### Localization

- `l10n/app_localizations.dart` — Generated `AppLocalizations` class
- `l10n/app_en.arb`, `app_es.arb`, `app_he.arb`, `app_hi.arb` — Localization strings (English, Spanish, Hebrew, Hindi)

### Utilities & Mixins

- `core/mixins/date_formats.dart` — Date formatting mixin
- `core/mixins/validators.dart` — Input validation mixin
- `core/mixins/helper_methods.dart` — General helper mixin
- `core/mixins/notifiers.dart` — Toast/snackbar notification utilities
- `core/mixins/feature_discovery_mixin.dart` — Feature discovery support
- `core/utils/responsive_utils.dart` — Responsive layout utilities
- `core/utils/enums_type_def.dart` — Shared enums and type definitions
- `core/extensions/dio_request_extension.dart` — Dio request extensions
- `core/extensions/responsive_theme_extension.dart` — `ResponsiveThemeExtension`, the typography scale carried on `ThemeData.extensions` (see [Theming](#theming))

## Usage

```yaml
# In your feature's pubspec.yaml
dependencies:
  app_core:
    path: ../../packages/core
```

```dart
// Import specific modules
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:app_core/core/theme/theme.dart';
import 'package:app_core/core/utils/connectivity_handler.dart';
import 'package:app_core/core/data/db/db_handler.dart';
import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/kiosk/kiosk_service.dart';
import 'package:app_core/l10n/app_localizations.dart';
```

## Dependencies

| Package | Purpose |
|---------|---------|
| `dio` / `dio_cache_interceptor` | HTTP networking with caching |
| `rxdart` | Reactive stream extensions |
| `sqflite` | Local SQLite database |
| `shared_preferences` | Simple key-value storage |
| `flutter_secure_storage` | Encrypted secure storage |
| `firebase_core` | Firebase initialization |
| `firebase_analytics` | Event tracking and analytics |
| `firebase_auth` | Authentication |
| `firebase_crashlytics` | Crash reporting |
| `firebase_messaging` | Push notifications (FCM) |
| `firebase_remote_config` | Remote configuration |
| `flutter_bloc` | BLoC/Cubit state management |
| `provider` | App-level state (theme, locale) |
| `get_it` | Dependency injection |
| `go_router` | Declarative routing |
| `connectivity_plus` | Network connectivity monitoring |
| `google_fonts` | Google Fonts integration |
| `mqtt_client` | MQTT protocol for IoT |
| `dart_periphery` | Hardware GPIO/I2C for Raspberry Pi |
| `shelf` | Local HTTP server |
| `fpdart` | Functional programming utilities |
| `equatable` | Value equality |
| `google_sign_in` | Google authentication |
| `http_certificate_pinning` | SSL certificate pinning |
| `intl` | Internationalization support |

## Dependent Modules

All 14 feature modules depend on this package:

- [daily_tracker_feature](../../features/daily_tracker_feature/README.md)
- [deep_linking_feature](../../features/deep_linking_feature/README.md)
- [feature_discovery_module](../../features/feature_discovery_module/README.md)
- [feature_localization](../../features/feature_localization/README.md)
- [isolates_feature](../../features/isolates_feature/README.md)
- [push_notifications](../../features/push_notifications/README.md)
- [regular_widgets](../../features/regular_widgets/README.md)
- [responsive_showcase](../../features/responsive_showcase/README.md)
- [routing_feature](../../features/routing_feature/README.md)
- [schools](../../features/schools/README.md)
- [scrolling](../../features/scrolling/README.md)
- [shortcuts_feature](../../features/shortcuts_feature/README.md)
- [smart_control_iot](../../features/smart_control_iot/README.md)
- [smart_control_mqtt](../../features/smart_control_mqtt/README.md)

## Related

- [Root README](../../README.md)
- [UI Kit Package](../ui_kit/README.md)

## Offline integration

Reusable offline storage and syncing now live in `app_offline`
(`../offline`). `app_core` provides the connectivity monitor and the
`AppFailure` contract consumed by that package.

## Error model

All network and data errors funnel through `AppFailure`
(`core/data/network/app_failure.dart`) so that repositories, cubits, and the
UI share one vocabulary for "what went wrong" instead of passing raw
exceptions or HTTP status codes around.

### `AppFailure` fields

| Field | Type | Meaning |
|---|---|---|
| `kind` | `AppFailureKind` | The normalized failure category. Everything downstream (`ErrorPresenter`, `ExceptionView`, `SyncEngine`) branches on this, not on `statusCode` or `lastError` text. |
| `statusCode` | `int?` | The raw HTTP status code, when the failure came from a response. `null` for connectivity/timeout/cancellation failures that never got a response. |
| `messageKey` | `String` | `'error.${kind.name}'`. Carried for callers that want a stable machine-readable key instead of a localized string. |
| `cause` | `Object?` | The original exception (typically a `DioException`) or context object, kept for logging/debugging. |
| `isCancellation` | `bool` | `true` only for `AppFailureKind.cancelled`. Lets presenters suppress toasts for requests the app itself cancelled. |
| `retryAfter` | `Duration?` | Parsed from the `Retry-After` response header on `429` and `503` responses. Only the seconds form is supported (e.g. `Retry-After: 30`); the HTTP-date form is not parsed and leaves this `null`. |
| `isRemoteUnavailable` | `bool` (derived) | `true` for `noInternet`, `timeout`, `serverError`, `serviceUnavailable`. This is the single signal that decides whether a caller should fall back to local/offline data or treat the failure as permanent. |

### Status code → kind

`mapStatusCodeToAppFailure` (`core/data/network/app_failure_mapper.dart`) is
the single place that turns an HTTP status code into an `AppFailureKind`:

| HTTP status | `AppFailureKind` | `isRemoteUnavailable` |
|---|---|---|
| 400 | `validationError` | no |
| 401 | `unauthorized` | no |
| 403 | `forbidden` | no |
| 404 | `notFound` | no |
| 408 | `timeout` | yes |
| 409 | `conflict` | no |
| 422 | `validationError` | no |
| 429 | `rateLimited` | no |
| 500 | `serverError` | yes |
| 502, 503, 504 | `serviceUnavailable` | yes |
| anything else | `unknown` | no |

`401` and `403` are deliberately separate kinds: `401` means "sign in
again", `403` means "you're signed in but not allowed to do this". `409`
(`conflict`) and `422` (`validationError`) are mapped explicitly so they no
longer fall through to `unknown`. Any status code that isn't listed above
maps to `unknown` and is reported to Crashlytics via `ReportError.errorLog`
so unmapped codes don't go unnoticed.

`mapDioExceptionToAppFailure` handles the non-HTTP cases: `cancel` →
`cancelled`, the timeout variants → `timeout`, `connectionError` →
`noInternet`, anything else → `unknown` (also reported). `appFailureFrom`
is the catch-all normalizer used at repository catch sites: it passes
through an existing `AppFailure`, maps a `DioException`, and wraps anything
else as `unknown`.

### How the rest of the app uses `AppFailure`

- **Repositories** (e.g. `features/schools/lib/data/repository/`) catch
  errors at the data boundary and return `Left(appFailureFrom(error))` so
  the presentation layer never sees a raw `DioException`.
- **Cubits/Blocs** fold repository results and call
  `ErrorPresenter.presentToast(failure, context)` on failure, and otherwise
  carry the `AppFailure` into an error state for the UI to render.
- **`ErrorPresenter`** (`analytics_exception_handler/error_presenter.dart`)
  is the single place that turns a `kind` into a localized message
  (`AppLocalizations.errorXxx`) and exposes `presentToast`, which skips
  toasting for `isCancellation` failures.
- **`ExceptionView`** (`packages/ui_kit/lib/exception.dart`) renders a
  full-screen error state: it calls `ErrorPresenter.message` for the text
  and picks an illustration based on `kind` (`unauthorized`/`forbidden`
  share the "no access" image; `noInternet` and `timeout` have their own;
  everything else falls back to a generic "something went wrong" image).

### Sync rules for 409, 404, and 403

`app_offline`'s `SyncEngine` (`packages/offline/lib/src/sync/sync_engine.dart`)
pushes queued `SyncOperation`s and branches on the resulting `AppFailure`:

- **409 (`conflict`)** on a queued **upsert** is treated as already applied:
  the engine runs the same success path as a clean push (`onSynced`, then
  delete the queued operation) and counts it as succeeded, instead of
  retrying or failing.
- **404 (`notFound`)** on **any** queued operation (upsert or delete) means
  there's nothing left to push against remotely. The engine removes the
  operation from the queue, counts it as succeeded, and logs the failure to
  Crashlytics via `OfflineLogger.error` so the drop is still visible even
  though sync "succeeded". A 404 on an upsert can also mean the parent
  record or endpoint is missing rather than the row itself being deleted;
  removing the write discards the local change without a retry, and the
  Crashlytics log is the only record of it.
- **403 (`forbidden`)** is not remote-unavailable, so it takes the existing
  "permanent failure" path: the operation is marked failed and stays in the
  failed queue rather than being retried. It surfaces in
  `OfflineManager.failedOperations()` / the offline queue UI with its
  `lastError`, where the user can retry or discard it.

All of this branches on `error.kind` and `error.statusCode`, never on the
stringified `lastError` text stored on `SyncOperation`.
