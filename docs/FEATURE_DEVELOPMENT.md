# Feature development in Flutter End to End

Use this guide to take a requirement from the first conversation to a verified change. It applies to developers and AI agents working on the Flutter host, its packages and integrations with separate backend repositories. The [project overview](PROJECT_OVERVIEW.md) explains the learning goals. Every example should teach a technique that a developer can safely carry into a production project.

**Start with the [checklist for your ticket](#25-checklists-by-requirement)** or follow the [Expense Tracker walkthrough](#26-expense-tracker-walkthrough) from acceptance criteria to delivery.

| Stage | Decisions and actions |
| --- | --- |
| Understand | [Workflow](#1-development-workflow) · [Requirements](#2-requirement-analysis) · [Ownership](#3-classification-and-ownership) · [Impact](#4-impact-analysis) · [Reuse](#5-discover-existing-capabilities) · [Approval](#6-solution-design-and-approval) |
| Set up | [New package](#7-create-a-feature-package) · [Layout](#8-choose-a-layout) · [Dependencies](#9-manage-dependencies) |
| Build a journey | [Domain](#10-implement-the-domain) · [Data](#11-implement-data-access) · [API](#12-agree-on-the-api-contract) · [State](#13-design-presentation-state) · [UI](#14-build-the-interface) |
| Integrate | [Routing](#15-integrate-routes-and-deep-links) · [Lifetimes](#16-initialize-and-release-resources) · [Configuration](#17-configure-feature-availability) · [Localization](#18-add-assets-and-translations) |
| Handle failures | [Offline behavior](#19-design-offline-behavior) · [Recovery and logging](#20-handle-failures-and-log-events) |
| Deliver | [Multiple repositories](#21-coordinate-repositories) · [Validation](#22-verify-functionality-and-write-tests) · [Documentation](#23-update-documentation) · [Review and delivery](#24-review-and-deliver) |

## 1. Development workflow

1. Understand the user journey. Read applicable `AGENTS.md` files, package READMEs, [project structure](PROJECT_STRUCTURE.md), [architecture](ARCHITECTURE.md), [coding standards](CODING_STANDARDS.md) and relevant [decision records](adr/README.md).
2. Inspect the current behavior and working trees. Identify affected repositories, reusable capabilities, risks and open questions. For a bug, reproduce it or record why reproduction is blocked.
3. Discuss the solution and obtain approval for the scope **before editing files**. Agree on API changes before implementing either side.
4. Establish the common foundation. Identify shared domain concepts, repository boundaries, data ownership and package structure. Then implement one business journey at a time through domain, data, state and UI. Verify that journey before building the next.
5. Exercise the complete flow and edge cases. Correct defects, write and run the relevant automated tests, update documentation and review the diff. Report the outcome and any gaps.

Apply the standards to new and changed behavior. Keep [existing deviations](PROJECT_STRUCTURE.md#20-existing-architectural-deviations) in separate refactoring work unless the approved change addresses them. Planned infrastructure and automation in this guide describe a direction. Check what is available in the current checkout before designing around it.

## 2. Requirement analysis

Write the requirement in terms the user can verify. A small ticket may need only a few sentences. For a larger change, use this outline in the discussion or design document.

| Question | Record |
| --- | --- |
| Who needs what outcome? | Actor, goal, starting point and current behavior |
| What changes for them? | Steps, permissions, rules, inputs and observable result |
| What happens when things go wrong? | Invalid input, missing data, interruptions, duplicate actions and recovery |
| How will we know it works? | Acceptance criteria with starting conditions, an action and an expected outcome |
| What stays unchanged? | Exclusions, existing clients, supported platforms and data to preserve |
| What needs clarification? | Unresolved business decisions, constraints and assumptions that could change the solution |

For example, “Given a saved list, when refresh times out, the previous rows remain visible and the user can retry.” This distinguishes a failed refresh from an initial load failure and a successful empty result.

## 3. Classification and ownership

Classify the change by responsibility. An independent user capability, its own business rules and data, independent availability or a standalone learning goal all support a new package. A new page alone rarely establishes that boundary.

| Requirement | Default owner and approach |
| --- | --- |
| New independent feature | Create a workspace package under `features/`. A standalone barcode scanner is one example. |
| Subfeature | Keep a journey that only makes sense within its parent inside that package. |
| Enhancement | Extend the existing operation and preserve its public contract where possible. |
| Bug fix | Locate the broken responsibility, correct it there and cover the regression. |
| Shared infrastructure or UI | Choose Core for generic infrastructure, UI Kit for customizable controls or a distinct shared package when justified. |
| Refactoring or technical debt | Name the boundary being improved and behavior to preserve. |
| Performance or security | Identify the affected path and define a measurable improvement or the access rule to enforce. |
| Migration or configuration | Identify consumers, supported versions, defaults and recovery on failure. |
| Documentation | Update the guide closest to the decision, with private details kept in the owning repository. |

Keep the [dashboard](../lib/features/dashboard) under `lib/`. Its migration is separate work. Features never import sibling features. The host composes them, UI Kit may depend on Core, and shared packages stay independent of features. See [ADR-002](adr/ADR-002-feature-independence.md).

## 4. Impact analysis

Size the analysis by risk. A one-line permission change can have a larger impact than a new page.

| Risk | What to present before implementation |
| --- | --- |
| Trivial | Intended change and affected files |
| Small | Affected components, observable behavior and regression risk |
| Medium | Package dependencies, layer boundaries, integration points and validation plan |
| Large | Affected repositories, platforms, contracts, data, lifecycle, alternatives and rollout order |
| Critical | Include migration, recovery, rollback and compatibility with deployed versions and existing data |

Trace entry points through routes, guards, configuration, state, use cases, APIs and storage. Follow the result back to the UI. Check shared consumers, offline behavior, permissions, localization, accessibility, performance, tests and documentation where relevant. Identify what remains unknown. For changes involving a backend or submodule, start [repository coordination](#21-coordinate-repositories) now.

## 5. Discover existing capabilities

Search the owning package, shared package public APIs, their documentation and the declared dependencies. Inspect other features for patterns while preserving their independence.

| Need | Where to look first | What the feature still decides |
| --- | --- | --- |
| Progress or input | UI Kit's [adaptive indicator](../packages/ui_kit/lib/widgets/responsive_widgets/adaptive_loading_indicator.dart), [button](../packages/ui_kit/lib/widgets/responsive_widgets/adaptive_button.dart) and [text field](../packages/ui_kit/lib/widgets/non_responsive_widgets/text_field.dart) | When to show progress, labels, validation and submission |
| Networking | Core's [network client](../packages/core/lib/core/data/network/network_client.dart) | Endpoint, payload, mapping and operation policy |
| Persistence | Core's [database handler](../packages/core/lib/core/data/db/db_handler.dart) and [registry](../packages/core/lib/core/data/db/db_handler_registry.dart) | Schema, queries, migration and reconciliation |

Reuse a suitable API. If it needs customization, evaluate a backward-compatible extension and verify existing consumers. Keep behavior local when it encodes a journey's rules. A general date picker can belong to UI Kit from its first use while an allowed booking window stays in the feature. Weigh ownership, reuse and maintenance cost before extracting code.

## 6. Solution design and approval

Read-only investigation and proposals can proceed during discussion. Present enough detail for the owner to decide whether the change meets the requirement. A useful proposal covers the outcome, affected packages and repositories, existing components to reuse, proposed data flow and UI, dependency and contract changes, alternatives, risks, implementation order and verification. Include unresolved questions and exclusions.

| Scope | Where to keep the decision |
| --- | --- |
| Small fix or enhancement | Conversation or ticket |
| Complex feature | `features/<name>/docs/designs/` |
| Project-wide design | `docs/designs/` |
| Cross-repository change | Coordinated design with links and appropriate visibility in each repository |
| Significant lasting decision | [ADR](adr/README.md) at the owning scope |
| Breaking change or migration | Design with compatibility, rollout and rollback steps |

Do the approved work without reconfirming routine steps. If a new dependency, architecture change, breaking API, unexpected schema change or additional repository falls outside that agreement, explain the impact and obtain approval before expanding scope. Continue independent approved work. [Git and deployment actions](CODING_STANDARDS.md#ai-collaboration-and-approval) require their own authorization.

## 7. Create a feature package

Use this sequence for a new independent feature. For an existing feature, start with its current entry point and preserve its layout.

1. Choose a descriptive `snake_case` name under `features/`. Check the [workspace](../pubspec.yaml) for naming and dependency conflicts.
2. Give the package its own `pubspec.yaml` with matching name, aligned SDK constraints, `resolution: workspace` and direct dependencies. Add the package path to the root `workspace` list and a direct host dependency when the host consumes it.
3. Create a focused public barrel and the injection, router and wrapper files under `lib/core/`. Export the entry APIs required by the host. Use [grouped barrels and relative imports](CODING_STANDARDS.md#5-imports-and-exports) within `lib/` and package imports across packages.
4. Choose the internal layout below. Create only the responsibilities the feature needs. Keep implementation details private to the package. Where `lib/src/` is used, keep it behind public exports.
5. Add `README.md` and `AGENTS.md`. Include local assets, localization, configuration, platform setup and offline support where applicable. Add relevant tests during validation.
6. Resolve approved dependencies with `fvm flutter pub get` from the workspace root. Review the lockfile change, integrate the route through the host and verify entry, exit and re-entry.

Use the manual steps and directory templates today. A scaffolding CLI or Mason templates, workspace registration automation and structural validation are future work.

## 8. Choose a layout

Use the [complete directory trees](PROJECT_STRUCTURE.md#6-internal-feature-structure). Consider the number of business journeys, rules and data they share, offline needs, expected growth and how easily each part can be tested.

| Layout | Choose it when | Organize the package around |
| --- | --- | --- |
| [Layer-first](PROJECT_STRUCTURE.md#61-layer-first-structure) | One or a few closely related journeys change together | Package-wide `domain/`, `data/` and `presentation/` |
| [Feature-first](PROJECT_STRUCTURE.md#62-feature-first-structure) | Subfeatures own distinct rules and sources | A set of layers inside each functional area |
| [Hybrid](PROJECT_STRUCTURE.md#63-hybrid-structure) | Several journeys share entities and storage | Shared domain and data with separate presentation areas |

Document the choice and rationale in the package README and AGENTS guide. Apply Clean Architecture at every size. Avoid empty folders and arbitrary mixing of layouts. Discuss a structural migration separately if ownership changes.

## 9. Manage dependencies

### Select and approve

Explain the unmet need, existing alternatives, owning package, supported SDKs and platforms, maintenance history, license, security considerations, transitive cost, build size, performance, testability and replacement cost.

- Reuse a declared dependency within scope. Mention adding an existing workspace library to another package in the proposal.
- Get approval for new third-party or development dependencies, platform plugins, Git dependencies, replacements, major upgrades, prereleases and overrides. Approval in the implementation plan covers the specified change.
- Declare each direct import in the consuming package. Keep development tools with their consumers and workspace tooling at the root. Avoid relying on transitive imports or re-exporting vendors for convenience.
- Keep network, persistence, permissions, authentication, analytics and other infrastructure behind application-oriented contracts. State libraries, Equatable, Fpdart and simple utilities generally need no wrapper. Put business-specific contracts in the feature. Keep infrastructure types out of the domain.

### Coordinate versions

Use the [FVM pin](../.fvmrc), align Dart SDK constraints and prefer consistent caret constraints for regular and development dependencies across consumers. Avoid `any` and implicit unbounded versions in new declarations. Explain exact pins and pin approved Git sources to immutable commits. Keep the workspace `pubspec.lock` under version control and review unexpected resolution changes.

Check patches against affected packages. For minor releases, also review the changelog and regression risks. Plan major or SDK upgrades across consumers with migration and compatibility checks. Prioritize security fixes and scope unrelated upgrades separately.

### Control temporary overrides

Investigate a conflict first. For an approved temporary workaround, centralize a committed override in the root `pubspec.yaml`. Record the reason, owner, tracking reference, review date and removal condition beside it. Validate affected packages, revisit the override during maintenance and remove it once the underlying issue is resolved. Keep local experiments in an untracked `pubspec_overrides.yaml`. Never commit machine-specific paths or unverified forks.

## 10. Implement the domain

Start with business language and rules. Apply [ADR-001](adr/ADR-001-clean-architecture.md) and keep the domain pure Dart, including the dependencies of shared abstractions.

| Decision | Owner | Example |
| --- | --- | --- |
| Identity and behavior of one record | Immutable entity | Whether a pending expense can be edited |
| Validity and equality of a constrained value | Value object | A positive amount in a known currency |
| Calculation across records | Domain service | Total expenses in one currency |
| Decision across multiple inputs | Domain policy | Whether a budget requires approval |
| Access to related business data | Repository contract | Read and save expenses |
| One business operation | Callable use case | Add an expense or watch the list |

Use primitives for ordinary fields. For a constrained value, restrict construction, validate every creation path and return a structured failure for expected invalid input. Compare value objects by contents. Inject sources of time or identifiers where determinism matters. Keep Flutter, GetIt, JSON, database annotations and localized messages out of business types.

Group related operations in a cohesive `abstract interface class`. Split read and write contracts when clients need different responsibilities. Avoid a generic CRUD base by default. Expose domain types only.

Give every operation, including CRUD, its own `VerbNounUseCase` with constructor injection and a `call()` method. Use no argument, one simple positional value or an immutable object in `domain/params/` for related inputs. A generic base use case is optional only when a shared requirement justifies it.

| Expected outcome | Signature |
| --- | --- |
| Synchronous, fallible operation | `Either<Failure, T>` |
| Asynchronous operation | `Future<Either<Failure, T>>` |
| Reactive operation | `Stream<Either<Failure, T>>` |
| Successful operation with no payload | Use `Unit` for `T` |

An individual use case can depend on repository contracts, policies and services. A workflow may coordinate other independent use cases when it reuses real business operations. Define ordering, transaction boundaries, partial success and recovery. For example, if registration succeeds and sending a notification fails, retry only the notification when safe. Avoid cycles, deep chains and calls into another feature.

## 11. Implement data access

A layer-first feature with remote and local storage can organize its data layer under `lib/` like this.

```text
data/
├── data_sources/
│   ├── local/
│   └── remote/
├── models/
│   ├── requests/
│   ├── responses/
│   └── local/
├── mappers/
└── repositories/
```

1. Define a model for each distinct representation. Separate request, response and stored models when responsibilities or fields differ. Use manual conversion or `json_serializable`. Check nulls, missing required fields, unknown values, timestamps and units. Preserve meaningful absence.
2. Create a dedicated data source for each external source used. Keep endpoint calls, decoding and persistence details here. Introduce a source interface when substitution, multiple implementations or isolation in tests warrants it.
3. Map explicitly between models and entities. Use separate mapper extensions for direct conversions and classes for complex or injected mappings. Avoid model inheritance from entities. Regenerate output from its inputs following [serialization conventions](CODING_STANDARDS.md#16-models-serialization-and-code-generation).
4. Implement the repository contract. Coordinate source selection, caching, invalidation, synchronization and consistency. Delegate complex coordination to a data-layer service if needed. Convert expected errors to failures at this boundary.

For a successful lookup with no records, return `Right([])`. A missing required ID is a decoding failure. Returning a fabricated ID or an empty list would hide the defect.

## 12. Agree on the API contract

For new or modified APIs, agree on the contract during design, before either implementation. Compare existing endpoints and clients. Record the contract in the owning backend's OpenAPI document or equivalent and coordinate changes with Flutter.

| Contract area | Agree on |
| --- | --- |
| Access | Resource, method, authentication, authorization and ownership |
| Request | Headers, path and query parameters, payload, validation, dates, time zones and units |
| Result | Status codes, field types, nullability, stable error identifiers and example responses |
| Collections | Filtering, ordering, pagination and empty results |
| Writes | Duplicate handling, idempotency, concurrency, offline replay and partial failure |
| Evolution | Older clients, versioning if needed, migration, rollout order and rollback |

Use a named Core client or derive a journey client for scoped headers, base URL or interceptors. Keep endpoint definitions, authentication requirements and request construction in the feature. Let Core handle shared transport configuration. Cancel only owned requests, set justified timeout overrides and [retry safely](#20-handle-failures-and-log-events). See [ADR-006](adr/ADR-006-networking.md).

Once agreed, both sides can work independently against synthetic examples. Verify real integration in development, including malformed input, denied access, failure responses and previously supported clients. Keep private contracts and fixtures in their owning repositories.

## 13. Design presentation state

Choose the approach per [ADR-004](adr/ADR-004-state-management.md). BLoC suits event-driven workflows, Cubit simpler transitions, Riverpod reactive examples and Provider simple shared state. Retain the existing choice during enhancements, including BLoC/Cubit in Daily Tracker. Justify mixing approaches or changing libraries. Use GetIt for dependency injection across features.

- Keep theme and locale with the host, authentication with the session and journey data with the narrowest owner that needs it. Keep temporary control state in the widget with `setState` or a notifier where useful.
- Inject use cases into state components. Keep repositories, external I/O and `BuildContext` outside them. Handle `Left` and `Right` with exhaustive pattern matching.
- Use [immutable sealed state hierarchies with final variants](CODING_STANDARDS.md#13-state-management-conventions) for custom states. Protect collections and include all render-relevant values in equality. Render exhaustively.
- Distinguish initial loading, successful content, empty results and failure. For refresh or pagination, retain usable data and represent progress or failure alongside it. Add submission, partial success, offline or session states when needed.
- Render persistent state with builders or selectors. Trigger navigation, dialogs, sheets and snackbars once through listeners or effects. Avoid repeating them on rebuild.
- Debounce search and ignore obsolete results. Prevent overlapping requests for the same page and duplicate submissions. Order dependent updates. Cancel owned work and stop emitting after disposal.

## 14. Build the interface

Compose a page from focused widgets. A list page might own the toolbar, filters and results section while a row renders one record. Prefer `const` and stateless widgets where possible. Create controllers once and release them with their owner. Keep external calls and side effects out of `build()`.

**Design system.** UI Kit centralizes reusable, customizable controls, loaders, feedback and adaptive behavior. Use [Core theme values and shared tokens](CODING_STANDARDS.md#11-ui-development-standards) for colors, typography, spacing, radii, elevation, motion and breakpoints. Pass localized labels, values, validators and callbacks from the feature. Keep business-specific compositions and justified style extensions local.

| Concern | Implementation and verification |
| --- | --- |
| Forms | Choose keyboard types, autofill and focus order. Show field feedback, retain input on failure and handle unsaved edits. Domain rules apply to every entry point. The backend enforces permissions and data integrity. |
| Adaptive layout | Use available space. Try a compact column, wider multi-column or master-detail layout as appropriate. Check resizing, orientation, safe areas, keyboard insets, split screens and supported foldables. |
| Interaction | Verify touch, keyboard, focus, shortcuts, pointer and hover behavior where applicable. Check browser and platform back navigation. |
| Accessibility | Check semantics, screen readers, touch targets, contrast, text scaling, reduced motion, accessible errors and alternatives to color-only feedback or complex gestures. |
| Appearance | Verify light and dark themes, long translations and both reading directions. Use presentation mappers for formatted labels or view-specific models. |
| Performance | Limit rebuilds with selectors, render large lists lazily, paginate and size images appropriately. Profile heavy work before caching or moving CPU work off the UI isolate. |

## 15. Integrate routes and deep links

Expose a GoRouter module through the package barrel. Keep names globally unique, paths consistently prefixed and child routes, parameters and feature guards local. Compose entry routes in the [host router](../lib/core/routing/routing.dart). The host owns global redirects, availability and unknown destinations.

Use named routes, path parameters for identifiers and query parameters for optional shareable state. A URL must contain enough information to reconstruct the destination after a refresh. Avoid relying solely on `extra`. Validate incoming values before use.

```text
Dashboard, notification or direct link
    → Resolve and validate destination
    → Check availability and session
    → Restore eligible destination after sign-in if needed
    → Initialize feature and localization scope
    → Open the requested page or show recovery
```

Use typed results for returning values. Route between features through host callbacks or injected contracts. Keep shared session state behind an abstraction. Use an explicit event contract only where independent communication requires one.

Check cold, background and foreground entry, duplicate notifications, back navigation, invalid or expired links, missing resources, disabled features and web refresh. Recheck access on return from sign-in. Protected resources still require backend authorization.

## 16. Initialize and release resources

Keep route construction lightweight. Register shared essentials at startup and initialize feature dependencies lazily in the entry wrapper. This controls lifetime independently of whether code is bundled. See [ADR-003](adr/ADR-003-dependency-injection.md) and the [Smart Control entry example](../features/smart_control_iot/lib/core/smart_control_wrapper_page.dart).

| Owner | Typical resources | Release point |
| --- | --- | --- |
| Application | Configuration, logging, lazy shared client and database | Host teardown |
| Session | Identity, credentials, account caches | Logout, switch or expiration |
| Feature | Scoped repositories, sources, journey clients | Exit from the whole feature |
| Journey | Multi-step form state | Completion or cancellation |
| Page | Factory-created BLoC or Cubit, subscriptions | Page removal |
| Widget | Text controllers, focus nodes, animations | Widget disposal |

Use GetIt in composition modules and inject dependencies through constructors. Choose factories for fresh instances and scoped lazy singletons for shared ones. Let concurrent entries await the same initialization. Await prerequisites, show progress and undo partial registrations before a safe retry. Opening a child must preserve parent state. Release owned requests, timers, subscriptions, workers and sockets without closing shared resources. Check exit, re-entry and account changes during a request.

## 17. Configure feature availability

Keep the following decisions independent and expose typed configuration to consumers.

| Decision | Responsibility |
| --- | --- |
| Environment | Development or production service URLs, logging, analytics and diagnostics. Validate required settings and guard against development endpoints in production. Keep backend secrets off the client. |
| Flavor | Branding and packaging. Preserve [Android flavors](PROJECT_STRUCTURE.md#15-flavors) `dash`, `flutter` and `dart`. Check native targets before claiming a supported combination. |
| Platform and build | Determine what is included and supported. A runtime flag cannot supply an absent module. |
| Runtime policy | Decide whether an included capability is enabled for the current context. |

**Planned shared policy.** Core has a [Firebase Remote Config service](../packages/core/lib/core/firebase/services/firebase_remote_config_service.dart). The common availability policy in the [structure guide](PROJECT_STRUCTURE.md#16-feature-configuration) still needs implementation.

1. Start with typed local defaults. Apply valid previously activated values, then fetch and validate remote updates without unnecessarily delaying startup. Retain a valid cached or local value when offline or when an override is invalid.
2. Use the same resolution for dashboard visibility, route eligibility and lazy initialization. Respect build, platform, flavor and environment restrictions. Handle user permissions separately and enforce authorization on the backend.
3. Block direct entry to unavailable features. Define how to protect unsaved work if a flag changes during a journey. Document defaults, activation timing, refresh policy and retirement of obsolete flags.

## 18. Add assets and translations

Declare new resources in the owning pubspec, use `snake_case` names and generate package-aware references with FlutterGen. Preserve existing host `asset/` paths. Place reusable illustrations in `packages/ui_kit/assets/` and feature resources in `features/<name>/assets/`. Verify loading from a consuming application. See [asset ownership](PROJECT_STRUCTURE.md#10-asset-management).

Follow [ADR-008](adr/ADR-008-hybrid-localization.md). The host owns locale selection, persistence and app delegates. Core owns [common messages](../packages/core/lib/l10n). Put business terms and feature errors in the owning package's `lib/l10n/` ARB files. Configure a unique generated class in `l10n.yaml`, use `gen-l10n` and expose the delegate through the package API. The entry wrapper supplies it for dashboard and direct entry while inheriting the host locale.

Verify English, Spanish, Hindi and Hebrew (`en`, `es`, `hi`, `he`). Check missing keys, placeholders, plurals, dates, numbers, currencies and switching languages while the feature is open. Use complete translated messages, directional spacing and alignment, and check directional icons and navigation in RTL. Pass resolved strings into shared controls.

## 19. Design offline behavior

Choose a policy **per operation** using [ADR-007](adr/ADR-007-offline-architecture.md). Record freshness, invalidation, account and profile isolation, allowed fallback conditions and the visible result. A failed authorization check must never reveal protected cached data.

| Policy | Behavior |
| --- | --- |
| Online only | Require a current server decision, such as authentication. |
| Local only | Read or store a device preference locally. |
| Cache first | Use a valid cached value, otherwise fetch it. |
| Network first | Try the server and allow an eligible cached fallback on specified transient failures. |
| Stale-while-revalidate | Show the prior value and indicate background refresh. |
| Offline first | Persist eligible work locally and reconcile it later. |

Core owns reusable database setup, connectivity, handler registration and shared synchronization infrastructure. The feature owns tables, queries, migrations, handlers and business policies. Confirm available implementations before estimating work. Durable synchronization and conflict handling are target capabilities.

### Design a recoverable write

1. Validate the operation and persist the local change and pending work atomically where possible. Show a pending state only after durable storage succeeds.
2. Scope the queue to the account and profile. Preserve it across restarts. Define a logout policy that protects unresolved work and prevents replay under another identity.
3. Coordinate automatic and manual sync through the same queue. Prevent concurrent duplicate work, preserve dependencies and use a stable operation identifier with backend support for safe replay.
4. Show pending, synchronizing, synchronized and failed states. Retry transient failures with bounded backoff when safe. Retain unresolved changes and offer recovery for permanent failures.
5. Choose conflict handling for each write. A version or ETag can detect a stale edit. Consider server precedence, permitted client precedence, reliable timestamp ordering, merging independent fields or user resolution. Preserve both versions until resolved. The backend enforces concurrency and data integrity.

Version schemas explicitly. Use incremental migrations with transactions where appropriate. Test supported older schemas, pending operations and recovery after interruption. Preserve user data and avoid destructive database recreation in production. Discuss unexpected schema changes before editing.

## 20. Handle failures and log events

Use the convention in [ADR-005](adr/ADR-005-error-handling.md), including when an older example uses the opposite ordering.

```text
Data source → Repository maps transport, parsing or storage errors
            → Left(Failure) or Right(value) → Use case
            → State component → Localized feedback and recovery
```

Core owns generic network, timeout, authentication, authorization, storage, parsing, validation, server and unexpected failures. The feature owns business and operation-specific failures. Its presentation mapper resolves feature errors and delegates common feedback to shared UI Kit behavior using Core translations. Keep raw exceptions, server text and stack traces out of the UI.

| Situation | User experience and retry policy |
| --- | --- |
| Initial load fails | Show recovery and retry if safe. Keep an empty result distinct. |
| Refresh or partial operation fails | Preserve usable content and explain which part failed. |
| Field rejected or submission fails | Keep input and show the correction. Avoid blind resubmission. |
| Temporary outage, timeout or rate limit | Bound retries to safe operations. Respect server retry instructions. Reconcile uncertain writes before repeating them. |
| Session expired or permission denied | Coordinate a controlled refresh or sign-in for expiry. Explain denied access without looping. |
| Conflict or synchronization failure | Keep the pending change visible and offer the approved resolution. |
| Intentional cancellation | Stop work without showing a failure for routine navigation. |

Inject the [Core logger](CODING_STANDARDS.md#15-logging-and-debugging). Use trace where supported and debug for development, info for significant events, warning for recoverable conditions, error for failed operations and fatal for failures that stop the application. Separate operational logging, analytics and crash reporting. Preserve stack traces and report unexpected incidents once with sanitized feature, operation and correlation identifiers where available. Avoid silent catches, direct prints, credentials, tokens, personal data and full confidential payloads.

## 21. Coordinate repositories

Treat one business request as a single plan with independent working trees. Inspect all relevant, accessible implementations before proposing edits. Record unavailable repositories or environments as gaps.

For example, a developer can describe the outcome once and ask for a coordinated review.

> Let users add a note to an existing record and see it after reopening the app. Review the Flutter feature and backend together. Check whether the current API and offline storage support notes, identify any migration, and propose the changes before editing. Older clients must keep working.

Trace the edit through the form, use case, stored record, request, server validation and response. Check whether an older client saving the record could erase the note by omitting the new field. Agree on the meaning of an omitted field, an empty string and an explicit null before changing either side.

| Boundary | Check |
| --- | --- |
| Flutter host and shared packages | Integration, public fallback, routing, shared capabilities and affected consumers |
| Private Flutter submodule | Owning package guidance, local changes, feature layers and integration points |
| Separate backend repository | Existing API, validation, authorization, business logic, persistence and migration needs |

For Daily Tracker, inspect [workspace membership and the bridge](PROJECT_STRUCTURE.md#18-private-submodules) before assuming the private source is enabled. Preserve the current selection and the [public stub](../lib/features/daily_tracker_stub/daily_tracker_entry_point.dart). Keep private code, business decisions, contracts, translations, fixtures and screenshots inside the appropriate private boundary.

1. Check staged, unstaged and untracked work in each affected repository. Preserve developer changes. Distinguish host-only, shared, frontend-only, backend-only and coordinated work.
2. Agree on one design covering affected owners, contract examples, rollout, verification and recovery. Prefer additive, backward-compatible changes. Decide which server, schema and client versions must coexist.
3. Implement only approved portions in dependency order. Verify each side independently, then exercise the full journey against a compatible development backend. Verify public fallback and enabled behavior in available configurations without silently changing the current checkout.
4. Plan deployment and rollback separately. For example, a compatible server addition can precede a client that relies on it. Keep old fields until supported clients no longer need them. Address schema recovery separately from code rollback.
5. Review diffs per repository. Keep commits and pull requests independent and link related work where visibility permits. A submodule change and a parent revision update are separate actions. Provide one [completion report](#completion-report).

## 22. Verify functionality and write tests

**Functionality first.** Identify scenarios during planning. Implement the flow, verify success and edge cases, correct defects, then write automated tests and rerun affected regressions. Test-first development is optional. Prioritize business-critical behavior. Improve coverage incrementally without an initial percentage gate.

| Scope | What to exercise | Where |
| --- | --- | --- |
| Domain | Value boundaries, policies, use case inputs, success and failure | Package unit tests |
| Data | Serialization, malformed data, source selection, failures, cache and conflict outcomes | Package unit and repository tests |
| Presentation | State transitions, stale results, one-time effects, submission and recovery | Package state and widget tests |
| UI | Interaction, adaptive layouts, themes, text scaling, semantics, RTL and useful visual comparisons | Widget, accessibility and selected golden tests |
| Journey | Direct links, unavailable routes, exit, re-entry and supported offline paths | Package integration tests or host `integration_test/` for host and cross-feature flows |
| API and migration | Actual contract compatibility, authorization, upgrades, existing records and pending changes | Owning backend and client suites plus development integration checks |

Use [testing conventions](CODING_STANDARDS.md#21-testing-conventions) and the [test directory guide](PROJECT_STRUCTURE.md#12-testing-structure). Name files `*_test.dart` and cases `should <behavior> when <condition>`. Arrange, Act, Assert. Prefer deterministic fixtures, controlled time and isolated fakes. Avoid live APIs in unit and widget tests. Reset registrations and dispose resources between cases.

For packages with source and test directories, run from the owning package using FVM. Narrow formatting to changed Dart files when appropriate.

```bash
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
```

Run affected host checks separately. Exercise integration tests on the relevant device or platform and verify applicable builds and flavors. Regenerate outputs when inputs change and inspect the diff. Compare diagnostics against the existing baseline. Resolve new issues and record unrelated findings separately. For documentation-only work, check claims, examples, links and anchors.

[Incremental enforcement](CODING_STANDARDS.md#20-code-quality-and-linting) leaves stronger gates for later work. Custom lints, automated dependency and boundary checks, documentation validation, hooks, expanded CI checks and coverage gates are future improvements.

## 23. Update documentation

Update the nearest owner and link common rules. Include a small usage example and explain the learning objective when introducing a capability.

| Change | Document to maintain |
| --- | --- |
| New or changed package | `README.md` for purpose, setup, platforms, public API, layout rationale, state choice and usage. `AGENTS.md` for boundaries, entry points, dependencies, lifecycle, commands and verification. |
| Shared control or service | Owning package guide with customization, example and compatibility notes |
| New integration or configuration | Setup instructions, supported targets, defaults and fallback behavior |
| API or migration | Owning contract, client compatibility, deployment sequence and recovery instructions |
| Project convention | Relevant overview, structure, architecture, coding or workflow guide and applicable root agent instructions |
| Significant decision | [Decision record](adr/README.md) in the owning scope and its index |

Follow the [documentation structure](PROJECT_STRUCTURE.md#19-documentation-structure). Distinguish current behavior, agreed standards and future work. Do not publish private details or create unrelated documentation outside the approved scope.

## 24. Review and deliver

### Definition of Done

Self-review the full diff against the [code review checklist](CODING_STANDARDS.md#24-code-review-checklist). Apply the relevant checks below. Identify any missing evidence.

- [ ] Every acceptance criterion has an observed result. Existing behavior, supported clients and stored data remain compatible or have an approved migration.
- [ ] Package boundaries, layers, dependency choices, resource lifetimes and cleanup follow the agreed design.
- [ ] Loading, empty, failure, recovery, duplicate actions and offline scenarios are covered where relevant.
- [ ] UI reuse, supported layouts, accessibility, localization and both themes were verified on applicable targets.
- [ ] Access controls, sensitive data handling, logging and relevant performance risks were reviewed.
- [ ] Relevant automated tests and regression checks passed. Formatting, analysis, generated output and applicable builds introduce no new issues.
- [ ] Documentation is current. The diff is within scope, preserves developer work and includes no unrelated cleanup.
- [ ] The delivery report identifies actual checks, their outcomes and outstanding risks.

Fix violations introduced by the change. For existing defects, warnings, duplication or outdated dependencies, record the location, impact and suggested follow-up ticket. If an existing issue blocks the requirement, discuss the scope change before fixing it.

### Completion report

Use the most accurate status for the work. **Implemented** means the code is written. **Functionally verified** means the specified flows were exercised. **Tested** means the named automated tests actually ran successfully. **Partially verified** identifies outstanding checks. **Blocked** identifies a dependency or decision preventing progress. Reserve **Complete** for work meeting all applicable criteria.

| Report field | Include |
| --- | --- |
| Outcome | Requirement, status and observed behavior against acceptance criteria |
| Scope | Changes by repository and package, including affected layers, contracts and migrations |
| Compatibility | Existing clients, offline data, rollout risks and recovery where relevant |
| Evidence | Commands, suites, devices, environments, manual results and failed or skipped checks |
| Documentation and gaps | Updated guides, known limitations, pending verification and separate follow-ups |
| Git state | Per-repository changes, submodule revision status and authorized actions actually performed |

Follow [Git conventions](CODING_STANDARDS.md#22-git-conventions). Branch creation, staging, commits, pushes, pull requests, merges, submodule revision updates and deployment each need explicit authorization covering that action. When authorized, use related ticket-based branches and Conventional Commits. Include the requirement, summary, affected packages, design decisions, checks, appropriate UI evidence, linked changes, migration, risks and rollback in each pull request.

## 25. Checklists by requirement

Start with the applicable checklist and combine them for mixed work. Use [scope and approval](#6-solution-design-and-approval) before editing and the [Definition of Done](#definition-of-done) before closing.

### New feature

- [ ] Confirm independence, learning goal and [layout](#8-choose-a-layout). Create the [package](#7-create-a-feature-package), focused exports and both package guides.
- [ ] Deliver one complete business journey at a time. Verify [entry](#15-integrate-routes-and-deep-links), exit, re-entry, failure and integration with the host.

### Enhancement

- [ ] Trace the existing flow and [reuse](#5-discover-existing-capabilities) its state owner, contracts and controls.
- [ ] Check new behavior and regressions for existing users, stored data and consumers.

### Bug fix

- [ ] Capture expected and actual results, reproduction steps and the affected layer.
- [ ] Correct the cause, repeat the original steps and add a [regression test](#22-verify-functionality-and-write-tests).

### Refactoring

- [ ] Identify the [boundary](#3-classification-and-ownership), public contracts and observable behavior to preserve.
- [ ] Compare behavior before and after, check consumers and separate unrelated changes.

### Shared Core functionality

- [ ] Establish a generic, feature-independent [contract](#9-manage-dependencies) and a clear resource owner.
- [ ] Test success, failure, cleanup and existing consumer compatibility. Document how to integrate the service.

### Shared UI Kit component

- [ ] Inspect similar controls and [theme values](#14-build-the-interface). Accept labels, values and callbacks without business logic.
- [ ] Verify customization, consumers, light and dark themes, adaptive layout, accessibility and RTL. Include usage guidance.

### API integration

- [ ] Agree on the [contract](#12-agree-on-the-api-contract), authentication, permissions, validation, errors and compatibility.
- [ ] Verify mapping, malformed responses, cancellation, retry safety and integration against the development backend.

### Database migration

- [ ] Confirm approval, versions, supported upgrade paths and [recovery strategy](#19-design-offline-behavior).
- [ ] Exercise upgrades and interruption with representative records. Verify data integrity and pending work after restart.

### Offline functionality

- [ ] Select a [policy for each operation](#19-design-offline-behavior), including expiry, permissions, identity isolation and conflicts.
- [ ] Test offline entry, restart, reconnection, manual sync, repeated delivery, account changes and recovery.

### Performance improvement

- [ ] Measure the affected journey on a representative target and identify the bottleneck using the [performance guidance](ARCHITECTURE.md#19-performance-and-architectural-compliance).
- [ ] Repeat the same measurement after the change. Report results and check behavior, resource use and regressions.

### Cross-repository development

- [ ] Identify [affected working trees](#21-coordinate-repositories), visibility, compatible versions, implementation order and recovery.
- [ ] Verify each side and the integrated flow. Report per-repository status, private fallback coverage and remaining gaps together.

### Configuration change

- [ ] Identify the [configuration owner](#17-configure-feature-availability), default, supported targets, override precedence and rollback.
- [ ] Check valid, missing, invalid and offline values. Verify that unavailable features stay inaccessible through direct links.

### Documentation only

- [ ] Verify claims against code and accepted decisions. Keep examples fictional or public and distinguish [planned work](#23-update-documentation).
- [ ] Check references, anchors, examples, rendering and the final diff for unintended edits.

## 26. Expense Tracker walkthrough

**Fictional example.** This walkthrough describes a proposed feature and API. It makes no claim that the package, endpoint, queue or tests already exist. It shows how to apply the workflow to one complete journey.

### Define the outcome

A traveler wants to record an expense without connectivity and see it after reopening the app. On reconnect, the server should store one expense even if the first response is lost. Limit this example to one account, a single currency (INR) and the add-and-list journey. Exclude editing, currency conversion and reporting.

| Given | When | Expected result |
| --- | --- | --- |
| An eligible user with no saved rows | They open Expenses | The empty screen offers Add expense. |
| The device is offline | They save ₹42.50 for Travel | One pending row appears and survives restart. |
| The amount is zero or invalid | They submit | The form retains input and shows an inline correction. No row or queued write is created. |
| The server saved the expense but the response was lost | The user retries | The same operation resolves to the same server record. One synchronized row remains. |
| Another user signs in | They open Expenses | They cannot read or replay the first user's pending work. |

### Scope and agree on the design

Treat Expenses as a new independent learning example. The host provides entry, the feature owns spending rules and storage, and a separate example backend owns reconciliation. A durable write and a new endpoint make this a multi-repository design. Check Core storage, queue capabilities, network clients, UI Kit controls and existing dependencies. Identify any missing shared support and propose it explicitly.

Compare online-only submission with offline-first creation. Only the second meets the restart criterion. Agree on the local schema, replay contract, routes, recovery, package changes and verification before editing. Record the design in the feature's `docs/designs/` and keep server implementation details with the backend.

### Prepare the contract and package

For this example, agree that `POST /expenses` takes an authenticated request with a stable operation ID. The server scopes that ID to the authenticated owner. It stores the outcome with the expense so that the same ID and payload return the original record. Reuse of the same ID with different content produces a conflict.

A sample request body uses minor units to represent ₹42.50 exactly.

```json
{
  "operationId": "example-op-17",
  "amountMinor": 4250,
  "currency": "INR",
  "category": "travel"
}
```

The example success response identifies both the canonical record and the pending operation.

```json
{
  "id": "example-expense-31",
  "operationId": "example-op-17",
  "version": 1
}
```

Define validation and access errors, duplicate behavior and the retention period for replay results before relying on retries. If that period expires, reconcile the operation with the backend before attempting another create.

Register `features/expense_tracker/` in the workspace and declare the host dependency. Choose layer-first because the form and list share one domain and one storage model. Use a Cubit for the submission flow and a separate list state owner. Record those choices, setup, entry points, supported platforms and verification steps in the package README and AGENTS guide.

```text
features/expense_tracker/
├── AGENTS.md
├── README.md
├── pubspec.yaml
├── l10n.yaml
├── lib/
│   ├── expense_tracker.dart
│   ├── core/
│   │   ├── expense_tracker_injection_module.dart
│   │   ├── expense_tracker_router_module.dart
│   │   └── expense_tracker_wrapper_page.dart
│   ├── domain/
│   │   ├── entities/expense_entity.dart
│   │   ├── value_objects/expense_amount.dart
│   │   ├── repositories/expense_repository.dart
│   │   └── use_cases/
│   │       ├── add_expense_use_case.dart
│   │       └── watch_expenses_use_case.dart
│   ├── data/
│   │   ├── data_sources/
│   │   │   ├── local/expense_local_data_source.dart
│   │   │   └── remote/expense_remote_data_source.dart
│   │   ├── models/
│   │   ├── mappers/
│   │   └── repositories/expense_repository_impl.dart
│   ├── presentation/
│   │   ├── cubit/
│   │   ├── pages/
│   │   └── widgets/
│   └── l10n/
└── test/
```

This abbreviated tree shows the main entry points. Add grouped barrels, individual models, local migration files and tests as their responsibilities are implemented.

### Implement the journey

1. **Open the list.** Export named GoRouter routes for `/expenses` and `/expenses/add`. Apply the agreed local default and any valid remote override through the same availability check for normal and direct entry. The wrapper prepares GetIt bindings, storage and the feature delegate once. Resolve page Cubits from factories.
2. **Observe saved data.** `WatchExpensesUseCase` consumes the domain repository's `Stream<Either<Failure, List<ExpenseEntity>>>`. Observe owner-scoped local rows. Render loading, empty, content and failure distinctly. Do not let an older refresh erase pending records.
3. **Capture an expense.** Reuse UI Kit input, button and progress controls. Localize the amount, category, pending and retry labels in all four languages. Validate the input format in presentation. Construct an immutable positive `ExpenseAmount` in minor units in the domain. Check the same business constraint on the backend.
4. **Save once.** The form Cubit prevents repeat submission and invokes `AddExpenseUseCase`. The repository creates a stable operation ID and stores the pending record and queue entry in one local transaction. On failure, return a storage failure and preserve the form. On success, close the form through a one-time listener. The list stream shows the pending row.
5. **Synchronize.** Both manual retry and automatic reconnect use the same work item. The remote source sends the original payload through a named Core client. Map the response, associate the local row with the server ID, persist its version and clear pending work atomically. If the acknowledgment is lost, keep the same ID and reconcile on retry.
6. **Recover.** Bound retries for transient faults. On a payload conflict, retain the user's data and offer resolution. Stop on denied access. Keep diagnostics free of the expense contents. On account change, detach the old stream and prevent another session from processing its queue.

### Verify and hand over

First exercise the acceptance table on a development build. Save offline, restart and reconnect. Simulate a lost acknowledgment after the backend commits. Trigger manual sync during reconnection. Check the local list, server record count and queue together. A single visible row alone cannot prove the server avoided duplicates.

Then automate the high-risk paths. Suitable test cases include `should reject zero when creating an expense amount`, `should keep the form when local storage fails` and `should reuse the operation ID when the acknowledgment is lost`. Cover the transition from pending to synchronized, a second account, disabled direct entry and Hebrew layout. Run package, host and backend checks against the agreed targets.

Update the feature guides, API contract and migration notes. Review the implementation against the [Definition of Done](#definition-of-done). Report results per repository, including device coverage and unresolved checks. If only the simulated client path ran, mark integration **Partially verified** until server behavior is confirmed.
