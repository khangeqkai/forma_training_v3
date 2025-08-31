import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../../core/services/zstd_compression_service.dart';

part 'temporal_data_controller.g.dart';

@riverpod
class TemporalDataController extends _$TemporalDataController {
  @override
  FutureOr<List<TemporalForceData>> build() async {
    return [];
  }

  /// Load and decode temporal data for a session
  Future<void> loadTemporalData(MaxPullSessionEntity session) async {
    if (session.temporalDataBlob == null) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    
    try {
      // FIXED: Follow correct Python pipeline: Base64 decode → Zstd decompress → RLE-Delta decode
      
      // Step 1: Check if temporalDataBlob is already Base64-decoded or still encoded
      Uint8List binaryData;
      if (session.temporalDataBlob!.length > 4 && 
          session.temporalDataBlob![0] == 0x28 && 
          session.temporalDataBlob![1] == 0xB5 && 
          session.temporalDataBlob![2] == 0x2F && 
          session.temporalDataBlob![3] == 0xFD) {
        // Already Zstd binary data (magic bytes 0x28B52FFD)
        binaryData = session.temporalDataBlob!;
      } else {
        // Need to Base64 decode first (the missing step!)
        final base64String = String.fromCharCodes(session.temporalDataBlob!);
        binaryData = base64Decode(base64String);
      }
      
      // Step 2: Zstd decompress
      final zstdDecompressed = await ZstdCompressionService.decompressTemporalBlob(binaryData);
      if (zstdDecompressed == null) {
        state = const AsyncValue.data([]);
        return;
      }
      
      // Step 3: RLE-Delta decode
      final decodedData = await TemporalDataDecoder.decode(zstdDecompressed);
      
      state = AsyncValue.data(decodedData);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Get current temporal data
  List<TemporalForceData> getCurrentData() {
    return state.value ?? [];
  }
}

@riverpod
class TemporalDataSummaryController extends _$TemporalDataSummaryController {
  @override
  FutureOr<TemporalDataSummary> build() async {
    return TemporalDataSummary.empty();
  }

  /// Load summary for temporal data
  Future<void> loadSummary(
    List<TemporalForceData> data,
    MaxPullSessionEntity session,
  ) async {
    state = const AsyncValue.loading();
    
    try {
      final summary = await TemporalDataDecoder.getSummary(
        data,
        session.temporalDataBlob,
        session.createdAt,
      );
      state = AsyncValue.data(summary);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}