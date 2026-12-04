import 'package:flutter/widgets.dart';
import 'package:flutter_custom_utils/util/context_utils.dart';
import 'package:flutter_custom_utils/util/utils.dart';

/// Returns the number of columns of at least [itemWidth] that fit in
/// [availableWidth]. Always returns at least one column.
int _crossCount(double availableWidth, int itemWidth) {
  final count = (availableWidth / itemWidth).floor();
  return count < 1 ? 1 : count;
}

/// Returns the width left after subtracting [discardSize] from the screen.
double _availableWidth(BuildContext context, double? discardSize) {
  final available = context.cWidth - (discardSize ?? 0.0);
  if (available <= 0) {
    throw ArgumentError.value(
      discardSize,
      'discardSize',
      'Must leave a positive width (screen width: ${context.cWidth}).',
    );
  }
  return available;
}

void _validatePositive(int value, String name) {
  if (value <= 0) {
    throw ArgumentError.value(value, name, 'Must be greater than zero.');
  }
}

/// Calculate the responsive `crossAxisCount` for a GridView based on item width.
///
/// This function calculates the number of columns whose width is at least
/// [width] and that fit in the available screen width ([BuildContext.cWidth]),
/// optionally excluding [discardSize] for horizontal padding or other chrome.
///
/// The result is always at least `1`, even when [width] is wider than the
/// screen.
///
/// Parameters:
/// - `context`: The [BuildContext] used to access the screen width.
/// - `width`: The minimum width of each grid item.
/// - `logData`: (Optional) Set to `true` to log the calculated count.
/// - `discardSize`: (Optional) Horizontal space to exclude from the calculation.
///
/// Returns the calculated `crossAxisCount` as an integer.
///
/// Note: this helper does not account for grid spacing. When spacing matters,
/// prefer [SliverGridDelegateWithMaxCrossAxisExtent].
int cGetResCrossCountGrid({
  required BuildContext context,
  required int width,
  bool logData = false,
  double? discardSize,
}) {
  _validatePositive(width, 'width');
  final available = _availableWidth(context, discardSize);
  final count = _crossCount(available, width);
  if (logData) {
    cLog('GridCount => $count');
  }
  return count;
}

/// Calculate the responsive `childAspectRatio` for a GridView based on item
/// dimensions.
///
/// The number of columns is the same value returned by
/// [cGetResCrossCountGrid], so the two helpers stay in sync. The ratio keeps
/// each item's height equal to [height] while its width fills the computed
/// column.
///
/// Parameters:
/// - `context`: The [BuildContext] used to access the screen width.
/// - `height`: The design height of each grid item.
/// - `width`: The design width of each grid item, used to compute the column
///   count.
/// - `logData`: (Optional) Set to `true` to log the calculated aspect ratio.
/// - `discardSize`: (Optional) Horizontal space to exclude from the calculation.
///
/// Returns the calculated `childAspectRatio` as a double.
///
/// Note: this helper does not account for grid spacing. When spacing matters,
/// prefer [SliverGridDelegateWithMaxCrossAxisExtent].
double cGetResGridRatio({
  required BuildContext context,
  required int height,
  required int width,
  bool logData = false,
  double? discardSize,
}) {
  _validatePositive(width, 'width');
  _validatePositive(height, 'height');
  final available = _availableWidth(context, discardSize);
  final itemWidth = available / _crossCount(available, width);
  final ratio = itemWidth / height;
  if (logData) {
    cLog('GridAspectRatio => $ratio');
  }
  return ratio;
}

/// Calculate the `childAspectRatio` for a GridView with a fixed
/// [crossAxisCount].
///
/// The ratio keeps each item's height equal to [height] while its width is the
/// available width divided by [crossAxisCount].
///
/// Parameters:
/// - `context`: The [BuildContext] used to access the screen width.
/// - `crossAxisCount`: The number of columns in the GridView.
/// - `height`: The design height of each grid item.
/// - `width`: Retained for backwards compatibility; it no longer affects the
///   result because the column width is derived from [crossAxisCount].
/// - `logData`: (Optional) Set to `true` to log the calculated aspect ratio.
/// - `discardSize`: (Optional) Horizontal space to exclude from the calculation.
///
/// Returns the calculated `childAspectRatio` as a double.
///
/// Note: this helper does not account for grid spacing. When spacing matters,
/// prefer [SliverGridDelegateWithMaxCrossAxisExtent].
double cGetGridRatio({
  required BuildContext context,
  required int crossAxisCount,
  required int height,
  required int width,
  bool logData = false,
  double? discardSize,
}) {
  _validatePositive(crossAxisCount, 'crossAxisCount');
  _validatePositive(height, 'height');
  final available = _availableWidth(context, discardSize);
  final ratio = (available / crossAxisCount) / height;
  if (logData) {
    cLog('GridAspectRatio => $ratio');
  }
  return ratio;
}
