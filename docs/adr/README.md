# Architecture Decision Records

An Architecture Decision Record (ADR) explains why the project chose an approach, what alternatives the team considered and which trade-offs it accepted. Use the [architecture guide](../ARCHITECTURE.md) for the rules and the [project structure guide](../PROJECT_STRUCTURE.md) for where to apply them.

## Decision index

All eight decisions were accepted on **13 December 2026**. Acceptance establishes the standard for new work. Existing packages may still follow earlier conventions. Each record identifies what to verify before copying an example.

| Record | Question | Decision |
| --- | --- | --- |
| [ADR-001](ADR-001-clean-architecture.md) | How does a screen reach data? | Use a dedicated use case, a repository contract and data sources. |
| [ADR-002](ADR-002-feature-independence.md) | How do features work together? | Keep packages independent and let the host compose navigation. |
| [ADR-003](ADR-003-dependency-injection.md) | When should dependencies exist? | Use GetIt with explicit ownership and lazy feature entry. |
| [ADR-004](ADR-004-state-management.md) | Which state library should a feature use? | Choose per feature and keep the choice in presentation. |
| [ADR-005](ADR-005-error-handling.md) | How do expected failures reach the user? | Return `Either<Failure, T>` and localize feedback in presentation. |
| [ADR-006](ADR-006-networking.md) | Who configures network clients? | Core supplies named clients and features customize them as needed. |
| [ADR-007](ADR-007-offline-architecture.md) | What happens when connectivity changes? | Share infrastructure and choose caching, synchronization and conflict policies per operation. |
| [ADR-008](ADR-008-hybrid-localization.md) | Where do translations live? | Share common strings in Core and keep business vocabulary in its owning feature. |

## Maintaining the record

- Record decisions that change package boundaries, affect several consumers or would be costly to reverse. Keep everyday implementation details in the package README.
- Put project-wide records here and package-specific records in the owning package's `docs/adr/` directory. Private decisions stay in private repositories.
- Use the next available number and a short filename such as `ADR-009-<topic>.md`. Include the title, date, status, context, alternatives, decision, rationale, consequences and related documentation. Explain what someone can check in the code today.
- Use **Proposed** while discussing a decision and **Accepted** after agreement. Use **Deprecated** when retiring guidance or **Superseded** when another record replaces it. Link both records and preserve the original reasoning.
- Keep this index and the [ADR policy](../ARCHITECTURE.md#20-architecture-decision-records) aligned as decisions evolve. Track existing implementation gaps separately from the work that introduced the standard.
