import 'dart:typed_data';
import 'package:crop_image/crop_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

const oneBytes = 1048576;

/// Opens a file picker dialog allowing the user to select an image file,
/// optionally crop it, and then perform actions based on user interaction.
///
/// - `context`: The `BuildContext` used to display the dialog.
/// - `cropDisable`: Disables cropping when `true`. Defaults to `false`.
/// - `title`: Optional dialog title.
/// - `aspectRatio`: Aspect ratio for cropping. Defaults to `1.7`.
/// - `allowedExtensions`: Allowed image extensions. Defaults to PNG/JPG/JPEG/WEBP.
/// - `maxFileSizeInBytes`: Optional maximum file size.
/// - `maxImageDimension`: Caps the longest side of the decoded preview image so
///   large photos do not exhaust memory. Defaults to 4096; set to `null` to
///   decode at full resolution.
/// - `okButton`: Called with the image bytes and file name when confirmed.
/// - `cancelButton`: Called when the user cancels.
/// - `errors`: Called with a human-readable error message.
/// - `picker`: Overrides the underlying file picker, primarily for testing.
///
/// The callbacks are responsible for dismissing the dialog, for example with
/// `Navigator.of(context).pop()`. The returned [Future] completes when the
/// dialog is dismissed.
Future<void> cPickAndCropImage(
  BuildContext context, {
  bool cropDisable = false,
  Widget? title,
  double aspectRatio = 1.7,
  List<String> allowedExtensions = const ['png', 'jpg', 'jpeg', 'webp'],
  int? maxFileSizeInBytes,
  int? maxImageDimension = 4096,
  required void Function(Uint8List data, String fileName) okButton,
  required void Function() cancelButton,
  void Function(String message)? errors,
  Future<FilePickerResult?> Function()? picker,
}) async {
  const processingMessage =
      'Upon processing the image, please remain patient until the completion of the task.';

  final selectedFile = await (picker ??
      () => FilePicker.pickFiles(
            withData: true,
            type: FileType.custom,
            allowedExtensions: allowedExtensions,
          ))();
  if (selectedFile == null || selectedFile.files.isEmpty) {
    return;
  }

  final picked = selectedFile.files.first;
  final bytes = picked.bytes;
  if (bytes == null) {
    errors?.call('Could not read the selected image.');
    return;
  }
  if (maxFileSizeInBytes != null && picked.size > maxFileSizeInBytes) {
    errors?.call(
      'The file is too big required size is ${maxFileSizeInBytes / oneBytes} MB and provided ${picked.size / oneBytes} MB',
    );
    return;
  }

  if (!context.mounted) {
    return;
  }

  final scrollController = ScrollController();
  final cropController =
      cropDisable ? null : CropController(aspectRatio: aspectRatio);
  var processing = false;

  try {
    await showAdaptiveDialog<void>(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> close(void Function() action) async {
              if (processing) {
                errors?.call(processingMessage);
                return;
              }
              action();
            }

            Future<void> submit() async {
              if (processing) {
                errors?.call(processingMessage);
                return;
              }

              if (cropDisable) {
                okButton(bytes, picked.name);
                return;
              }

              final controller = cropController;
              if (controller == null) {
                errors?.call('Image cropper is not available.');
                return;
              }

              setDialogState(() {
                processing = true;
              });
              ui.Image? bitmap;
              try {
                bitmap = await controller.croppedBitmap();
                final data =
                    await bitmap.toByteData(format: ui.ImageByteFormat.png);
                if (data == null) {
                  errors?.call('Could not encode the cropped image.');
                  return;
                }
                if (!dialogContext.mounted) {
                  return;
                }
                okButton(data.buffer.asUint8List(), picked.name);
              } catch (error) {
                errors?.call('Could not crop the image: $error');
              } finally {
                bitmap?.dispose();
                if (dialogContext.mounted) {
                  setDialogState(() {
                    processing = false;
                  });
                } else {
                  processing = false;
                }
              }
            }

            final ImageProvider<Object> imageProvider = MemoryImage(bytes);
            final ImageProvider<Object> boundedProvider =
                (maxImageDimension == null)
                    ? imageProvider
                    : ResizeImage(
                        imageProvider,
                        width: maxImageDimension,
                        height: maxImageDimension,
                        policy: ResizeImagePolicy.fit,
                      );
            final image = Image(
              image: boundedProvider,
              fit: BoxFit.contain,
              gaplessPlayback: true,
            );

            return AlertDialog.adaptive(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              title: title,
              content: Scrollbar(
                controller: scrollController,
                thumbVisibility: true,
                trackVisibility: true,
                thickness: 10,
                radius: Radius.zero,
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: cropDisable
                      ? image
                      : Center(
                          child: SizedBox(
                            width: MediaQuery.sizeOf(dialogContext).width * 0.6,
                            child: CropImage(
                              controller: cropController!,
                              image: image,
                              gridColor: Colors.black,
                              gridCornerSize: 50,
                              gridThinWidth: 1,
                              gridThickWidth: 4,
                              scrimColor:
                                  const Color.fromRGBO(158, 158, 158, 0.7),
                              alwaysShowThirdLines: true,
                            ),
                          ),
                        ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: processing
                      ? null
                      : () {
                          close(cancelButton);
                        },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: processing
                      ? null
                      : () {
                          submit();
                        },
                  child: processing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
    scrollController.dispose();
    // CropController currently has no public dispose; drop the reference.
  }
}
