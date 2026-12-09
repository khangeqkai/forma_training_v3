import 'dart:ui';

/// Device colours as stored in the database: `#AARRGGBB` (written) or
/// `#RRGGBB` (also read). The `#` is optional when reading.
abstract final class ColorHex {
  static final _pattern = RegExp(r'^#?([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$');

  /// Parses a stored colour; throws [FormatException] when it is not one.
  static Color parse(String hex) {
    final match = _pattern.firstMatch(hex.trim());
    if (match == null) {
      throw FormatException(
        'Stored colour "$hex" is not #RRGGBB or #AARRGGBB',
      );
    }
    final digits = match.group(1)!;
    return Color(int.parse(digits.length == 6 ? 'FF$digits' : digits, radix: 16));
  }

  /// The `#AARRGGBB` form saved to the database.
  static String format(Color color) {
    String channel(double value) =>
        ((value * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    return '#${channel(color.a)}${channel(color.r)}${channel(color.g)}'
            '${channel(color.b)}'
        .toUpperCase();
  }
}
