# Melos Enhancement Plan — flutter_end_to_end

## Problem Statement
`flutter_end_to_end` already has a multi-package setup: Dart's native
`workspace:` / `resolution: workspace` for dependency resolution, plus a
`melos:` key embedded in the root `pubspec.yaml` with three scripts
(`analyze`, `format:check`, `test`). But Melos is underused:

- CI (`ci.yaml`) runs plain `flutter analyze` / `flutter test` / `dart format`
  at the root, and manually re-runs tests only for `features/schools` — the
  other 13 feature packages aren't linted/tested in CI.
- No package filtering vocabulary is demoed (`scope`, `ignore`, `dirExists`,
  `fileExists`).
- No package has a `version:` field, so per-package versioning isn't possible.
- No `melos version` / changelog exploration exists — releases are handled
  separately via `mathieudutour/github-tag-action` and a manual
  `check-version.yml` script against the root app's own version.

## Requirements
- Build on the existing native pub workspace and embedded `melos:` config —
  don't replace or duplicate it.
- Demonstrate the full Melos filter vocabulary (`scope`, `ignore`,
  `dirExists`, `fileExists`).
- Wire Melos into the existing GitHub Actions `ci.yaml` so every workspace
  package is actually covered, not just root + `schools`.
- Add `melos version` / changelog as a **dry-run-only** exploration — must
  not touch or replace the existing tag-based release workflow
  (`release.yaml`, `check-version.yml`).
- `daily_tracker_feature` (git submodule, not in `workspace:`) stays out of
  scope entirely.
- Document the commands in `README.md`, and separately document how native
  pub workspace and Melos divide responsibilities, with a short contrast
  against the `my_ee_app_lite` reference repo's older path-dependency style.

## Background / Research Findings
- Root `pubspec.yaml`: `workspace:` lists `packages/core`, `packages/ui_kit`,
  and 14 feature packages (not `daily_tracker_feature`).
  `melos: useRootAsPackage: true`, dev dependency `melos: ^7.5.0`.
- `app_core` (`packages/core`) is the shared base; `ui_kit` and most
  features depend on it via `path:`. Only `schools` is currently wired as a
  path dependency into the root app itself.
- `ci.yaml`: `check_version` → `lint_and_test` (root
  `flutter analyze`/`test`/`dart format`, plus a manual `features/schools`
  test step) → `build_android`/`build_web`/`build_ios`/`build_pi`. No
  `melos` invocation anywhere despite being a dev dependency.
- `release.yaml` auto-tags on push to `main` via a third-party action;
  `check-version.yml` diffs the root `version:` field between branches.
  Both left as-is by this plan.
- No package currently has a `version:` field, which `melos version` needs.

## Proposed Solution

```mermaid
flowchart LR
  A[Task 1: add version to packages] --> B[Task 2: filter-vocabulary scripts]
  B --> C[Task 3: wire melos into ci.yaml]
  C --> D[Task 4: dry-run melos version preview]
  D --> E[Task 5: README commands + docs + final regression pass]
```

Incrementally extend the existing Melos config and CI, safe to merge at
every step, never breaking current green CI.

## Task Breakdown

### Task 1: Add `version:` to every workspace package
- **Objective:** Add a starting `version: 0.1.0` field (next to
  `name:`/`description:`) to `packages/core/pubspec.yaml`,
  `packages/ui_kit/pubspec.yaml`, and all 14 `features/*/pubspec.yaml`
  entries listed under the root's `workspace:`. Don't touch
  `daily_tracker_feature` or the root app's own `version: 2.7.0+15`.
- **Test requirement:** Run `flutter pub get` at root, then
  `dart run melos list -l` to confirm every package resolves and shows its
  version.
- **Demo:** `melos list -l` output showing all 16 workspace packages each
  with a version number.

### Task 2: Add filter-vocabulary example scripts
- **Objective:** Extend `melos.scripts` in root `pubspec.yaml` with scripts
  exercising each filter type:
  - `format` — using `dirExists: lib`
  - `clean` — `flutter clean` via `exec`, no filter
  - `test:ui-kit` — using `scope: ui_kit`
  - one script using `ignore` (e.g. excluding `schools` from a generic
    "showcase features only" script)
  Keep existing `analyze`, `format:check`, `test` scripts unchanged.
- **Test requirement:** Run each new script locally
  (`dart run melos run <script-name>`) and confirm the package subset
  touched matches expectations.
- **Demo:** Terminal output from each new script showing the exact packages
  it operated on.

### Task 3: Wire Melos into `ci.yaml`
- **Objective:** In the `lint_and_test` job, replace
  `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`,
  and the separate `features/schools`-only test step with
  `dart run melos run format:check --no-select`,
  `dart run melos run analyze --no-select`, and
  `dart run melos run test --no-select` — the existing `test` script's
  `dirExists: test` filter already covers every feature with tests, not
  just `schools`.
- **Test requirement:** Confirm the updated job is a strict superset of
  previous coverage; run via a draft PR (or `act` locally if available) to
  confirm it passes.
- **Demo:** CI job log showing Melos iterating over every workspace package
  with a `test/` folder.

### Task 4: Add a dry-run-only `melos version` preview
- **Objective:** Add a `version:preview` script running
  `melos version --dry-run` (verify exact no-tag/no-changelog-write flags
  for Melos 7.5.0 via `dart run melos version --help`, since flags vary by
  major version) so it previews proposed bumps/changelogs from
  conventional-commit messages without writing files, tagging, or pushing.
  Not wired into required CI checks; doesn't touch
  `release.yaml`/`check-version.yml`.
- **Test requirement:** On a branch with a conventional-commit message
  touching one package, run the preview and confirm it proposes a bump
  only for that package.
- **Demo:** Terminal output showing Melos's dry-run changelog proposal for
  a single touched package.

### Task 5: README command cheat-sheet, workspace-vs-Melos doc, final regression pass
- **Objective:**
  - Add a **"Melos Commands"** section to `README.md`:
    `dart run melos run analyze`, `dart run melos run format:check`,
    `dart run melos run test`, the scoped examples from Task 2, how to
    target any single package ad hoc (`--scope=<package>`), and
    `dart run melos run version:preview`.
  - Add `docs/melos-and-workspace.md` explaining what native
    `workspace:`/`resolution: workspace` already provides vs. what Melos
    adds on top, with a short contrast against `my_ee_app_lite`'s older
    path-dependency style.
- **Test requirement:** Run every command listed in the new README section
  exactly as written and confirm each works as described.
- **Demo:** Updated `README.md` with a working command cheat-sheet,
  `docs/melos-and-workspace.md`, and a clean, fully green final local Melos
  run across the whole workspace.
