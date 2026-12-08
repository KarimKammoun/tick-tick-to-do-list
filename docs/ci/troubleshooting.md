# CI troubleshooting

Notes on the failures that are not obvious from the logs, kept so the same
investigation does not have to be redone.

## `Analyze` fails on every file: `material.dart` is deprecated

### Symptom

`CI / Analyze, format check and test` fails at the `Analyze` step on a tree that
compiles, formats and tests cleanly. The `Build` workflow (Android APK, Windows
executable) stays green on the same commit.

### Cause

`ci.yml` asked `subosito/flutter-action` for `channel: stable` without pinning a
version. Stable moved to Flutter 3.50, where the Material library is deprecated
in favour of the standalone `material_ui` package:

```dart
// packages/flutter/lib/material.dart, Flutter 3.50
@Deprecated(
  'Use package:material_ui/material_ui.dart instead. '
  'This feature was deprecated after v3.47.0-0.0.pre.',
)
library material;
```

Every file importing `package:flutter/material.dart` therefore emits a
`deprecated_member_use` **hint**, and `flutter analyze` fails on hints (rule 3 of
`CLAUDE.md`). Since almost every file of the project imports Material, the whole
analysis fails. A compiler ignores hints, which is why `Build` was unaffected.

The deprecation first appears in the **3.50.0** tag. `3.47.9` is the last stable
release without it (verified against the tags themselves), and it still
satisfies the `flutter: ">=3.35.0"` floor of `pubspec.yaml`, which needs
`AppBarThemeData` and `InputDecorationThemeData`.

### Fix

`ci.yml` pins `FLUTTER_VERSION: 3.47.9`. `build.yml` keeps pinning `3.50.1`,
because `android/` and `windows/` were generated from those templates; analysis
and packaging intentionally run on two different SDKs.

When the project does migrate to `package:material_ui`, both pins can move to
the same recent release again.

### Debugging notes

Things that make a red `Analyze` hard to bisect, worth knowing before trying
again:

- **The job logs are not always readable.** `gh run view --log` and
  `.../actions/runs/<id>/logs` can fail with `EOF`; the check-run annotations
  only report `Process completed with exit code 1`. Bisecting by pushing is the
  fallback, and it is slow.
- **Map a run to its commit by SHA**, never by "most recent run": with
  `concurrency: cancel-in-progress`, a run can belong to the previous commit and
  report a stale conclusion.
- **An invalid key in `analyzer.errors` breaks `flutter pub get`**, not
  `analyze`. For instance `unnecessary_brace_in_string_interps` is a *lint*, not
  a diagnostic, so writing it under `errors:` makes the *Install dependencies*
  step fail and `Analyze` appear as `skipped`, which reads like a pass.
- **`exclude:` is not neutral.** A file that is analysed while one of its
  imports is excluded still gets diagnostics, and an excluded file that is
  imported is not reported at all. Conclusions drawn from "one file included"
  runs are therefore unreliable.
- **The `Check formatting` step runs before `Analyze`.** Editing a tracked file
  without running `dart format` fails that step and skips `Analyze`, so a
  formatting mistake looks like an analysis result.
