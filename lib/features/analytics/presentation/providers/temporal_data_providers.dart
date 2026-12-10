import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../domain/services/climbing_grade_strength_calculator_service.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../../../core/services/zstd_compression_service.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';

part 'temporal_data_providers.g.dart';

@riverpod
Future<List<TemporalForceData>> temporalData(
  Ref ref,
  String sessionId,
) async {
  try {
    final session =
        await ref.watch(maxPullSessionByIdProvider(sessionId).future);
    final storageBlob = session.temporalDataBlob;
    if (storageBlob == null) {
      throw StateError('Session $sessionId has no recorded force data');
    }
    
    final samples = await ZstdCompressionService.decodeStoredBlob(storageBlob);

    // Step 3: RLE-Delta decode
    final decodedData = await TemporalDataDecoder.decode(samples);
    
    return decodedData;
  } catch (e) {
    throw Exception('Failed to decode temporal data: $e');
  }
}

@riverpod
ClimbingGradeStrengthCalculatorService climbingGradeStrengthCalculatorService(Ref ref) {
  return ClimbingGradeStrengthCalculatorService(
    ref.read(fingerStrengthLookupServiceProvider),
  );
}
