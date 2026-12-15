# ADR-004 — Choose state management per feature

**Status** Accepted · **Date** 2026-12-13

## Context

The project teaches multiple ways to build Flutter applications. Developers should be able to compare state management approaches while recognizing the same business and data boundaries across examples.

## Options considered

- A single library across the workspace simplifies onboarding but limits the range of approaches developers can study.
- A separate choice on every screen allows experimentation but makes state ownership and cleanup difficult to follow within one journey.
- A feature-level choice keeps each example coherent while allowing different packages to demonstrate different techniques.

## Decision and rationale

Choose the state management approach for a new feature based on its teaching goal, state lifetime and interaction complexity. Preserve the established approach when extending a package. A new example may demonstrate Riverpod while an existing feature continues using BLoC or Cubit.

Keep the state library in presentation. State components call use cases, handle success and failure, and expose renderable state. GetIt remains the shared dependency injection convention. The host can manage app-wide concerns such as theme and locale independently.

Document the choice, owner, initialization and disposal in the package's README and AGENTS.md. Keep transient widget state local when it belongs to one control.

## Consequences and verification

Contributors may encounter several libraries across packages. Consistent use-case contracts let them compare how each approach handles loading, empty, successful and failed states. Test those transitions and repeated navigation. Treat a state library migration as separately scoped work.

[AppUpdateCubit](../../features/app_update_feature/lib/presentation/cubit/app_update_cubit.dart) illustrates constructor injection of a use case. [The host](../../lib/main.dart) uses CommonProvider for theme and locale. These examples demonstrate different responsibilities.

See [presentation and state management](../ARCHITECTURE.md#8-presentation-and-state-management), [ADR-001](ADR-001-clean-architecture.md) and [ADR-003](ADR-003-dependency-injection.md).
