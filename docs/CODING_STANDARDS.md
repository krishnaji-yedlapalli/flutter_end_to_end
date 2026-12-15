# Flutter End to End coding standards

Use this guide for new code and the parts of existing code a change touches. Start with the [project overview](PROJECT_OVERVIEW.md), use [project structure](PROJECT_STRUCTURE.md) to locate the owner, and consult the [architecture decisions](adr/README.md) for the reasoning behind each boundary.

| Level | How to apply it |
| --- | --- |
| **MUST** | Required for new work. Resolve violations before accepting a change. Some rules still require human review. |
| **SHOULD** | Follow by default. Explain a departure when the trade-off matters to reviewers. |
| **MAY** | Choose according to the feature's needs. |

[Formatting and lint policy](#20-code-quality-and-linting) · [Testing](#21-testing-conventions) · [Git and approvals](#22-git-conventions) · [Review checklist](#24-code-review-checklist)

## 1. Coding philosophy

Write code that a developer studying one feature can follow from the screen to the data source and back. Prefer clear names, simple control flow and explicit dependencies.

- **MUST** keep presentation, business rules and external access separate. Apply [SOLID principles](ARCHITECTURE.md#4-solid-in-practice) even in small examples.
- **SHOULD** keep the implementation simple (KISS), give each business rule one owner (DRY) and avoid building abstractions for hypothetical requirements (YAGNI).
- **SHOULD** prefer immutable values and composition. Make dependencies replaceable so tests can exercise a rule without starting the application.
- Before extracting similar code, ask whether both callers should change for the same reason. Keep coincidentally similar business rules in their respective features.

## 2. Dart coding conventions

Use the Dart SDK bundled with the [pinned Flutter version](../.fvmrc). Follow the package's language constraint and use the Dart formatter. Prefer language features that clarify intent, such as exhaustive switches over sealed types, named parameters for flags and collection literals with clear element types.

Keep the domain pure Dart. Approved framework-independent dependencies include Equatable and Fpdart. Check the imports of shared abstractions before using them in the domain. See [ADR-001](adr/ADR-001-clean-architecture.md).

## 3. Naming conventions

| Identifier | Convention | Examples |
| --- | --- | --- |
| Packages, directories, files and asset names | `snake_case` | `user_profile`, `use_cases/`, `get_user_use_case.dart` |
| Classes, enums, extensions and mixins | PascalCase | `UserEntity`, `EventStatus`, `StringExtensions`, `ValidationMixin` |
| Variables, methods, enum values and constants | lowerCamelCase | `selectedProfile`, `fetchUsers`, `inProgress`, `maxRetryCount` |
| Private members | Leading underscore | `_userRepository` |
| Type parameters | Conventional or descriptive name | `T`, `TResponse` |
| Booleans | Positive condition where practical | `isLoading`, `hasPermission`, `canSubmit`, `shouldRefresh` |

Choose verbs that tell the caller what happens. Use `fetch` for remote retrieval, `get` for lookup, `initialize` for setup and `create`, `update`, `delete`, `save` or `clear` for mutations. Use `validate` for checks, `on` for event handlers and `to` or `from` for conversions. Prefer a getter for inexpensive property-like access.

Use [role-based file and class names](PROJECT_STRUCTURE.md#9-naming-conventions) consistently. Avoid redundant package prefixes and suffixes unless needed to prevent a collision.

## 4. File and class organization

Keep one primary responsibility per file. A `StatefulWidget` and its private `State` can share a file. Keep a sealed state hierarchy and its related variants together. Move unrelated types to their own files.

**SHOULD** order members consistently, skipping sections that do not apply.

| Type | Member order |
| --- | --- |
| Regular class | Static constants → static properties → constructors → public fields → private fields → getters and setters → public methods → private methods → cleanup |
| Widget state | Properties → `initState` → `didChangeDependencies` → `didUpdateWidget` → `dispose` → event handlers → private helpers → `build` |

Choose layer-first, feature-first or hybrid organization using the [feature layout examples](PROJECT_STRUCTURE.md#6-internal-feature-structure). Keep private implementation details in their owning library.

## 5. Imports and exports

**MUST** use barrel files for logically grouped components. A barrel is a Dart file that exports the public members of a group. For example, `domain/entities/entities.dart` can expose these entities.

```dart
export 'school_entity.dart';
export 'student_entity.dart';
```

- Use relative imports and exports within a package's `lib/` tree. Use `package:` imports across packages. Tests outside `lib/` access production code through its package name.
- Import the appropriate barrel for a group. Inside the group, avoid importing a barrel that re-exports the importing file. Prevent circular imports and exports.
- Keep each barrel focused. Avoid exposing a whole feature's internals. Never import another package's `lib/src/` or a sibling feature. Declare direct dependencies in the consuming package.
- Remove unused and duplicate imports. Use descriptive aliases when necessary. Barrel names **SHOULD** match the containing directory.
- Group directives by Dart SDK, Flutter SDK, third-party packages, shared project packages and relative imports. Separate groups with blank lines and sort alphabetically within each group.

Illustrative imports from a feature's `lib/presentation/pages/` directory follow. Include only the groups and symbols the file uses.

```dart
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app_core/core/routing/routing_exports.dart';
import 'package:ui_kit/mixins/mixins.dart';

import '../../domain/entities/entities.dart';
import '../widgets/widgets.dart';
```

See the existing [routing barrel](../packages/core/lib/core/routing/routing_exports.dart) and [UI Kit mixins](../packages/ui_kit/lib/mixins/mixins.dart). If automated ordering disagrees with the project grouping, flag the conflict for review before changing lint settings.

## 6. Variables and data types

- Use `const` for compile-time constants, `final` for values assigned once at runtime and `var` or an explicit type for mutable locals.
- Infer obvious local types. Specify the type when the result would otherwise be hard to infer while reading the code.
- **MUST** type public fields, getters, return values, parameters and collection elements explicitly. Keep public APIs free of `var` and raw collections.
- Prefer `Object?` for unknown values. Confine `dynamic` to boundaries that require it and validate external input before use.

```dart
const maxAttempts = 3;
final selectedIds = <String>{};
final List<UserEntity> users = await loadCachedUsers();
```

## 7. Null safety

Use nullable types only when absence carries meaning. **MUST** handle missing mandatory API fields explicitly. Never invent a valid-looking identifier with `id ?? ''`. Use an empty list for a successful lookup with no matches. Distinguish that outcome from an uninitialized or failed lookup.

Use `!` only when a documented invariant or framework contract guarantees a value. Prefer promotion, early returns, null-aware operators or pattern matching. Reserve `late final` for lifecycle-dependent initialization that cannot happen in a constructor.

```dart
String requireUserId(Map<String, Object?> json) {
  final id = json['id'];
  if (id is! String || id.trim().isEmpty) {
    throw const FormatException('Missing or invalid user ID');
  }
  return id;
}
```

This example detects malformed data at the decoding boundary. The repository maps the parsing error to a structured failure before it reaches presentation.

## 8. Classes and object design

Keep domain entities immutable. Prefer immutable models and `const` constructors where possible. Protect internal members, avoid mutable global state and inject dependencies through constructors. Let GetIt own shared lifetimes instead of adding a second singleton mechanism inside a service.

| Declaration | Use |
| --- | --- |
| `class` | Regular implementations |
| `abstract interface class` | Repository and service contracts |
| `abstract class` | Shared abstract behavior with implementation |
| `final class` | Concrete types with restricted external subtyping |
| `sealed class` | Closed hierarchies such as a feature's presentation states |
| `abstract final class` | Related static constants or utility operations |
| `mixin` | Focused reusable behavior with clear requirements |

Use a positional constructor parameter for a single dependency. Use required named parameters for multiple dependencies. Use named parameters for widget inputs, entities, models and optional arguments. Follow framework signatures when overriding existing APIs.

This use case takes the [repository contract in Section 19](#19-comments-and-documentation) as its only dependency.

```dart
class GetUsersUseCase {
  const GetUsersUseCase(this.repository);

  final UserRepository repository;

  Future<Either<Failure, List<UserEntity>>> call() {
    return repository.fetchUsers();
  }
}
```

## 9. Functions and methods

Give each function one responsibility, an explicit return type and a meaningful name. Prefer short, pure functions and early returns. Use arrow syntax for a single clear expression and a block for multi-step logic.

| Input | Convention |
| --- | --- |
| One simple value | Positional, as in `getUser(userId)` |
| Multiple simple values | Named, as in `updateUser(userId: id, name: name)` |
| Boolean flags and optional inputs | Named, as in `fetchUsers(forceRefresh: true)` |
| Related, reusable or complex input | Immutable parameter class, such as `UpdateUserParams` in `domain/params/` |
| Input with its own validity rules | Domain value object |

Four parameters prompt a design review. A parameter class should represent a coherent concept. Use one callable use case per business operation, including simple CRUD.

## 10. Flutter widget standards

- **MUST** keep business logic, API calls and side effects out of `build()`. Start work through a lifecycle-aware owner. Create controllers once and dispose them with their owner.
- **SHOULD** use `StatelessWidget` when local mutable state is unnecessary. Prefer `const` construction and narrow rebuilds to the values that changed.
- Keep trivial expressions inline. A small, one-off composition may use a private helper. Prefer a named widget class for a complex, reusable, independently testable or independently rebuilding section.
- Give stateful sections their own owner. A screen-specific widget belongs in the feature. Promote genuinely generic controls to UI Kit.

## 11. UI development standards

Check [UI Kit](../packages/ui_kit/README.md) and [Core](../packages/core/README.md) first. Reuse suitable components. Pass labels, values, callbacks and validators from the journey. For example, use the existing [adaptive indicator](../packages/ui_kit/lib/widgets/responsive_widgets/adaptive_loading_indicator.dart) for inline progress.

| Value | Owner |
| --- | --- |
| Shared colors, typography, spacing, radii, elevation, breakpoints and motion durations | Core theme and design tokens |
| Control-specific defaults and adaptive behavior | UI Kit |
| Values that belong to one journey | Feature-local styles or theme extensions |
| A justified one-off layout value | Nearest widget or method |

Prefer `Theme.of(context).colorScheme.primary` and `Theme.of(context).textTheme.titleLarge` over fixed brand colors or repeated text styles. Avoid arbitrary dimensions. Use directional padding and alignment where relevant.

**MUST** support light and dark themes, relevant screen sizes, adaptive platform behavior, accessibility, text scaling, localization and both reading directions. Check keyboard and pointer interaction on desktop. Resolve user-facing copy through [shared and feature localization](adr/ADR-008-hybrid-localization.md).

## 12. Asynchronous programming

- Declare `Future<T>`, `Future<void>` or `Stream<T>` explicitly. Avoid `async void` except where a callback signature requires it.
- Prefer `async` and `await` to nested `then` calls. Preserve the order of dependent operations. Run independent work concurrently when safe and handle partial failures deliberately.
- Await work by default. Mark intentionally detached futures with `unawaited()` and handle their failures explicitly. The marker does not catch errors.
- After an asynchronous gap, check the relevant context's validity before using it. Stop emitting state after the owning component closes.
- Cancel owned requests and subscriptions where supported, prevent duplicate work and debounce frequent inputs such as searches. Do not cancel another journey's requests on a shared client.

```dart
Future<void> saveAndClose({
  required BuildContext context,
  required Future<bool> Function() save,
}) async {
  final saved = await save();
  if (!context.mounted || !saved) return;
  Navigator.of(context).pop();
}
```

Use asynchronous I/O for network and database operations. Keep small transformations on the main isolate. Profile CPU-heavy parsing or transformations before selecting `compute()`, `Isolate.run()` or a long-lived worker. Account for platform support and communication costs. Keep rendering on the main isolate and close owned ports and workers.

## 13. State management conventions

Choose the library [per feature](adr/ADR-004-state-management.md). Use **sealed classes with final variants** for custom state hierarchies. Keep state immutable, including its collections. Use value equality where appropriate, include every field affecting rendering and avoid equivalent emissions.

```dart
sealed class UsersState {
  const UsersState();
}

final class UsersLoading extends UsersState {
  const UsersLoading();
}

final class UsersLoaded extends UsersState {
  UsersLoaded({required List<UserEntity> users})
      : users = List.unmodifiable(users);

  final List<UserEntity> users;
}

final class UsersError extends UsersState {
  const UsersError({required this.failure});

  final Failure failure;
}
```

State components invoke use cases and never store a `BuildContext`, call repositories directly or access APIs and databases. Split independent operations into separate state components. Preserve usable content during refresh when appropriate. For example, a refresh failure can retain the last successful list and expose a retry action.

Use builders or selectors to render state and listeners for one-time actions such as navigation, snackbars or dialogs. In BLoC, use `BlocBuilder`, `BlocSelector` and `BlocListener` for these roles. Combine them with `BlocConsumer` when both responsibilities belong together.

## 14. Error handling conventions

Use Fpdart `Either<Failure, T>` for expected outcomes. **Left is failure. Right is success.** Handle both branches with exhaustive Dart pattern matching. Switch exhaustively on sealed UI states too.

```dart
UsersState toUsersState(Either<Failure, List<UserEntity>> result) {
  return switch (result) {
    Left(value: final failure) => UsersError(failure: failure),
    Right(value: final users) => UsersLoaded(users: users),
  };
}
```

Map transport, parsing and persistence errors at the repository boundary. Keep a successful empty result distinct from a failure. Use structured failures for known conditions. Preserve original stack traces, prefer `rethrow` when propagating the same exception and avoid empty catches, silent fallbacks and deep catch nesting.

Resolve messages in presentation. A feature chooses recovery, such as an inline correction, retry view or reauthentication prompt. Never show raw server messages, exceptions or stack traces. See [ADR-005](adr/ADR-005-error-handling.md) for the existing compatibility issue.

## 15. Logging and debugging

Use the centralized Core logging abstraction. Prefer constructor injection for repositories, data sources and services. Shared helpers are appropriate during bootstrap and in global error handlers. Keep any domain diagnostics framework-independent. Limit widget logging to relevant UI diagnostics.

| Level | Intended use |
| --- | --- |
| `debug` | Development diagnostics |
| `info` | Significant application events |
| `warning` | Recoverable or suspicious conditions |
| `error` | Failed operations and unexpected technical errors |
| `fatal` | Failures that prevent the application continuing |

Include the feature, operation and useful sanitized metadata. Preserve stack traces for unexpected failures and report each incident once. Keep credentials, tokens and personal information out of logs. Avoid complete API bodies, noisy build or loop logging, and direct `print()` or `debugPrint()` outside logger implementations. Remove temporary diagnostics.

Use console diagnostics during development. Disable debug output in production and select sanitized events for monitoring, including Crashlytics where supported. Treat this as the logging standard when extending existing implementations.

## 16. Models, serialization and code generation

Use separate immutable data models and domain entities. Both manual serialization and `json_serializable` are supported. Select a method suited to the payload and learning objective. Validate mandatory fields, handle nullable fields explicitly and test malformed input, enums, timestamps and conversions.

- Keep JSON and persistence annotations in the data layer. Separate request and response models when their structures differ.
- Use **mapper extensions** for simple conversions and **dedicated mapper classes** when mapping is complex or requires injected dependencies. Keep mapping separate from model and entity definitions.
- Put data-to-domain and reverse mappings in `data/mappers/`. Put optional domain-to-UI mapping in presentation. Avoid inheritance between data models and entities.
- Keep generated files in the owning package. Run its generator when inputs change, review the diff and never edit generated output by hand. Use FlutterGen for new package assets and `gen-l10n` for translations.

```dart
extension UserModelMapper on UserModel {
  UserEntity toEntity() => UserEntity(id: id, name: name);
}

extension UserEntityMapper on UserEntity {
  UserModel toModel() => UserModel(id: id, name: name);
}
```

## 17. Extensions, mixins and utilities

| Need | Choose | Keep it focused |
| --- | --- | --- |
| Convenient behavior on an existing type | Extension | Group by target type or responsibility. Avoid surprising side effects. |
| Behavior reused by several classes | Mixin | Make requirements explicit and avoid hidden mutable state. |
| Independent pure operation | Top-level function | Keep it close to its consumers. |
| Related stateless operations | Utility class | Use a descriptive name and avoid GetIt lookups. |
| Configuration, external dependencies or lifecycle | Injectable service | Make ownership and disposal clear. |
| Business operation | Use case | Depend on domain contracts. |

Prefer composition to complex mixin hierarchies. Keep feature helpers local. Put generic infrastructure in Core and generic presentation behavior in UI Kit. Maintain focused barrels for each logical group. Avoid unrelated helpers accumulating in `common_utils.dart`.

## 18. Constants and configuration

Use lower camel case for constants. Keep values as close as practical to their owner. Prefer local `const` for one method, private top-level constants for one file, private `static const` for one class and `abstract final` namespaces for related reusable values.

```dart
abstract final class RetryConstants {
  static const int maxAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 5);
}
```

Prefer typed units such as `Duration`. The values above illustrate declaration style. Retry safety and timing depend on the operation.

| Value | Place |
| --- | --- |
| Shared transport defaults, storage conventions and design tokens | Core |
| Widget defaults | UI Kit or the owning feature |
| Business rules, endpoint paths and route names | Owning feature and its route module |
| Branding and service URLs | Host flavor and deployment configuration respectively |
| Feature availability | Planned local defaults with Firebase Remote Config overrides |
| Display copy and asset references | Localization resources and generated asset accessors |
| Credentials and user preferences | Secure storage for credentials, appropriate persistence for preferences |

Never embed credentials or environment-specific service URLs in feature code. Keep server secrets off the client. See [configuration ownership](PROJECT_STRUCTURE.md#14-environments).

## 19. Comments and documentation

Write clear English sentences. Use `///` for public APIs, classes, methods, repository contracts, use cases, public extensions and mixins, and shared widgets and services. Self-explanatory properties, constructors and private helpers may omit redundant comments.

Document complex algorithms, important invariants, unusual business rules and platform limitations. Explain why a choice matters. Include practical examples for reusable APIs. Keep comments current, remove commented-out code and avoid manually documenting generated output.

```dart
/// Provides users visible to the active account.
abstract interface class UserRepository {
  /// Returns an empty list when the account has no saved users.
  ///
  /// A failed lookup returns a failure so the screen can offer a retry.
  Future<Either<Failure, List<UserEntity>>> fetchUsers();
}
```

Use `TODO` for unfinished work and `FIXME` for known defects. State the action and include an existing tracking ticket when available, for example `// FIXME(#456): Prevent duplicate saves during rapid taps.`

Each package **MUST** maintain its own `README.md` and `AGENTS.md`. Update affected guides alongside the code. Record significant decisions in the appropriate [ADR directory](adr/README.md).

## 20. Code quality and linting

Use the official Dart formatter, two-space indentation, an 80-character line width by default and formatter-managed trailing commas. Prefer single quotes unless double quotes improve readability. Remove trailing whitespace and end files with a newline.

### Review thresholds

| Measure | Review at |
| --- | ---: |
| Dart file | 300 lines |
| Regular method | 40 lines |
| Widget build method | 60 lines |
| Parameters | 4 |
| Conditional nesting | 3 levels |
| Cyclomatic complexity | 10 per method |

These are **SHOULD** review prompts. They do not automatically fail a build. Exclude generated code. Split responsibilities when it improves understanding, keeping a coherent operation together when that reads better.

### Controlled suppression and incremental adoption

1. Fix the cause first. Suppress a diagnostic only for a justified technical limitation. Explain the reason next to the directive and reference an existing ticket for temporary workarounds where available.
2. Prefer a single-line suppression. Reserve file-level suppression for exceptional cases. Never suppress a finding just to pass a check.
3. Apply standards to new and modified code within scope. Separate pre-existing findings from new ones. Record existing violations, their impact and suggested refactoring tickets. Leave unrelated cleanup for separate approval.

**Current checks.** Review the [root analyzer configuration](../analysis_options.yaml), any package overrides and the [CI workflow](../.github/workflows/ci.yaml). Some rules are currently disabled or ignored. For example, the root disables `avoid_print` and ignores `use_build_context_synchronously`. A clean analyzer run cannot establish compliance on its own.

**Deferred enforcement.** Introduce `strict-casts`, `strict-inference` and `strict-raw-types` incrementally after assessing existing findings. Shared lint configuration, the custom lint package, architecture checks and stronger automated gates belong to later work. No new lint configuration is required to use this guide.

## 21. Testing conventions

**Functionality first.** Implement the agreed behavior, check the flow and edge cases, then write and run relevant tests. Test-first development is optional. Add regression coverage for bug fixes. Follow the [testing layout](PROJECT_STRUCTURE.md#12-testing-structure).

- Match the implementation filename with `_test.dart`, such as `user_mapper_test.dart`. Group cases by behavior or component. Name cases `should <behavior> when <condition>`.
- Use Arrange, Act, Assert. Test observable behavior and public contracts. Use deterministic synthetic fixtures, isolated mocks or fakes, controlled time and no live API calls in unit or widget tests.
- Reset mocks and registrations and dispose test-owned resources between tests. Avoid arbitrary delays.
- Use `test` or `flutter_test`, Mocktail, `bloc_test` or Riverpod's `ProviderContainer` according to the package. Use Flutter golden matchers and accessibility guidelines where applicable. Use `integration_test` for complete journeys.

```dart
void main() {
  group('requireUserId', () {
    test('should reject an empty ID when decoding a user', () {
      // Arrange
      final json = <String, Object?>{'id': '  '};

      // Act
      String decode() => requireUserId(json);

      // Assert
      expect(decode, throwsFormatException);
    });
  });
}
```

The example tests the decoder in [Section 7](#7-null-safety). In a test file, import the owning library and the test framework.

| Area | Exercise |
| --- | --- |
| Use cases and repositories | Business rules, success and failure, source selection, mapping and caching |
| Sources, models and mappers | Request construction, responses, storage errors, missing fields and conversions |
| State and widgets | Initial state, transitions, refresh, rendering, interaction, accessibility and localization |
| Routing and offline behavior | Deep links, invalid parameters, redirects, offline queues, synchronization and conflicts |
| Shared components | Customization, supported platforms and existing consumers |

Run focused checks with the SDK from FVM. These commands illustrate a package that has both source and test directories. Run them from the package root and narrow the paths for a targeted change.

```bash
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
```

Run host checks separately for integration changes. Establish a behavior-focused coverage baseline and improve it incrementally. Exclude generated code from coverage calculations. Percentage thresholds are deferred.

## 22. Git conventions

Use `<type>/<ticket>-<short-description>` when a ticket exists, such as `feature/201-add-event-notes`, `bugfix/202-profile-selection` or `docs/205-coding-standards`. Omit the ticket segment when none exists. Use matching logical branch names across affected repositories where practical.

Follow Conventional Commits. The [commit message validator](../scripts/validate_commit_msg.sh) recognizes `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `build`, `ci` and `revert`. Use a concise subject and a useful scope. Mark breaking changes explicitly.

```text
feat(profile): add a display name
fix(auth): handle session expiration
test(profile): cover missing display names
```

Maintain independent commits and pull requests per affected repository. Reference related PRs where appropriate. Include the requirement or ticket, summary, affected packages, design decisions, API changes, migrations, compatibility risks, checks run and relevant UI evidence. Protect private implementation details in public descriptions.

### AI collaboration and approval

Read-only inspection, analysis and proposals can proceed during discussion. Discuss the proposed solution and get explicit approval before creating or modifying files. Keep edits within that approval. Branch creation, staging, commits, pushes, PR creation, merging, submodule revision updates and deployment each require explicit authorization covering that action.

Check each affected repository's staged and unstaged changes. Preserve developer work. Report exactly which checks ran, their results and any gaps.

## 23. Anti-patterns

| Avoid | Use instead |
| --- | --- |
| Importing a sibling feature or wiring a concrete feature into Core | A host callback, injected contract or shared registration point |
| Calling an API or repository directly from a Cubit | State component → use case → repository contract → implementation → data source |
| JSON annotations in entities or UI labels in failures | Separate data mapping and presentation localization |
| Global mutable state, scattered GetIt lookups or manual singletons | Constructor injection and [explicit lifetimes](adr/ADR-003-dependency-injection.md) |
| Starting requests, allocating controllers or showing dialogs during build | Lifecycle-aware owners and listeners for one-time actions |
| Rebuilding a whole page for a small change | Select the relevant state and extract a focused widget |
| Copying a shared widget or hardcoding dimensions, colors and strings | Check existing components, design tokens and localization first |
| Positional flags, unsafe assertions, deeply nested conditions or empty catches | Named flags, explicit validation, guard clauses and structured failures |
| Adding dependencies or abstractions before evaluating existing capabilities | Explain the unmet need, scope and trade-off before introducing them |
| Hiding diagnostics, editing generated output or removing behavior to pass checks | Address the root cause, regenerate from inputs and verify behavior |
| Assuming business rules, changing architecture silently or expanding the task | Clarify material uncertainties and agree on changes before editing |
| Overwriting local work, running unauthorized Git actions or claiming unrun tests | Preserve the working tree, respect approvals and report actual results |

## 24. Code review checklist

Apply the relevant checks to the change. Explain skipped verification and remaining risks.

### Architecture

- [ ] Package and layer dependencies respect [Clean Architecture](adr/ADR-001-clean-architecture.md) and [feature independence](adr/ADR-002-feature-independence.md).
- [ ] Existing shared capabilities were evaluated. New responsibilities have clear owners.
- [ ] GetIt registration, initialization, exit and re-entry respect dependency lifetimes.

### Code quality

- [ ] Naming, file organization, barrel files, import paths and formatting follow this guide.
- [ ] Types, null handling, immutable state and asynchronous behavior are deliberate.
- [ ] No new analyzer violations, unnecessary duplication or speculative abstractions were introduced.
- [ ] Exceptions to guidance and any suppressions are justified.

### User interface

- [ ] Suitable UI Kit controls and theme values are reused.
- [ ] Layout, localization, RTL, accessibility, text scaling and platform interactions are covered.
- [ ] Loading, empty, success, refresh and failure states have appropriate feedback.

### Performance and security

- [ ] Resources are released and unnecessary rebuilds or duplicate requests are avoided.
- [ ] Credentials and personal data are protected. Logs and user-facing errors are sanitized.
- [ ] Expected failures, safe retries and offline behavior follow the operation's policy.

### Testing

- [ ] Relevant tests and regression cases cover critical behavior and edge cases.
- [ ] Formatting, analysis and applicable package and host tests were run.
- [ ] Actual results, unverified behavior and known gaps are reported.

### Documentation

- [ ] Affected README, AGENTS and technical guides reflect the change.
- [ ] Significant architectural decisions are recorded in the appropriate scope.

### Git

- [ ] Changes stay within the approved scope and preserve existing developer work.
- [ ] Branch and commit naming follow conventions when those actions are authorized.
- [ ] Related repositories, PRs and submodule revisions are handled independently and with approval.
