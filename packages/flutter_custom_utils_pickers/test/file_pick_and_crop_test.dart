import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_utils_pickers/flutter_custom_utils_pickers.dart';
import 'package:flutter_test/flutter_test.dart';

// A valid 1x1 transparent PNG.
final Uint8List _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
  'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

FilePickerResult _result({
  Uint8List? bytes,
  String name = 'photo.png',
  int? size,
}) {
  final data = bytes ?? _tinyPng;
  return FilePickerResult([
    PlatformFile(name: name, size: size ?? data.length, bytes: data),
  ]);
}

Future<void> _launch(
  WidgetTester tester,
  Future<void> Function(BuildContext context) launch,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => launch(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('cPickAndCropImage', () {
    testWidgets('does nothing when the picker is dismissed', (tester) async {
      var errors = 0;
      var ok = 0;
      var cancelled = 0;
      var completed = false;

      await _launch(tester, (context) async {
        await cPickAndCropImage(
          context,
          cropDisable: true,
          picker: () async => null,
          okButton: (_, __) => ok++,
          cancelButton: () => cancelled++,
          errors: (_) => errors++,
        );
        completed = true;
      });

      expect(completed, isTrue);
      expect(errors, 0);
      expect(ok, 0);
      expect(cancelled, 0);
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('reports an error when the file has no bytes', (tester) async {
      final messages = <String>[];

      await _launch(tester, (context) {
        return cPickAndCropImage(
          context,
          picker: () async => FilePickerResult([
            PlatformFile(name: 'photo.png', size: 10),
          ]),
          okButton: (_, __) {},
          cancelButton: () {},
          errors: messages.add,
        );
      });

      expect(messages, ['Could not read the selected image.']);
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('reports an error when the file is too large', (tester) async {
      final messages = <String>[];

      await _launch(tester, (context) {
        return cPickAndCropImage(
          context,
          maxFileSizeInBytes: 4,
          picker: () async => _result(size: 8),
          okButton: (_, __) {},
          cancelButton: () {},
          errors: messages.add,
        );
      });

      expect(messages, hasLength(1));
      expect(messages.single, contains('The file is too big'));
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('calls cancelButton and completes when cancelled',
        (tester) async {
      var cancelled = 0;
      var completed = false;

      await _launch(tester, (context) async {
        await cPickAndCropImage(
          context,
          cropDisable: true,
          picker: () async => _result(),
          okButton: (_, __) {},
          cancelButton: () {
            cancelled++;
            Navigator.of(context).pop();
          },
        );
        completed = true;
      });

      expect(find.text('Submit'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(cancelled, 1);
      expect(completed, isTrue);
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('returns the picked bytes when cropping is disabled',
        (tester) async {
      Uint8List? received;
      String? receivedName;
      var completed = false;

      await _launch(tester, (context) async {
        await cPickAndCropImage(
          context,
          cropDisable: true,
          picker: () async => _result(name: 'avatar.png'),
          okButton: (data, name) {
            received = data;
            receivedName = name;
            Navigator.of(context).pop();
          },
          cancelButton: () {},
        );
        completed = true;
      });

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(completed, isTrue);
      expect(receivedName, 'avatar.png');
      expect(received, isNotNull);
      expect(received, equals(_tinyPng));
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('renders the cropper when cropping is enabled', (tester) async {
      await _launch(tester, (context) {
        return cPickAndCropImage(
          context,
          picker: () async => _result(),
          okButton: (_, __) {},
          cancelButton: () {},
        );
      });

      expect(find.text('Submit'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });

    testWidgets('crops the image and returns PNG bytes', (tester) async {
      Uint8List? received;
      String? receivedName;

      await _launch(tester, (context) {
        return cPickAndCropImage(
          context,
          picker: () async => _result(name: 'cropped.png'),
          okButton: (data, name) {
            received = data;
            receivedName = name;
            Navigator.of(context).pop();
          },
          cancelButton: () {},
        );
      });

      // Let the image decode on the real engine before submitting.
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();

      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pumpAndSettle();

      expect(receivedName, 'cropped.png');
      expect(received, isNotNull);
      expect(received!.length, greaterThan(8));
      // PNG signature.
      expect(
        received!.sublist(0, 8),
        [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
      );
      expect(find.text('Submit'), findsNothing);
    });
  });
}
