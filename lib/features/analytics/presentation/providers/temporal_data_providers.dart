import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';

part 'temporal_data_providers.g.dart';

@riverpod
Future<List<TemporalForceData>> temporalData(
  Ref ref,
  Uint8List storageBlob,
) async {
  try {
    // The storageBlob is already the decompressed RLE+Delta data
    // (Database storage: RLE+Delta → Zstd → Base64 → DB, but on retrieval it's decoded back to RLE+Delta)
    return await TemporalDataDecoder.decode(storageBlob);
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
    // The storageBlob is already the RLE+Delta data
    final data = await TemporalDataDecoder.decode(storageBlob);
    return TemporalDataDecoder.getSummary(data, storageBlob, sessionStart);
  } catch (e) {
    throw Exception('Failed to get temporal data summary: $e');
  }
}