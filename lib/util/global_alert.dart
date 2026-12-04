import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/util/context_utils.dart';
import 'package:flutter_custom_utils/util/widget_utils.dart';

_AlwaysOnTopAlert? _activeAlert;

/// Shows a modal, always-on-top alert over the current [Overlay].
///
/// Only one alert is shown at a time; showing a new one closes the previous.
/// Use [cCloseAlwaysOnTopAlert] to dismiss it. The alert is themed from the
/// ambient [Theme], so it adapts to light and dark mode.
void cShowAlwaysOnTopAlert({
  required BuildContext context,
  required String message,
  String? title,
  VoidCallback? ok,
  String? okText,
  VoidCallback? cancel,
  String? cancelText,
  double width = 400,
}) {
  // If an alert is already being shown, remove it first.
  cCloseAlwaysOnTopAlert();

  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (context) => TopAlert(
      message: message,
      title: title,
      ok: ok,
      okText: okText,
      cancelText: cancelText,
      cancel: cancel,
      width: width,
    ),
  );

  final handle = _AlwaysOnTopAlert(overlay: overlay, entry: entry);
  _activeAlert = handle;
  overlay.insert(entry);
}

/// Closes the currently shown always-on-top alert, if any.
void cCloseAlwaysOnTopAlert() {
  _activeAlert?.close();
  _activeAlert = null;
}

/// Owns an [OverlayEntry] and removes it exactly once, guarding against the
/// overlay already being disposed.
class _AlwaysOnTopAlert {
  _AlwaysOnTopAlert({required this.overlay, required this.entry});

  final OverlayState overlay;
  final OverlayEntry entry;
  bool _closed = false;

  void close() {
    if (_closed) {
      return;
    }
    _closed = true;
    if (overlay.mounted) {
      entry.remove();
    } else {
      entry.dispose();
    }
  }
}

class TopAlert extends StatefulWidget {
  final String? title;
  final String message;
  final VoidCallback? ok;
  final String? okText;
  final VoidCallback? cancel;
  final String? cancelText;
  final double width;
  const TopAlert({
    super.key,
    this.title,
    required this.message,
    required this.width,
    this.cancel,
    this.ok,
    this.okText,
    this.cancelText,
  });

  @override
  State<TopAlert> createState() => _TopAlertState();
}

class _TopAlertState extends State<TopAlert> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: context.cIsTablet ? widget.width : context.cWidth - 50,
            maxHeight: context.cHeight - 50,
          ),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.title != null)
                Text(
                  widget.title ?? '',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              Text(
                widget.message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ).cPadOnly(t: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.cancel != null)
                    OutlinedButton(
                      onPressed: widget.cancel,
                      child: Text(widget.cancelText ?? 'Cancel'),
                    ).cPadOnly(r: 5),
                  if (widget.ok != null)
                    OutlinedButton(
                      onPressed: widget.ok,
                      child: Text(widget.okText ?? 'OK'),
                    ).cPadOnly(r: 5),
                ],
              ).cAlignment(Alignment.bottomRight).cPadOnly(t: 10),
            ],
          ),
        ),
      ),
    );
  }
}
