# Flutter End to End

## 1. Project introduction

Flutter End to End is a multi-platform Flutter application that developers can study and use as the starting point for their own apps. The monorepo brings together a runnable host application, independent feature packages and shared libraries in a [Dart Pub workspace](../pubspec.yaml).

## 2. Problem statement

A code sample can show how to open a screen from a notification. Building that capability into an application raises more questions. Which package owns the route? What happens when the app starts from a deep link? How does the screen obtain its dependencies, handle a failure and release resources when the user leaves?

This project helps developers answer those questions by tracing working features through the application.

## 3. Vision and objectives

Developers should be able to understand one feature in isolation, see how the host integrates it and reuse the relevant parts in another application. As the collection grows, adding one example should leave unrelated features independent and keep application startup fast.

## 4. Target audience

- **New Flutter developers** can follow a user action from the dashboard to a screen and learn where UI, business rules and data access belong.
- **Intermediate developers** can study complete flows such as deep linking, push notifications and offline data access.
- **Experienced developers and teams** can evaluate design choices, compare implementations and reuse the workspace as a foundation for a product.

## 5. Reference application and starter template

**As a reference application**, start with the [feature directory](../README.md#directory-guide). For example, explore [deep linking](../features/deep_linking_feature/README.md) to see how a URL reaches the app, then inspect the [host router](../lib/core/routing/routing.dart) to understand how the destination is selected.

**As a starter template**, clone the repository, follow the [project setup instructions](../README.md#project-setup) and build a new feature in its own package. Reuse the existing infrastructure and UI components where they fit. The long-term goal is to let developers select the capabilities their product needs through configuration.

## 6. Learning through multiple technical approaches

Features can demonstrate different solutions to the same problem. State management is one example. An existing feature can demonstrate BLoC and Cubit, while a new feature can demonstrate Riverpod. Each package should explain its choice, how it manages state and what trade-offs a developer should consider.

Clean Architecture applies across the project. GetIt is the shared dependency injection standard, and GoRouter is the navigation standard. These common conventions help developers compare the parts that vary between examples.

## 7. Production readiness standards

Every feature, including a small demonstration, must meet the same production readiness standard. The following expectations guide development and review. Existing features may still have gaps.

| Area | What the feature should demonstrate |
| --- | --- |
| Design and maintenance | Apply Clean Architecture and SOLID principles. Give each layer a clear responsibility and document the feature's public entry points. |
| Testing | Cover business rules with unit tests, visible states with widget tests and critical journeys with integration tests. |
| Reliability | Handle loading, empty results, failures and recovery. Define offline behavior where applicable. The project-wide error-handling design remains open. |
| Performance | Defer feature initialization until entry. Release owned resources and verify that repeated visits do not duplicate work. |
| Security and privacy | Protect sensitive data, respect access boundaries and keep credentials and personal data out of examples and logs. |
| User experience | Support accessible interaction, localized content, responsive layouts and appropriate platform behavior. |

## 8. Multi-platform support

The application targets Android, iOS, web, macOS, Windows and Linux, including Raspberry Pi deployments. Individual capabilities depend on platform APIs, hardware and plugin support. Each feature should identify its supported platforms, explain any setup requirements and handle unavailable capabilities gracefully.

## 9. Modular and independent feature packages

Each new feature belongs in its own package under [features/](../features). A feature owns its business rules, data access, presentation state, tests and GoRouter module. The host composes the routes. Feature-specific GetIt registrations and initialization happen when the user enters the feature, including through a direct link.

Features must remain independent of one another. Keep behavior local when it serves a single feature. For genuinely reusable functionality, choose the package that owns the responsibility.

| Package | Responsibility | Example |
| --- | --- | --- |
| [Core](../packages/core/README.md) | Shared infrastructure and abstractions | Database creation and network clients |
| [UI Kit](../packages/ui_kit/README.md) | Customizable presentation components that can use Core | Buttons, text fields, dialogs and loading indicators |

For example, Core can provide database initialization while a feature owns its queries and business rules. A distinct reusable capability can justify another shared package when neither Core nor UI Kit is a good fit.

## 10. Configurable feature selection

**Runtime configuration is the first planned approach.** The goal is to let developers select features available in a build without manually editing the dashboard, route table and dependency registrations separately.

For example, if push notifications are disabled, the dashboard should omit the entry, direct links should have no active destination in that feature, and its services should remain uninitialized. If enabled, the feature should become available and initialize on entry.

Runtime selection controls application behavior. It does not remove bundled code or dependencies, grant access to private source code or replace authorization checks.

## 11. Public and private modules

The public application should remain usable without access to private repositories. Daily Tracker is a private activity-tracking feature maintained as a Git submodule with a separate backend repository.

The host currently uses a [stub bridge](../lib/features/daily_tracker_stub/daily_tracker_entry_point.dart) when the private package is unavailable. This mechanism is separate from planned runtime selection. Keep private business rules, API contracts and implementation details in their respective private repositories.

## 12. Future direction

Expand the collection with production-ready examples that teach different technical approaches. Priorities include runtime feature selection, a consistent error-handling design and continued development of Daily Tracker and shared infrastructure.

Build-time selection remains a possible later enhancement for applications that need to exclude unused code and dependencies. When an existing implementation conflicts with an architectural standard, document the impact and propose a separate refactoring ticket.
