# ADR-002 — Keep feature packages independent

**Status** Accepted · **Date** 2026-12-13

## Context

A developer adopting the starter template may want deep linking without the other examples. A feature that imports a sibling's pages or state forces both packages into that developer's application. Optional private modules make this dependency especially costly.

## Options considered

- Direct feature imports make navigation simple but couple packages and their release cycles.
- A shared catalog of every feature route removes some imports but makes Core responsible for each feature's navigation details.
- Host composition keeps integration in one place and lets each package control its own route tree. The host must provide callbacks or navigation implementations.

## Decision and rationale

Create a separate workspace package for each new feature. A feature can depend on Core and UI Kit. UI Kit may depend on Core. Neither shared package should import a feature.

Each feature exposes its GoRouter module. Use local routes within the feature, a host-provided callback for a simple transition to another feature and an injected navigation contract for a more complex flow. The host composes routes and handles availability, global redirects and unknown destinations.

Keep business rules and helpers local until unrelated consumers can share them. Extract generic infrastructure to Core, customizable controls to UI Kit and distinct reusable responsibilities to a dedicated package when justified.

## Consequences and verification

The host does more integration work. A feature can evolve its internal pages without updating other features. Verify that disabling a feature removes its dashboard entry and route eligibility once runtime selection is implemented. A direct link must respect the same checks.

The [host router](../../lib/core/routing/routing.dart) composes the [Smart Control module](../../features/smart_control_iot/lib/core/smart_control_router_module.dart) and still defines some other feature routes inline. Keep those migrations and the dashboard extraction separate from ordinary feature work. Preserve the [public stub](../../lib/features/daily_tracker_stub/daily_tracker_entry_point.dart) when the private checkout is absent.

See [known boundary violations](../PROJECT_STRUCTURE.md#20-existing-architectural-deviations) and [dependency lifetimes](ADR-003-dependency-injection.md).
