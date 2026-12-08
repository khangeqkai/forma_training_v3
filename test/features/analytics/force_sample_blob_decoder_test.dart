import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/services/export_cancellation.dart';
import 'package:forma_training/features/analytics/domain/services/force_sample_blob_decoder.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart'
    show HandSelection;
import 'package:forma_training/features/train/domain/services/rle_delta_compression_service.dart';

// The Zstd plugin cannot run in VM tests. A stand-in "Zstd" frame is the
// magic bytes followed by the payload unchanged; the real library is
// exercised by the web smoke test.
const _magic = [0x28, 0xB5, 0x2F, 0xFD];

Uint8List _fakeZstd(Uint8List payload) =>
    Uint8List.fromList([..._magic, ...payload]);

Future<Uint8List?> _fakeUnzstd(Uint8List bytes) async =>
    Uint8List.sublistView(bytes, _magic.length);

const _decoder = ForceSampleBlobDecoder(zstdDecompress: _fakeUnzstd);

/// 30 zero samples, 40 rising left-hand samples, 10 zero samples,
/// 20 falling right-hand samples.
final _input = <(double, HandSelection)>[
  for (var i = 0; i < 30; i++) (0.0, HandSelection.none),
  for (var i = 0; i < 40; i++) (10 + i * 0.7, HandSelection.left),
  for (var i = 0; i < 10; i++) (0.0, HandSelection.none),
  for (var i = 0; i < 20; i++) (60 - i * 1.3, HandSelection.right),
];

Future<Uint8List> _rle() async =>
    (await RleDeltaCompressionService.compress(forceData: _input))!;

void main() {
  test('decodes the normal stored form exactly', () async {
    final rle = await _rle();
    final samples = await _decoder.decode(_fakeZstd(rle));
    final reference =
        (await RleDeltaCompressionService.decompress(compressedData: rle))!;

    expect(samples, hasLength(_input.length));
    for (var i = 0; i < samples.length; i++) {
      final (timeMs, force, hand) = reference[i];
      expect(samples[i].forceKg, force, reason: 'sample $i');
      expect(samples[i].timeSeconds, closeTo(timeMs / 1000, 1e-9));
      expect(
          samples[i].hand,
          switch (hand) {
            HandSelection.left => 'left',
            HandSelection.right => 'right',
            HandSelection.none => null,
          });
    }
    expect(samples[30].forceKg, 10.0);
    expect(samples[99].forceKg, closeTo(60 - 19 * 1.3, 0.05));
  });

  test('decodes a bare RLE stream saved without Zstd', () async {
    final samples = await _decoder.decode(await _rle());
    expect(samples, hasLength(_input.length));
  });

  test('decodes Base64 text of either form', () async {
    final rle = await _rle();
    for (final bytes in [_fakeZstd(rle), rle]) {
      final text = Uint8List.fromList(utf8.encode(base64Encode(bytes)));
      expect(await _decoder.decode(text), hasLength(_input.length));
    }
  });

  test('stops a long decode when cancelled', () async {
    // One pause of 50,000 samples: the decoder pauses inside it and then
    // sees the cancellation.
    final cancellation = ExportCancellation()..cancel();
    final longPause = Uint8List.fromList([0x00, 0xD0, 0x86, 0x03]);
    await expectLater(
      _decoder.decode(longPause, cancellation: cancellation),
      throwsA(isA<ExportCancelledException>()),
    );
    expect(await _decoder.decode(longPause), hasLength(50000));
  });

  group('rejects', () {
    Future<void> rejects(Uint8List bytes) =>
        expectLater(_decoder.decode(bytes), throwsA(isA<FormatException>()));

    test('empty data', () => rejects(Uint8List(0)));

    test('data in no known format',
        () => rejects(Uint8List.fromList(utf8.encode('not a recording!'))));

    test('a recording cut off mid-number', () async {
      // Active sample whose varint continuation byte is missing.
      await rejects(Uint8List.fromList([0x01, 0x80]));
    });

    test('an unknown tag in the middle', () async {
      final rle = await _rle();
      // The stream opens with a 2-byte pause (tag 0x00, run 30), so a tag
      // starts at offset 2.
      expect(rle.sublist(0, 2), [0x00, 30]);
      final damaged =
          Uint8List.fromList([...rle.sublist(0, 2), 0x07, ...rle.sublist(2)]);
      await rejects(_fakeZstd(damaged));
    });

    test(
        'a zero-length pause', () => rejects(Uint8List.fromList([0x00, 0x00])));

    test('a reading that drops to zero or below', () async {
      // Deltas of +100 then -100 tenths of a kg: the second reading is 0.
      // Packed = zigzag(delta) << 1 | hand: 400 = [0x90, 0x03],
      // 398 = [0x8E, 0x03].
      await rejects(Uint8List.fromList([0x01, 0x90, 0x03, 0x01, 0x8E, 0x03]));
    });

    test('Zstd data the library throws on', () async {
      const decoder = ForceSampleBlobDecoder(zstdDecompress: _throwingUnzstd);
      await expectLater(decoder.decode(_fakeZstd(Uint8List.fromList([1]))),
          throwsA(isA<FormatException>()));
    });

    test('Zstd data that does not unpack', () async {
      const decoder = ForceSampleBlobDecoder(zstdDecompress: _failingUnzstd);
      await expectLater(decoder.decode(_fakeZstd(Uint8List.fromList([1]))),
          throwsA(isA<FormatException>()));
    });
  });
}

Future<Uint8List?> _failingUnzstd(Uint8List _) async => null;

Future<Uint8List?> _throwingUnzstd(Uint8List _) async =>
    throw Exception('ZSTD_error_corruption_detected');
