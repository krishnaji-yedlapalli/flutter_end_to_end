# Agent instructions for UI Kit

## 1. Scope

Apply the [root agent instructions](../../AGENTS.md) for discussion, approvals, file protection, Git and reporting. This guide covers [`ui_kit`](pubspec.yaml), the shared Flutter presentation package. Keep its components easy to discover, customize, test and reuse across independent features.

## 2. Find a component before building one

Read the relevant [README](README.md) section and any available component guide. Check the implementation, its public exports and representative callers. A constructor parameter alone does not prove that a control renders or honors it. Expand the search only when the change affects other components or consumers.

| Need | Start here | Check |
| --- | --- | --- |
| Action | [AdaptiveButton](lib/widgets/responsive_widgets/adaptive_button.dart), [responsive variants](lib/widgets/responsive_widgets/buttons) and [ButtonMixin](lib/mixins/buttons_mixin.dart) | Required callbacks, disabled behavior, platform styling and actual sizing |
| Text entry or selection | [CustomTextField](lib/widgets/non_responsive_widgets/text_field.dart) and [CustomDropDown](lib/widgets/non_responsive_widgets/custom_dropdown.dart) | Controller ownership, initial value, validation, focus and labels |
| Inline progress | [AdaptiveLoadingIndicator](lib/widgets/responsive_widgets/adaptive_loading_indicator.dart) and [Loaders](lib/mixins/loaders.dart) | Material or Cupertino behavior, centering and determinate progress |
| Dialog | [AdaptiveDialog](lib/widgets/responsive_widgets/adaptive_dialog.dart) and [CustomDialogs](lib/mixins/dialogs.dart) | Actions, dismissal, callback timing and localized copy |
| Cards | [AdaptiveCard](lib/widgets/responsive_widgets/adaptive_card.dart) and [card helpers](lib/mixins/cards_mixin.dart) | Content slots, tap behavior and layout constraints |
| Layout and typography | [Layout builders](lib/widgets/responsive_widgets/adaptive_layout_builder.dart), [text widgets](lib/widgets/responsive_widgets/text_widgets) and [Core device configuration](../core/lib/core/device/config/device_configurations.dart) | Available space, text scaling, orientation and resizing |
| Navigation and controls | [Navigation bar](lib/widgets/responsive_widgets/adaptive_navigation_bar.dart), [app bar](lib/widgets/non_responsive_widgets/custom_app_bar.dart), [switch](lib/widgets/responsive_widgets/adaptive_switch.dart) and [slider](lib/widgets/responsive_widgets/adaptive_slider.dart) | Selected values, focus, semantics and caller callbacks |
| Error or missing route | [ExceptionView](lib/exception.dart) and [PageNotFound](lib/page_not_found.dart) | Current messages, assets, recovery and host dependencies |
| Presentation helpers | [Extensions](lib/extensions/extensions.dart) and [mixins](lib/mixins/mixins.dart) | Existing behavior and which consumers use it |

For example, `Loaders.circularLoader()` centers a Material spinner. `AdaptiveLoadingIndicator` lets the parent choose placement and switches platform style. Its current Cupertino branch ignores `value`. Check the actual progress requirement before substituting one for the other.

## 3. Decide where a change belongs

| Owner | Responsibility |
| --- | --- |
| [Core](../core/AGENTS.md) | Theme foundations, shared design tokens, device configuration, breakpoints, common translations and infrastructure |
| UI Kit | Customizable controls, presentation helpers, reusable layouts, interaction behavior and accessible feedback |
| Feature | Screen composition, business-specific forms and cards, business validation, state management, data access and decisions about when to show feedback |
| Host | Application composition, global navigation, active locale and theme selection |

UI Kit can depend on Core. Keep Core independent of UI Kit. Never import the application, sibling features or private implementation details into shared controls.

1. Reuse an existing component if it covers the behavior.
2. If there is a gap, consider composition or a backward-compatible extension. Check how existing callers would render with the defaults.
3. Add a shared component only when it has a clear use outside the original journey. Keep feature-specific behavior local even when screens look similar.

For a delete confirmation, UI Kit can present the dialog and emit the choice. The feature supplies the localized question, decides whether deletion is allowed, invokes the use case and handles the outcome.

## 4. Design reusable components

