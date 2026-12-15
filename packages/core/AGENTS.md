# Agent instructions for Core

## 1. Package identity

These instructions cover `packages/core/`, the [`app_core` workspace package](pubspec.yaml). Core supplies infrastructure shared by the host, UI Kit and independent features. A consumer should be able to use one capability without initializing an unrelated journey.

## 2. Applicable instructions

Apply the [root agent instructions](../../AGENTS.md) for scope, approvals, developer work protection, privacy, Git and reporting. Follow the [coding standards](../../docs/CODING_STANDARDS.md) and the applicable [architecture decisions](../../docs/adr/README.md). This file adds Core-specific checks.

## 3. Context discovery

Start with the relevant [README](README.md) section and any existing capability guide under `docs/`. Use the table to locate the source and verify current behavior. Follow the affected symbols to their consumers. Skip unrelated guides and modules.

| Task | Inspect first |
| --- | --- |
| Networking | [NetworkClient](lib/core/data/network/network_client.dart), [named registrations](lib/core/data/network/network_injection_module.dart), relevant [interceptors](lib/core/data/interceptors) and [ADR-006](../../docs/adr/ADR-006-networking.md) |
| Storage and database | [TokenStorage](lib/core/data/token/token_storage.dart) for tokens. For SQLite, distinguish the [DbHandler contract](lib/core/data/utils/abstract_db_handler.dart), [SqfLiteDbHandler](lib/core/data/db/db_handler.dart) and [registry](lib/core/data/db/db_handler_registry.dart). |
| Offline sync | [OfflineHandler](lib/core/data/db/offline_handler.dart), [queue model](lib/core/data/models/queue_item/queue_item.dart), [connectivity](lib/core/utils/connectivity_handler.dart) and [ADR-007](../../docs/adr/ADR-007-offline-architecture.md) |
| Failures | [NetworkFailure](lib/core/data/network/network_failure.dart), [existing exception handling](lib/analytics_exception_handler/exception_handler.dart) and [ADR-005](../../docs/adr/ADR-005-error-handling.md) |
| Logging and analytics | [Logger](lib/core/common/logger), [analytics and reporting](lib/analytics_exception_handler) and [logging standards](../../docs/CODING_STANDARDS.md#15-logging-and-debugging) |
| Firebase | [Service interfaces](lib/core/firebase/services), matching [implementations](lib/core/firebase/services_impl) and [registration](lib/core/firebase/firebase_injection_module.dart) |
| Theme | [Theme entry point](lib/core/theme/theme.dart), [theme definitions](lib/core/theme) and affected consumers |
| Localization | [Generator settings](l10n.yaml), [shared catalogs](lib/l10n) and [ADR-008](../../docs/adr/ADR-008-hybrid-localization.md) |
| Routing | [Routing exports](lib/core/routing/routing_exports.dart), relevant [helpers](lib/core/routing) and [host composition](../../lib/core/routing/routing.dart) |
| Device and platform | [Device configuration](lib/core/device/config), [conditional exports](lib/core/platform/platform.dart) and selected implementation |
| Kiosk and embedded | [Kiosk contract](lib/core/kiosk/kiosk_service.dart), [platform adapters](lib/core/kiosk/platform) and [embedded services](lib/core/platform/embedded) |

## 4. Package boundaries

- Core must remain independent of UI Kit, the host and feature packages. Treat [existing exceptions](#15-known-technical-debt) as migration work.
- Keep common infrastructure, theme foundations, device utilities and shared translations here. UI Kit owns reusable controls, loaders, dialogs and error views.
- Features own business rules, endpoint definitions, schemas, migrations, concrete handlers, sync policies and business vocabulary. The host composes routes and decides availability.
- Keep private feature code, configuration, contracts and fixtures out of Core.

## 5. Capability admission

Before adding a capability, identify a real consumer and the generic responsibility it needs. Can an unrelated feature use it without adopting another journey's rules? Who configures it, owns its lifetime and handles failure?

Keep the implementation local if its meaning depends on one journey. A clearly generic capability can belong in Core from its first use. Discuss a dedicated package when the responsibility falls outside Core and UI Kit.

## 6. Existing capability discovery

Search existing contracts, implementations, registrations and callers before adding a dependency or abstraction. Check whether configuration or a compatible extension meets the requirement.

For example, inspect `NetworkClient.createJourneyClient()` for a scoped override. Keep the feature's headers and URL strategy local to its client. Avoid changing global behavior for one caller.

## 7. Architecture guardrails

- Accept typed configuration and injected collaborators. Avoid hardcoded feature identifiers, endpoints and branching on a particular consumer.
- Keep framework-independent contracts free of Flutter, plugin and transport types, including transitive imports. Keep adapters at the infrastructure boundary.
- Preserve the distinction between transport errors and domain failures. Repositories map expected infrastructure errors, and presentation resolves localized feedback. Never show a toast or dialog from new transport code.
- Keep abstractions focused on a concrete need. Avoid blanket wrappers and generic base classes. Sanitize diagnostics and preserve useful failure context.

## 8. Dependency management

Review [direct dependencies](pubspec.yaml) and the [workspace dependency policy](../../docs/FEATURE_DEVELOPMENT.md#9-manage-dependencies). Evaluate effects on all consuming targets, especially plugin registration, native build requirements and transitive cost. Keep feature-only libraries in the feature. Never re-export a vendor library solely for convenience.

## 9. Public API management

Use focused barrels with relative exports. Inspect both direct imports and re-exports before changing a symbol. Preserve defaults, result semantics, error behavior and resource ownership as well as signatures.

Check implementations and test doubles even when adding an optional argument. For a breaking change, obtain approval for the migration. Where practical, introduce the replacement, document deprecation, migrate consumers and remove the old API in separately approved work.

## 10. Lifecycle management

Follow [ADR-003](../../docs/adr/ADR-003-dependency-injection.md). Keep shared prerequisites in host startup. Register optional services lazily with GetIt and inject dependencies through constructors. Await required initialization and guard repeated registration, concurrent entry and recovery after failure.

Define ownership of clients, streams, timers, isolates and other resources. A feature may cancel its own requests and dispose its own derived client. Never call `cancelAllRequests()` on a shared client when one page closes. Check re-entry, logout and account isolation where relevant.

## 11. Platform compatibility

Isolate platform-specific imports behind appropriate adapters, conditional imports or exports. Check both the selected implementation and fallback. Expose unsupported behavior explicitly. Keep hardware-specific requirements out of common entry points.

Verify affected mobile, web, desktop or embedded targets according to risk. Distinguish verified behavior, limitations, unsupported targets and unverified targets. A successful host build establishes only the configuration tested.

## 12. Consumer impact analysis

Start at the changed declaration. Trace exports, implementers, registrations, extensions, direct callers, affected indirect callers and tests. Check the [workspace](../../pubspec.yaml) and actual imports before relying on a README consumer list. Respect access and scope limits.

For a `NetworkClient.makeRequest` change, inspect `NetworkClientImpl`, GetIt bindings, derived clients, request interceptors, response decoders, feature data sources and fakes. Check both named clients and the unnamed compatibility binding. From the workspace root, narrow searches to the relevant paths as needed.

```bash
rg -n 'NetworkClient|makeRequest\(' --glob '*.dart' lib packages features test integration_test
```

Identify affected consumers and compatibility risks before editing. Inspection alone does not authorize consumer changes.

## 13. Testing and validation

Verify the changed behavior first, then write relevant automated tests. Run targeted FVM formatting, analysis and tests from the owning package as described in the [root validation guide](../../AGENTS.md#13-testing-and-quality-assurance). Check which suites exist and disclose missing coverage.

| Area | Verify where applicable |
| --- | --- |
| Networking and services | Named bindings, isolated overrides, cancellation, timeout, malformed data, failure mapping and cleanup |
| Storage and sync | Handler selection, upgrades, preserved data, restart, account isolation, duplicate delivery and recovery |
| Theme and localization | Representative consumers, both themes, supported locales, RTL and generated output |
| Platform adapters | Supported implementation, fallback and affected target builds |

Exercise affected consumer packages and host integration separately. For documentation changes, check references, examples and claims against the source.

## 14. Documentation maintenance

Within approved scope, update the [Core README](README.md) and relevant capability guides when an API, initialization, behavior or platform requirement changes. Include the source, prerequisites, consumption example, customization, cleanup and migration guidance where useful. Keep this discovery table current.

Distinguish available behavior from recommendations, legacy paths, partial support and planned work. Verify examples against the implementation. Keep generated localization files untouched by hand.

## 15. Known technical debt

- [#205 — Decouple Core offline storage from Schools](https://github.com/krishnaji-yedlapalli/flutter_end_to_end/issues/205). [Offline registration](lib/core/data/db/offline_injection_module.dart) and [offline data import](lib/core/data/db/dumping_offline_data.dart) reference a concrete Schools handler. Avoid adding feature dependencies to these paths.
- [#206 — Audit Core and plan a phased migration](https://github.com/krishnaji-yedlapalli/flutter_end_to_end/issues/206). Keep the broader architecture audit, refactoring and comprehensive README rewrite separate from routine changes.

Check the current source and issue status before acting. Discuss blocking conflicts and leave unrelated remediation for its approved scope.

## 16. Completion checklist

- [ ] Core is the appropriate owner. Existing capabilities and simpler extensions were evaluated.
- [ ] No new feature coupling, private details or unnecessary dependencies were introduced.
- [ ] Public API behavior, affected consumers and migration risks were reviewed.
- [ ] Initialization, disposal, failure handling and applicable platform behavior were checked.
- [ ] Relevant Core and consumer checks were run, with any gaps identified.
- [ ] Documentation reflects the approved change. Unrelated code, technical debt and developer work remain untouched.
