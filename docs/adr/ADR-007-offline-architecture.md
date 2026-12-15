# ADR-007 — Share offline infrastructure and choose policies per operation

**Status** Accepted · **Date** 2026-12-13

## Context

A profile lookup may tolerate cached data. Authentication needs a current server decision. An edit may be safe to queue only if the backend can reconcile a later replay. Even within one feature these operations need different guarantees.

## Options considered

- Putting all database behavior in Core centralizes setup but makes shared code depend on feature schemas.
- Giving every feature a separate offline stack preserves ownership but duplicates connectivity, queue and retry logic.
- Sharing infrastructure and letting each feature set its own policies keeps schemas local. Per-operation policies require more explicit decisions than one global or feature-wide default.

## Decision and rationale

Core owns database initialization, generic storage operations, handler registration, connectivity monitoring and reusable synchronization infrastructure. The feature owns its tables, queries, migrations, local data sources and business rules. Its repository chooses a policy for each operation.

| Policy | When to use it |
| --- | --- |
| Network only | A current server response is essential. |
| Cache only | The user explicitly requested local content. |
| Network first | An eligible cached fallback is acceptable after a transient failure. |
| Cache first | A cached record remains valid within its freshness window. |
| Stale-while-revalidate | A previous value is useful while the screen refreshes. |
| Offline first | An authorized local edit can be stored and safely reconciled later. |

Use the same durable queue for automatic and manual sync. Preserve ordering where operations depend on one another. Isolate work by user and profile, coordinate duplicate prevention with the backend and retry transient failures with backoff only when replay is safe. Expose pending, synchronizing, synchronized and failed states.

For each write, decide how to detect a stale update and resolve it. Options include server or client precedence, reliable timestamps, field-level merging and user choice. A version or ETag can detect a conflict. Preserve unresolved changes until reconciliation. The backend enforces concurrency and integrity.

## Consequences and verification

Each operation needs explicit freshness, invalidation and fallback rules. An authorization failure must never expose protected cached data. Test restart with pending edits, reconnect during manual sync, account switching, repeated delivery and conflicting edits.

The [handler registry](../../packages/core/lib/core/data/db/db_handler_registry.dart) is an existing extension point. [Offline registration](../../packages/core/lib/core/data/db/offline_injection_module.dart) still imports a Schools handler directly. Move that responsibility to feature entry in a separate refactoring ticket. The queue and conflict policies above describe the target design.

See [offline access](../ARCHITECTURE.md#14-offline-access-and-caching), [synchronization](../ARCHITECTURE.md#15-synchronization-and-conflicts) and [feature independence](ADR-002-feature-independence.md).
