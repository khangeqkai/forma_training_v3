import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'zstd_compression_service.dart';

/// Write side of the temporal blob pipeline: RLE+Delta → Zstd → Base64.
class TemporalBlobStorageService {
  /// Compresses RLE+Delta data with Zstd and Base64-encodes it for the
  /// database. Throws when compression fails, so the caller can keep the
  /// unsaved data and report it instead of storing a session without its
  /// force curve.
  static Future<String> prepareForStorage(Uint8List rleDeltaCompressedData) async {
    final zstdCompressed =
        await ZstdCompressionService.compressTemporalBlob(rleDeltaCompressedData);
    return base64Encode(zstdCompressed);
  }
}
