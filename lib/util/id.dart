import 'dart:math';

/// Generates unique identifiers.
///
/// [ID] provides two kinds of identifiers:
/// - Snowflake IDs via [getSnowflakeID] / [getSnowflakeIDAsync].
/// - Short random IDs via [getUniqueID].
///
/// ## Isolate safety
///
/// Generator state is stored in static fields, so every isolate has its own
/// copy. Generating snowflake IDs from multiple isolates with the same
/// [machineId] can therefore produce duplicate IDs. Use a distinct
/// [machineId] per isolate (0-31), or generate IDs from a single isolate.
class ID {
  /// Milliseconds since the Unix epoch used as the snowflake timestamp base.
  ///
  /// 2021-07-01T00:00:00Z.
  // ignore: constant_identifier_names
  static const int EPOCH = 1625097600000;

  /// Number of bits reserved for the machine identifier.
  // ignore: constant_identifier_names
  static const int MACHINE_ID_BITS = 5;

  /// Number of bits reserved for the per-millisecond sequence.
  // ignore: constant_identifier_names
  static const int SEQUENCE_BITS = 12;

  /// Largest valid machine identifier.
  // ignore: constant_identifier_names
  static const int MAX_MACHINE_ID = (1 << MACHINE_ID_BITS) - 1;

  /// Maximum sequence value within a single millisecond.
  // ignore: constant_identifier_names
  static const int MAX_SEQUENCE = (1 << SEQUENCE_BITS) - 1;

  static const String _randomAlphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  static final Random _random = Random.secure();

  static int _lastTimestamp = -1;
  static int _sequence = 0;

  /// The machine identifier used in snowflake IDs.
  ///
  /// Must be between `0` and [MAX_MACHINE_ID] (inclusive).
  final int machineId;

  /// Creates a generator for the given [machineId].
  ///
  /// Throws an [ArgumentError] when [machineId] is outside the supported range.
  ID(this.machineId) {
    if (machineId < 0 || machineId > MAX_MACHINE_ID) {
      throw ArgumentError.value(
        machineId,
        'machineId',
        'Must be between 0 and $MAX_MACHINE_ID.',
      );
    }
  }

  /// Returns a snowflake ID synchronously.
  ///
  /// If more than [MAX_SEQUENCE] + 1 IDs are requested within the same
  /// millisecond, this method throws a [StateError] instead of blocking the
  /// isolate. Use [getSnowflakeIDAsync] to wait for the next millisecond.
  ///
  /// Throws a [StateError] if the system clock moves backwards.
  String getSnowflakeID() {
    final id = _tryNextSnowflake();
    if (id == null) {
      throw StateError(
        'Generated more than ${MAX_SEQUENCE + 1} IDs in one millisecond. '
        'Use getSnowflakeIDAsync() to wait for the next millisecond.',
      );
    }
    return id.toString();
  }

  /// Returns a snowflake ID, waiting for the next millisecond when the
  /// per-millisecond sequence is exhausted.
  ///
  /// Unlike [getSnowflakeID], this method never busy-waits or blocks the
  /// isolate while waiting.
  ///
  /// Throws a [StateError] if the system clock moves backwards.
  Future<String> getSnowflakeIDAsync() async {
    while (true) {
      final id = _tryNextSnowflake();
      if (id != null) {
        return id.toString();
      }
      await _waitNextMillis(_lastTimestamp);
    }
  }

  /// Returns the next snowflake ID, or `null` when the sequence for the
  /// current millisecond is exhausted.
  BigInt? _tryNextSnowflake() {
    final timestamp = DateTime.now().millisecondsSinceEpoch - EPOCH;

    if (timestamp < _lastTimestamp) {
      throw StateError('Clock moved backwards. Rejecting request.');
    }

    if (timestamp == _lastTimestamp) {
      _sequence = (_sequence + 1) & MAX_SEQUENCE;
      if (_sequence == 0) {
        // Sequence exhausted; let the caller wait or fail.
        return null;
      }
    } else {
      _sequence = 0;
    }

    _lastTimestamp = timestamp;

    return (BigInt.from(timestamp) << (MACHINE_ID_BITS + SEQUENCE_BITS)) |
        (BigInt.from(machineId) << SEQUENCE_BITS) |
        BigInt.from(_sequence);
  }

  /// Waits until the wall clock has advanced past [lastTimestamp].
  static Future<void> _waitNextMillis(int lastTimestamp) async {
    do {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    } while (DateTime.now().millisecondsSinceEpoch - EPOCH <= lastTimestamp);
  }

  /// Returns a short random identifier.
  ///
  /// [length] is the number of random characters to append. When [timeStamp]
  /// is `true`, a base-36 timestamp is prepended.
  ///
  /// Example:
  /// ```dart
  /// final id = ID(1);
  /// print(id.getUniqueID(8)); // e.g. "m3k9x2ab1z4f8c7d"
  /// ```
  String getUniqueID([int length = 4, bool timeStamp = true]) {
    if (length < 0) {
      throw ArgumentError.value(length, 'length', 'Must not be negative.');
    }

    final buffer = StringBuffer();
    if (timeStamp) {
      buffer.write(DateTime.now().millisecondsSinceEpoch.toRadixString(36));
    }
    for (var i = 0; i < length; i++) {
      buffer.write(_randomAlphabet[_random.nextInt(_randomAlphabet.length)]);
    }
    return buffer.toString();
  }
}
