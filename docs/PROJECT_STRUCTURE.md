# Project structure

Use this guide to decide where a change belongs in Flutter End to End. The [project overview](PROJECT_OVERVIEW.md) explains how the repository serves as both a reference application and a starter template.

**Current** describes the checked-in layout. **Standard** describes the conventions for new development. **Planned** identifies work that needs a separate implementation or migration.

## 1. Monorepo overview

The Flutter host, `sample_latest`, and its packages share a Dart Pub workspace. The [root pubspec](../pubspec.yaml) lists active members under `workspace`. Each member has its own `pubspec.yaml` with `resolution: workspace`. A package can exist on disk without being enabled in the workspace.

Use the Flutter SDK pinned in [.fvmrc](../.fvmrc). Resolve dependencies from the workspace root with `fvm flutter pub get`. Declare dependencies in each package that imports them. Workspace membership alone does not describe which package consumes another.

## 2. Root directory structure

**Current.** The main source and support directories are organized as follows.

```text
flutter_end_to_end/
├── lib/                         Flutter application host
│   ├── main.dart                Entry point and shared startup
│   ├── analytics_exception_handler/
│   ├── core/                    Host environment and route composition
│   └── features/                Dashboard and Daily Tracker stub
├── features/                    Independent Flutter feature packages
├── packages/
│   ├── core/                    Shared infrastructure (app_core)
│   └── ui_kit/                  Reusable presentation components
├── asset/                       Existing host assets and flavor branding
├── test/                        Host unit and widget tests
├── integration_test/            End-to-end application journeys
├── test_driver/                 Web integration test driver
├── android/  ios/  macos/       Native runners and build configuration
├── linux/  windows/  web/       Desktop runners and web entry files
├── functions/                   Firebase Functions and TypeScript services
├── hardware_firmware/           Device firmware
├── scripts/                     Development, release and device setup
├── .github/workflows/           Continuous integration and release jobs
├── docs/                        Project-wide guidance
├── analysis_options.yaml        Root analyzer configuration
├── build.yaml                   Code generation configuration
└── pubspec.yaml                 Host dependencies and workspace members
```

