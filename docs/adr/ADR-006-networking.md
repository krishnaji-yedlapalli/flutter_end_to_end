# ADR-006 — Share network infrastructure and customize clients per feature

**Status** Accepted · **Date** 2026-12-13

## Context

The application talks to different services with distinct URL conventions, credentials and request policies. A feature needs to adapt to its backend without changing unrelated traffic or duplicating transport code.

## Options considered

| Approach | Trade-off |
| --- | --- |
| One client with identical settings for all requests | Simple setup, but global changes can affect unrelated backends. |
| Independent Dio setup in every feature | Full control, with repeated work for failure mapping, timeouts, logging and cancellation. |
| Shared client abstraction with named and derived clients | Common behavior and isolated overrides, with explicit ownership of configuration and disposal. |

## Decision and rationale

Core owns the network abstraction, Dio configuration, common interceptors, token storage abstractions, certificate pinning infrastructure, timeouts, cancellation, caching and transport error classification.

Resolve a named client in the feature injection module. Reuse it when the defaults fit. Derive a journey client for feature-specific authentication, headers, base URLs or interceptors. Keep those settings local to the client that needs them.

The remote data source owns endpoint calls, parameters, uploads, downloads and response decoding. The repository coordinates data sources and maps transport outcomes to domain values. Presentation and domain code should remain independent of Dio.

## Consequences and verification

A feature can customize its requests without maintaining another networking stack. A shared client also has shared lifetime and cancellation behavior. On feature exit, cancel only owned requests and release only owned resources.

[NetworkInjectionModule](../../packages/core/lib/core/data/network/network_injection_module.dart) registers named Azure and Firebase clients. [NetworkClient](../../packages/core/lib/core/data/network/network_client.dart) exposes `makeRequest` and `createJourneyClient`. Its [NetworkFailure](../../packages/core/lib/core/data/network/network_failure.dart) describes transport failure. Map it before returning a domain result.

Verify client selection, isolation of headers across services, timeout behavior, cancellation and malformed responses with controlled test data. Ensure logs exclude tokens and sensitive bodies.

See [networking standards](../ARCHITECTURE.md#13-networking), [dependency ownership](ADR-003-dependency-injection.md) and [failure mapping](ADR-005-error-handling.md).
