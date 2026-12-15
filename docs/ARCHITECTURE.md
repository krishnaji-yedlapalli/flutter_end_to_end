# Flutter End to End architecture

The [project overview](PROJECT_OVERVIEW.md) explains the purpose of the application. The [project structure guide](PROJECT_STRUCTURE.md) explains where files belong. This guide defines how packages interact, who owns each decision and how to evaluate a change.

**Scope.** These are the agreed standards for new development, including small teaching examples. **Current implementation** notes point to existing code. **Planned** identifies work that still needs implementation. Existing differences belong in separate refactoring tickets.

## 1. Design goals

A developer should be able to trace an action from a widget to storage and back, replace a data source without changing the screen, and add a feature without changing its siblings. Keep examples small enough to teach one idea while meeting the same production readiness standards as larger features.

Choose a [layer-first, feature-first or hybrid layout](PROJECT_STRUCTURE.md#6-internal-feature-structure) according to complexity. The dependency rules apply to all three.

## 2. Application and package boundaries

The host assembles the application. Each feature owns a user journey. Shared packages provide capabilities that make sense across unrelated journeys.

```text
Application host
├── Shared startup, environment, locale and theme
├── Dashboard, route composition and feature availability
├── Feature A ──► UI Kit ──► Core
│           └──────────────► Core
└── Feature B ─────────────► Core
```

- The host can consume shared packages directly. Keep the [dashboard](../lib/features/dashboard) in its current location until its separate migration.
- Each new feature gets its own workspace package. Features never import sibling features. The host coordinates journeys that span packages.
- Core and UI Kit remain independent of features. UI Kit may consume Core. Keep the dependency direction one-way.
- Daily Tracker lives in a private submodule with a separate API repository. Preserve the [public bridge](../lib/features/daily_tracker_stub/daily_tracker_entry_point.dart). Keep private contracts, data and business rules in the private repositories.

## 3. Clean Architecture

The arrows below describe **source dependencies**. Both outer layers depend on contracts defined by the domain.

```text
Presentation           Domain                    Data
State component ────► Use case
                         │ calls
                         ▼
                  Repository contract ◄──── Repository implementation
                                       implements
```

The feature's injection module connects the concrete implementations to those contracts. It is the place where code knows how to construct objects from different layers.

| Layer | Owns | Keep outside |
| --- | --- | --- |
| Presentation | Widgets, state, UI mapping, localized feedback | Data implementations, API calls, persistence and business rules |
| Domain | Entities, value objects, use cases, repository contracts | Flutter, BuildContext, GetIt, Dio, Firebase, data models and UI Kit |
| Data | Data sources, serialization, repository implementations, mapping and cache coordination | Widgets, presentation state and localized copy |

## 4. SOLID in practice

| Principle | Design check |
| --- | --- |
| Single responsibility | Can an endpoint change without rewriting the screen or the business rule? |
| Open/closed | Can a feature supply a new offline handler through an existing registration point? |
| Liskov substitution | Do the live repository and a test double honor the same success, failure and ordering guarantees? |
| Interface segregation | Can a read-only consumer depend on a small contract without implementing unrelated writes? |
| Dependency inversion | Can a use case run with an injected repository contract and no Flutter initialization? |

## 5. Domain dependencies

Keep the domain pure Dart. Equatable and Fpdart are approved framework-independent utilities. A shared abstraction is suitable only if its own dependencies also remain independent of Flutter, plugins and infrastructure implementations.

Check the imports behind a shared type. For example, a repository contract can expose a domain failure, while a transport type that carries a Dio response stays in the data layer. If a genuinely shared contract cannot remain independent within Core, propose a dedicated pure Dart package.

## 6. Entities, repository contracts and use cases

Use immutable entities for business data. Every repository has an abstract contract in the domain layer. Expose domain types and structured failures through the contract.

Give each business operation its own callable use case, including simple CRUD operations. Inject dependencies through constructors. A use case can coordinate multiple repository contracts when a rule spans them.

| Input | Preferred signature |
| --- | --- |
| No input | `call()` |
| One simple value | `call(String userId)` |
| Related inputs | `call(UpdateUserParams params)` |
| Value with business constraints | `call(EmailAddress email)` |

Keep immutable parameter classes in `domain/params/`. Use a value object when validity or behavior belongs to the value itself.

For example, a feature with a `UserEntity` and a shared `Failure` contract can expose a lookup this way.

```dart
abstract interface class UserRepository {
  Future<Either<Failure, UserEntity>> getUser(String userId);
}

class GetUserUseCase {
  const GetUserUseCase(this.repository);

  final UserRepository repository;

  Future<Either<Failure, UserEntity>> call(String userId) {
    return repository.getUser(userId);
  }
}
```

## 7. Data access and mapping

Every external operation goes through a dedicated data source. An online-only feature needs a remote source. Add a local source when the feature actually uses persistence.

| Component | Responsibility |
| --- | --- |
| Remote data source | Call the configured network client, supply endpoint parameters and decode the wire format. |
| Local data source | Read and write stored records through the appropriate database or storage abstraction. |
| Data model and mapper | Represent API or stored fields, serialize them and explicitly convert them to and from domain values. |
| Repository implementation | Implement the domain contract, coordinate sources, choose the operation's cache policy and map expected failures. |

Keep data models separate from domain entities. Prefer explicit conversion over inheritance. A change to a JSON key should affect serialization and its tests without changing the domain contract.

## 8. Presentation and state management

Choose state management per feature. Preserve the existing approach when extending a package. BLoC and Cubit are established examples. A new feature can demonstrate Riverpod. Explain the choice and state lifetime in the package guide.

State components invoke use cases. A simple view can display domain entities directly. Introduce a UI model and a presentation mapper when the view needs formatted dates, localized labels, colors or other display-specific values. Keep business validation in the domain.

## 9. Example request and response

Consider a profile screen opened through a deep link. This is an illustrative flow for a new feature.

```text
Profile page → State component → GetUserUseCase → UserRepository
                                                     │
                                      GetIt supplies UserRepositoryImpl
                                                     │
                                        ┌────────────┴────────────┐
                                  Local data source        Remote data source
                                        │                         │
                                    Storage                  NetworkClient
```

1. The host checks availability and opens the route. The feature validates the identifier and prepares its dependencies.
2. The state component emits a loading state and calls `GetUserUseCase(userId)`.
3. The repository follows the lookup policy. For a network-first read, it can use a valid cached record after an eligible connectivity failure.
4. The repository maps the data model into `UserEntity` or returns a structured failure. The use case applies any remaining business rules.
5. The state component handles both outcomes. The page renders the profile or offers a suitable recovery action. A failed lookup and a successful empty result remain distinct.

## 10. Dependency injection

Use GetIt in the host and feature injection modules. Bind repository contracts to implementations, inject data sources into repositories and inject use cases into state components. Keep service lookups out of domain logic.

Register only shared prerequisites at startup. Initialize feature dependencies at their entry boundary. Await asynchronous prerequisites before using dependent objects. Guard repeated registration and choose factories for fresh instances or lazy singletons for intentionally shared instances.

**Current implementation.** [Host startup](../lib/main.dart) registers shared infrastructure. The [Smart Control wrapper](../features/smart_control_iot/lib/core/smart_control_wrapper_page.dart) illustrates registration at feature entry.

## 11. Dependency lifetimes and cleanup

| Lifetime | Examples | End of ownership |
| --- | --- | --- |
| Application | Core network clients, database infrastructure, configuration and logging | Host teardown |
| User session | Authenticated identity, credentials and user-specific caches | Logout, account switch or session expiration |
| Feature | Data sources, repositories and journey-specific clients | Exit from the entire feature |
| Page | Page-owned BLoCs, Cubits and subscriptions | Page removal |
| Widget | Focus nodes, timers, animations and text controllers | Widget disposal |

Use GetIt scopes for dependencies that share a lifetime. Let the widget tree manage page and widget resources where appropriate. Opening a child page must preserve the parent journey. Public journeys can run without a signed-in session.

Release owned subscriptions, requests, timers, isolates, ports and sockets. Keep shared clients alive for other consumers. Test repeated entry, sign-out during a request and switching accounts with pending work.

## 12. Routing and navigation

Each package exposes a GoRouter module. The [host router](../lib/core/routing/routing.dart) composes the modules and owns global redirects, unavailable destinations and unknown routes.

| Situation | Navigation mechanism |
| --- | --- |
| Within a feature | Feature-owned paths, parameters, redirects and child routes |
| Simple transition between features | Host-provided callback |
| Reusable or complex cross-feature navigation | Framework-independent navigation contract supplied by the host |
| Deep link | Host availability and session checks followed by feature-level parameter validation |

Direct links and dashboard taps must reach the same initialization path. Verify invalid parameters, disabled features, back navigation and re-entry.

## 13. Networking

**Current implementation.** [NetworkInjectionModule](../packages/core/lib/core/data/network/network_injection_module.dart) registers Azure and Firebase clients. [NetworkClient](../packages/core/lib/core/data/network/network_client.dart) exposes typed requests and `createJourneyClient` for customization.

Core owns Dio setup, common interceptors, token storage abstractions, certificate pinning infrastructure, timeouts, cancellation, caching and transport failure classification. A feature owns its endpoints, models, request construction and journey-specific authentication. Use a named client or derive a journey client when a feature needs different headers, interceptors or a base URL.

Keep Dio behind the client abstraction. Coordinate cancellation, duplicate requests, uploads and downloads at the appropriate data boundary. Account for sensitive headers and payloads when adding diagnostics.

## 14. Offline access and caching

Core owns reusable database initialization, generic operations, connectivity monitoring and the [handler registry](../packages/core/lib/core/data/db/db_handler_registry.dart). The feature owns its tables, queries, migrations, concrete handlers and expiration rules. Register the feature's handler on entry.

**Choose a policy per repository operation.** A single feature can use several policies.

| Policy | Behavior | Example |
| --- | --- | --- |
| Network only | Require a current server response. | Authenticate a user |
| Cache only | Read local data without a network request. | Open a downloaded item |
| Network first | Try the server, then use an eligible cached value on an allowed failure. | Load a profile |
| Cache first | Use a valid cached value, otherwise fetch it. | Read reference data |
| Stale-while-revalidate | Present cached data and refresh it in the background. | Display a dashboard |
| Offline first | Persist an eligible change locally and queue synchronization. | Edit a record that supports deferred updates |

Define freshness, invalidation, user isolation and fallback conditions for each operation. A failed authorization check must never trigger a fallback that reveals protected cached data.

## 15. Synchronization and conflicts

Support automatic synchronization on reconnection and manual synchronization on demand. Both paths should use the same queue and expose pending, synchronizing, synchronized and failed states.

- Core provides durable queue handling, retry scheduling, progress reporting and duplicate prevention. Preserve ordering for dependent operations. Coordinate with the backend to make replay safe.
- Features decide which operations can be queued and how to execute them. Scope queued work to the correct user and profile. Preserve pending operations across restarts and prevent replay under a different account.
- Retry transient failures with backoff only when the operation is safe to replay. Retain unresolved changes for recovery. UI Kit supplies reusable progress and conflict controls.

Choose conflict resolution **per operation**. Detect stale updates using a version or ETag where supported. Decide whether the server or client wins, timestamps are reliable enough for last-write-wins, fields can merge safely, or the user must choose. The backend enforces concurrency and data integrity. Preserve both versions when a conflict still needs resolution.

## 16. Error handling and recovery

**Agreed decision.** Use Fpdart `Either<Failure, T>` for expected repository and use-case outcomes. This resolves the open error-handling question in the earlier overview. Asynchronous operations return `Future<Either<Failure, T>>`.

1. The data source handles the external API. The current network client returns `Either<NetworkFailure, NetworkResponse<T>>`. Its [transport failure](../packages/core/lib/core/data/network/network_failure.dart) is an input to mapping.
2. The repository maps expected infrastructure failures into framework-independent domain failures. Core owns common network, server, storage, parsing, validation and unexpected failure definitions, plus an extensible business failure contract. Each feature defines its own business failures.
3. Use cases propagate failures or apply business rules. Presentation handles both `Left` and `Right`. Keep unexpected programming errors diagnosable with their original stack traces.
4. The feature's presentation mapper resolves feature-specific messages and delegates generic failures to UI Kit's shared mapper. Use the appropriate Core or feature localization resources. Keep raw server messages and stack traces out of the UI.

UI Kit owns reusable error views, banners, dialogs, snackbars, inline errors and retry controls. The feature chooses the response for each journey.

| Situation | Presentation and recovery |
| --- | --- |
| Invalid field | Show an inline message and preserve the entered value. |
| Initial load failed | Show a full-page error and offer retry when safe. |
| Background refresh failed | Keep usable content visible and indicate that refresh failed. |
| Offline or timed out | Indicate connectivity state and offer an eligible offline path or retry. |
| Session expired | Request authentication and protect user-specific content. |
| Business conflict | Explain the conflict and offer the allowed corrective actions. |

## 17. Logging and security

Inject a common Core logging abstraction. Support console, Crashlytics where available, and combined implementations. Use development diagnostics locally and selective, sanitized reporting in production. Log an unexpected failure once at the boundary with enough context to diagnose it. Avoid treating routine validation failures as crashes.

Core supplies secure storage, token handling, encryption abstractions, session infrastructure and log sanitization. Features own their authentication flows and request only the permissions they need. The backend enforces access and ownership. Keep credentials, tokens and sensitive personal information out of source, logs and fixtures. Clear sensitive session state on logout.

## 18. Configuration and shared UI

Keep deployment environment, branding and feature availability independent. Support development and production. Preserve the existing flavors described in the [structure guide](PROJECT_STRUCTURE.md#15-flavors).

**Planned.** Resolve runtime availability from local defaults, valid Firebase Remote Config overrides and cached values when offline. Apply the same result to the dashboard, routes and feature initialization. A flag cannot authorize a request or add a private module missing from the build.

Reuse Core theme and device utilities and customizable UI Kit components. Keep journey decisions in the feature. Use FlutterGen for new package-owned assets and `gen-l10n` for shared and feature-specific translations. See [asset ownership](PROJECT_STRUCTURE.md#10-asset-management) and [localization](PROJECT_STRUCTURE.md#11-localization).

## 19. Performance and architectural compliance

Keep startup work small, subscribe only to relevant state changes and lazily render large lists. Paginate data, size and cache images appropriately, debounce repeated input and use efficient database operations. Profile heavy work before moving it to an isolate on supported platforms.

Measure startup, frame rendering, memory and network behavior with Flutter DevTools and platform-appropriate monitoring. Include lower-resource devices such as Raspberry Pi when relevant. Establish performance budgets from measured behavior.

### Review a change

1. Discuss the requirement and agree on scope before editing. Implement the functionality, verify the flow and edge cases, then add relevant tests. Test-first development is optional.
2. Check package imports and layer boundaries. Ensure every external operation uses a data source and every business operation has a use case. Verify that widgets contain no business logic or hardcoded user-facing messages.
3. Test success, failure, cleanup and applicable offline paths. Follow the [testing structure](PROJECT_STRUCTURE.md#12-testing-structure) and update the owning package's README and AGENTS.md.
4. Prevent new violations. Document existing ones with a source location, impact and a separate refactoring proposal. See [known deviations](PROJECT_STRUCTURE.md#20-existing-architectural-deviations), including Core's current dependency on a Schools handler.

**Planned enforcement.** Establish a baseline of existing violations and reduce it as tickets close. Add targeted analyzer rules, custom lints, architecture tests, Git hooks and CI checks in later phases. Keep review focused on newly introduced issues.

## 20. Architecture Decision Records

An Architecture Decision Record (ADR) preserves the reasoning behind a significant choice. Use one when a decision affects several packages, changes a lasting boundary or commits the project to a difficult-to-reverse approach. Routine implementation details belong in the package guide.

For example, selecting `Either<Failure, T>` across repositories and use cases merits a record because it changes contracts across layers. Choosing a particular screen's retry button label belongs in that feature's localization resources.

**Planned locations.** Project-wide records belong in `docs/adr/`. Decisions confined to a package belong in its own `docs/adr/`. Keep private decisions in their private repository. Individual records will be created in a separately approved phase.

| Field | What to capture |
| --- | --- |
| Title, date and status | Identify the decision and mark it Proposed, Accepted, Deprecated or Superseded. |
| Context | Explain the problem, constraints and affected consumers. |
| Options considered | Compare the alternatives using the same criteria. |
| Decision and rationale | State the choice and why it fits the project. |
| Consequences | Record benefits, costs, limitations and migration implications. |
| Related documents | Link relevant guides, source files and any earlier or superseding decision. |

When a decision changes, preserve the earlier reasoning and link the replacement record. Update this guide to reflect the active standard.
