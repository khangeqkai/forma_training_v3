import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/services/zstd_compression_service.dart';

void main() {
  group('ZstdCompressionService.decodeStoredBlob', () {
    test('passes uncompressed RLE+Delta bytes from older builds through',
        () async {
      final raw = Uint8List.fromList([0x01, 0x05, 0x83, 0x00, 0xFF]);
      expect(await ZstdCompressionService.decodeStoredBlob(raw), raw);
    });

    test('keeps Base64-looking bytes that do not hide a Zstd frame', () async {
      // Valid Base64 text, but its content is not Zstd: left as stored
      final text = Uint8List.fromList(ascii.encode('QUJDRA=='));
      expect(await ZstdCompressionService.decodeStoredBlob(text), text);
    });

    test('an empty blob is an error, not an empty curve', () async {
      expect(
        () => ZstdCompressionService.decodeStoredBlob(Uint8List(0)),
        throwsFormatException,
      );
    });
  });
}
