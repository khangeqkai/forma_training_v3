import 'dart:convert';
import 'dart:typed_data';

import 'package:zstandard/zstandard.dart';

import '../entities/session_export_file.dart';
import 'export_cancellation.dart';

/// Unpacks Zstd-compressed bytes; returns null when they cannot be unpacked.
typedef ZstdDecompress = Future<Uint8List?> Function(Uint8List bytes);

Future<Uint8List?> _zstandardDecompress(Uint8List bytes) => bytes.decompress();

/// Decodes a stored force recording into raw samples.
///
/// The stored forms, as written by the save paths:
/// - Zstd over the RLE+Delta stream (the normal case),
/// - the bare RLE+Delta stream (saved when Zstd compression failed),
/// - either of those still Base64 text (max pull rows encoded twice).
///
/// Strict: unlike `RleDeltaCompressionService.decompress`, which skips
/// unknown bytes and reads cut-off numbers as zero, any byte that does not
/// fit the format throws a [FormatException], so a damaged recording can
/// never pass for a complete one.
class ForceSampleBlobDecoder {
  const ForceSampleBlobDecoder(
      {ZstdDecompress zstdDecompress = _zstandardDecompress})
      : _zstdDecompress = zstdDecompress;

  final ZstdDecompress _zstdDecompress;

  static const int sampleRateHz = 60;

  static const List<int> _zstdMagic = [0x28, 0xB5, 0x2F, 0xFD];
  static const int _tagZeroRun = 0x00;
  static const int _tagActiveSample = 0x01;

  /// Readings are stored in tenths of a kg.
  static const double _scale = 10.0;

  /// Same bound as the chart decoder (about 4.6 hours of pause): a longer
  /// run is a damaged length.
  static const int _maxZeroRun = 1000000;

  /// Varints in this format fit in 31 bits (5 bytes), which also keeps the
  /// bit operations below exact under JavaScript's 32-bit integers on web.
  static const int _maxVarintBytes = 5;
  static const int _maxVarintValue = 0x7FFFFFFF;

  /// Throws [ExportCancelledException] if [cancellation] is cancelled
  /// while decoding.
  Future<List<ForceSample>> decode(
    Uint8List storedBlob, {
    ExportCancellation? cancellation,
  }) =>
      _decode(storedBlob, allowBase64: true, cancellation: cancellation);

  Future<List<ForceSample>> _decode(
    Uint8List bytes, {
    required bool allowBase64,
    ExportCancellation? cancellation,
  }) async {
    if (bytes.isEmpty) {
      throw const FormatException('Recorded force data is empty');
    }
    if (_hasZstdMagic(bytes)) {
      Uint8List? rle;
      try {
        rle = await _zstdDecompress(bytes);
      } catch (_) {
        // The library throws on some damaged frames and returns null on
        // others; both mean the same thing here.
        rle = null;
      }
      if (rle == null || rle.isEmpty) {
        throw const FormatException(
            'Recorded force data could not be unpacked');
      }
      return _parseRle(rle, cancellation);
    }
    final first = bytes[0];
    if (first == _tagZeroRun || first == _tagActiveSample) {
      return _parseRle(bytes, cancellation);
    }
    if (allowBase64) {
      final Uint8List inner;
      try {
        inner = base64Decode(ascii.decode(bytes));
      } on FormatException {
        throw const FormatException(
            'Recorded force data is not in a known format');
      }
      return _decode(inner, allowBase64: false, cancellation: cancellation);
    }
    throw const FormatException('Recorded force data is not in a known format');
  }

  /// Samples decoded between pauses that let the UI draw a frame (in a
  /// browser, decoding shares the one thread with everything else).
  static const int _samplesPerYield = 20000;

  Future<List<ForceSample>> _parseRle(
    Uint8List bytes,
    ExportCancellation? cancellation,
  ) async {
    final samples = <ForceSample>[];
    var nextYield = _samplesPerYield;
    var offset = 0;
    var lastValue = 0;

    while (offset < bytes.length) {
      final tagOffset = offset;
      final tag = bytes[offset++];
      final (value, next) = _readVarint(bytes, offset);
      offset = next;

      if (samples.length >= nextYield) {
        nextYield += _samplesPerYield;
        await Future<void>.delayed(Duration.zero);
        cancellation?.check();
      }

      switch (tag) {
        case _tagZeroRun:
          if (value == 0 || value > _maxZeroRun) {
            throw FormatException(
                'Recorded force data has an invalid pause length',
                null,
                tagOffset);
          }
          for (var i = 0; i < value; i++) {
            // A single pause can hold up to [_maxZeroRun] samples.
            if (samples.length >= nextYield) {
              nextYield += _samplesPerYield;
              await Future<void>.delayed(Duration.zero);
              cancellation?.check();
            }
            samples.add(ForceSample(
              timeSeconds: samples.length / sampleRateHz,
              forceKg: 0,
              hand: null,
            ));
          }
        case _tagActiveSample:
          final zigzag = value >> 1;
          final delta = zigzag.isEven ? zigzag ~/ 2 : -((zigzag + 1) ~/ 2);
          lastValue += delta;
          if (lastValue <= 0) {
            throw FormatException(
                'Recorded force data has an invalid reading', null, tagOffset);
          }
          samples.add(ForceSample(
            timeSeconds: samples.length / sampleRateHz,
            forceKg: lastValue / _scale,
            hand: (value & 1) == 0 ? 'left' : 'right',
          ));
        default:
          throw FormatException(
              'Recorded force data is damaged', null, tagOffset);
      }
    }
    return samples;
  }

  static (int, int) _readVarint(Uint8List bytes, int offset) {
    var value = 0;
    for (var i = 0; i < _maxVarintBytes; i++) {
      final at = offset + i;
      if (at >= bytes.length) {
        throw FormatException('Recorded force data is cut off', null, at);
      }
      final byte = bytes[at];
      // Multiply instead of shifting: a 5th-byte shift would overflow 32 bits.
      value += (byte & 0x7F) * (1 << (7 * i));
      if ((byte & 0x80) == 0) {
        if (value > _maxVarintValue) break;
        return (value, at + 1);
      }
    }
    throw FormatException('Recorded force data is damaged', null, offset);
  }

  static bool _hasZstdMagic(Uint8List bytes) {
    if (bytes.length < _zstdMagic.length) return false;
    for (var i = 0; i < _zstdMagic.length; i++) {
      if (bytes[i] != _zstdMagic[i]) return false;
    }
    return true;
  }
}
