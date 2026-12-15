# ADR-008 — Share common translations and keep feature vocabulary local

**Status** Accepted · **Date** 2026-12-13

## Context

The host supports English, Spanish, Hindi and Hebrew. Common controls need consistent wording, while individual journeys introduce specialized terms. A private feature also needs to keep its translations inside its own repository.

## Options considered

| Approach | Trade-off |
| --- | --- |
| Centralize every string in Core | One catalog to generate, but every feature change touches shared resources and can expose private vocabulary. |
| Give each feature a complete catalog | Independent ownership, with duplicated translations for common actions. |
| Combine shared and feature catalogs | Reusable common wording and local ownership, with additional delegate setup and locale coverage checks. |

## Decision and rationale

Use Flutter's `gen-l10n` for both scopes. The host controls locale selection, persistence, supported languages and app-wide localization delegates. Core owns common messages. A feature owns terms that depend on its business context.

Keep feature ARB files under the package's `lib/l10n/` directory. Its `l10n.yaml` defines a unique generated class, such as `RemindersLocalizations`. The package's entry wrapper makes its delegate available to the journey while inheriting the host locale and shared resources. A direct link must initialize the same localization scope as dashboard entry.

For example, a reminder editor can reuse a shared translation for “Cancel” and resolve “Repeat every weekday” from its own catalog. Pass the resolved labels to reusable UI Kit controls. Keep localized copy out of domain failures and entities.

## Consequences and verification

A feature can ship its own vocabulary without changing unrelated packages. Each catalog must cover the supported locales, placeholders and plural forms. Verify switching languages while a feature is open, Hebrew right-to-left layout, shared dialogs and direct entry. Check that the public app still works when a private feature is absent.

The [Core generator configuration](../../packages/core/l10n.yaml), [shared translations](../../packages/core/lib/l10n) and [host registration](../../lib/main.dart) show the current shared setup. Feature-local generation and delegate registration are the standard for new feature-specific translations.

See [localization ownership](../PROJECT_STRUCTURE.md#11-localization), [feature independence](ADR-002-feature-independence.md) and [localized failures](ADR-005-error-handling.md).
