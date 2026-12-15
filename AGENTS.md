# Agent instructions for Flutter End to End

**Discuss before editing.** Read and investigate freely within the task. Work independently once the user approves the scope. Preserve developer changes and follow the [Git authorization rules](#14-git-operations).

## 1. Project identity

Flutter End to End is a multi-platform Flutter reference application and starter template in a [Dart Pub workspace](pubspec.yaml). Keep examples easy to follow from screen to storage and back. Apply the same production readiness standards to teaching examples and larger features.

The host composes independent packages under `features/`. Shared infrastructure lives in `packages/core/` and reusable controls in `packages/ui_kit/`. Daily Tracker has a private Flutter submodule and a separate backend. The [project overview](docs/PROJECT_OVERVIEW.md) explains the learning objectives.

## 2. Agent responsibilities

- Understand the user's goal, acceptance criteria and exclusions. Preserve existing behavior outside the agreed change.
- Check the actual implementation. Distinguish observed facts, assumptions, accepted standards and planned capabilities.
- Exercise independent judgment. Explain material trade-offs, challenge unsuitable approaches with evidence and recommend a practical solution.
- Own implementation, verification and correction of defects introduced within the approved scope. Avoid speculative abstractions.

## 3. Instruction hierarchy

Follow governing platform instructions and the user's explicit requirements. Within the project, apply these sources in order of relevance to the affected files.

1. Read applicable package or directory `AGENTS.md` instructions for local boundaries, entry points and checks.
2. Apply this root guide across the Flutter workspace. Read each separate repository's own guidance when working there.
3. Consult the relevant [accepted ADRs](docs/adr/README.md) and project guides for the decisions and their rationale.
4. Use existing code as evidence of current behavior. Check examples against the standards before copying them.

Local instructions refine project defaults within their scope. Flag an unresolved conflict with a mandatory boundary before changing the affected implementation. If a package guide is missing, use this guide and the code, report the gap and continue where the requirement is clear.

## 4. Documentation and context discovery

Start with the owning package's instructions and relevant README sections. Search for the affected symbols, callers and tests. Read only the sections needed for the current decision. Expand to other packages or repositories when a dependency or risk warrants it. Reuse context already read unless it may have changed.

| Task | Start with |
| --- | --- |
| Domain | [Entities, contracts and use cases](docs/ARCHITECTURE.md#6-entities-repository-contracts-and-use-cases), [ADR-001](docs/adr/ADR-001-clean-architecture.md), [ADR-005](docs/adr/ADR-005-error-handling.md) and the affected domain files |
| Data or API | [Data access](docs/FEATURE_DEVELOPMENT.md#11-implement-data-access), [ADR-006](docs/adr/ADR-006-networking.md), relevant sources, models, mappers and contract |
| Presentation | [ADR-004](docs/adr/ADR-004-state-management.md), state owner and affected widgets. Consult UI Kit for controls and [ADR-008](docs/adr/ADR-008-hybrid-localization.md) for translations. |
| Routes or injection | [Host and feature boundaries](docs/adr/ADR-002-feature-independence.md), [ADR-003](docs/adr/ADR-003-dependency-injection.md), router, wrapper and registrations |
| Offline behavior | [ADR-007](docs/adr/ADR-007-offline-architecture.md), applicable Core storage contracts and feature policies |
| Shared UI | [UI standards](docs/CODING_STANDARDS.md#11-ui-development-standards), UI Kit component, theme and affected consumers |
| Full feature | [Package layouts](docs/PROJECT_STRUCTURE.md#6-internal-feature-structure), [architecture](docs/ARCHITECTURE.md) and [development checklist](docs/FEATURE_DEVELOPMENT.md#25-checklists-by-requirement) |
| Tests, bug fixes or documentation | Affected execution path, existing tests, [testing conventions](docs/CODING_STANDARDS.md#21-testing-conventions) or the source of the documented claim |

**Domain-only example.** For a new use case and repository contract, skip UI Kit, routing, localization and unrelated feature guides. Consult Core only for relevant shared abstractions and the backend only if contract verification requires it. Mention downstream work separately. Keep edits within the requested layer.

## 5. Requirement interpretation and approval

| User intent | Action |
| --- | --- |
| Discuss, recommend, review, check or explain | Inspect and respond without editing. |
| “Yes” or “I agree” | Accept the decision being discussed. Proceed with edits only when the question explicitly requested implementation approval. |
| “Continue” | Continue the established activity within its current scope. |
| “Create”, “fix” or “implement” | Carry out the clearly specified or agreed change. Resolve material uncertainty before editing. |
| “Revert your changes” | Undo only your own changes within the requested scope, following [file protection](#9-file-and-developer-work-protection). |

For a new requirement, present the intended outcome, owners, reuse opportunities, risks and verification plan. Scale the detail to the [impact](docs/FEATURE_DEVELOPMENT.md#4-impact-analysis). A specific request to make an agreed change already authorizes it.

Ask about unresolved business rules, materially different outcomes, data integrity and compatibility. Consolidate related questions. Decide routine naming, organization and implementation details independently. Never ask twice for approval already given.

## 6. Implementation scope

- Respect explicit repository, feature, layer and file limits. Permission to inspect related code does not extend the edit scope.
- For an end-to-end request, identify all affected layers and repositories in one plan. Implement one approved journey at a time.
- Discuss additional dependencies, new repositories, architectural or state library changes, breaking APIs, unexpected migrations and unrelated refactors before expanding scope. Continue independent approved work.
- Preserve the [dashboard](lib/features/dashboard) in the host until its migration is explicitly authorized.

## 7. Architecture guardrails

Apply the [coding standards](docs/CODING_STANDARDS.md) and Clean Architecture to new and modified behavior.

- Give each independent feature its own workspace package. Choose layer-first, feature-first or hybrid organization by responsibility and complexity. Never import sibling features. The host coordinates cross-feature navigation.
- Keep the domain pure Dart. Use immutable entities, cohesive repository contracts and one callable use case per business operation, including CRUD.
- Data implementations coordinate dedicated sources, explicit model mapping, cache policy and expected failures. Keep external types out of domain contracts.
- Handle `Either<Failure, T>` exhaustively. Left carries failure and right carries success. Localize feedback in presentation.
- Preserve each feature's state approach, including Daily Tracker's BLoC/Cubit. State owners invoke use cases. Keep business rules, I/O and side effects out of widget builds.
- Expose feature-owned GoRouter modules. Use GetIt with constructor injection and lazy setup for both dashboard and direct entry. Release resources with their owner.
- Follow [hybrid localization](docs/PROJECT_STRUCTURE.md#11-localization), accessibility, responsive layout and theme standards for UI work.
- Use focused barrels, relative imports and exports within a package's `lib/` and `package:` imports across packages. Tests import production code by package name.

## 8. Existing code and reusability

Search the owner first. For applicable work, inspect [shared capabilities](docs/PROJECT_STRUCTURE.md#7-shared-packages) before adding an abstraction, dependency or widget.

- Reuse or compatibly extend existing APIs. For example, check UI Kit's [adaptive loader](packages/ui_kit/lib/widgets/responsive_widgets/adaptive_loading_indicator.dart) before creating an indicator.
- Keep journey-specific decisions local. Share generic infrastructure through Core and customizable presentation through UI Kit. UI Kit may depend on Core. Neither package should depend on a feature.
- Check existing consumers before changing shared behavior. Avoid extracting similar code whose business rules can evolve independently.

## 9. File and developer work protection

Before edits, inspect `git status --short`, relevant unstaged and staged diffs, and untracked files in each affected working tree. Preserve the original state of unrelated work.

- Make focused edits. Avoid broad rewrites, unrelated formatting, unnecessary generation and lockfile churn. Regenerate from changed inputs using the owning package's tools. Never hand-edit generated output.
- Re-read concurrently modified files. Preserve compatible changes and discuss overlapping edits that cannot be reconciled safely.
- On a requested revert, compare against the starting state. Reverse only your edits. Remove only files you created in scope after checking for later contributions. Verify the resulting diff and report unresolved overlaps. Never use a blanket reset.

## 10. Cross-repository development

For [coordinated work](docs/FEATURE_DEVELOPMENT.md#21-coordinate-repositories), distinguish the Flutter host, `features/daily_tracker_feature/` submodule and separate backend. Discover checkouts through workspace context, user references or approved local configuration. Keep machine-specific paths out of public instructions.

1. Inspect relevant, accessible implementations and local instructions. Identify unavailable repositories and the decisions they affect.
2. Propose one plan covering contract changes, old clients, migrations, offline data, rollout order, recovery and verification. Agree on API changes before implementing either side.
3. Preserve [submodule enablement and the public stub](docs/PROJECT_STRUCTURE.md#18-private-submodules). Check membership and bridge exports. Never toggle the private feature as a side effect.
4. Verify each changed repository, then the integrated journey and applicable public fallback. Report gaps together. Keep Git histories, approvals and parent revision updates distinct.

## 11. Security and privacy

- Keep private implementation details, business rules, API contracts, fixtures and screenshots inside their private repositories. Use fictional examples in public documents.
- Avoid printing secrets during investigation. Keep credentials, tokens, personal data and confidential payloads out of code, logs, reports and test fixtures. Use synthetic data and appropriate secure storage.
- Preserve authentication, backend authorization and account isolation. Feature flags cannot grant access. Obtain explicit approval before modifying live resources.

## 12. Dependencies and tooling

Use the [FVM pin](.fvmrc), owning package directory and existing scripts. Resolve approved dependency changes from the workspace root with `fvm flutter pub get` when needed. Declare direct dependencies in each consuming package.

Follow the [dependency policy](docs/FEATURE_DEVELOPMENT.md#9-manage-dependencies). Get approval for new external dependencies, replacements, major upgrades and overrides. Avoid automatic upgrades, global SDK changes and speculative `flutter clean` runs. Diagnose failures before broadening a fix. Obtain approval before destructive commands or changes to SDKs, analyzer enforcement or CI/CD.

Use applicable skills and available checks within their authorized scope. Delegate only when authorized. Verify which hooks, generators and lint rules exist. Planned automation may be absent.

## 13. Testing and quality assurance

Implement the functionality, exercise the flow and edge cases, then write and run relevant automated tests. Add regression coverage for bugs. Follow the [verification guide](docs/FEATURE_DEVELOPMENT.md#22-verify-functionality-and-write-tests).

| Change | Verify |
| --- | --- |
| Domain or data | Unit tests for rules, mapping, source selection and failure outcomes |
| State or UI | State transitions, widget behavior, visual results, accessibility and localization |
| Shared package | Affected consumers and compatibility |
| API, offline or migration | Contracts, integration, upgrades, data preservation, replay and recovery as applicable |
| Documentation only | Claims against code, examples, links, anchors and Markdown structure |

Use `fvm dart format --output=none --set-exit-if-changed` with the changed Dart paths, `fvm flutter analyze` and focused `fvm flutter test` targets from the owning package. Expand to host, backend, device and build checks according to impact. Distinguish pre-existing findings from new issues. Never claim an unrun check passed.

## 14. Git operations

Read status, history, diffs, branches and submodule state as needed. **Every Git mutation requires explicit authorization covering that action.** This includes branch creation or switching, staging, commits, pushes, pulls, rebases, stashes, resets, discards, revision updates, pull requests, merges and releases. Deployment also requires explicit authorization.

A single instruction may authorize several actions. Review the intended diff, exclude unrelated work, follow [Git conventions](docs/CODING_STANDARDS.md#22-git-conventions) and preserve hooks. Never rewrite shared history without explicit approval.

## 15. Documentation maintenance

Update the [owning documentation](docs/PROJECT_STRUCTURE.md#19-documentation-structure) within approved scope. Keep one authoritative explanation and link to it.

- Maintain package `README.md` for developers and `AGENTS.md` for local operating instructions. Document shared capabilities, configuration and contract changes where they belong.
- Record significant approved decisions in the appropriate ADR scope. Preserve history and distinguish implemented, agreed and planned behavior.
- Avoid storing temporary conversations or silently changing standards. Flag missing or outdated guidance outside scope separately.

## 16. Communication standards

During discussion, summarize your understanding, recommend an approach and group material questions. During implementation, share meaningful progress, risks and blockers without narrating routine commands.

For small changes, report the result, checks and remaining limitations. For coordinated work, provide [one completion report](docs/FEATURE_DEVELOPMENT.md#completion-report) covering each repository, compatibility, migrations, documentation, verification evidence, outstanding risks and Git or submodule state. Identify partial verification and blocked work explicitly.

## 17. Technical debt and conflict resolution

Correct issues introduced by your work. For unrelated findings, report the location, impact and suggested follow-up separately. Highlight significant security risks promptly without exposing sensitive details. Avoid expanding a ticket to clean up legacy code.

When guidance differs from the code, identify the applicable accepted decision and the current implementation. If the discrepancy blocks safe progress, explain the trade-off and ask for the specific decision needed. Continue unaffected work.

## 18. Completion checklist

Review the diff against the [Definition of Done](docs/FEATURE_DEVELOPMENT.md#definition-of-done) before reporting completion.

- [ ] The requirement, accepted corrections and scope limits are reflected in the result.
- [ ] Applicable instructions, architecture, reuse and dependency rules were followed.
- [ ] Developer changes, private information, public fallback and repository boundaries are protected.
- [ ] Relevant behavior, tests and quality checks were verified or gaps are explicitly reported.
- [ ] Documentation is current within scope. No unrelated files, dependencies or unauthorized Git actions were introduced.
- [ ] The report distinguishes completed work, remaining risks and separate follow-ups.
