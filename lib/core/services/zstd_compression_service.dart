import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:zstandard/zstandard.dart';

/// Zstd layer of the temporal blob pipeline: RLE+Delta → Zstd → Base64.
///
/// Failures throw. Returning the input instead would store or decode bytes
/// in the wrong format and lose the force curve without anyone knowing.
class ZstdCompressionService {
  static const List<int> _magic = [0x28, 0xB5, 0x2F, 0xFD];

  /// Whether [data] starts with the Zstd frame magic number.
  static bool isZstd(Uint8List data) {
    if (data.length < _magic.length) return false;
    for (var i = 0; i < _magic.length; i++) {
      if (data[i] != _magic[i]) return false;
    }
    return true;
  }

  /// Compresses RLE+Delta data. Throws [StateError] when Zstd fails.
  static Future<Uint8List> compressTemporalBlob(Uint8List data) async {
    if (data.isEmpty) {
      throw ArgumentError.value(data, 'data', 'No force samples to compress');
    }
    final compressed = await data.compress();
    if (compressed == null) {
      throw StateError('Zstd compression failed (${data.length} bytes)');
    }
    return compressed;
  }

  /// Recovers the RLE+Delta data from a stored blob whose storage Base64
  /// has been removed. Every reader goes through this, so all accept the
  /// same stored forms: a Zstd frame; a Zstd frame Base64-encoded a second
  /// time (some rows); RLE+Delta bytes older builds stored uncompressed.
  static Future<Uint8List> decodeStoredBlob(Uint8List bytes) {
    return decompressTemporalBlob(_unwrapSecondBase64(bytes));
  }

  static final _base64Text = RegExp(r'^[A-Za-z0-9+/]+={0,2}$');

  /// The inner bytes when [bytes] is Base64 text of a Zstd frame; [bytes]
  /// otherwise.
  static Uint8List _unwrapSecondBase64(Uint8List bytes) {
    if (isZstd(bytes)) return bytes;
    final text = String.fromCharCodes(bytes);
    if (text.length % 4 != 0 || !_base64Text.hasMatch(text)) return bytes;
    final inner = base64Decode(text);
    return isZstd(inner) ? inner : bytes;
  }

  /// Recovers the RLE+Delta data.
  ///
  /// Zstd frames are decompressed; a failure throws [StateError]. Data
  /// without the Zstd magic number is returned unchanged: older builds stored
  /// RLE+Delta bytes uncompressed when Zstd was unavailable.
  static Future<Uint8List> decompressTemporalBlob(Uint8List data) async {
    if (data.isEmpty) {
      throw const FormatException('No force samples stored');
    }
    if (!isZstd(data)) return data;
    final decompressed = await data.decompress();
    if (decompressed == null || decompressed.isEmpty) {
      throw StateError('Zstd decompression failed (${data.length} bytes)');
    }
    return decompressed;
  }
}
