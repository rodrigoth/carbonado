This is a multi-package Dart/Flutter monorepo. Make the smallest correct change and keep edits scoped to the relevant package, feature, or file.

## Scope

- Follow the existing architecture, naming, public APIs, package boundaries, and state-management approach.
- Do not refactor, rename public APIs, move files, reformat unrelated code, write tests, or change dependencies unless required.
- Do not edit generated files, build outputs, lockfiles, or cache files unless explicitly requested.
- After all modifications, check it using dart analyze and run relevant unit tests.

## Dart and Flutter

- Write idiomatic, readable, null-safe Dart.
- Prefer `final`, `const`, strong types, immutable values, and small composable widgets.
- Avoid unnecessary `dynamic`, force unwraps, heavy work in `build`, and using `BuildContext` after `await` without `context.mounted`.
- Dispose controllers, focus nodes, streams, animations, and similar resources.
- Avoid magic numbers and magic strings; use named `const`s, enums, getters, or helpers. Do not prefix variable or const names with `k`; use a normal descriptive name (e.g. `panelScaleDefault`, not `kPanelScaleDefault`).
- The target resolution is 1920x1080, with OS display scales of 100% and 125%. Layouts depend on the available logical width, read with `LayoutBuilder`. Do not branch layouts on the display scale.
- Always prefer typed data. Do not use raw maps or tuple records (`Map<K, (int, int)>`, records) to carry structured data across APIs or layers. Define a small immutable class or DTO instead.
- All user-facing strings must live in `strings.dart`.
- API has this to log and return results to the GUI and CLI: `op_result.dart`. Log messages shall contain technical info, while user messages are less technical.
- Dont try to execute flutter tests, you are inside a linux container.
- No speculative code: Build the simplest solution that works right now. Do not add abstractions, factories, interfaces, or extensibility "just in case".
- No defensive bloat: Do not add error handling, fallbacks, or validation for impossible scenarios. Trust internal code and framework guarantees.

## Comments and Organization

- Before each major Dart section, use this exact banner style:

```dart
// ---------------------------------------------------------------------------
// Receive path
// ---------------------------------------------------------------------------
```
- The section banner is the only allowed comment. Do not add any other comment (`//`, `///`, or block), inside or outside functions; the code should be self readable.
- When the user says "check my comments", grep the code for `REVIEW:`, address each one, and then remove the `REVIEW:` comment.
- When building flutter widgets, put the build always immediate after widget init lifecycle block. 
- Private and helpers functions or widgets, shall be place after the build.

### File locations

- Interfaces: `lib/api/interfaces/...`.
- Implementations: `lib/api/...`.
- DTOs: `lib/dto/...`.


## Consumers

This project always has both a GUI and a CLI as consumers of the domain layer. Public APIs must remain usable from both:

- Prefer string or primitive types for public API parameters that represent device values (e.g. enum names), so a CLI can pass raw input without importing generated models.
- Keep generated model types (enums, DTOs) internal to the domain layer or re-export them through a stable, non-generated boundary (e.g. `enum/`).
- The GUI may convert typed values to their raw string form at the call site; the domain layer is responsible for parsing and validation.

## Document
- Do not justify decisions made, or how it was before and how it is now.
- Keep it the documentation simple, dont over justify.
- Simple and direct sentences.
