[![Publisher](https://img.shields.io/pub/publisher/flutter_custom_utils?label=From)](https://repadtech.com/)
[![License](https://img.shields.io/github/license/Essentialutils/flutter_custom_utils)](https://github.com/Essentialutils/flutter_custom_utils/blob/main/LICENSE)
[![Pub Version](https://img.shields.io/pub/v/flutter_custom_utils.svg?logo=dart&logoColor=00b9fc)](https://pub.dev/packages/flutter_custom_utils)
[![Pub Points](https://img.shields.io/pub/points/flutter_custom_utils?logo=dart&logoColor=00b9fc)](https://pub.dev/packages/flutter_custom_utils)
[![Popularity](https://img.shields.io/pub/popularity/flutter_custom_utils?logo=dart&logoColor=00b9fc)](https://pub.dev/packages/flutter_custom_utils)
[![Likes](https://img.shields.io/pub/likes/flutter_custom_utils?logo=dart&logoColor=00b9fc)](https://pub.dev/packages/flutter_custom_utils)
[![Platforms](https://badgen.net/pub/flutter-platform/flutter_custom_utils)](https://pub.dev/packages/flutter_custom_utils)

# flutter_custom_utils

A comprehensive collection of Flutter & Dart utilities — extensions and helpers for strings, colors, dates, grids, widgets, lists, device info, file picking, and more.

> **Note:** This library works seamlessly across all platforms (Android, iOS, Windows, Linux, macOS, Web, Fuchsia) with no additional configuration.

## Table of Contents

- [Overview](#overview)
- [Installation](#installation)
- [Quick Reference](#quick-reference)
- [String Utilities](#string-utilities)
- [Color Utilities](#color-utilities)
- [Date & Time Utilities](#date--time-utilities)
- [Duration Utilities](#duration-utilities)
- [Grid Utilities](#grid-utilities)
- [Widget Extensions](#widget-extensions)
- [Context Extensions](#context-extensions-mediaquery--theme)
- [List Utilities](#list-utilities)
- [Double Utilities](#double-utilities)
- [ID Generation](#id-generation)
- [Platform Detection](#platform-detection)
- [Web URL Strategy](#web-url-strategy)
- [Global Overlay Alert](#global-overlay-alert)
- [Click Wrapper (CClick)](#click-wrapper-cclick)
- [Logging](#logging)
- [Sub-packages](#sub-package-flutter_custom_utils_pickers)
- [Deprecated APIs](#deprecated-apis)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

`flutter_custom_utils` is a comprehensive collection of Flutter and Dart utilities designed to reduce boilerplate in everyday development. It provides extensions and helpers for strings, colors, dates, grids, widgets, lists, device info, file picking, and more.

### Sub-packages

| Package | Description |
|---------|-------------|
| [`flutter_custom_utils_pickers`](https://pub.dev/packages/flutter_custom_utils_pickers) | Image picking & cropping (depends on `file_picker`, `crop_image`) |
| [`flutter_custom_utils_device_info`](https://pub.dev/packages/flutter_custom_utils_device_info) | Device ID & info (depends on `device_info_plus`) |

---

## Installation

```yaml
dependencies:
  flutter_custom_utils: ^0.5.0
  # Optional sub-packages
  flutter_custom_utils_pickers: ^0.5.0
  flutter_custom_utils_device_info: ^0.5.0
```

---

## Quick Reference

| Category | Key Features |
|----------|--------------|
| **Strings** | Casing, validation (email, phone, URL, numeric), currency, URL encoding, builders |
| **Colors** | Hex ↔ Color conversion (supports `#rgb`, `#argb`, `#rrggbb`, `#aarrggbb`) |
| **Dates & Time** | Formatting, aging (relative time), parsing, `TimeOfDay` ↔ String |
| **Durations** | Readable constructors (`5.cSeconds`, `2.cDays`), delayed execution |
| **Grids** | Responsive `crossAxisCount` & `childAspectRatio` with optional padding |
| **Widgets** | Padding, margin, clipping, visibility, shadow, hero, alignment, sizing, banners |
| **Context** | MediaQuery & Theme shortcuts (`context.cWidth`, `context.cTheme`, etc.) |
| **Lists** | Random selection, safe first/firstWhere |
| **Doubles** | Distance (m/km), Weight (g/kg), Discount percentage |
| **IDs** | Snowflake IDs (sync/async), short unique IDs |
| **Platform** | `cIsAndroid`, `cIsIOS`, `cIsWeb`, `cIsWindows`, `cIsMacOS`, `cIsLinux`, `cIsFuchsia` |
| **URL Strategy** | `cSetPathUrl()` / `cSetHashUrl()` for web |
| **Global Alert** | Always-on-top modal alerts |
| **Click Wrapper** | `CClick` with hover, tap, double-tap, long-press |
| **Logging** | `cLog()` — green console output |

---

## String Utilities

```dart
// Casing
'hello world'.cToCapitalized;  // "Hello world"
'hello world'.cToTitleCase;    // "Hello World"

// Validation
'text'.cIsLowerCase;
'TEXT'.cIsAllCap;
'12345'.cIsDigit;              // true
'-12.5'.cIsNumeric;            // true
'dev@example.com'.cIsEmail;    // true
'text'.cIsAlphabetOnly;
'9876543210'.cIsPhoneIND;      // 10-digit Indian mobile
'https://example.com'.cIsURL;
'+1 555 010 9999'.cIsPhoneNumber;

// Boolean conversion
'true'.cToBoolean;   // true
'1'.cToBoolean;      // true
'false'.cToBoolean;  // false
'0'.cToBoolean;      // false

// Currency
'1000'.cToCurrencyIND;        // "₹ 1,000.00"
'1000'.cToCurrency(symbol: '$'); // "$ 1,000.00"

// Reversing & building
'text'.cReverse;              // "txet"
cBuildString((sb) => sb.write('hello')); // "hello"

// URL encoding (application/x-www-form-urlencoded)
cFormUrlEncode({'name': 'Jane Doe', 'city': 'New York'});
// "name=Jane+Doe&city=New+York"
```

---

## Color Utilities

```dart
// Color → Hex
const color = Color(0xFF42A5F5);
color.cToHex();                    // "#42a5f5"
color.cToHex(withAlpha: true);     // "#ff42a5f5"
color.cToHex(leadingHashSign: false); // "42a5f5"

// Hex → Color
'#42A5F5'.cToColor();    // Color(0xFF42A5F5)
'#FF42A5F5'.cToColor();  // Color(0xFF42A5F5)
'#abc'.cToColor();       // Color(0xFFAABBCC)
'0xFF42A5F5'.cToColor(); // Color(0xFF42A5F5)
```

---

## Date & Time Utilities

```dart
// DateTime formatting
final date = DateTime(2023, 9, 13);
date.cGetFormattedDate();                    // "13/09/2023"
date.cGetFormattedDate(format: 'MM-dd-yyyy'); // "09-13-2023"
'2023-09-13'.cGetFormattedDate(format: 'MMMM d, y'); // "September 13, 2023"

// DateTime → aging (relative time)
DateTime.now().subtract(Duration(days: 2)).cDateToAging(); // "2 days ago"
DateTime.now().subtract(Duration(days: 45)).cDateToAging(); // "1 month ago"

// String → DateTime
'2023-09-26 14:30:00'.cGetDateFromString(); // DateTime?

// Combine date + time
final date = DateTime(2023, 9, 13);
final time = TimeOfDay(hour: 15, minute: 30);
date.cApplied(time); // 2023-09-13 15:30:00.000

// TimeOfDay ↔ String
TimeOfDay(hour: 14, minute: 30).cTimeOfDayToString(); // "2:30 PM"
'2:30 PM'.cToTimeOfDay(); // TimeOfDay?
```

---

## Duration Utilities

```dart
// Readable duration constructors
500.cMilliseconds;
5.cSeconds;
10.cMinutes;
2.cHours;
3.cDays;

// Delayed execution
2.cSeconds.cDelay(() => print('after 2s'));
Duration(seconds: 3).cDelay(() => print('after 3s'));

// Chaining
2.cSeconds.cDelay(() {
  1.cSeconds.cDelay(() => print('nested'));
});
```

---

## Grid Utilities

```dart
// Responsive crossAxisCount (columns fit at least `width`)
GridView.count(
  crossAxisCount: cGetResCrossCountGrid(context: context, width: 180),
  children: ...
);

// Responsive childAspectRatio (derived from design height/width)
GridView.count(
  crossAxisCount: cGetResCrossCountGrid(context: context, width: 180),
  childAspectRatio: cGetResGridRatio(context: context, height: 165, width: 180),
  children: ...
);

// Fixed crossAxisCount with responsive aspect ratio
GridView.count(
  crossAxisCount: 2,
  childAspectRatio: cGetGridRatio(
    context: context,
    crossAxisCount: 2,
    height: 165,
    width: 180,
  ),
  children: ...
);

// Optional: discardSize for horizontal padding/chrome
cGetResCrossCountGrid(context: context, width: 180, discardSize: 32);
```

---

## Widget Extensions

```dart
// Padding
Text('data').cPadAll(10);
Text('data').cPadSymmetric(h: 10, v: 5);
Text('data').cPadOnly(l: 10, t: 5, r: 10, b: 5);
Text('data').cPadZero;

// Margin
Text('data').cMargAll(10);
Text('data').cMargSymmetric(h: 10, v: 5);
Text('data').cMargOnly(l: 10, t: 5);
Text('data').cMargZero;

// ClipRRect
Container().cClipAll(10);
Container().cClipHorizontal(l: 10, r: 10);
Container().cClipVertical(t: 10, b: 10);
Container().cClipOnly(tl: 10, tr: 10, bl: 10, br: 10);

// Sliver
Text('data').cToSliver;

// Visibility & Effects
Text('data').cVisible(true);
Text('data').cOpacity(0.3);
Text('data').cAbsorb(true);
Text('data').cShadow(elevation: 4, color: Colors.black26);
Text('data').cHero('hero-tag');
Text('data').cSizedBox(100, 100); // height, width

// Alignment & Positioning
Text('data').cToCenter;
Text('data').cAlignment(Alignment.topCenter);
Text('data').cPosition(l: 10, r: 10, t: 10, b: 10); // inside Stack
Text('data').cExpanded(2); // inside Row/Column

// PreferredSize & AspectRatio
Text('data').cPreferSize(50);
Text('data').cAspectRatio(16/9);

// Banner
Widget bannerWidget = myWidget.cBanner(
  disable: false,
  location: BannerLocation.topStart,
  message: 'NEW',
  color: Colors.red,
  radius: 8,
);
```

---

## Context Extensions (MediaQuery & Theme)

```dart
context.cSize;        // MediaQuery.size
context.cMQuery;      // MediaQueryData
context.cWidth;       // screen width
context.cHeight;      // screen height
context.cTheme;       // ThemeData
context.cIsDarkMode;  // bool
context.cIconColor;   // Color?
context.cTextTheme;   // TextTheme
context.cOrient;      // Orientation
context.cIsLand;      // bool
context.cIsPort;      // bool
context.cDevicePixelRatio; // double
context.cIsTablet;    // bool (shortestSide > 600)
```

---

## List Utilities

```dart
// Random item (null if empty)
['a', 'b', 'c'].cRandomSelect;

// Safe first / firstWhere (null if empty or not found)
['a', 'b', 'c'].cFirst;                    // 'a'
[].cFirst;                                 // null
['a', 'b', 'c'].cFirstWhere((e) => e == 'b'); // 'b'
```

---

## Double Utilities

```dart
// Distance (meters → "m" or "km")
1500.0.cToDistance; // "1.5 km"
750.0.cToDistance;  // "750 m"

// Weight (grams → "g" or "kg")
1500.0.cToWeight; // "1.5 kg"
750.0.cToWeight;  // "750 g"

// Discount percentage
cGetOffer(offerPrice: 90, ordinalPrice: 100);        // "10 %"
cGetOffer(offerPrice: 20, ordinalPrice: 60, round: true); // "67 %"
```

---

## ID Generation

```dart
final id = ID(machineId: 1); // machineId: 0-31

// Snowflake IDs (unique, time-ordered, 64-bit)
id.getSnowflakeID();          // sync, throws if >4096/ms
await id.getSnowflakeIDAsync(); // async, waits for next ms

// Short random IDs
id.getUniqueID(8);     // e.g. "m3k9x2ab" (with timestamp)
id.getUniqueID(8, false); // e.g. "x2ab1z4f" (no timestamp)
```

---

## Platform Detection

```dart
// Available everywhere — constants resolved at compile time
cIsAndroid;
cIsIOS;
cIsLinux;
cIsWindows;
cIsMacOS;
cIsWeb;
cIsFuchsia;
```

---

## Web URL Strategy

```dart
void main() {
  // Remove hash from URL: https://repad.dev/#/splash → https://repad.dev/splash
  cSetPathUrl();
  // Or use hash strategy explicitly
  // cSetHashUrl();
  runApp(MyApp());
}
```

---

## Global Overlay Alert

```dart
// Shows a modal alert that stays on top until dismissed
cShowAlwaysOnTopAlert(
  context: context,
  title: 'Alert',
  message: 'Something important!',
  ok: () => cCloseAlwaysOnTopAlert(),
  okText: 'OK',
  cancel: () => cCloseAlwaysOnTopAlert(),
  cancelText: 'Cancel',
  width: 400, // max width (responsive on tablets)
);

// Dismiss programmatically
cCloseAlwaysOnTopAlert();
```

---

## Click Wrapper (`CClick`)

```dart
CClick(
  onTap: () => print('Tapped!'),
  onDoubleTap: () => print('Double tapped!'),
  onLongPress: () => print('Long pressed!'),
  onHover: (isHovering) => print('Hover: $isHovering'),
  cursor: SystemMouseCursors.click,
  child: Container(
    width: 100,
    height: 100,
    color: Colors.blue,
    child: Center(child: Text('Click me')),
  ),
)
```

---

## Logging

```dart
cLog('This appears in green in VS Code console');
// Optional custom tag
cLog('Custom tag', n: 'my-tag');
```

---

## Sub-package: `flutter_custom_utils_pickers`

```dart
import 'package:flutter_custom_utils_pickers/flutter_custom_utils_pickers.dart';

await cPickAndCropImage(
  context,
  cropDisable: false,
  aspectRatio: 1.7,
  allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'],
  maxFileSizeInBytes: 5 * 1024 * 1024, // 5 MB
  maxImageDimension: 4096,
  okButton: (Uint8List data, String fileName) {
    setState(() => croppedImg = data);
    Navigator.pop(context);
  },
  cancelButton: () => Navigator.pop(context),
  errors: (msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg))),
);
```

---

## Sub-package: `flutter_custom_utils_device_info`

```dart
import 'package:flutter_custom_utils_device_info/flutter_custom_utils_device_info.dart';

final deviceId = await cGetDeviceId();
// Android: Settings.Secure.ANDROID_ID
// iOS: identifierForVendor
// Windows: deviceId
// Linux: machine-id
// macOS: systemGUID
// Web: vendor + userAgent + hardwareConcurrency
```

---

## Deprecated APIs

The following are kept for backward compatibility but will be removed in a future major version. Use the replacements shown.

| Deprecated | Replacement |
|------------|-------------|
| `getResCrossCountGrid` | `cGetResCrossCountGrid` |
| `getResGridRatio` | `cGetResGridRatio` |
| `getGridRatio` | `cGetGridRatio` |
| `buildString` | `cBuildString` |
| `CHColor.fromHex` | `'#hex'.cToColor()` |
| `CHColor.toHex` | `color.cToHex()` |
| `getDeviceId` | `cGetDeviceId` |

## Contributing

Contributions are welcome! Please open an issue or pull request on [GitHub](https://github.com/Essentialutils/flutter_custom_utils).

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes (`git commit -m "Add my feature"`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Open a Pull Request

---

## License

[MIT](https://github.com/Essentialutils/flutter_custom_utils/blob/main/LICENSE)

---

![Repobeats](https://repobeats.axiom.co/api/embed/2101af02ba767cc668c359f4f1167731c55e3e87.svg)