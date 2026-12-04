# AGENTS.md

## Workflow rules (mandatory)
- Never touch git (commit, push, branch, merge, rebase, etc.) without explicit user permission. Reading git history is always allowed.
- Always plan first: create/update `plan.md`, list tasks, then execute one by one. Ask user permission before starting each next task. Remove a task from plan.md once completed and verified.
- After completing a task, run tests/analysis and confirm nothing broke before reporting done.
- For major changes to features/methods: deprecate the old (use `@Deprecated` with guidance) and create a new one; choose deprecation approach based on change type.
- Never add a co-author tag to commit messages.

## Project
Flutter package `flutter_custom_utils` (root) plus subpackages in `packages/`:
- `flutter_custom_utils_pickers`
- `flutter_custom_utils_device_info`
- `example` app

SDK: Dart >=3.4.0 <4.0.0, Flutter >=3.22.0. Main deps: intl.

## Commands (run per package; CI does root + each subpackage + example)
- deps: `flutter pub get`
- format check: `dart format --output=none --set-exit-if-changed lib test`
- analyze: `flutter analyze --no-fatal-infos` (info-level tracked in plan.md; warnings/errors fatal)
- tests: `flutter test`
- single test: `flutter test test/<file>.dart` or `flutter test --name "<pattern>"`
- publish dry-run (root): `dart pub publish --dry-run`

Lint: `flutter_lints` + extra rules in `analysis_options.yaml` (single quotes, trailing commas, no relative lib imports, package imports only, file_names/package_names errors).

## Style
- Single quotes, trailing commas, package imports only (no relative lib imports).
- avoid_print true.

## Notes
- `build/`, `.dart_tool/` generated; ignore.
- Info-level analyzer issues tracked in plan.md.