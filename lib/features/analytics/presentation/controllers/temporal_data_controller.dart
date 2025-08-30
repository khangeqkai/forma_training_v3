import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';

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
      // The temporalDataBlob is already the decompressed RLE+Delta data
      // (Database storage: RLE+Delta → Zstd → Base64 → DB, but on retrieval it's decoded back to RLE+Delta)
      final decodedData = await TemporalDataDecoder.decode(session.temporalDataBlob!);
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
      // The temporalDataBlob is already the RLE+Delta data needed for summary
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