# flutter_custom_utils example

A runnable showcase of the utilities provided by
[`flutter_custom_utils`](https://pub.dev/packages/flutter_custom_utils).

The app is a single scrollable page with sections for:

- String extensions and URL encoding
- Color conversion (`cToHex`, `cToColor`)
- Distance, weight, and discount formatting
- Duration helpers and `cDelay`
- Date and time formatting/parsing
- List helpers and `ID` generation
- Widget extensions (padding, margin, clipping, visibility, shadows)
- Responsive grid helpers
- `CClick` and the always-on-top alert overlay
- Platform detection and `cGetDeviceId`

## Run it

```bash
cd example
flutter pub get
flutter run -d chrome
```

The example depends on the parent package through a path dependency, so it
always exercises the current source in `lib/`.
