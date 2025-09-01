import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';
import '../../domain/services/climbing_grade_strength_calculator_service.dart';
import '../../../../core/services/zstd_compression_service.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../../train/presentation/providers/endurance_profile_providers.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

part 'temporal_data_providers.g.dart';

@riverpod
Future<List<TemporalForceData>> temporalData(
  Ref ref,
  String blobHash,  // Use hash of blob for stable identity
) async {
  try {
    // Get the session that has this blob hash
    final sessions = await ref.read(maxPullSessionsProvider.future);
    final session = sessions.firstWhere(
      (s) => s.temporalDataBlob != null && s.temporalDataBlob.hashCode.toString() == blobHash,
      orElse: () => throw Exception('Session with blob hash not found'),
    );
    
    final storageBlob = session.temporalDataBlob!;
    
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
      // Check if it's valid Base64 before decoding
      try {
        final base64String = String.fromCharCodes(storageBlob);
        // Base64 strings only contain A-Z, a-z, 0-9, +, /, =
        final isBase64 = RegExp(r'^[A-Za-z0-9+/]*={0,2}$').hasMatch(base64String);
        if (isBase64) {
          binaryData = base64Decode(base64String);
        } else {
          // Not Base64, assume it's already binary
          binaryData = storageBlob;
        }
      } catch (e) {
        // If Base64 decode fails, assume it's already binary
        binaryData = storageBlob;
      }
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
ClimbingGradeStrengthCalculatorService climbingGradeStrengthCalculatorService(Ref ref) {
  return ClimbingGradeStrengthCalculatorService(
    ref.read(fingerStrengthLookupServiceProvider),
  );
}

@riverpod
Future<ClimbingMetricsEntity?> currentUserClimbingMetrics(Ref ref) async {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return null;
  
  final usecase = ref.read(getClimbingMetricsUsecaseProvider);
  final result = await usecase(currentUser.id);
  
  return result.fold(
    (failure) => null,
    (metrics) => metrics,
  );
}