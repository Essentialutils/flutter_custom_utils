import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_custom_utils_device_info/flutter_custom_utils_device_info.dart';
import 'package:flutter_custom_utils_pickers/flutter_custom_utils_pickers.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_custom_utils',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      home: HomePage(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tapCount = 0;
  int _doubleTapCount = 0;
  int _longPressCount = 0;
  bool _hovering = false;
  bool _showHidden = true;
  bool _absorb = false;
  String _delayStatus = 'Not started';
  String _snowflake = 'Tap “Generate” to create one';
  String _snowflakeSync = 'Tap “Generate (sync)” to create one';
  String _uniqueId = 'Tap “Unique ID” to create one';
  String _deviceId = 'Tap “Fetch” to load';

  // Image pick & crop state.
  final GlobalKey _captureKey = GlobalKey();
  Uint8List? _pickedBytes;
  String _pickedInfo = 'No image picked yet';
  bool _cropDisable = false;
  double _aspectRatio = 1.7;
  String _extensions = 'png, jpg, jpeg, webp';
  int _maxFileSizeMb = 5;
  int _maxImageDimension = 4096;

  Uint8List? _screenshot;
  String _screenshotInfo = 'No screenshot captured yet';

  Future<void> _runDelay() async {
    setState(() => _delayStatus = 'Waiting 1 second…');
    await 1.cSeconds.cDelay();
    if (!mounted) return;
    setState(() => _delayStatus = 'Completed after 1 second');
  }

  Future<void> _generateSnowflake() async {
    final id = await ID(1).getSnowflakeIDAsync();
    if (!mounted) return;
    setState(() => _snowflake = id);
  }

  void _generateSnowflakeSync() {
    try {
      setState(() => _snowflakeSync = ID(1).getSnowflakeID());
    } catch (error) {
      setState(() => _snowflakeSync = 'Error: $error');
    }
  }

  void _generateUniqueId() {
    setState(
      () => _uniqueId = 'with stamp: ${ID(1).getUniqueID(8)}\n'
          'no stamp: ${ID(1).getUniqueID(8, false)}',
    );
  }

  Future<void> _fetchDeviceId() async {
    setState(() => _deviceId = 'Loading…');
    try {
      final id = await cGetDeviceId();
      if (!mounted) return;
      setState(() => _deviceId = id);
    } catch (error) {
      if (!mounted) return;
      setState(() => _deviceId = 'Error: $error');
    }
  }

  List<String> get _allowedExtensions => _extensions
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  Future<void> _pickImage() async {
    await cPickAndCropImage(
      context,
      cropDisable: _cropDisable,
      title: Text(_cropDisable ? 'Pick an image' : 'Pick and crop an image'),
      aspectRatio: _aspectRatio,
      allowedExtensions: _allowedExtensions,
      maxFileSizeInBytes:
          _maxFileSizeMb <= 0 ? null : _maxFileSizeMb * oneBytes,
      maxImageDimension: _maxImageDimension <= 0 ? null : _maxImageDimension,
      okButton: (data, fileName) {
        Navigator.of(context).pop();
        if (!mounted) return;
        setState(() {
          _pickedBytes = data;
          _pickedInfo =
              '$fileName · ${(data.lengthInBytes / 1024).toStringAsFixed(1)} KB';
        });
      },
      cancelButton: () {
        Navigator.of(context).pop();
      },
      errors: (message) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
    );
  }

  Future<void> _captureScreenshot() async {
    try {
      final data = await cTakePicture(_captureKey);
      if (!mounted) return;
      setState(() {
        _screenshot = data;
        _screenshotInfo =
            'Captured ${(data.lengthInBytes / 1024).toStringAsFixed(1)} KB PNG';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _screenshotInfo = 'Error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = context.cWidth;
    final contentWidth = screenWidth < 720 ? screenWidth : 720.0;
    final discard = screenWidth - contentWidth + 64;
    final columns = cGetResCrossCountGrid(
      context: context,
      width: 110,
      discardSize: discard,
    );
    final gridRatio = cGetResGridRatio(
      context: context,
      height: 90,
      width: 110,
      discardSize: discard,
    );
    final fixedRatio = cGetGridRatio(
      context: context,
      crossAxisCount: columns,
      height: 90,
      width: 110,
      discardSize: discard,
    );
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('flutter_custom_utils'),
        actions: [
          IconButton(
            tooltip: widget.isDark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _HeaderCard(
                width: screenWidth,
                height: context.cHeight,
                isTablet: context.cIsTablet,
                isLandscape: context.cIsLand,
                isDarkMode: context.cIsDarkMode,
              ),

              // ── Strings ────────────────────────────────────────────────
              _SectionCard(
                title: 'Strings',
                icon: Icons.text_fields,
                children: [
                  _InfoRow('cToCapitalized', 'hello world'.cToCapitalized),
                  _InfoRow('cToTitleCase', 'hello world'.cToTitleCase),
                  _InfoRow('cIsLowerCase', 'abc'.cIsLowerCase.toString()),
                  _InfoRow('cIsAllCap', 'ABC'.cIsAllCap.toString()),
                  _InfoRow('cReverse', 'Flutter'.cReverse),
                  _InfoRow('cIsNull(null)',
                      StringCasingExtension.cIsNull(null).toString()),
                  _InfoRow('cIsDigit', '12345'.cIsDigit.toString()),
                  _InfoRow('cIsNumeric', '1e3'.cIsNumeric.toString()),
                  _InfoRow('cIsEmail', 'dev@example.com'.cIsEmail.toString()),
                  _InfoRow(
                      'cIsAlphabetOnly', 'abc123'.cIsAlphabetOnly.toString()),
                  _InfoRow('cIsPhoneIND', '9876543210'.cIsPhoneIND.toString()),
                  _InfoRow('cToBoolean', 'TRUE'.cToBoolean.toString()),
                  _InfoRow('cIsURL', 'https://repad.dev'.cIsURL.toString()),
                  _InfoRow('cIsPhoneNumber',
                      '+91 9876543210'.cIsPhoneNumber.toString()),
                  _InfoRow('cToCurrencyIND', '1234.5'.cToCurrencyIND),
                  _InfoRow(
                    'cToCurrency(symbol: \$)',
                    '1234.5'.cToCurrency(symbol: '\$ '),
                  ),
                  _InfoRow(
                    'cToCurrency(decimalDigits: 0)',
                    '1234.5'.cToCurrency(decimalDigits: 0),
                  ),
                  _InfoRow(
                    'cFormUrlEncode',
                    cFormUrlEncode({'q': 'flutter utils', 'page': '1'}),
                  ),
                  _InfoRow(
                    'cBuildString',
                    cBuildString((sb) {
                      sb.write('built ');
                      sb.write('string');
                    }),
                  ),
                ],
              ),

              // ── Colors ─────────────────────────────────────────────────
              _SectionCard(
                title: 'Colors',
                icon: Icons.palette_outlined,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _Swatch(color: '#42A5F5'.cToColor()),
                      _Swatch(color: '#abc'.cToColor()),
                      _Swatch(color: '#FF9800'.cToColor()),
                      _Swatch(color: '#FF42A5F5'.cToColor()),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow('cToHex()', '#42A5F5'.cToColor().cToHex()),
                  _InfoRow(
                    'cToHex(withAlpha: true)',
                    '#42A5F5'.cToColor().cToHex(withAlpha: true),
                  ),
                  _InfoRow(
                    'cToHex(leadingHashSign: false)',
                    '#42A5F5'.cToColor().cToHex(leadingHashSign: false),
                  ),
                ],
              ),

              // ── Context & responsive ───────────────────────────────────
              _SectionCard(
                title: 'Context & responsive',
                icon: Icons.screen_rotation_outlined,
                children: [
                  _InfoRow('cSize', context.cSize.toString()),
                  _InfoRow('cWidth × cHeight',
                      '${context.cWidth.toStringAsFixed(0)} × ${context.cHeight.toStringAsFixed(0)}'),
                  _InfoRow('cOrient', context.cOrient.toString()),
                  _InfoRow('cIsLand / cIsPort',
                      '${context.cIsLand} / ${context.cIsPort}'),
                  _InfoRow('cIsTablet', context.cIsTablet.toString()),
                  _InfoRow('cIsDarkMode', context.cIsDarkMode.toString()),
                  _InfoRow('cDevicePixelRatio',
                      context.cDevicePixelRatio.toString()),
                  _InfoRow(
                      'cIconColor', context.cIconColor?.cToHex() ?? 'null'),
                ],
              ),

              // ── Units & discounts ──────────────────────────────────────
              _SectionCard(
                title: 'Units & discounts',
                icon: Icons.straighten,
                children: [
                  _InfoRow('1500.0.cToDistance', 1500.0.cToDistance),
                  _InfoRow('1250.0.cToWeight', 1250.0.cToWeight),
                  _InfoRow(
                    'cGetOffer(45, 60)',
                    cGetOffer(offerPrice: 45, ordinalPrice: 60),
                  ),
                  _InfoRow(
                    'cGetOffer(…, round: true)',
                    cGetOffer(offerPrice: 45, ordinalPrice: 60, round: true),
                  ),
                  _InfoRow(
                    'cGetOffer(…, prefix/suffix)',
                    cGetOffer(
                      offerPrice: 45,
                      ordinalPrice: 60,
                      round: true,
                      prefix: 'Save ',
                      suffix: ' off',
                    ),
                  ),
                ],
              ),

              // ── Durations ──────────────────────────────────────────────
              _SectionCard(
                title: 'Durations',
                icon: Icons.timer_outlined,
                children: [
                  _InfoRow('2.cHours', 2.cHours.toString()),
                  _InfoRow('90.cMinutes', 90.cMinutes.toString()),
                  _InfoRow('500.cMilliseconds', 500.cMilliseconds.toString()),
                  _InfoRow('3.cDays', 3.cDays.toString()),
                  _InfoRow('Status', _delayStatus),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _runDelay,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Run 1.cSeconds.cDelay()'),
                  ),
                ],
              ),

              // ── Dates & times ──────────────────────────────────────────
              _SectionCard(
                title: 'Dates & times',
                icon: Icons.event_outlined,
                children: [
                  _InfoRow(
                    'DateTime.now().cGetFormattedDate()',
                    now.cGetFormattedDate(),
                  ),
                  _InfoRow(
                    "cGetFormattedDate(format: 'MMMM d, y')",
                    '2023-09-13'.cGetFormattedDate(format: 'MMMM d, y'),
                  ),
                  _InfoRow(
                    'String.cGetDateFromString()',
                    '2023-09-13 14:30:00'.cGetDateFromString().toString(),
                  ),
                  _InfoRow(
                    '3 days ago.cDateToAging()',
                    now.subtract(const Duration(days: 3)).cDateToAging(),
                  ),
                  _InfoRow(
                    "String '2023-08-01'.cDateToAging()",
                    '2023-08-01'.cDateToAging(),
                  ),
                  _InfoRow(
                    'TimeOfDay.cTimeOfDayToString()',
                    const TimeOfDay(hour: 14, minute: 30).cTimeOfDayToString(),
                  ),
                  _InfoRow(
                    'null.cTimeOfDayToString()',
                    null.cTimeOfDayToString(),
                  ),
                  _InfoRow(
                    "'2:30 PM'.cToTimeOfDay()",
                    '2:30 PM'.cToTimeOfDay().cTimeOfDayToString(),
                  ),
                  _InfoRow(
                    'cApplied(TimeOfDay(15, 30))',
                    now
                        .cApplied(const TimeOfDay(hour: 15, minute: 30))
                        .cGetFormattedDate(format: 'dd/MM/yyyy HH:mm'),
                  ),
                ],
              ),

              // ── Lists & IDs ────────────────────────────────────────────
              _SectionCard(
                title: 'Lists & IDs',
                icon: Icons.tag,
                children: [
                  _InfoRow('cFirst', ['Flutter', 'Dart'].cFirst ?? 'null'),
                  _InfoRow(
                    'cFirstWhere(isEven)',
                    [1, 2, 3, 4].cFirstWhere((v) => v.isEven)?.toString() ??
                        'null',
                  ),
                  _InfoRow(
                    'cRandomSelect',
                    ['Dart', 'Flutter', 'Utils'].cRandomSelect.toString(),
                  ),
                  _InfoRow('getUniqueID(8)', _uniqueId),
                  _InfoRow('getSnowflakeID()', _snowflakeSync),
                  _InfoRow('getSnowflakeIDAsync()', _snowflake),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: _generateSnowflake,
                        icon: const Icon(Icons.add),
                        label: const Text('Async snowflake'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _generateSnowflakeSync,
                        icon: const Icon(Icons.bolt),
                        label: const Text('Sync snowflake'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _generateUniqueId,
                        icon: const Icon(Icons.fingerprint),
                        label: const Text('Unique ID'),
                      ),
                    ],
                  ),
                ],
              ),

              // ── Widget helpers: padding / margin / clip ────────────────
              _SectionCard(
                title: 'Padding, margin & clip',
                icon: Icons.crop_free,
                children: [
                  const Text('cPadAll(8)'),
                  const SizedBox(height: 4),
                  Container(
                    color: Colors.indigo,
                    child: const Text('padded',
                            style: TextStyle(color: Colors.white))
                        .cPadAll(8),
                  ),
                  const SizedBox(height: 8),
                  const Text('cPadSymmetric(h: 16, v: 8)'),
                  Container(
                    color: Colors.indigo,
                    child:
                        const Text('sym', style: TextStyle(color: Colors.white))
                            .cPadSymmetric(h: 16, v: 8),
                  ),
                  const SizedBox(height: 8),
                  const Text('cPadOnly(t: 12, l: 24)'),
                  Container(
                    color: Colors.indigo,
                    child: const Text('only',
                            style: TextStyle(color: Colors.white))
                        .cPadOnly(t: 12, l: 24),
                  ),
                  const SizedBox(height: 8),
                  const Text('cMargAll(8) around a box'),
                  Container(
                    color: Colors.teal,
                    child: const Text('margin',
                            style: TextStyle(color: Colors.white))
                        .cMargAll(8),
                  ),
                  const SizedBox(height: 8),
                  const Text('cClipAll / Horizontal / Vertical / Only'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(width: 60, height: 60, color: Colors.indigo)
                          .cClipAll(12),
                      Container(width: 60, height: 60, color: Colors.teal)
                          .cClipHorizontal(l: 30, r: 0),
                      Container(width: 60, height: 60, color: Colors.deepOrange)
                          .cClipVertical(t: 30, b: 0),
                      Container(width: 60, height: 60, color: Colors.pink)
                          .cClipOnly(tl: 30, br: 30),
                    ],
                  ),
                ],
              ),

              // ── Widget helpers: visibility / opacity / absorb / shadow ─
              _SectionCard(
                title: 'Visibility, opacity, absorb & shadow',
                icon: Icons.visibility_outlined,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('cVisible(_showHidden)'),
                    value: _showHidden,
                    onChanged: (v) => setState(() => _showHidden = v),
                  ),
                  const Text(
                    'This text is hidden by cVisible when the switch is off.',
                  ).cVisible(_showHidden),
                  const SizedBox(height: 8),
                  const Text('cOpacity(0.6)').cOpacity(0.6),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('cAbsorb(_absorb)'),
                    value: _absorb,
                    onChanged: (v) => setState(() => _absorb = v),
                  ),
                  const Text(
                          'Absorbing pointer events blocks the button below.')
                      .cAbsorb(_absorb),
                  FilledButton(
                    onPressed: () => setState(() => _tapCount++),
                    child: const Text('Tap while absorbing'),
                  ),
                  const SizedBox(height: 8),
                  const Text('cShadow variants'),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      Container(width: 80, height: 60, color: Colors.indigo)
                          .cShadow(elevation: 4),
                      Container(width: 80, height: 60, color: Colors.teal)
                          .cShadow(
                        elevation: 8,
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.teal,
                      ),
                      Container(width: 80, height: 60, color: Colors.deepOrange)
                          .cShadow(shape: BoxShape.circle, elevation: 6),
                    ],
                  ),
                ],
              ),

              // ── Widget helpers: position / align / size / aspect ───────
              _SectionCard(
                title: 'Position, align, size & aspect ratio',
                icon: Icons.open_with_outlined,
                children: [
                  const Text('cToCenter'),
                  SizedBox(
                    height: 40,
                    child: const Text('centered').cToCenter,
                  ),
                  const SizedBox(height: 8),
                  const Text('cAlignment(centerRight)'),
                  SizedBox(
                    height: 40,
                    child:
                        const Text('right').cAlignment(Alignment.centerRight),
                  ),
                  const SizedBox(height: 8),
                  const Text('cPosition inside a Stack'),
                  SizedBox(
                    height: 80,
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          color: Colors.indigo,
                        ),
                        Container(
                          color: Colors.amber,
                          child: const Text('top-left').cPosition(t: 8, l: 8),
                        ),
                        Container(
                          color: Colors.teal,
                          child:
                              const Text('bottom-right').cPosition(b: 8, r: 8),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('cSizedBox(h: 40, w: 120) + cAspectRatio(2)'),
                  Container(
                    color: Colors.indigo,
                    child: const Text('sized box')
                        .cSizedBox(40, 120)
                        .cAlignment(Alignment.center),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    color: Colors.teal,
                    child: const Text('aspect 2:1')
                        .cAspectRatio(2)
                        .cAlignment(Alignment.center),
                  ),
                ],
              ),

              // ── Widget helpers: expanded / banner / sliver ─────────────
              _SectionCard(
                title: 'Expanded, banner & sliver',
                icon: Icons.dashboard_customize_outlined,
                children: [
                  const Text('cExpanded inside a Row'),
                  Row(
                    children: [
                      const Text('left ').cExpanded(1),
                      Container(
                        color: Colors.indigo,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: const Text('right',
                            style: TextStyle(color: Colors.white)),
                      ).cExpanded(2),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('cBanner'),
                  Container(
                    height: 60,
                    color: Colors.indigo,
                    child: const Text('banner demo')
                        .cAlignment(Alignment.center)
                        .cBanner(
                          disable: false,
                          location: BannerLocation.topStart,
                          message: 'BANNER',
                          color: Colors.amber,
                          radius: 8,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text('cToSliver (inside a scroll view)'),
                  SizedBox(
                    height: 120,
                    child: CustomScrollView(
                      shrinkWrap: true,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Container(
                            height: 30,
                            color: Colors.teal,
                            child: const Text('sliver item'),
                          ),
                        ),
                        const Text('regular widget via cToSliver').cToSliver,
                      ],
                    ),
                  ),
                ],
              ),

              // ── Hero animation ─────────────────────────────────────────
              _SectionCard(
                title: 'Hero animation',
                icon: Icons.animation,
                children: [
                  const Text('Tap the tile to open a page with a shared Hero.'),
                  const SizedBox(height: 8),
                  CClick(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HeroDetailPage(),
                      ),
                    ),
                    child: Container(
                      height: 90,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.indigo, Colors.lightBlue],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'cHero → tap to navigate',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ).cHero('demo-hero'),
                  ),
                ],
              ),

              // ── Responsive grid ────────────────────────────────────────
              _SectionCard(
                title: 'Responsive grid',
                icon: Icons.grid_view,
                children: [
                  _InfoRow(
                    'cGetResCrossCountGrid(width: 110)',
                    columns.toString(),
                  ),
                  _InfoRow(
                    'cGetResGridRatio(height: 90, width: 110)',
                    gridRatio.toStringAsFixed(2),
                  ),
                  _InfoRow(
                    'cGetGridRatio(crossAxisCount: $columns)',
                    fixedRatio.toStringAsFixed(2),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 8,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      childAspectRatio: gridRatio,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(
                            63,
                            81,
                            181,
                            0.15 + (index % 4) * 0.2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(child: Text('$index')),
                      );
                    },
                  ),
                ],
              ),

              // ── Interaction (CClick + global alert) ────────────────────
              _SectionCard(
                title: 'Interaction',
                icon: Icons.touch_app_outlined,
                children: [
                  CClick(
                    onTap: () => setState(() => _tapCount++),
                    onDoubleTap: () => setState(() => _doubleTapCount++),
                    onLongPress: () => setState(() => _longPressCount++),
                    onHover: (hovering) => setState(() => _hovering = hovering),
                    cursor: SystemMouseCursors.grab,
                    child: Container(
                      height: 110,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Taps: $_tapCount\n'
                          'Double taps: $_doubleTapCount\n'
                          'Long presses: $_longPressCount\n'
                          'Hovering: ${_hovering ? 'yes' : 'no'}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      cShowAlwaysOnTopAlert(
                        context: context,
                        title: 'Always-on-top alert',
                        message: 'This overlay is provided by '
                            'cShowAlwaysOnTopAlert().',
                        okText: 'Got it',
                        width: 360,
                        ok: () {
                          cCloseAlwaysOnTopAlert();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('OK pressed')),
                          );
                        },
                        cancelText: 'Close',
                        cancel: cCloseAlwaysOnTopAlert,
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Show top alert'),
                  ),
                ],
              ),

              // ── Image pick & crop (all customizations) ─────────────────
              _SectionCard(
                title: 'Image pick & crop',
                icon: Icons.image_outlined,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('cropDisable'),
                    subtitle: const Text('Skip cropping, use the raw image'),
                    value: _cropDisable,
                    onChanged: (v) => setState(() => _cropDisable = v),
                  ),
                  Text('aspectRatio: ${_aspectRatio.toStringAsFixed(2)}'),
                  Slider(
                    value: _aspectRatio,
                    min: 0.5,
                    max: 3,
                    divisions: 25,
                    label: _aspectRatio.toStringAsFixed(2),
                    onChanged: (v) => setState(() => _aspectRatio = v),
                  ),
                  TextFormField(
                    initialValue: _extensions,
                    decoration: const InputDecoration(
                      labelText: 'allowedExtensions (comma separated)',
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _extensions = v),
                  ),
                  const SizedBox(height: 8),
                  Text('maxFileSizeInBytes: '
                      '${_maxFileSizeMb <= 0 ? 'none' : '$_maxFileSizeMb MB'}'),
                  Slider(
                    value: _maxFileSizeMb.toDouble(),
                    min: 0,
                    max: 20,
                    divisions: 20,
                    label: '$_maxFileSizeMb MB',
                    onChanged: (v) =>
                        setState(() => _maxFileSizeMb = v.round()),
                  ),
                  Text('maxImageDimension: '
                      '${_maxImageDimension <= 0 ? 'full resolution' : _maxImageDimension}'),
                  Slider(
                    value: _maxImageDimension.toDouble(),
                    min: 0,
                    max: 8192,
                    divisions: 32,
                    label: _maxImageDimension.toString(),
                    onChanged: (v) =>
                        setState(() => _maxImageDimension = v.round()),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Pick image'),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow('Last picked', _pickedInfo),
                  const SizedBox(height: 8),
                  if (_pickedBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _pickedBytes!,
                        height: 220,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),

              // ── Screenshot (cTakePicture) ──────────────────────────────
              _SectionCard(
                title: 'Screenshot (cTakePicture)',
                icon: Icons.camera_alt_outlined,
                children: [
                  RepaintBoundary(
                    key: _captureKey,
                    child: Container(
                      height: 90,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.pink, Colors.deepOrange],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'Capture me',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _captureScreenshot,
                    icon: const Icon(Icons.photo),
                    label: const Text('Capture widget'),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow('Result', _screenshotInfo),
                  if (_screenshot != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _screenshot!,
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ],
              ),

              // ── Misc utilities ─────────────────────────────────────────
              _SectionCard(
                title: 'Misc utilities',
                icon: Icons.auto_awesome,
                children: [
                  _InfoRow(
                    'getPlaceHolderImage()',
                    getPlaceHolderImage(w: 120, h: 60),
                  ),
                  const SizedBox(height: 8),
                  Image.network(getPlaceHolderImage(w: 120, h: 60)),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => cLog('Hello from example', n: 'example'),
                    icon: const Icon(Icons.terminal),
                    label: const Text('Run cLog'),
                  ),
                  const SizedBox(height: 8),
                  const _InfoRow(
                    'cSetPathUrl() / cSetHashUrl()',
                    'Call once in main() before runApp() on web.',
                  ),
                ],
              ),

              // ── Platform & device ──────────────────────────────────────
              _SectionCard(
                title: 'Platform & device',
                icon: Icons.devices_other,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PlatformChip(label: 'Web', active: cIsWeb),
                      _PlatformChip(label: 'Android', active: cIsAndroid),
                      _PlatformChip(label: 'iOS', active: cIsIOS),
                      _PlatformChip(label: 'Windows', active: cIsWindows),
                      _PlatformChip(label: 'macOS', active: cIsMacOS),
                      _PlatformChip(label: 'Linux', active: cIsLinux),
                      _PlatformChip(label: 'Fuchsia', active: cIsFuchsia),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow('cGetDeviceId()', _deviceId),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _fetchDeviceId,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Fetch device ID'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Second route used to demonstrate the [Hero] animation via `cHero`.
class HeroDetailPage extends StatelessWidget {
  const HeroDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hero detail'),
        bottom: Container(
          height: 6,
          color: Theme.of(context).colorScheme.primary,
        ).cPreferSize(6),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.indigo, Colors.lightBlue],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  'cHero',
                  style: TextStyle(color: Colors.white, fontSize: 28),
                ),
              ),
            ).cHero('demo-hero'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.width,
    required this.height,
    required this.isTablet,
    required this.isLandscape,
    required this.isDarkMode,
  });

  final double width;
  final double height;
  final bool isTablet;
  final bool isLandscape;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'flutter_custom_utils',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              'A live showcase of the package utilities. Resize the window or '
              'rotate the device to watch the responsive helpers react.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(
                    '${width.toStringAsFixed(0)} × '
                    '${height.toStringAsFixed(0)}',
                  ),
                ),
                Chip(label: Text(isTablet ? 'Tablet' : 'Phone')),
                Chip(label: Text(isLandscape ? 'Landscape' : 'Portrait')),
                Chip(label: Text(isDarkMode ? 'Dark mode' : 'Light mode')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return Container(
      width: 128,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            color.cToHex(),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            color.cToHex(withAlpha: true),
            style: TextStyle(color: textColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _PlatformChip extends StatelessWidget {
  const _PlatformChip({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(
        active ? Icons.check_circle : Icons.remove_circle_outline,
        size: 18,
        color: active ? scheme.primary : scheme.outline,
      ),
      label: Text(label),
      backgroundColor: active ? scheme.primaryContainer : null,
    );
  }
}
