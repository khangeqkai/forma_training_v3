import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../../../core/services/zstd_compression_service.dart';

part 'temporal_data_providers.g.dart';

@riverpod
Future<List<TemporalForceData>> temporalData(
  Ref ref,
  Uint8List storageBlob,
) async {
  try {
    // FIXED: Follow correct Python pipeline: Base64 decode → Zstd decompress → RLE-Delta decode
    // Step 1: Check if storageBlob is already Base64-decoded or still encoded
    Uint8List binaryData;
    if (storageBlob.length > 4 && 
        storageBlob[0] == 0x28 && 
        storageBlob[1] == 0xB5 && 
        storageBlob[2] == 0x2F && 
        storageBlob[3] == 0xFD) {
      // Already Zstd binary data (magic bytes 0x28B52FFD)
      binaryData = storageBlob;
    } else {
      // Need to Base64 decode first (the missing step!)
      final base64String = String.fromCharCodes(storageBlob);
      binaryData = base64Decode(base64String);
    }
    
    // Step 2: Zstd decompress
    final zstdDecompressed = await ZstdCompressionService.decompressTemporalBlob(binaryData);
    if (zstdDecompressed == null) {
      return [];
    }
    
    // Step 3: RLE-Delta decode
    final decodedData = await TemporalDataDecoder.decode(zstdDecompressed);
    
    return decodedData;
  } catch (e) {
    throw Exception('Failed to decode temporal data: $e');
  }
}

@riverpod
Future<TemporalDataSummary> temporalDataSummary(
  Ref ref,
  Uint8List storageBlob,
  DateTime sessionStart,
) async {
  try {
    // FIXED: Use same pipeline as temporalData provider
    // Step 1: Check if storageBlob is already Base64-decoded or still encoded
    Uint8List binaryData;
    if (storageBlob.length > 4 && 
        storageBlob[0] == 0x28 && 
        storageBlob[1] == 0xB5 && 
        storageBlob[2] == 0x2F && 
        storageBlob[3] == 0xFD) {
      // Already Zstd binary data (magic bytes 0x28B52FFD)
      binaryData = storageBlob;
    } else {
      // Need to Base64 decode first
      final base64String = String.fromCharCodes(storageBlob);
      binaryData = base64Decode(base64String);
    }
    
    // Step 2: Zstd decompress
    final zstdDecompressed = await ZstdCompressionService.decompressTemporalBlob(binaryData);
    if (zstdDecompressed == null) {
      return TemporalDataSummary.empty();
    }
    
    // Step 3: RLE-Delta decode
    final data = await TemporalDataDecoder.decode(zstdDecompressed);
    
    // Use the decompressed RLE+Delta data for summary
    return TemporalDataDecoder.getSummary(data, zstdDecompressed, sessionStart);
  } catch (e) {
    throw Exception('Failed to get temporal data summary: $e');
  }
}