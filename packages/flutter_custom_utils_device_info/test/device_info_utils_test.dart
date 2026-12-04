import 'package:flutter/services.dart';
import 'package:flutter_custom_utils_device_info/flutter_custom_utils_device_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('cGetDeviceId', () {
    test('returns a non-empty string or throws MissingPluginException',
        () async {
      try {
        final deviceId = await cGetDeviceId();
        expect(deviceId, isNotEmpty);
      } on MissingPluginException catch (_) {
        // Expected in test environment without platform implementation
      }
    });
  });
}
