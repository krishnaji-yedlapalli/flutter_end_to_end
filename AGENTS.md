# Flutter End to End agent guide

This repository is the Flutter host and Pub workspace. Read `README.md` before changing project setup. Daily Tracker is a private Git submodule at `features/daily_tracker_feature`; its own `README.md` and `AGENTS.md` explain the product flow and package conventions. The API lives in the separate `daily_tracker-backend` repository.

For Daily Tracker work, check Git status in both the host and submodule before editing. Keep changes to the feature in the submodule repository, and make host routing, shared-package, and workspace changes in this repository. Coordinate API payload, date, and route changes with the backend. When updating the submodule pointer, confirm the intended frontend commit is available and document the corresponding host change. Preserve existing uncommitted changes, including generated workspace configuration from the enable/disable script.

Use the Flutter SDK pinned in `.fvmrc`. Run `flutter pub get` and relevant analysis or tests from the host root when validating an enabled Daily Tracker package. The public host can use the stub bridge when private submodule access is unavailable; see the Daily Tracker section of `README.md`.
