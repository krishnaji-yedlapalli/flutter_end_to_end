# ADR-005 — Return expected failures with Fpdart Either

**Status** Accepted · **Date** 2026-12-13

## Context

A failed request, an empty response and a business rule violation need different recovery actions. A screen needs enough information to choose an action and explain it in the user's language. This decision resolves the question left open in the [project overview](../PROJECT_OVERVIEW.md#7-production-readiness-standards).

## Options considered

| Approach | Trade-off |
| --- | --- |
| Exceptions for all failures | Familiar syntax, but a caller cannot see expected outcomes in the return type. |
| Fpdart `Either` | Explicit, composable outcomes using an existing dependency. Developers must learn the left and right convention. |
| Custom sealed result | Readable pattern matching, with another project-specific API to maintain. |

## Decision and rationale

Repository contracts and use cases return `Either<Failure, T>` for expected outcomes, wrapped in `Future` for asynchronous work. **Left carries a failure. Right carries the successful value.** For example, `Right([])` means a successful lookup found no records. It must remain distinct from a failed lookup.

1. The data source handles transport or persistence details. The repository maps expected errors into framework-independent failures.
2. Core owns common network, server, storage, parsing, validation and unexpected failure definitions and an extensible business failure abstraction. Concrete business failures belong to the feature domain.
3. The feature's presentation mapper resolves business messages and delegates shared messages to UI Kit using Core translations. The feature selects feedback and recovery, such as an inline validation error, retry view or reauthentication prompt.
4. Retain diagnostic context for unexpected errors. Report once through the injected Core logger, sanitize sensitive data and never display a raw exception or server message.

## Consequences and verification

Test both branches, including empty results, failed refreshes and localized recovery. Existing [SchoolsUseCase](../../features/schools/lib/domain/use_cases/schools_usecase/school_usecase.dart) returns schools on the left and errors on the right. Migrate that contract and its callers together in a separate ticket to avoid reversing behavior.

See [error handling and recovery](../ARCHITECTURE.md#16-error-handling-and-recovery), [networking](ADR-006-networking.md) and [localization](ADR-008-hybrid-localization.md).
