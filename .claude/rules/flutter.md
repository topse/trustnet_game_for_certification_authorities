---
paths:
  - "**/*.dart"
  - "pubspec.yaml"
  - "analysis_options.yaml"
template: rules/flutter
template-version: cb26e10c8f6f
---

# Flutter

- No business logic in widgets: widgets render state and forward user intent.
- One state-management approach per project, recorded in docs/konzept/technik/Architektur.md.
- Split UI into widget classes, not methods returning widgets; `const` constructors wherever possible.
- After `await`, check `context.mounted` before using a BuildContext.
- Dispose controllers, focus nodes and subscriptions.
- Layout adapts to window size (`LayoutBuilder`, `MediaQuery.sizeOf`), not to platform checks.
- User-facing strings go through gen-l10n once the project is localized.
- Widget tests for non-trivial screens and flows; golden tests only when agreed.
- Platform-specific code kept in one place, apart from widgets.
- Every app has an About dialog (`showAboutDialog`, which links to `showLicensePage`) showing the app version read with `package_info_plus`.
