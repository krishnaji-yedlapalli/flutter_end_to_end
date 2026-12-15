# ADR-003 — Use GetIt with explicit dependency lifetimes

**Status** Accepted · **Date** 2026-12-13

## Context

Creating every feature's repositories, listeners and clients at startup increases work for users who never open those features. Disposing shared dependencies whenever a page closes can break an active session or another journey.

## Options considered

| Lifetime strategy | Trade-off |
| --- | --- |
| Register once and retain everything | Simple lookup, but feature resources and user state can outlive their owners. |
| Dispose everything on feature exit | Predictable for local objects, but shared services may be rebuilt or closed too early. |
| Assign each dependency to its owner | More lifecycle decisions, with explicit cleanup and reuse across the correct boundaries. |

## Decision and rationale

Use GetIt in host and feature injection modules. Inject dependencies through constructors so a use case can run without a service locator. Initialize feature registrations on entry, including direct links, and await asynchronous prerequisites before resolving consumers.

| Owner | Examples | Release point |
| --- | --- | --- |
| Application | Shared network clients, database infrastructure, logger | Host teardown |
| Session | User identity and account-specific caches | Logout, account switch or expiration |
| Feature | Repositories, data sources and journey clients | Exit from the whole journey |
| Page or widget | Cubits, subscriptions, text and animation controllers | Disposal of the owning component |

Use lazy singletons for intentionally shared instances and factories for fresh ones. Group registrations with the same lifetime in a GetIt scope when useful. Let the widget tree own its local resources. A public feature can run without an authenticated session.

## Consequences and verification

The entry wrapper must handle repeated visits and initialization failure. Opening a child page must preserve parent state. Exercise cold deep links, exit and re-entry, and logout during a request. Check for duplicated listeners, stale data and accidental disposal of shared clients.

[Host startup](../../lib/main.dart), the [Smart Control wrapper](../../features/smart_control_iot/lib/core/smart_control_wrapper_page.dart) and [Schools registrations](../../features/schools/lib/core/schools_injection_module.dart) illustrate parts of this design. Review cleanup independently for each feature.

See [dependency lifetimes and cleanup](../ARCHITECTURE.md#11-dependency-lifetimes-and-cleanup) and [state ownership](ADR-004-state-management.md).
