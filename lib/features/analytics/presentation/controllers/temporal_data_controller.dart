import 'dart:convert';
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';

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
      // First, properly decompress the temporal data blob using the full storage pipeline
      // The temporalDataBlob from DB is: Base64-decoded Zstd-compressed RLE+Delta data
      // We need to: Zstd decompress → then RLE+Delta decode
      final base64Encoded = base64Encode(session.temporalDataBlob!);
      final rleDeltaData = await TemporalBlobStorageService.retrieveFromStorage(base64Encoded);
      
      if (rleDeltaData == null) {
        state = const AsyncValue.data([]);
        return;
      }
      
      // Now decode the properly decompressed RLE+Delta data
      final decodedData = await TemporalDataDecoder.decode(rleDeltaData);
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
      // First decompress the temporal data blob if available
      Uint8List? rleDeltaData;
      if (session.temporalDataBlob != null) {
        final base64Encoded = base64Encode(session.temporalDataBlob!);
        rleDeltaData = await TemporalBlobStorageService.retrieveFromStorage(base64Encoded);
      }
      
      final summary = await TemporalDataDecoder.getSummary(
        data,
        rleDeltaData,
        session.createdAt,
      );
      state = AsyncValue.data(summary);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}