For a list of examples and their learning objectives, see the [feature directory](../README.md#directory-guide).

## 3. Application host

The host assembles the application. [lib/main.dart](../lib/main.dart) initializes shared services, sets up app-wide providers and applies the theme, locale and router. [lib/core/environment/](../lib/core/environment) supplies host configuration. The [host router](../lib/core/routing/routing.dart) composes feature entry routes.

Three directories use the name `core`. Pick the one that owns the decision.

| Location | Responsibility |
| --- | --- |
| `lib/core/` | How this application integrates packages |
| `features/<name>/lib/core/` | How one feature registers dependencies, exposes routes and initializes its journey |
| `packages/core/lib/core/` | How reusable infrastructure works across consumers |

## 4. Dashboard

**Current.** Keep the [dashboard](../lib/features/dashboard) in the host. Its [home screen items](../lib/features/dashboard/constants/home_screen_items.dart) provide navigation into the examples.

**Planned.** Migrate the dashboard to `features/dashboard/` in a separate refactoring ticket. Until then, preserve its location and behavior.

## 5. Feature packages

**Standard.** Give every new feature an independent package under the top-level `features/` directory. Extend an existing journey inside its owning package. Root `lib/features/` is reserved for the current host integrations.

1. Create the package, declare its dependencies and add it to the root workspace. Add a direct host dependency when the host consumes the package.
2. Expose a GoRouter module that owns the feature's child routes, parameters and redirects. Compose its entry route in the host.
3. Register feature dependencies with GetIt when the user enters the feature. Dashboard navigation and direct links must both trigger the required setup. Keep expensive operations out of route construction and application startup.
4. Choose state management for the feature and explain the choice in its README. Preserve existing choices when extending a package. BLoC, Cubit and Riverpod are examples of approaches the project can demonstrate.
5. Verify entry, exit and re-entry. Release journey-owned resources and avoid duplicate registrations or listeners.

## 6. Internal feature structure

Apply Clean Architecture at every size. Keep business rules and repository contracts in `domain/`, data access and mapping in `data/`, and screens, widgets and presentation state in `presentation/`. Create folders only for responsibilities the feature actually has.

Choose a layout based on which parts of the feature change together. Each tree shows one workspace package. A nested `lib/features/` directory groups functional areas inside that package.

### 6.1 Layer-first structure

Use this layout for a single journey or a few closely related operations. Group files by their architectural responsibility.

```text
features/<feature_name>/
├── lib/
│   ├── core/
│   │   ├── feature_injection_module.dart
│   │   ├── feature_router_module.dart
│   │   └── feature_wrapper_page.dart
│   ├── data/
│   │   ├── data_sources/
│   │   │   ├── local/
│   │   │   └── remote/
│   │   ├── models/
│   │   ├── repositories/
│   │   └── mappers/
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── use_cases/
│   ├── presentation/
│   │   ├── pages/
│   │   ├── widgets/
│   │   ├── cubit/
│   │   ├── ui_models/
│   │   └── ui_mappers/
│   └── shared/
│       ├── constants/
│       ├── enums/
│       ├── extensions/
│       ├── params/
│       └── utils/
├── assets/
├── test/
├── docs/
├── AGENTS.md
├── README.md
└── pubspec.yaml
```

### 6.2 Feature-first structure

Use this layout when each functional area owns its business rules and data sources. A developer can follow a change through all three layers within one area. The tree expands authentication to show the pattern for the other areas.

```text
features/<feature_name>/
├── lib/
│   ├── core/
│   │   ├── feature_injection_module.dart
│   │   ├── feature_router_module.dart
│   │   └── feature_wrapper_page.dart
│   ├── features/
│   │   ├── authentication/
│   │   │   ├── data/
│   │   │   │   ├── data_sources/
│   │   │   │   ├── models/
│   │   │   │   └── repositories/
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   ├── repositories/
│   │   │   │   └── use_cases/
│   │   │   └── presentation/
│   │   │       ├── pages/
│   │   │       ├── widgets/
│   │   │       └── cubit/
│   │   ├── profiles/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   └── dashboard/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   └── shared/
│       ├── constants/
│       ├── extensions/
│       ├── widgets/
│       └── utils/
├── assets/
├── test/
├── docs/
├── AGENTS.md
├── README.md
└── pubspec.yaml
```

### 6.3 Hybrid structure

Use this layout when several journeys share entities, repositories and data sources but each manages its own screens and state. Group use cases by functional area inside the package-wide domain layer.

```text
features/<feature_name>/
├── lib/
│   ├── core/
│   │   ├── feature_injection_module.dart
│   │   ├── feature_router_module.dart
│   │   ├── feature_wrapper_page.dart
│   │   ├── network/
│   │   └── services/
│   ├── data/
│   │   ├── data_sources/
│   │   ├── models/
│   │   ├── repositories/
│   │   └── mappers/
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── use_cases/
│   │       ├── authentication/
│   │       ├── profiles/
│   │       └── dashboard/
│   ├── features/
│   │   ├── authentication/
│   │   │   └── presentation/
│   │   │       ├── pages/
│   │   │       ├── widgets/
│   │   │       └── cubit/
│   │   ├── profiles/
│   │   │   └── presentation/
│   │   └── dashboard/
│   │       └── presentation/
│   └── shared/
│       ├── constants/
│       ├── enums/
│       ├── extensions/
│       ├── mixins/
│       ├── params/
│       ├── widgets/
│       └── utils/
├── assets/
├── test/
├── docs/
├── AGENTS.md
├── README.md
└── pubspec.yaml
```

### 6.4 Structure selection guidelines

| Criterion | Layer-first | Feature-first | Hybrid |
| --- | --- | --- | --- |
| Typical complexity | Low to medium | High | Medium to high |
| Functional areas | Few, closely related | Multiple, independent | Multiple, related |
| Domain layer | Package-wide | Per area | Package-wide |
| Data layer | Package-wide | Per area | Package-wide |
| Presentation layer | Centralized | Per area | Per area |
| Illustrative example | Schools | Independent business areas within one package | Daily Tracker |

Apply these conventions to all three layouts.

- Replace the `feature_` filename prefix with the package's descriptive name. Keep the injection module, router module and entry wrapper in `lib/core/`.
- Use the state management directory appropriate to the package, such as `cubit/`, `bloc/` or `providers/`.
- Keep helpers reused only within the package in `lib/shared/`. Add `lib/l10n/`, `l10n.yaml`, `integration_test/`, `assets/` and `docs/` as needed.
- Maintain both `AGENTS.md` and `README.md`. Explain the layout choice in `AGENTS.md`.
- Treat these trees as design examples. Schedule changes to existing package layouts through separate refactoring tickets.

## 7. Shared packages

Check existing capabilities before creating a new implementation.

| Owner | Responsibility | Example |
| --- | --- | --- |
| [Core](../packages/core/README.md) | Generic infrastructure and abstractions | [Database initialization](../packages/core/lib/core/data/db/db_handler.dart), [network client](../packages/core/lib/core/data/network/network_client.dart) |
| [UI Kit](../packages/ui_kit/README.md) | Reusable controls and UI helpers that journeys can customize | [Adaptive button](../packages/ui_kit/lib/widgets/responsive_widgets/adaptive_button.dart), [text field](../packages/ui_kit/lib/widgets/non_responsive_widgets/text_field.dart), [loading indicator](../packages/ui_kit/lib/widgets/responsive_widgets/adaptive_loading_indicator.dart) |
| Feature package | Business rules, feature data and journey-specific presentation | A query for records belonging to one feature, or the decision to show a loader |

Keep a helper local if its meaning depends on one feature. Extract it when other features can use it without inheriting that business logic. Consider a dedicated shared package for a distinct reusable responsibility that falls outside Core and UI Kit.

## 8. Package dependencies

**Standard.** Arrows show who imports whom.

```text
Host ──► Feature A ──► UI Kit ──► Core
  │          └──────────────────► Core
  └────► Feature B ─────────────► Core
```

The host can also use Core and UI Kit directly. Features must never depend on sibling feature packages. For a flow that crosses boundaries, let the host coordinate navigation and pass the required values or callbacks. Keep shared packages independent of individual features.

## 9. Naming conventions

Use descriptive `snake_case` for packages, folders and Dart files, and `PascalCase` for classes. Prefer a concise package name such as `reminders`. Add a qualifier such as `_feature` only when needed to avoid ambiguity or a name collision.

| Responsibility | Example path under `lib/` | Class |
| --- | --- | --- |
| API model | `data/models/user_model.dart` | `UserModel` |
| Data source | `data/data_sources/remote/user_remote_data_source.dart` | `UserRemoteDataSource` |
| Entity | `domain/entities/user_entity.dart` | `UserEntity` |
| Repository contract | `domain/repositories/user_repository.dart` | `UserRepository` |
| Implementation | `data/repositories/user_repository_impl.dart` | `UserRepositoryImpl` |
| Use case | `domain/use_cases/get_user_use_case.dart` | `GetUserUseCase` |
| Page | `presentation/pages/user_page.dart` | `UserPage` |
| Cubit and state | `presentation/cubit/user_cubit.dart`, `presentation/cubit/user_state.dart` | `UserCubit`, `UserState` |
| Routing | `core/user_router_module.dart` | `UserRouterModule` |
| Dependency injection | `core/user_injection_module.dart` | `UserInjectionModule` |

Use plural collection names such as `widgets/`, `helpers/`, `utils/` and `assets/`. Preserve existing names until a migration is explicitly planned.

## 10. Asset management

**Current.** The host declares branding and flavor resources under [asset/](../asset). Preserve these paths.

**Standard for new assets.** Use FlutterGen to generate package-aware asset references. Use `snake_case` filenames, declare resources in the owner's pubspec and generate references in that package. Verify that a consuming app can load the resource.

- The host owns branding, launcher icons and splash assets.
- `packages/ui_kit/assets/` owns generic visual resources such as shared illustrations.
- `features/<name>/assets/` owns feature-specific images, audio, animations and JSON fixtures used at runtime.

Never load assets directly from a sibling feature. Migrating existing paths and references to FlutterGen is separate work.

## 11. Localization

**Current.** [Core's localization directory](../packages/core/lib/l10n) contains English, Spanish, Hindi and Hebrew ARB files. The host registers `AppLocalizations.delegate` and manages the active locale.

**Standard.** Use hybrid localization with Flutter's `gen-l10n`. Core owns common messages. Each feature owns its business vocabulary in `lib/l10n/`, with its own `l10n.yaml` and generated class name, such as `RemindersLocalizations`. Configure the feature wrapper to make its delegate available on entry while inheriting the host locale and shared translations.

Support the host's languages, plural forms, placeholders, locale-aware formatting and both text directions. Keep private strings in the private package.

## 12. Testing structure

| Location | Coverage |
| --- | --- |
| `features/<name>/test/` and `packages/<name>/test/` | Unit, widget, golden and accessibility tests for the owning package, plus local fixtures and mocks |
| `<package>/integration_test/` | Feature journeys that can run independently |
| [test/](../test) | Host behavior, application setup and widget composition |
| [integration_test/](../integration_test) | Complete journeys, deep links and interactions between the host and features |
| [test_driver/](../test_driver) | Web integration test driver |

For new package tests, use `unit/`, `widget/`, `golden/`, `accessibility/`, `fixtures/` and `mocks/` as needed. Unit tests can mirror the package's data, domain and presentation layers.

## 13. Development approach

Discuss the requirement and agree on the scope before changing files. Implement the functionality first, verify the user flow and edge cases, then write the relevant tests. Test-first development is optional. Run package checks from the owning package and host checks for changes to integration points. Report any unverified behavior.

## 14. Environments

The agreed deployment environments are **development** and **production**. Use development for local work and testing, and production for live services. Keep environment-specific service settings separate from branding and feature availability. Staging is outside the current scope.

## 15. Flavors

Keep the three existing [Android product flavors](../android/app/build.gradle) — `dash`, `flutter` and `dart`. Check each platform's native build configuration for available variants.

The current [EnvironmentType](../packages/core/lib/core/environment/environment_type.dart) represents flavor selection. The [Dart configuration resolver](../lib/core/environment/flavor_configurations.dart) also recognizes `dailyTracker` for a specialized entry route. That value does not define a fourth Android product flavor or a deployment environment.

## 16. Feature configuration

**Planned.** Combine local defaults with Firebase Remote Config so the project demonstrates both approaches. Core already provides a [Remote Config service](../packages/core/lib/core/firebase/services/firebase_remote_config_service.dart). A common feature-selection policy still needs implementation.

The host should start with local defaults, apply valid remote overrides and fall back to cached or local values when offline. Use the same resolved selection for dashboard visibility, route registration and eligibility for lazy initialization. For example, disabling a feature should also prevent a direct link from initializing it.

Runtime selection does not remove bundled dependencies or provide authorization. Build-time selection remains a possible future enhancement.

## 17. Platform directories

Keep platform-specific setup in the corresponding runner. Android and Apple projects own native build variants, permissions and platform integration. Linux and Windows own desktop runner setup. The web directory owns browser entry files and hosting assets. Keep platform-independent behavior in Dart packages and handle unsupported capabilities explicitly.

Raspberry Pi application setup belongs with Linux and [device scripts](../scripts). [Hardware firmware](../hardware_firmware) has a separate lifecycle from the Flutter application.

## 18. Private submodules

Daily Tracker lives at `features/daily_tracker_feature/` as a [private Git submodule](../.gitmodules). Its API has a separate repository. The public host uses a [stub entry point](../lib/features/daily_tracker_stub/daily_tracker_entry_point.dart) when the private feature is disabled.

Check the workspace membership and bridge export before diagnosing missing imports. Preserve the current enablement state. Check Git changes separately in each affected repository and keep private code, API contracts, fixtures and business rules inside the private repositories.

## 19. Documentation structure

**Standard.** Every feature and shared package, including small examples, must maintain both `AGENTS.md` and `README.md`. Add a local `docs/` directory when the complexity warrants a longer explanation.

| Location | What belongs there |
| --- | --- |
| Root `README.md` and `docs/` | Project purpose, setup, workspace structure and standards shared across packages |
| Root `AGENTS.md` | Project-wide instructions and pointers to the relevant guides |
| Package `AGENTS.md` | Local boundaries, chosen layout, state management, entry points, dependencies and verification steps |
| Package `README.md` | Purpose, learning objectives, setup, usage, supported platforms and implementation overview |
| Package `docs/` | Detailed workflows, business rules, API examples and technical decisions specific to that package |

Update the owning document when behavior or conventions change. Link to common guidance instead of copying it into every package.

## 20. Existing architectural deviations

Report existing deviations with their location, impact and a suggested refactoring ticket. Keep unrelated restructuring outside the current requirement.

| Current observation | Impact | Separate follow-up |
| --- | --- | --- |
| The [host router](../lib/core/routing/routing.dart) defines some feature pages and child routes directly. | Internal navigation changes can require edits in the host. | Move route trees into their packages while preserving URLs and deep links. |
| Core's [offline registration](../packages/core/lib/core/data/db/offline_injection_module.dart) and [offline data loading](../packages/core/lib/core/data/db/dumping_offline_data.dart) import a Schools handler. | Generic infrastructure depends on a feature and can initialize it before entry. | Let the feature register its handler through the shared abstraction. Verify offline behavior and startup. |
| Existing packages vary in naming and documentation coverage. | Developers must learn different paths and conventions for similar tasks. | Migrate names and fill documentation gaps package by package, checking affected imports and links. |
