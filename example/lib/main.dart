import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_custom_utils_device_info/flutter_custom_utils_device_info.dart';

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
  bool _hovering = false;
  bool _showHidden = true;
  String _delayStatus = 'Not started';
  String _snowflake = 'Tap “Generate” to create one';
  String _deviceId = 'Tap “Fetch” to load';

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
              _SectionCard(
                title: 'Strings',
                icon: Icons.text_fields,
                children: [
                  _InfoRow('cToCapitalized', 'hello world'.cToCapitalized),
                  _InfoRow('cToTitleCase', 'hello world'.cToTitleCase),
                  _InfoRow('cReverse', 'Flutter'.cReverse),
                  _InfoRow(
                    'cIsEmail',
                    'dev@example.com'.cIsEmail.toString(),
                  ),
                  _InfoRow('cIsPhoneIND', '9876543210'.cIsPhoneIND.toString()),
                  _InfoRow(
                    'cFormUrlEncode',
                    cFormUrlEncode({'q': 'flutter utils', 'page': '1'}),
                  ),
                ],
              ),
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
              _SectionCard(
                title: 'Units & discounts',
                icon: Icons.straighten,
                children: [
                  _InfoRow('1500.0.cToDistance', 1500.0.cToDistance),
                  _InfoRow('1250.0.cToWeight', 1250.0.cToWeight),
                  _InfoRow(
                    'cGetOffer(offerPrice: 45, ordinalPrice: 60)',
                    cGetOffer(offerPrice: 45, ordinalPrice: 60),
                  ),
                  _InfoRow(
                    'cGetOffer(…, round: true)',
                    cGetOffer(
                      offerPrice: 45,
                      ordinalPrice: 60,
                      round: true,
                    ),
                  ),
                ],
              ),
              _SectionCard(
                title: 'Durations',
                icon: Icons.timer_outlined,
                children: [
                  _InfoRow('2.cHours', 2.cHours.toString()),
                  _InfoRow('90.cMinutes', 90.cMinutes.toString()),
                  _InfoRow('Status', _delayStatus),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _runDelay,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Run 1.cSeconds.cDelay()'),
                  ),
                ],
              ),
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
                    '3 days ago.cDateToAging()',
                    now.subtract(const Duration(days: 3)).cDateToAging(),
                  ),
                  _InfoRow(
                    'TimeOfDay.cTimeOfDayToString()',
                    const TimeOfDay(hour: 14, minute: 30).cTimeOfDayToString(),
                  ),
                  _InfoRow(
                    "'2:30 PM'.cToTimeOfDay()",
                    '2:30 PM'.cToTimeOfDay().cTimeOfDayToString(),
                  ),
                  _InfoRow(
                    'cApplied(TimeOfDay(hour: 15, minute: 30))',
                    now
                        .cApplied(const TimeOfDay(hour: 15, minute: 30))
                        .cGetFormattedDate(format: 'dd/MM/yyyy HH:mm'),
                  ),
                ],
              ),
              _SectionCard(
                title: 'Lists & IDs',
                icon: Icons.tag,
                children: [
                  _InfoRow('cFirst', ['Flutter', 'Dart'].cFirst ?? 'null'),
                  _InfoRow(
                    'cFirstWhere((value) => value.isEven)',
                    [1, 2, 3, 4]
                            .cFirstWhere((value) => value.isEven)
                            ?.toString() ??
                        'null',
                  ),
                  _InfoRow(
                    'cRandomSelect',
                    ['Dart', 'Flutter', 'Utils'].cRandomSelect.toString(),
                  ),
                  _InfoRow(
                    'ID(1).getUniqueID(8)',
                    ID(1).getUniqueID(8),
                  ),
                  _InfoRow('Snowflake ID', _snowflake),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _generateSnowflake,
                    icon: const Icon(Icons.add),
                    label: const Text('Generate snowflake ID'),
                  ),
                ],
              ),
              _SectionCard(
                title: 'Widget extensions',
                icon: Icons.widgets_outlined,
                children: [
                  Container(
                    height: 90,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.indigo, Colors.lightBlue],
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'cPadAll + cClipAll + cShadow',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ).cPadAll(16).cClipAll(12).cMargAll(8).cShadow(
                        elevation: 6,
                        color: Colors.indigo,
                        borderRadius: BorderRadius.circular(12),
                      ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('cVisible(_showHidden)'),
                    value: _showHidden,
                    onChanged: (value) => setState(() => _showHidden = value),
                  ),
                  const Text(
                    'This text is hidden by cVisible when the switch is off.',
                  ).cVisible(_showHidden),
                  const SizedBox(height: 8),
                  const Text(
                    'This text is always visible but uses cOpacity(0.6).',
                  ).cOpacity(0.6),
                ],
              ),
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
              _SectionCard(
                title: 'Interaction',
                icon: Icons.touch_app_outlined,
                children: [
                  CClick(
                    onTap: () => setState(() => _tapCount++),
                    onHover: (hovering) => setState(() => _hovering = hovering),
                    child: Container(
                      height: 90,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Taps: $_tapCount\n'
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
