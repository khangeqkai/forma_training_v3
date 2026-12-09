import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/utils/color_hex.dart';

void main() {
  test('reads #AARRGGBB and #RRGGBB, with or without #', () {
    expect(ColorHex.parse('#FFE53E3E'), const Color(0xFFE53E3E));
    expect(ColorHex.parse('e53e3e'), const Color(0xFFE53E3E));
    expect(ColorHex.parse('#80E53E3E'), const Color(0x80E53E3E));
  });

  test('writes #AARRGGBB that reads back', () {
    const color = Color(0xFF4FD1C7);
    expect(ColorHex.format(color), '#FF4FD1C7');
    expect(ColorHex.parse(ColorHex.format(color)), color);
  });

  test('throws on anything else instead of guessing a colour', () {
    for (final bad in ['', '#FFF', 'blue', '#GG0000', '#FF00000']) {
      expect(() => ColorHex.parse(bad), throwsFormatException, reason: bad);
    }
  });
}