- Prefer small composable widgets with useful defaults, typed inputs, callbacks and optional children or builders. Use named constructors or variants when combinations of boolean flags become ambiguous.
- Keep the public API independent of BLoC, Cubit, Riverpod and Provider. Pass renderable values and intent callbacks. The consumer decides how to obtain state and respond to actions.
- Keep transient interaction state local. The creator owns disposal of controllers, focus nodes and animations. Detach listeners from borrowed objects when replaced or removed. Never dispose a controller supplied by a caller.
- Keep business rules, service lookups, networking, database access and feature navigation out of new controls. Accept validation feedback and localized messages from consumers.
- Keep `build()` free of side effects. Avoid repeated dialogs and duplicate submissions. Verify enabled, disabled, loading, success and failure behavior where supported.
- Follow [widget conventions](../../docs/CODING_STANDARDS.md#10-flutter-widget-standards). Prefer `const` construction and limit rebuilds to the affected controls.

## 5. Theming, layout and accessibility

Follow the [UI standards](../../docs/CODING_STANDARDS.md#11-ui-development-standards). Resolve defaults through the active theme and shared tokens. Allow scoped customization without mutating global settings or hardcoding feature branding.

- Adapt to parent constraints and available space. Check narrow and wide layouts, keyboard insets, orientation, text scaling and long labels. Avoid treating a device category as a guarantee of available width.
- Check light and dark themes, contrast, touch targets, accessible names, focus order, keyboard activation, pointer behavior and reduced motion. Provide cues beyond color alone.
- Follow [hybrid localization](../../docs/adr/ADR-008-hybrid-localization.md). Use directional padding and alignment. Check RTL in Hebrew, including navigation icons and mixed-direction text.
- Keep reusable illustrations in package-owned assets. Follow [asset guidance](../../docs/PROJECT_STRUCTURE.md#10-asset-management) for new resources and verify them from a consuming app. Avoid new dependencies on host asset paths.

## 6. Exports and consumer compatibility

Check the [responsive barrel](lib/widgets/responsive_widgets/widgets.dart), [standard controls barrel](lib/widgets/non_responsive_widgets/non_responsive_widgets.dart) and any narrower exports. Follow [import and export conventions](../../docs/CODING_STANDARDS.md#5-imports-and-exports). Keep public groups focused. Avoid exporting demos or implementation details from new APIs.

Before changing a default, callback, constructor, export or layout, trace direct imports and barrel consumers. A change to padding, focus, dismissal or callback timing can break a screen without breaking compilation. Preserve behavior unless a migration is approved.

Representative callers include [Schools form fields](../../features/schools/lib/presentation/pages/schools/widgets/create_update_school.dart), [Schools loaders](../../features/schools/lib/presentation/pages/schools/schools_page.dart) and [responsive button examples](../../features/responsive_showcase/lib/sections/button_widgets_section.dart). Inspect relevant consumers without expanding the approved edit scope.

## 7. Verification

Implement and exercise the affected flow first. Then add relevant widget, accessibility and regression tests following the [test conventions](../../docs/CODING_STANDARDS.md#21-testing-conventions). Use golden tests where visual comparisons add value.

For adaptive widgets, check how the [host](../../lib/main.dart) calls `DeviceConfiguration.initiate()` and updates resolution and orientation. Supply the necessary device state, theme, localization and navigation context in isolated examples and tests. Verify platform-specific branches on suitable targets.

| Change | Evidence to collect |
| --- | --- |
| Input or button | Initial and updated values, enabled and disabled interactions, validation, focus and one callback per action |
| Loader or dialog | Placement, semantics, dismissal, cancellation, repeated opening and cleanup |
| Layout, theme or text | Light and dark renderings, compact and expanded constraints, long translations, RTL and enlarged text |
| Shared API or export | Existing callers still compile, render and behave correctly, including affected host flows |

Run targeted FVM formatting, analysis and applicable tests from the owning package. Inspect the [package analyzer settings](analysis_options.yaml) and available test infrastructure first. Run relevant consumer checks separately. Report missing suites, unverified platforms and pre-existing diagnostics. For documentation-only changes, validate claims, references and examples.

## 8. Existing limitations and deferred work

Recheck these observations against current code before relying on them. Report unrelated issues separately with location, impact and suggested follow-up. The items below do not authorize refactoring.

- [AdaptiveResponsiveButton](lib/widgets/responsive_widgets/buttons/adaptive_responsive_button.dart) currently accepts `icon`, `isFullWidth`, `baseFontSize`, `basePadding` and `baseIconSize` without applying them to the rendered button. Verify each option before recommending it.
- [ExceptionView](lib/exception.dart) uses hardcoded English text and host asset paths. Avoid copying those patterns.
- [Server wrappers](lib/widgets/local_server), [application providers](lib/presentation/provider) and [database screens](lib/presentation/screens) need an ownership review before extending their responsibilities. The MQTT wrapper contains fixed connection settings.
- Evaluate overlapping buttons, loaders, dialogs and cards against actual consumers before proposing consolidation. Preserve existing imports and behavior until migration is agreed.

## 9. Documentation and completion

Use the README for component discovery and short usage examples. Add detailed guidance for complex component families under `docs/` when approved. Document working parameters, defaults, prerequisites, controller ownership, platform limits and accessible usage. Link to representative examples and distinguish current behavior from proposed APIs.

The comprehensive README rewrite is deferred until the UI Kit refactoring review. A dedicated interactive component showcase is a future enhancement. Evaluate the [existing responsive showcase](../../features/responsive_showcase) before introducing another example package.

Before reporting completion, check the [root completion checklist](../../AGENTS.md#18-completion-checklist) and confirm the following.

- [ ] The change belongs in UI Kit and existing components were evaluated.
- [ ] The API supports customization without coupling to a feature or state library.
- [ ] Affected callers, resource ownership and behavioral compatibility were checked.
- [ ] Relevant layout, theme, accessibility, localization and interaction checks were performed or gaps were identified.
- [ ] Documentation is accurate within scope. Unrelated refactoring and developer changes remain untouched.
