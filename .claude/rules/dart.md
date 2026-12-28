---
paths:
  - "**/*.dart"
  - "pubspec.yaml"
  - "analysis_options.yaml"
template: rules/dart
template-version: cb26e10c8f6f
---

# Dart

- Follow Effective Dart. Lints from analysis_options.yaml (default: `package:lints/recommended.yaml`, or `flutter_lints` for Flutter). `dart format` and `dart analyze` / `flutter analyze` with zero issues.
- Structure: docs/konzept/technik/Architektur.md §4.
- `domain` is pure Dart: no Flutter, no I/O.
- Immutable models; sealed classes and switch expressions for states and results.
- No `!` unless the invariant is local and obvious.
- Every Future is awaited or explicitly `unawaited()`. Cancel subscriptions, close streams.
- Tests with `package:test`; replace dependencies through their interfaces.
