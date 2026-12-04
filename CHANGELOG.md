## 0.5.0

* **Breaking:** `ID.waitNextMillis`, `ID.lastTimestamp`, and `ID.sequence` are
  no longer public.
* `ID.getUniqueID()` now returns cryptographically random characters instead of
  repeating a single character.
* Added `ID.getSnowflakeIDAsync()`. `ID.getSnowflakeID()` now throws a
  `StateError` when its per-millisecond sequence is exhausted instead of
  blocking the isolate.
* `cFormUrlEncode()` now URL-encodes keys and values for
  `application/x-www-form-urlencoded` bodies.
* `cToBoolean` now throws a `FormatException` for invalid input.
* `cIsDigit` now matches digits only; use the new `cIsNumeric` for integers and
  doubles. `cIsPhoneIND` now enforces `^[6-9][0-9]{9}$`.
* `cToHex` documents a six-digit default and supports `withAlpha`.
  `cToColor` now supports `#rgb`, `#argb`, `#rrggbb`, `#aarrggbb`, and `0x`
  prefixes, and throws a `FormatException` for invalid input.
* Grid helpers use floor division with a minimum of one column and validate
  their input arguments.
* `cTakePicture` accepts any `GlobalKey`, validates that it wraps a
  `RepaintBoundary`, disposes the image, and supports a configurable
  `pixelRatio`.
* Raised the minimum SDK to Dart 3.4 / Flutter 3.22 and refreshed dependencies
  (`device_info_plus`, `file_picker`, `intl`, `flutter_lints`).
* Added unit and widget tests.
* Added a runnable `example/` app and a GitHub Actions CI workflow.

## 0.4.32

* Opt for the latest version consistently.
