# ADR-001 — Apply Clean Architecture to every feature

**Status** Accepted · **Date** 2026-12-13

## Context

Developers use this repository to learn how a complete feature works and to start their own applications. A small CRUD example is often the code a developer copies first. It needs to demonstrate the same dependency boundaries as a larger feature.

## Options considered

| Approach | Trade-off |
| --- | --- |
| Let presentation call concrete repositories for simple operations | Fewer classes, but the screen becomes sensitive to storage and API changes. |
| Group related operations in one use-case class | Fewer files, but unrelated operations can accumulate dependencies and change together. |
| Give each operation a use case and depend on repository contracts | More wiring, with a clear place to test each rule and replace external services. |

## Decision and rationale

Use one callable use case per business operation, including CRUD. Inject an abstract domain repository into the use case. Its data-layer implementation coordinates dedicated remote or local data sources. Create only the sources the operation needs.

Keep the domain pure Dart. Equatable, Fpdart and framework-independent shared abstractions are permitted. Keep Flutter, GetIt lookups, Dio and persistence models outside it. Pass a simple value directly, group related inputs in an immutable parameter class and use a value object when a value carries business rules.

Map API and persistence models explicitly to immutable domain entities. Add a UI model when formatting or display logic warrants it. This lets a server field change without forcing a change to a screen.

## Consequences and verification

A simple operation can require several files. Keep that cost proportional by choosing a [layout suited to the feature](../PROJECT_STRUCTURE.md#6-internal-feature-structure) and avoiding empty layers in purely visual examples. Test the use case with a fake repository, then test serialization and mapping separately.

[SchoolRepository](../../features/schools/lib/domain/repository/school_repository.dart) illustrates a domain contract. Its [current implementation](../../features/schools/lib/data/repository/schools_repository_impl.dart) calls the network client directly. Track extraction of a remote data source separately. For new external access, follow [ADR-006](ADR-006-networking.md).

See [domain contracts and use cases](../ARCHITECTURE.md#6-entities-repository-contracts-and-use-cases) and [error handling](ADR-005-error-handling.md).
