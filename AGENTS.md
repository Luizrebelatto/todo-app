# Done architecture conventions

## Project structure

- Organize production code by feature under `Done/Features/<FeatureName>`.
- Keep a feature's models, view models, and views in its own `Models`, `ViewModels`, and `Views` folders.
- Put application composition and dependency setup in `Done/App`.
- Put reusable, feature-agnostic foundations in `Done/Core`.
- Mirror production paths in `DoneTests` so ownership stays obvious.

## Architecture

- Use lightweight MVVM: views own rendering and SwiftUI property wrappers; view models own presentation state and behavior that is not persistence infrastructure.
- Keep view models `@MainActor` and prefer immutable published state until a feature needs mutation.
- Inject dependencies at an app or feature boundary. Do not create model containers, network clients, or other infrastructure inside leaf views.
- Keep SwiftData models focused on persisted data. Add domain behavior only when a feature requires it, and cover it with unit tests.
- Use `@Query` in the feature view for simple live SwiftData reads. Introduce repositories only when querying or mutation logic becomes complex enough to justify the abstraction.

## Design system

- Use semantic tokens from `Done/Core/DesignSystem` instead of raw colors, font sizes, or spacing values in feature views.
- Prefer Apple semantic colors and Dynamic Type styles so light mode, dark mode, contrast, and text-size changes work automatically.
- Add a token only when it represents a reusable role; avoid feature-specific values in the core design system.

## Testing

- Add unit tests for model defaults, optional values, and persistence behavior.
- Use in-memory `ModelContainer` configurations in tests; tests must not read or modify the app's on-disk store.
- Name tests by behavior using `test_<condition>_<expectedResult>`.

## Scope discipline

- Keep each workspace focused on its requested feature.
- Do not add task creation, editing, deletion, completion interactions, due-date interactions, or manual theme switching unless that workspace explicitly owns the feature.
